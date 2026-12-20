class_name KnockbackComponent
extends Node
## Holds a knockback velocity that decays over time. VelocityComponent adds it.

@export var decay: float = 900.0
## 0 = full knockback, 1 = immune (bosses).
@export_range(0.0, 1.0) var resistance: float = 0.0

var velocity: Vector2 = Vector2.ZERO


func apply(impulse: Vector2) -> void:
	velocity = impulse * (1.0 - resistance)


func is_active() -> bool:
	return velocity != Vector2.ZERO


func tick(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, decay * delta)


func _physics_process(delta: float) -> void:
	tick(delta)
