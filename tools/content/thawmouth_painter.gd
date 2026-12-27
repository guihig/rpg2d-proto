extends RefCounted
## Thawmouth, the Rimelands' harbor town, for land_builder.gd (the counterpart of
## haven_painter.gd). It stands where hot water comes out of the ground, so its cobbles
## are the only ones in the land that are never swept. The harbor street runs from the
## pier in the east to a bathhouse in the middle, and everybody walks around the pool.
## Its houses, stalls and trees are HOUSES and PROPS of rime_layout.gd.

const BARREL: Vector2i = Vector2i(6, 5)
const CRATE: Vector2i = Vector2i(7, 5)
const SIZE: Vector2i = Vector2i(34, 22)
const RECT: Rect2i = Rect2i(Vector2i.ZERO, SIZE)
const WALLED: bool = false
const GREEN: Vector2 = Vector2(16.5, 10.5)
const GREEN_RADII: Vector2 = Vector2(4.0, 2.6)
const RING_RADII: Vector2 = Vector2(8.0, 5.4)
## Cobbled cells of the roads past the last houses.
const ROAD: int = 3
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
## Goods on the quay: this town ships wool, and waits for lamp oil.
const CARGO: Dictionary[Vector2i, Vector2i] = {
	Vector2i(33, 7): BARREL,
	Vector2i(32, 7): BARREL,
	Vector2i(31, 13): CRATE,
	Vector2i(33, 13): CRATE,
	Vector2i(32, 13): BARREL,
	Vector2i(8, 13): CRATE,
	Vector2i(1, 8): BARREL,
}


## The harbor street runs west to east, Steam Lane north to south.
static func is_street(cell: Vector2i) -> bool:
	return (cell.y >= 10 and cell.y <= 11) or (cell.x >= 16 and cell.x <= 17)


func is_gate_road(cell: Vector2i) -> bool:
	return is_street(cell) and RECT.grow(ROAD).has_point(cell) and cell.x < SIZE.x


func paint_ground(layer: TileMapLayer) -> void:
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			layer.set_cell(Vector2i(x, y), 0, EARTH[int(posmod((x * 7349) ^ (y * 1931), 9) == 0)])


## The streets and the ring around the green; snow everywhere else.
func add_terrain(cobbles: Dictionary, grass: Dictionary) -> void:
	var around: Rect2i = RECT.grow(1)
	for y: int in range(around.position.y, around.end.y):
		for x: int in range(around.position.x, around.end.x):
			var cell: Vector2i = Vector2i(x, y)
			var from: Vector2 = Vector2(cell) - GREEN
			var green: bool = (from / GREEN_RADII).length() <= 1.0
			var ring: bool = (from / RING_RADII).length() <= 1.0
			if not green and ((is_street(cell) and x < SIZE.x) or ring):
				cobbles[cell] = true
			elif not cobbles.has(cell):
				grass[cell] = true


func paint_torches(_layer: TileMapLayer) -> void:
	pass


func paint_props(props: TileMapLayer) -> void:
	for cell: Vector2i in CARGO:
		props.set_cell(cell, 0, CARGO[cell])
