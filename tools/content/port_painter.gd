extends RefCounted
## Port Amber, the Amberlands' harbor town, for land_builder.gd (the counterpart of
## haven_painter.gd). It has no walls: cobbled streets from the pier to the square
## and out to the roads, on trodden sand. Its houses, stalls and palms are HOUSES
## and PROPS of amber_layout.gd.

const BARREL: Vector2i = Vector2i(6, 5)
const CRATE: Vector2i = Vector2i(7, 5)
const SIZE: Vector2i = Vector2i(36, 24)
const RECT: Rect2i = Rect2i(Vector2i.ZERO, SIZE)
const WALLED: bool = false
const SQUARE: Rect2i = Rect2i(12, 9, 11, 6)
## Cobbled cells of the roads past the last houses.
const ROAD: int = 4
const EARTH: Array[Vector2i] = [Vector2i(3, 94), Vector2i(4, 94)]
## Goods on the quay.
const CARGO: Dictionary[Vector2i, Vector2i] = {
	Vector2i(0, 8): BARREL,
	Vector2i(1, 8): BARREL,
	Vector2i(0, 9): CRATE,
	Vector2i(1, 14): CRATE,
	Vector2i(0, 14): BARREL,
	Vector2i(25, 9): BARREL,
	Vector2i(26, 14): CRATE,
	Vector2i(27, 14): BARREL,
}


## Main Street runs west to east, Mast Street north to south.
static func is_street(cell: Vector2i) -> bool:
	return (cell.y >= 10 and cell.y <= 12) or (cell.x >= 16 and cell.x <= 18)


func is_gate_road(cell: Vector2i) -> bool:
	return is_street(cell) and RECT.grow(ROAD).has_point(cell) and cell.x > 0


func paint_ground(layer: TileMapLayer) -> void:
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			layer.set_cell(Vector2i(x, y), 0, EARTH[int(posmod((x * 7349) ^ (y * 1931), 9) == 0)])


## Streets and the square; sand everywhere else.
func add_terrain(cobbles: Dictionary, grass: Dictionary) -> void:
	var around: Rect2i = RECT.grow(1)
	for y: int in range(around.position.y, around.end.y):
		for x: int in range(around.position.x, around.end.x):
			var cell: Vector2i = Vector2i(x, y)
			if (is_street(cell) and x >= 0) or SQUARE.has_point(cell):
				cobbles[cell] = true
			elif not cobbles.has(cell):
				grass[cell] = true


func paint_torches(_layer: TileMapLayer) -> void:
	pass


func paint_props(props: TileMapLayer) -> void:
	for cell: Vector2i in CARGO:
		props.set_cell(cell, 0, CARGO[cell])
