class_name ZoneClouds
extends CanvasLayer
## Clouds going by (ZoneData.clouds): the shadows of big slow clouds slide over the ground
## and the open sky between the islands, the way ZoneSea draws its light. The Overworld
## sets `target` and calls follow() with the view's top-left corner and the daylight each
## frame; at night the shadows are gone.

const SHADER: Shader = preload("res://src/world/overworld/zone_clouds.gdshader")
## How fast the shadows follow `target` (per second).
const BLEND_SPEED: float = 0.6

## The amount of cloud to blend to (0..1).
var target: float = 0.0
var amount: float = 0.0
var _material: ShaderMaterial


func _ready() -> void:
	layer = 1
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	var rect: ColorRect = ColorRect.new()
	rect.material = _material
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(rect)
	_apply(1.0)


## Snaps to `target` (on load).
func settle() -> void:
	amount = target
	_apply(1.0)


func follow(view_origin: Vector2, daylight: float, delta: float) -> void:
	amount = move_toward(amount, target, delta * BLEND_SPEED)
	_material.set_shader_parameter(&"offset", view_origin)
	_apply(daylight)


func _apply(daylight: float) -> void:
	_material.set_shader_parameter(&"amount", amount * daylight)
	visible = amount * daylight > 0.001
