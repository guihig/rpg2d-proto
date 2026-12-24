class_name RootBurst
extends Node2D
## The look of the treant's interrupt: roots shoot up around the caster's feet,
## hold for a moment and sink again.

const TIME: float = 0.8
const ROOTS: int = 6
const BARK: Color = Color("a0663a")
const DARK_BARK: Color = Color("4a2a1e")

var _time: float = 0.0
var _radius: float = 8.0


static func under(enemy: Enemy) -> void:
	var burst: RootBurst = RootBurst.new()
	burst._radius = enemy.body_radius() + 3.0
	burst.z_index = 1
	enemy.get_parent().add_child(burst)
	burst.global_position = enemy.global_position + Vector2(0, 6)


func _process(delta: float) -> void:
	_time += delta
	if _time >= TIME:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t: float = _time / TIME
	var rise: float = minf(1.0, t * 6.0) * clampf((1.0 - t) * 4.0, 0.0, 1.0)
	for i: int in ROOTS:
		var side: Vector2 = Vector2.from_angle(TAU * (i + 0.5) / ROOTS)
		var foot: Vector2 = (side * Vector2(_radius, _radius * 0.45)).round()
		var height: float = (13.0 + 3.0 * (i % 3)) * rise
		var tip: Vector2 = (foot + Vector2(-side.x * _radius * 0.7, -height)).round()
		draw_line(foot, tip, DARK_BARK, 4.0)
		draw_line(foot, tip, BARK, 2.0)
