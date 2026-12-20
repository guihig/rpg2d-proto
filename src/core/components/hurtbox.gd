class_name Hurtbox
extends Area2D
## Receives DamageInfo, applies defense, forwards to Health and Knockback.
## Set `invulnerable` from a Dodge state for i-frames.

signal hurt(info: DamageInfo)

@export var team: StringName = &"enemy"
@export var health: HealthComponent
## Optional: provides the defense stat.
@export var stats: StatsComponent
## Optional: receives the hit's knockback impulse.
@export var knockback: KnockbackComponent
## Seconds of invulnerability after each hit (0 = none).
@export var invulnerability_time: float = 0.0

var invulnerable: bool = false


## Returns true if the hit landed.
func receive(info: DamageInfo) -> bool:
	if invulnerable or info.team == team:
		return false
	if health != null and health.is_dead():
		return false
	var defense: float = stats.get_stat(&"defense") if stats else 0.0
	info.amount = DamageCalc.mitigate(info.amount, defense)
	if health != null:
		health.take_damage(info.amount, info)
	if knockback != null and info.knockback != Vector2.ZERO:
		knockback.apply(info.knockback)
	hurt.emit(info)
	if invulnerability_time > 0.0 and is_inside_tree():
		_start_invulnerability()
	return true


func _start_invulnerability() -> void:
	invulnerable = true
	await get_tree().create_timer(invulnerability_time).timeout
	invulnerable = false
