class_name ZoneSea
extends CanvasLayer
## The light of a sea that hangs overhead (ZoneData.sea): nets of light wander over the
## ground and bubbles go up past them, the way ZoneSnow draws snow. The Overworld sets
## `target` and calls follow() with the view's top-left corner and the daylight each
## frame; the deeper the region and the later the hour, the fainter the nets.

const SHADER: Shader = preload("res://src/world/overworld/zone_sea.gdshader")
## How fast the light follows `target` (per second).
const BLEND_SPEED: float = 0.6
## What is left of the nets at midnight.
const NIGHT: float = 0.25

## The amount of light to blend to (0..1).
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
	_material.set_shader_parameter(&"amount", amount * lerpf(NIGHT, 1.0, daylight))
	_material.set_shader_parameter(&"depth", minf(1.0, amount * 8.0))
	visible = amount > 0.001
