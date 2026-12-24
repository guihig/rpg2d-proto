class_name FloatingText
extends Node2D
## Text that rises from a spot and fades (damage numbers, pickup names). Moves in
## whole pixels, so the pixel font stays crisp. Made by `Fx.float_text`.

const RISE: float = 14.0
const TIME: float = 0.6

var text: String = ""
var color: Color = Color.WHITE


func _init(shown: String, ink: Color) -> void:
	text = shown
	color = ink
	z_index = 50
	CaveLighting.unshaded(self)


## Call once it is in the tree and placed.
func rise() -> void:
	position = position.round()
	var tween: Tween = create_tween().set_parallel()
	tween.tween_method(_rise_to, position.y, position.y - RISE, TIME)
	tween.tween_property(self, "modulate:a", 0.0, TIME * 0.4).set_delay(TIME * 0.6)
	tween.chain().tween_callback(queue_free)


func _rise_to(y: float) -> void:
	position.y = roundf(y)


func _draw() -> void:
	PixelText.draw(self, Vector2.ZERO, text, color, PixelText.Align.CENTER)
