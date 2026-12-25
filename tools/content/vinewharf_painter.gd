extends RefCounted
## Vinewharf, the Greenmaw's harbor town, for land_builder.gd (the counterpart of
## haven_painter.gd). It has no walls: the boards from the pier end at a round market
## place with the great drum in its middle, and three lanes lead off it. Its houses,
## stalls and trees are HOUSES and PROPS of maw_layout.gd.

const BARREL: Vector2i = Vector2i(6, 5)
const CRATE: Vector2i = Vector2i(7, 5)
const SIZE: Vector2i = Vector2i(34, 22)
const RECT: Rect2i = Rect2i(Vector2i.ZERO, SIZE)
const WALLED: bool = false
const MARKET: Vector2 = Vector2(17, 11)
const MARKET_RADII: Vector2 = Vector2(7.5, 5.2)
## Cobbled cells of the roads past the last houses.
const ROAD: int = 3
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
## Goods on the quay.
const CARGO: Dictionary[Vector2i, Vector2i] = {
	Vector2i(0, 7): CRATE,
	Vector2i(1, 7): BARREL,
	Vector2i(0, 13): BARREL,
	Vector2i(1, 13): CRATE,
	Vector2i(8, 13): CRATE,
	Vector2i(27, 9): BARREL,
	Vector2i(33, 13): CRATE,
}


## The harbor lane runs west to east, Vine Lane north to south.
static func is_street(cell: Vector2i) -> bool:
	return (cell.y >= 10 and cell.y <= 11) or (cell.x >= 16 and cell.x <= 17)


func is_gate_road(cell: Vector2i) -> bool:
	return is_street(cell) and RECT.grow(ROAD).has_point(cell) and cell.x > 0


func paint_ground(layer: TileMapLayer) -> void:
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			layer.set_cell(Vector2i(x, y), 0, EARTH[int(posmod((x * 7349) ^ (y * 1931), 9) == 0)])


## The lanes and the market place; jungle grass everywhere else.
func add_terrain(cobbles: Dictionary, grass: Dictionary) -> void:
	var around: Rect2i = RECT.grow(1)
	for y: int in range(around.position.y, around.end.y):
		for x: int in range(around.position.x, around.end.x):
			var cell: Vector2i = Vector2i(x, y)
			var market: bool = ((Vector2(cell) - MARKET) / MARKET_RADII).length() <= 1.0
			if (is_street(cell) and x >= 0) or market:
				cobbles[cell] = true
			elif not cobbles.has(cell):
				grass[cell] = true


func paint_torches(_layer: TileMapLayer) -> void:
	pass


func paint_props(props: TileMapLayer) -> void:
	for cell: Vector2i in CARGO:
		props.set_cell(cell, 0, CARGO[cell])
