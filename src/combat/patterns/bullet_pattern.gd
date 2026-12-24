class_name BulletPattern
extends Resource
## A projectile pattern: `count` bullets spread over `spread_degrees` (360 = ring),
## fired in `waves`, each wave rotated by `rotation_per_wave_degrees`.

@export_range(1, 64) var count: int = 1
@export_range(0.0, 360.0) var spread_degrees: float = 0.0
@export var speed: float = 90.0
@export var damage: int = 3
## Multiplier on each bullet's whole hit (damage + attack stat).
@export var power: float = 1.0
@export_range(1, 32) var waves: int = 1
@export var wave_delay: float = 0.2
@export var rotation_per_wave_degrees: float = 0.0
@export var lifetime: float = 3.0
## Extra targets each bullet passes through (0 = stops at the first hit).
@export_range(0, 10) var pierce: int = 0
## How the bullets look, and by that what they are: physical ones are stopped by
## armor, magic ones only half (ProjectileLooks).
@export var look: StringName = &""
## Degrees per second a bullet bends toward the closest foe ahead (0 = straight).
@export var homing: float = 0.0
@export var knockback: float = 60.0
## Telegraph time before the first wave (enemy flashes so players can react).
@export var windup: float = 0.35


## Unit directions of one wave, centered on `aim`.
func directions(aim: Vector2, wave: int = 0) -> Array[Vector2]:
	var base: float = aim.angle() + deg_to_rad(rotation_per_wave_degrees * wave)
	var dirs: Array[Vector2] = []
	if count <= 1:
		dirs.append(Vector2.from_angle(base))
		return dirs
	var spread: float = deg_to_rad(spread_degrees)
	var is_ring: bool = spread_degrees >= 360.0
	# A ring divides by count (no duplicate at 360°); an arc includes both ends.
	var step: float = spread / count if is_ring else spread / (count - 1)
	var start: float = base if is_ring else base - spread / 2.0
	for i: int in count:
		dirs.append(Vector2.from_angle(start + step * i))
	return dirs


## Seconds from the first wave to the last.
func duration() -> float:
	return (waves - 1) * wave_delay
