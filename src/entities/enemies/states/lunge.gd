extends EnemyState
## Melee attack: telegraph (shake + red tint), dash at the player's position,
## then recover. The hitbox is only active during the dash.

const TELEGRAPH_COLOR: Color = Color(1.0, 0.45, 0.45)

@export var hitbox: Hitbox
@export var windup: float = 0.4
@export var dash_time: float = 0.22
@export var dash_speed: float = 170.0
@export var recover: float = 0.35

var _time: float = 0.0
var _phase: int = 0
var _direction: Vector2 = Vector2.ZERO


func enter(_previous: StringName, _data: Dictionary) -> void:
	_time = 0.0
	_phase = 0
	enemy.movement.set_velocity(Vector2.ZERO)
	enemy.sprite.modulate = TELEGRAPH_COLOR
	enemy.face(enemy.direction_to_target())
	enemy.acted.emit(&"windup", windup)


func exit() -> void:
	hitbox.deactivate()
	enemy.sprite.modulate = Color.WHITE
	enemy.sprite.position = Vector2.ZERO
	enemy.start_attack_cooldown()
	enemy.acted.emit(&"idle", 0.0)


func physics_update(delta: float) -> void:
	_time += delta
	match _phase:
		0:
			enemy.sprite.position.x = 1.0 if int(_time * 40.0) % 2 == 0 else -1.0
			if _time >= windup:
				_phase = 1
				_time = 0.0
				enemy.sprite.position = Vector2.ZERO
				enemy.sprite.modulate = Color.WHITE
				_direction = enemy.direction_to_target()
				enemy.face(_direction)
				enemy.movement.set_velocity(_direction * dash_speed)
				hitbox.activate()
				Audio.play_at(&"enemy_strike", enemy.global_position)
				enemy.acted.emit(&"strike", dash_time + recover)
		1:
			if _time >= dash_time:
				_phase = 2
				_time = 0.0
				hitbox.deactivate()
		2:
			enemy.movement.decelerate(delta)
			if _time >= recover:
				transition_to(&"Chase")
				return
	enemy.movement.move(enemy)
