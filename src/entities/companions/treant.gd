class_name Treant
extends Companion
## The Druid's treant, raised with F for a while. Slow and tough: it swats what
## stands next to it, and its roots reach any caster around it (its reach counts
## from the treant, not from the hero).

const WALK_SPEED: float = 52.0
const HEEL: float = 44.0
const SWAT_REACH: float = 22.0
const SWAT_EVERY: float = 1.9
const SWAT_POWER: float = 0.7
## From the order to the roots breaking the ground.
const ROOT_TIME: float = 0.2
const LOST: float = 190.0

var lifetime: float = 45.0
var _root_left: float = 0.0


func _init() -> void:
	taunt_time = 4.0  # tough: it is meant to hold them


func kind() -> StringName:
	return &"treant"


func body_size() -> Vector2:
	return Vector2(14, 18)


func send_at(enemy: Enemy) -> void:
	super.send_at(enemy)
	_root_left = ROOT_TIME
	_look(enemy.global_position - global_position)
	_frames.play_roll(ROOT_TIME + 0.4)  # enemies' casting frames: arms up


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0 and prey == null and not health.is_dead():
		fell.emit()
		leave()
		return
	_sprite.visible = lifetime > 3.0 or fmod(lifetime, 0.3) < 0.2
	super._physics_process(delta)


func _strike(delta: float) -> void:
	_root_left -= delta
	if _root_left > 0.0:
		return
	var caught: Enemy = prey
	prey = null
	RootBurst.under(caught)
	struck.emit(caught)


func _live(_delta: float) -> void:
	var to_player: Vector2 = player.global_position - global_position
	if to_player.length() > LOST:
		_rejoin()
		return
	var enemy: Enemy = _nearest_enemy(global_position, SWAT_REACH)
	if enemy != null and _attack_left <= 0.0:
		_attack_left = SWAT_EVERY
		_look(enemy.global_position - global_position)
		_frames.play_attack(0.5)
		_hit(enemy, SWAT_POWER)
	elif enemy == null and to_player.length() > HEEL:
		velocity = to_player.normalized() * WALK_SPEED
