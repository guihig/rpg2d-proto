class_name ZoneSnow
extends CanvasLayer
## Falling snow drawn over the world (under the HUD) where it snows
## (ZoneData.snow), the counterpart of ZoneFog. The Overworld sets `target` and
## calls follow() with the view's top-left corner each frame; it gets thicker and
## thinner smoothly.

const SHADER: Shader = preload("res://src/world/overworld/zone_snow.gdshader")
## How fast the snow follows `target` (per second).
const BLEND_SPEED: float = 0.8

## The amount of snow to blend to (0..1).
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
	_apply()


## Snaps to `target` (on load).
func settle() -> void:
	amount = target
	_apply()


func follow(view_origin: Vector2, delta: float) -> void:
	amount = move_toward(amount, target, delta * BLEND_SPEED)
	_material.set_shader_parameter(&"offset", view_origin)
	_apply()


func _apply() -> void:
	_material.set_shader_parameter(&"amount", amount)
	visible = amount > 0.001
