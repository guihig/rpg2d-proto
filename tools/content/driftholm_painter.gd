extends RefCounted
## Driftholm, the Skerrows' harbor town, for land_builder.gd (the counterpart of
## haven_painter.gd). It has no walls: a boardwalk runs from the pier to the cobbled
## square and out to the east (its boards are PIERS of skerry_layout.gd), a cobbled
## lane crosses it. Its houses, stalls and trees are HOUSES and PROPS of that layout.

const BARREL: Vector2i = Vector2i(6, 5)
const CRATE: Vector2i = Vector2i(7, 5)
const SIZE: Vector2i = Vector2i(34, 22)
const RECT: Rect2i = Rect2i(Vector2i.ZERO, SIZE)
const WALLED: bool = false
const SQUARE: Rect2i = Rect2i(11, 7, 12, 8)
## Cobbled cells of the roads past the last houses.
const ROAD: int = 3
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
## Goods on the quay.
const CARGO: Dictionary[Vector2i, Vector2i] = {
	Vector2i(0, 7): BARREL,
	Vector2i(1, 7): CRATE,
	Vector2i(0, 13): CRATE,
	Vector2i(1, 13): BARREL,
	Vector2i(2, 13): BARREL,
	Vector2i(24, 8): BARREL,
	Vector2i(25, 13): CRATE,
	Vector2i(33, 8): CRATE,
}


## The boardwalk's line runs west to east, Kirk Lane north to south.
static func is_street(cell: Vector2i) -> bool:
	return (cell.y >= 9 and cell.y <= 11) or (cell.x >= 15 and cell.x <= 17)


func is_gate_road(cell: Vector2i) -> bool:
	return is_street(cell) and RECT.grow(ROAD).has_point(cell) and cell.x > 0


func paint_ground(layer: TileMapLayer) -> void:
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			layer.set_cell(Vector2i(x, y), 0, EARTH[int(posmod((x * 7349) ^ (y * 1931), 9) == 0)])


## The lane and the square; turf everywhere else.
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
