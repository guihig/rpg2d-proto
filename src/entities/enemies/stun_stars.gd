class_name StunStars
extends Node2D
## Stars circling over a stunned enemy's head, for as long as the stun lasts.

const COLOR: Color = Color("ffd860")
const STARS: int = 3
const RADIUS: float = 7.0
const TURN: float = 5.0

var _left: float = 0.0
var _time: float = 0.0


static func over(enemy: Enemy, seconds: float) -> void:
	var stars: StunStars = StunStars.new()
	stars._left = seconds
	stars.position = Vector2(0, enemy.head_y() + 2.0)
	stars.z_index = 5
	CaveLighting.unshaded(stars)
	enemy.add_child(stars)


func _physics_process(delta: float) -> void:
	_time += delta
	_left -= delta
	if _left <= 0.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	for i: int in STARS:
		var angle: float = _time * TURN + TAU * i / STARS
		var at: Vector2 = Vector2(cos(angle) * RADIUS, sin(angle) * 2.5).round()
		var color: Color = COLOR if sin(angle) > -0.3 else COLOR.darkened(0.35)
		draw_rect(Rect2(at + Vector2(-1, 0), Vector2(3, 1)), color)
		draw_rect(Rect2(at + Vector2(0, -1), Vector2(1, 3)), color)
