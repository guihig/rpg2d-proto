class_name SitePlacer
extends Node2D
## Picks a place for something big: its outline goes ahead of the hero, green where it fits
## and red with the reason where it doesn't. `interact` or attack puts it down, dodge or the
## menu key gives up. It knows nothing about camps, so furniture or a garden bed can use it.

signal placed(at: Vector2)
signal cancelled

const LOOK_EVERY: float = 0.1
const GOOD: Color = Color("9be36a")
const BAD: Color = Color("ff6a5a")

var player: Player
var picture: Texture2D
var picture_at: Vector2 = Vector2.ZERO
## The ground it takes, around the spot.
var ground: Rect2 = Rect2(-16, -16, 32, 32)
## Vector2 -> String: why it can't stand there ("" = it can).
var judge: Callable
var verb: String = "Put it here"
## How far ahead of the hero its near edge goes, and the grid it snaps to.
var ahead: float = 40.0
var step: float = 8.0
var _why: String = "…"
var _look: float = 0.0


func _ready() -> void:
	z_index = 7
	CaveLighting.unshaded(self)
	_follow()


func _physics_process(delta: float) -> void:
	_follow()
	_look -= delta
	if _look <= 0.0:
		_look = LOOK_EVERY
		_check()
	if player.health.is_dead():
		_give_up()


## Before the player's states see the keys.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact") or event.is_action_pressed(&"attack"):
		get_viewport().set_input_as_handled()
		_put_down()
	elif event.is_action_pressed(&"dodge") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_give_up()


func fits() -> bool:
	return _why == ""


func why() -> String:
	return _why


func _follow() -> void:
	var middle: Vector2 = ground.get_center()
	# The near edge of the outline, not its middle, is what stays ahead of you.
	var reach: float = ahead + absf(player.facing.y) * maxf(0.0, ground.size.y / 2.0 - 24.0)
	var at: Vector2 = player.global_position + player.facing * reach - middle
	at = (at / step).round() * step
	if at != global_position:
		global_position = at
		_look = minf(_look, 0.03)
		queue_redraw()


func _check() -> void:
	var before: String = _why
	_why = judge.call(global_position)
	if before != _why:
		queue_redraw()


func _put_down() -> void:
	_check()
	if _why != "":
		Audio.play(&"denied")
		return
	placed.emit(global_position)
	queue_free()


func _give_up() -> void:
	cancelled.emit()
	queue_free()


func _draw() -> void:
	var color: Color = GOOD if fits() else BAD
	draw_rect(ground, Color(color, 0.18))
	draw_rect(ground, color, false, 1.0)
	var top: float = ground.position.y
	if picture != null:
		var size: Vector2 = picture.get_size()
		var corner: Vector2 = picture_at - Vector2(size.x / 2.0, size.y)
		top = minf(top, corner.y)
		draw_texture(picture, corner.round(), Color(color.lerp(Color.WHITE, 0.6), 0.75))
	var text: String = "%s: %s" % [InputNames.of(&"interact"), verb] if fits() else _why
	var above: Vector2 = Vector2(ground.get_center().x, top - 5).round()
	PixelText.draw(self, above, text, color, PixelText.Align.CENTER)
