class_name Hurtbox
extends Area2D
## Receives DamageInfo, applies defense, forwards to Health and Knockback.
## Two independent kinds of invulnerability:
##  - `invulnerable`: a flag owned by gameplay states (e.g. Dodge i-frames)
##  - post-hit i-frames: `invulnerability_time` seconds after each landed hit
## Keeping them separate means one never cancels the other.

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
## Multiplier on hits before defense (talents).
var damage_taken: float = 1.0
var _iframes_left: float = 0.0


func is_invulnerable() -> bool:
	return invulnerable or _iframes_left > 0.0


## True while post-hit i-frames are running (used for blinking).
func has_hit_iframes() -> bool:
	return _iframes_left > 0.0


func _physics_process(delta: float) -> void:
	if _iframes_left > 0.0:
		_iframes_left -= delta


## Returns true if the hit landed.
func receive(info: DamageInfo) -> bool:
	if is_invulnerable() or info.team == team:
		return false
	if health != null and health.is_dead():
		return false
	var defense: float = stats.get_stat(&"defense") if stats else 0.0
	defense = DamageCalc.defense_against(info.type, defense) * info.armor_share
	var scale: float = damage_taken * LevelGap.for_hit(info, owner)
	scale *= LevelGap.boss_scale(info.source)
	if scale != 1.0:
		info.amount = maxi(1, roundi(info.amount * scale))
	info.amount = DamageCalc.mitigate(info.amount, defense)
	if invulnerability_time > 0.0:
		_iframes_left = invulnerability_time
	if knockback != null and info.knockback != Vector2.ZERO:
		knockback.apply(info.knockback)
	if health != null:
		health.take_damage(info.amount, info)
	# After damage, so listeners can check health.is_dead().
	hurt.emit(info)
	return true
