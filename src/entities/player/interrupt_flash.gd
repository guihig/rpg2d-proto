class_name InterruptFlash
extends Node2D
## The look of an interrupt: a jagged streak from the hero to the enemy and a
## ring breaking around it, for a moment.

const TIME: float = 0.28
const STEPS: int = 6
const JAG: float = 5.0

var _points: PackedVector2Array = []
var _color: Color = Color.WHITE
var _time: float = 0.0


static func strike(parent: Node, from: Vector2, enemy: Enemy, color: Color) -> void:
	var flash: InterruptFlash = InterruptFlash.new()
	flash._color = color
	flash.z_index = 40
	CaveLighting.unshaded(flash)
	parent.add_child(flash)
	flash.global_position = enemy.global_position
	var start: Vector2 = from - enemy.global_position
	for i: int in STEPS + 1:
		var point: Vector2 = start.lerp(Vector2.ZERO, float(i) / STEPS)
		if i > 0 and i < STEPS:
			point += start.orthogonal().normalized() * randf_range(-JAG, JAG)
		flash._points.append(point.round())


func _process(delta: float) -> void:
	_time += delta
	if _time >= TIME:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t: float = clampf(_time / TIME, 0.0, 1.0)
	var fade: Color = Color(_color, 1.0 - t)
	if _points.size() > 1:
		draw_polyline(_points, fade, 2.0)
		draw_polyline(_points, Color(1, 1, 1, 1.0 - t), 1.0)
	var radius: float = 8.0 + 12.0 * t
	for i: int in 4:
		var from: float = TAU * i / 4.0 + t * 0.6
		draw_arc(Vector2.ZERO, radius, from, from + TAU / 4.0 * (1.0 - t), 6, fade, 2.0)
