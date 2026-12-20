class_name VelocityComponent
extends Node
## Acceleration/friction movement for a CharacterBody2D. States call
## accelerate_towards()/decelerate() then move(body) each physics frame.

@export var max_speed: float = 80.0
@export var acceleration: float = 900.0
@export var friction: float = 1200.0
## Optional: if set, max speed comes from its move_speed stat.
@export var stats: StatsComponent
@export var knockback: KnockbackComponent

var velocity: Vector2 = Vector2.ZERO


func get_max_speed() -> float:
	return stats.get_stat(&"move_speed") if stats else max_speed


func accelerate_towards(direction: Vector2, delta: float) -> void:
	var target: Vector2 = direction.limit_length(1.0) * get_max_speed()
	velocity = velocity.move_toward(target, acceleration * delta)


func decelerate(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, friction * delta)


## Instantly set velocity (dodge rolls, dashes).
func set_velocity(value: Vector2) -> void:
	velocity = value


func move(body: CharacterBody2D) -> void:
	var extra: Vector2 = knockback.velocity if knockback else Vector2.ZERO
	body.velocity = velocity + extra
	body.move_and_slide()
	# Side view (grounded bodies): landing or bumping a ceiling stops vertical speed.
	if body.motion_mode == CharacterBody2D.MOTION_MODE_GROUNDED:
		if (body.is_on_floor() and velocity.y > 0.0) or (body.is_on_ceiling() and velocity.y < 0.0):
			velocity.y = 0.0
