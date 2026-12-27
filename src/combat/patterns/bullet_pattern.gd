class_name BulletPattern
extends Resource
## A projectile pattern: `count` bullets spread over `spread_degrees` (360 = ring),
## fired in `waves`, each wave rotated by `rotation_per_wave_degrees`. The fields
## under "Flight" shape bullet-hell patterns (bosses): walls with a gap, waves that
## aim again, lines of bullets at layered speeds, bullets that slow, stop, turn
## back toward the target or burst into rings. All off by default.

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

@export_group("Flight")
## Melee swings can't cut it (it wears a dark ring to say so).
@export var sturdy: bool = false
## Each wave aims at the target again (a stream that follows you).
@export var aim_each_wave: bool = false
## Turns the whole pattern off the aim (a sweep starts to one side).
@export var aim_offset_degrees: float = 0.0
## No bullets within this arc around the aim (a wall with a door), turning
## `gap_drift_degrees` further each wave.
@export_range(0.0, 180.0) var gap_degrees: float = 0.0
@export var gap_drift_degrees: float = 0.0
## Each direction fires this many bullets, each `layer_speed` times slower than
## the one before: the pattern comes as lines.
@export_range(1, 6) var layers: int = 1
@export var layer_speed: float = 0.75
## Speed change per second (negative slows down), kept within min..max speed.
@export var accel: float = 0.0
@export var min_speed: float = 0.0
@export var max_speed: float = 400.0
## Seconds after which each bullet turns toward the target, once, at
## `retarget_speed` (0 = never).
@export var retarget_after: float = 0.0
@export var retarget_speed: float = 120.0
## When its life runs out, each bullet bursts into this many (a ring) at
## `burst_speed`. The burst does not burst again.
@export_range(0, 24) var burst_count: int = 0
@export var burst_speed: float = 70.0


## Unit directions of one wave, centered on `aim`.
func directions(aim: Vector2, wave: int = 0) -> Array[Vector2]:
	var turned: float = aim.angle() + deg_to_rad(aim_offset_degrees)
	var base: float = turned + deg_to_rad(rotation_per_wave_degrees * wave)
	var dirs: Array[Vector2] = []
	if count <= 1:
		dirs.append(Vector2.from_angle(base))
		return dirs
	var spread: float = deg_to_rad(spread_degrees)
	var is_ring: bool = spread_degrees >= 360.0
	# A ring divides by count (no duplicate at 360°); an arc includes both ends.
	var step: float = spread / count if is_ring else spread / (count - 1)
	var start: float = base if is_ring else base - spread / 2.0
	var door: float = turned + deg_to_rad(gap_drift_degrees * wave)
	for i: int in count:
		var angle: float = start + step * i
		if (
			gap_degrees > 0.0
			and absf(angle_difference(angle, door)) < deg_to_rad(gap_degrees) / 2.0
		):
			continue
		dirs.append(Vector2.from_angle(angle))
	return dirs


## Speeds of the bullets fired along one direction (one per layer).
func speeds() -> PackedFloat32Array:
	var out: PackedFloat32Array = []
	for layer: int in layers:
		out.append(speed * pow(layer_speed, layer))
	return out


## Whether bullets change in flight (speed, a turn or a burst).
func shapes_flight() -> bool:
	return accel != 0.0 or retarget_after > 0.0 or burst_count > 0


## Seconds from the first wave to the last.
func duration() -> float:
	return (waves - 1) * wave_delay
