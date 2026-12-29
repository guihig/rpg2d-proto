class_name ZoneFog
extends CanvasLayer
## Drifting fog drawn over the world (under the HUD) in foggy zones
## (ZoneData.fog). The Overworld sets `target` and calls follow() with the
## view's top-left corner each frame; the fog thickens and thins smoothly.

const SHADER: Shader = preload("res://src/world/overworld/zone_fog.gdshader")
## How fast the fog follows `target` (per second).
const BLEND_SPEED: float = 0.8

## The fog amount to blend to (0..1).
var target: float = 0.0
var amount: float = 0.0
var _material: ShaderMaterial


func _ready() -> void:
	layer = 1
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.frequency = 0.02
	noise.fractal_octaves = 3
	var texture: NoiseTexture2D = NoiseTexture2D.new()
	texture.width = 128
	texture.height = 128
	texture.seamless = true
	texture.noise = noise
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter(&"noise", texture)
	var rect: ColorRect = ColorRect.new()
	rect.material = _material
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(rect)
	_apply()


## Snaps to `target` (on load, so you don't watch it roll in).
func settle() -> void:
	amount = target
	_apply()


func follow(view_origin: Vector2, delta: float, hero: Vector2 = Vector2(-9999.0, -9999.0)) -> void:
	amount = move_toward(amount, target, delta * BLEND_SPEED)
	_material.set_shader_parameter(&"offset", view_origin)
	_material.set_shader_parameter(&"clear_at", hero)
	_apply()


func _apply() -> void:
	_material.set_shader_parameter(&"amount", amount)
	visible = amount > 0.001
