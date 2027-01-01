class_name HitFeedback
extends Node
## Visual/feel response when `hurtbox` takes a hit: white flash, damage number,
## hitstop and screen shake. Purely cosmetic; gameplay never depends on it.

const FLASH_SHADER: Shader = preload("res://src/core/shaders/hit_flash.gdshader")
const FLASH_TIME: float = 0.12
const GROUP: StringName = &"hit_feedback"
## Darkness (1 - luminance of the light) where the rim starts, and how much more
## darkness until it is full.
const RIM_FROM: float = 0.2
const RIM_SPAN: float = 0.3
## The edge's own color before the light is taken out of it.
const RIM_TINT: Color = Color(0.8, 0.86, 1.0)
## The rim changes on actors only when it moved by this much.
const RIM_STEP: float = 0.03

## The light edge every actor wears now (0..1) and its color (set_rim).
static var rim: float = 0.0
static var rim_color: Color = RIM_TINT

@export var hurtbox: Hurtbox
@export var sprite: CanvasItem
## Player hits use red numbers and stronger shake/hitstop.
@export var is_player: bool = false
## How much of every light the sprite takes. Bosses stand in their own glow, so
## theirs is lower, and lowest for the pale ones (set in their scenes).
@export_range(0.0, 1.0) var light_share: float = 1.0:
	set(value):
		light_share = value
		if _material != null:
			_material.set_shader_parameter(&"light_share", value)

var _material: ShaderMaterial
var _tween: Tween


## The rim for a scene lit by `light` (its CanvasModulate): none in daylight,
## full where the light is about half gone, so the hero and enemies stay clear of
## dark ground (the Duskmere, the Tempest Stair, any night).
static func rim_for(light: Color) -> float:
	return clampf((1.0 - light.get_luminance() - RIM_FROM) / RIM_SPAN, 0.0, 1.0)


## Gives every actor in `tree` (and those made later) a light edge of `amount`.
## `light` is the scene's light, partly divided back out of the color so the
## edge stays pale under a dark tint. Small changes are skipped.
static func set_rim(tree: SceneTree, amount: float, light: Color) -> void:
	if absf(amount - rim) < RIM_STEP and not (amount == 0.0 and rim > 0.0):
		return
	rim = amount
	var lift: Color = Color(
		RIM_TINT.r / sqrt(maxf(light.r, 0.25)),
		RIM_TINT.g / sqrt(maxf(light.g, 0.25)),
		RIM_TINT.b / sqrt(maxf(light.b, 0.25))
	)
	rim_color = lift
	tree.call_group(GROUP, &"apply_rim")


func _ready() -> void:
	if sprite != null:
		# Own material per instance so flashes don't leak to other actors.
		_material = ShaderMaterial.new()
		_material.shader = FLASH_SHADER
		_material.set_shader_parameter(&"light_share", light_share)
		sprite.material = _material
		add_to_group(GROUP)
		apply_rim()
	if hurtbox != null:
		hurtbox.hurt.connect(_on_hurt)


func apply_rim() -> void:
	_material.set_shader_parameter(&"rim", rim)
	_material.set_shader_parameter(&"rim_color", rim_color)


func flash(color: Color = Color.WHITE) -> void:
	if _material == null:
		return
	_material.set_shader_parameter(&"flash_color", color)
	_material.set_shader_parameter(&"flash", Comfort.flash_scale())
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_flash, Comfort.flash_scale(), 0.0, FLASH_TIME)


func _set_flash(value: float) -> void:
	_material.set_shader_parameter(&"flash", value)


func _on_hurt(info: DamageInfo) -> void:
	flash()
	var text_color: Color = Color("ff5a5a") if is_player else Color.WHITE
	var text: String = str(info.amount)
	if info.is_crit:
		text_color = Color("ffd23f")
		text += "!"
	var actor: Node2D = owner as Node2D
	if actor != null:
		Fx.float_text(actor.get_parent(), actor.global_position, text, text_color)
	if is_player:
		Fx.hitstop(0.09)
		Fx.shake(0.55)
	else:
		Fx.hitstop(0.07 if info.is_crit else 0.04)
		Fx.shake(0.3 if info.is_crit else 0.15)
