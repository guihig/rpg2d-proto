class_name HealthComponent
extends Node
## Hit points. If `stats` is set, max_health follows its max_hp stat.

signal damaged(amount: int, info: DamageInfo)
signal healed(amount: int)
signal health_changed(current: int, maximum: int)
signal died

@export var max_health: int = 10
@export var stats: StatsComponent

var current: int = 0


func _ready() -> void:
	if stats != null:
		max_health = maxi(1, int(stats.get_stat(&"max_hp")))
		stats.stats_changed.connect(_on_stats_changed)
	current = max_health


func is_dead() -> bool:
	return current <= 0


## Applies damage and returns the amount actually removed.
func take_damage(amount: int, info: DamageInfo = null) -> int:
	if is_dead() or amount <= 0:
		return 0
	var applied: int = mini(amount, current)
	current -= applied
	damaged.emit(applied, info)
	health_changed.emit(current, max_health)
	if current == 0:
		died.emit()
	return applied


## Heals and returns the amount actually restored. Dead actors can't be healed.
func heal(amount: int) -> int:
	if is_dead() or amount <= 0:
		return 0
	var applied: int = mini(amount, max_health - current)
	if applied > 0:
		current += applied
		healed.emit(applied)
		health_changed.emit(current, max_health)
	return applied


## Changes max health, keeping the current HP ratio (e.g. when equipping gear).
func set_max_health(value: int) -> void:
	value = maxi(1, value)
	if value == max_health:
		return
	var ratio: float = float(current) / float(max_health)
	max_health = value
	if not is_dead():
		current = clampi(roundi(ratio * max_health), 1, max_health)
	health_changed.emit(current, max_health)


func _on_stats_changed() -> void:
	set_max_health(int(stats.get_stat(&"max_hp")))
