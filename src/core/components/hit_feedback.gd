class_name HitFeedback
extends Node
## Visual/feel response when `hurtbox` takes a hit: white flash, damage number,
## hitstop and screen shake. Purely cosmetic; gameplay never depends on it.

const FLASH_SHADER: Shader = preload("res://src/core/shaders/hit_flash.gdshader")
const FLASH_TIME: float = 0.12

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


func _ready() -> void:
	if sprite != null:
		# Own material per instance so flashes don't leak to other actors.
		_material = ShaderMaterial.new()
		_material.shader = FLASH_SHADER
		_material.set_shader_parameter(&"light_share", light_share)
		sprite.material = _material
	if hurtbox != null:
		hurtbox.hurt.connect(_on_hurt)


func flash(color: Color = Color.WHITE) -> void:
	if _material == null:
		return
	_material.set_shader_parameter(&"flash_color", color)
	_material.set_shader_parameter(&"flash", 1.0)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_flash, 1.0, 0.0, FLASH_TIME)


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
