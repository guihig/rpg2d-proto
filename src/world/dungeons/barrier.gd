class_name Barrier
extends StaticBody2D
## Bars across a corridor mouth. Closed: blocks bodies and bullets (world layer).
## Sized in tiles from its top-left corner. Built in code so the generated
## dungeon scenes only need `cells`.

const TILE: int = 16
const SHEET: Texture2D = preload("res://assets/tilesets/kenney_tiny_dungeon.png")
const BARS_REGION: Rect2 = Rect2(80, 96, 16, 16)

@export var cells: Vector2i = Vector2i(1, 3)

var closed: bool = false
var _shape: CollisionShape2D
var _shown: float = 0.0:
	set(value):
		_shown = value
		queue_redraw()


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_shape = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(cells * TILE)
	_shape.shape = rect
	_shape.position = Vector2(cells * TILE) / 2.0
	_shape.disabled = true
	add_child(_shape)


func set_closed(value: bool) -> void:
	closed = value
	_shape.set_deferred(&"disabled", not value)
	create_tween().tween_property(self, "_shown", 1.0 if value else 0.0, 0.2)


func _draw() -> void:
	if _shown <= 0.01:
		return
	for y: int in cells.y:
		for x: int in cells.x:
			var cell: Rect2 = Rect2(Vector2(x, y) * TILE, Vector2(TILE, TILE))
			# Bars drop in from above.
			cell.position.y -= (1.0 - _shown) * 8.0
			draw_texture_rect_region(SHEET, cell, BARS_REGION, Color(1, 1, 1, _shown))
