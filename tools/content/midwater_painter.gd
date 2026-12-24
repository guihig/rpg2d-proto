extends RefCounted
## Midwater, the harbor city, for land_builder.gd (like port_painter.gd): cobbled
## streets around a square, and a quay along the whole south side with a boardwalk and
## three piers (PIERS of midwater_layout.gd). Its houses, lamps and the fountain are HOUSES there.

const BARREL: Vector2i = Vector2i(6, 5)
const CRATE: Vector2i = Vector2i(7, 5)
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
const RECT: Rect2i = Rect2i(0, -7, 44, 33)
const WALLED: bool = false
const SQUARE: Rect2i = Rect2i(14, 10, 16, 6)
## Cobbled cells of the roads past the last houses.
const ROAD: int = 3
## Goods waiting for a ship.
const CARGO: Dictionary[Vector2i, Vector2i] = {
	Vector2i(1, 23): CRATE,
	Vector2i(2, 23): CRATE,
	Vector2i(2, 24): BARREL,
	Vector2i(5, 24): BARREL,
	Vector2i(14, 24): CRATE,
	Vector2i(15, 24): BARREL,
	Vector2i(27, 24): BARREL,
	Vector2i(28, 24): CRATE,
	Vector2i(29, 24): CRATE,
	Vector2i(39, 23): BARREL,
	Vector2i(40, 23): CRATE,
	Vector2i(40, 24): BARREL,
	Vector2i(19, 10): BARREL,
	Vector2i(37, 10): CRATE,
	Vector2i(3, 10): BARREL,
}


## Lamp Street runs west to east, Rope Lane behind it, Harbor Street north to south, and
## the quay along the sea.
static func is_street(cell: Vector2i) -> bool:
	var quay: bool = cell.y >= 21 and cell.x >= 0 and cell.x < RECT.end.x
	var lane: bool = cell.y in [-1, 0] and cell.x >= 2 and cell.x < RECT.end.x - 2
	var harbor: bool = cell.x >= 20 and cell.x <= 22
	return cell.y < RECT.end.y and (quay or lane or harbor or (cell.y >= 11 and cell.y <= 13))


func is_gate_road(cell: Vector2i) -> bool:
	return is_street(cell) and RECT.grow(ROAD).has_point(cell)


func paint_ground(layer: TileMapLayer) -> void:
	for y: int in range(RECT.position.y, RECT.end.y):
		for x: int in RECT.size.x:
			layer.set_cell(Vector2i(x, y), 0, EARTH[int(posmod((x * 7349) ^ (y * 1931), 9) == 0)])


## Streets and the square; lawns everywhere else.
func add_terrain(cobbles: Dictionary, grass: Dictionary) -> void:
	var around: Rect2i = RECT.grow(1)
	for y: int in range(around.position.y, around.end.y):
		for x: int in range(around.position.x, around.end.x):
			var cell: Vector2i = Vector2i(x, y)
			if is_street(cell) or SQUARE.has_point(cell):
				cobbles[cell] = true
			elif not cobbles.has(cell):
				grass[cell] = true


func paint_torches(_layer: TileMapLayer) -> void:
	pass


func paint_props(props: TileMapLayer) -> void:
	for cell: Vector2i in CARGO:
		props.set_cell(cell, 0, CARGO[cell])
