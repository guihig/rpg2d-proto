class_name ShotMark
extends Node2D
## What a bullet leaves where it ends: an arrow stuck in the wall, splinters, or
## the ring and sparks of a spell. Only for show.

enum Kind { STUCK, SPLINTERS, BURST }

const SECONDS: Dictionary[Kind, float] = {Kind.STUCK: 4.0, Kind.SPLINTERS: 0.25, Kind.BURST: 0.26}
## Stuck arrows fade over this long, and a new one replaces the oldest past MOST.
const FADE: float = 0.8
const MOST: int = 40
const STUCK_GROUP: StringName = &"stuck_shots"
const SPARKS: int = 7

var kind: Kind = Kind.BURST
var look: StringName = &""
var angle: float = 0.0
var enemy: bool = false
var _age: float = 0.0
var _turn: float = 0.0


static func leave(
	parent: Node, at: Vector2, p_kind: Kind, p_look: StringName, p_angle: float, p_enemy: bool
) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var mark: ShotMark = ShotMark.new()
	mark.kind = p_kind
	mark.look = p_look
	mark.angle = p_angle
	mark.enemy = p_enemy
	mark.position = at.round()
	if p_kind == Kind.STUCK:
		var others: Array[Node] = parent.get_tree().get_nodes_in_group(STUCK_GROUP)
		if others.size() >= MOST:
			others[0].queue_free()
		mark.add_to_group(STUCK_GROUP)
	else:
		mark.z_index = 6
		if p_kind == Kind.BURST:
			CaveLighting.unshaded(mark)
	parent.add_child(mark)


func _ready() -> void:
	_turn = randf() * TAU


func _process(delta: float) -> void:
	_age += delta
	if _age >= SECONDS[kind]:
		queue_free()
	elif kind == Kind.STUCK:
		modulate.a = clampf((SECONDS[kind] - _age) / FADE, 0.0, 1.0)
	else:
		queue_redraw()


func _draw() -> void:
	if kind == Kind.STUCK:
		var cell: Vector2 = Vector2.ONE * ProjectileLooks.CELL
		draw_texture_rect_region(
			Projectile.SHEET,
			Rect2(-cell / 2.0, cell),
			ProjectileLooks.region(look, angle, 0, enemy)
		)
		return
	var share: float = _age / SECONDS[kind]
	if kind == Kind.BURST:
		_draw_burst(share)
	else:
		_draw_splinters(share)


func _draw_burst(share: float) -> void:
	var bright: Color = ProjectileLooks.bright(look)
	var dark: Color = ProjectileLooks.dark(look)
	if share < 0.35:
		draw_circle(Vector2.ZERO, 4.0, Color(bright, 0.8))
		draw_circle(Vector2.ZERO, 2.0, Color.WHITE)
	for i: int in SPARKS:
		var way: Vector2 = Vector2.from_angle(_turn + TAU * i / SPARKS)
		var at: Vector2 = (way * (3.0 + 8.0 * sqrt(share))).round()
		var size: float = 2.0 if share < 0.55 else 1.0
		draw_rect(Rect2(at, Vector2(size, size)), bright if i % 2 == 0 else dark)


## Chips thrown back the way the shot came.
func _draw_splinters(share: float) -> void:
	for i: int in 4:
		var way: Vector2 = Vector2.from_angle(angle + PI + (i - 1.5) * 0.5)
		var at: Vector2 = (way * (2.0 + 9.0 * share) + Vector2(0, 8.0 * share * share)).round()
		var color: Color = (
			ProjectileLooks.bright(look) if i % 2 == 0 else ProjectileLooks.dark(look)
		)
		draw_rect(Rect2(at, Vector2(2, 1) if share < 0.6 else Vector2.ONE), color)
