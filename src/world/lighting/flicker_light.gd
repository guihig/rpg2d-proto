class_name FlickerLight
extends PointLight2D
## A light that flickers a little in strength and reach: wall torches (the
## defaults) and glowing creatures like wisps. Cosmetic randomness (randf),
## counted in game time. Outdoors, DayNight turns them down by day (`dim`).

const GROUP: StringName = &"flicker_lights"

@export var radius: int = 88
@export var tint: Color = Color(1.0, 0.72, 0.4)
@export var strength: float = 1.0
## How much the strength wobbles (fraction of `strength`).
@export var flicker: float = 0.12

## Multiplies the strength (DayNight sets it outdoors; 1 in caves).
var dim: float = 1.0
var _time: float = 0.0
var _speed: float = 1.0


func _ready() -> void:
	add_to_group(GROUP)
	texture = CaveLighting.light_texture(radius)
	color = tint
	energy = strength
	CaveLighting.cast_shadows(self)
	_time = randf() * 100.0
	_speed = randf_range(0.8, 1.25)


func _process(delta: float) -> void:
	_time += delta * _speed
	var wobble: float = sin(_time * 7.0) * 0.5 + sin(_time * 13.3) * 0.3 + sin(_time * 2.1) * 0.2
	energy = dim * strength * (1.0 + flicker * wobble)
	texture_scale = 1.0 + 0.03 * wobble
