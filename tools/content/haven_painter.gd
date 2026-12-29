extends RefCounted
## Haven, the walled town, for tools/build_world.gd. Haven sits at map cells
## (0, 0)–(29, 19) of the open world; its walls have two gates (north and
## south) onto Hearthmeadow. Paints Haven's ground tiles and props, and adds
## its square, lanes and lawn to the world's blended terrain sets.

const RIM_TL: Vector2i = Vector2i(1, 0)
const RIM_T: Vector2i = Vector2i(2, 0)
const RIM_TR: Vector2i = Vector2i(3, 0)
const SIDE_L: Vector2i = Vector2i(1, 1)
const SIDE_R: Vector2i = Vector2i(3, 1)
const RIM_BL: Vector2i = Vector2i(1, 2)
const RIM_B: Vector2i = Vector2i(2, 2)
const RIM_BR: Vector2i = Vector2i(3, 2)
const WALL_FACE: Vector2i = Vector2i(4, 3)
const WALL_BANNER: Vector2i = Vector2i(5, 2)
const FLOOR: Vector2i = Vector2i(0, 4)
const FLOOR_SPECKS: Vector2i = Vector2i(1, 4)
const FLOOR_SHADOW: Vector2i = Vector2i(2, 4)
const TORCH: Vector2i = Vector2i(12, 15)
const BARREL: Vector2i = Vector2i(6, 5)
const CRATE: Vector2i = Vector2i(7, 5)
const TABLE: Vector2i = Vector2i(0, 6)
const STOOL: Vector2i = Vector2i(1, 6)

## Town size in tiles; it starts at cell (0, 0).
const SIZE: Vector2i = Vector2i(30, 20)
const WALLED: bool = true
const RECT: Rect2i = Rect2i(Vector2i.ZERO, SIZE)
## Cobbled cells of the roads outside each gate.
const ROAD: int = 3
## Gate columns in the north and south walls.
const GATE_COLUMNS: Array[int] = [14, 15]
## Wall columns with a torch (clear of the banners at 9/20 and the gate).
const TORCH_COLUMNS: Array[int] = [3, 7, 12, 18, 23, 27]
## The smithy's yard stays bare earth: center cell and radii (in cells).
const YARD: Array = [Vector2(25.5, 5.0), Vector2(3.0, 2.4)]
## Lanes of cobbles from the square to the stall (west) and the tanner (east).
const LANES: Array[Rect2i] = [Rect2i(5, 10, 6, 2), Rect2i(19, 10, 5, 2)]

## Cottages along the north wall and two by the south gate, Brannoc's stall, the well
## in the square and lamps by the road (world_layout.gd adds them to its HOUSES).
const HOUSES: Array[Array] = [
	[Vector2i(10, 6), &"house_haven"],
	[Vector2i(20, 6), &"house_haven_stone"],
	[Vector2i(20, 17), &"house_haven"],
	[Vector2i(26, 17), &"house_haven_stone"],
	[Vector2i(5, 6), &"stall_haven"],
	[Vector2i(17, 10), &"well_haven"],
	[Vector2i(13, 7), &"street_lamp"],
	[Vector2i(16, 7), &"street_lamp"],
	[Vector2i(12, 13), &"street_lamp"],
	[Vector2i(17, 13), &"street_lamp"],
]
## Flowers in Wren's garden, on the doorsteps and by the square; two bushes (PROPS).
const PLANTS: Array[Array] = [
	[Vector2i(1, 7), &"flowers"],
	[Vector2i(1, 11), &"flowers"],
	[Vector2i(3, 12), &"flowers"],
	[Vector2i(6, 8), &"flowers"],
	[Vector2i(8, 7), &"flowers"],
	[Vector2i(12, 7), &"flowers"],
	[Vector2i(18, 7), &"flowers"],
	[Vector2i(22, 7), &"flowers"],
	[Vector2i(18, 18), &"flowers"],
	[Vector2i(22, 18), &"flowers"],
	[Vector2i(28, 18), &"flowers"],
	[Vector2i(11, 14), &"flowers"],
	[Vector2i(1, 17), &"bush"],
	[Vector2i(28, 12), &"bush"],
]

## The wall torches (TORCH_COLUMNS) and the street lamps, lit at night (LIGHTS).
const LIGHTS: Array[Array] = [
	[Vector2i(3, 1), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(7, 1), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(12, 1), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(18, 1), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(23, 1), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(27, 1), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(13, 5), 56, Color(1.0, 0.8, 0.5)],
	[Vector2i(16, 5), 56, Color(1.0, 0.8, 0.5)],
	[Vector2i(12, 11), 56, Color(1.0, 0.8, 0.5)],
	[Vector2i(17, 11), 56, Color(1.0, 0.8, 0.5)],
]


## The cobbled start of the roads outside the gates.
func is_gate_road(cell: Vector2i) -> bool:
	return absi(cell.x - 14) <= 2 and mini(absi(cell.y), absi(cell.y - SIZE.y + 1)) <= ROAD


static func is_gate(cell: Vector2i) -> bool:
	return cell.x in GATE_COLUMNS and (cell.y <= 1 or cell.y == SIZE.y - 1)


func paint_ground(layer: TileMapLayer) -> void:
	var last: Vector2i = SIZE - Vector2i.ONE
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			var tile: Vector2i
			if is_gate(Vector2i(x, y)):
				tile = FLOOR
			elif y == 0:
				tile = RIM_TL if x == 0 else (RIM_TR if x == last.x else RIM_T)
			elif y == last.y:
				tile = RIM_BL if x == 0 else (RIM_BR if x == last.x else RIM_B)
			elif x == 0:
				tile = SIDE_L
			elif x == last.x:
				tile = SIDE_R
			elif y == 1:
				tile = WALL_BANNER if x in [9, 20] else WALL_FACE
			elif y == 2:
				tile = FLOOR_SHADOW
			else:
				tile = FLOOR_SPECKS if posmod((x * 7349) ^ (y * 1931), 11) == 0 else FLOOR
			layer.set_cell(Vector2i(x, y), 0, tile)


## Adds the plaza, the lanes and the gate road (cobbles); lawn everywhere else inside
## the walls but the smithy's yard.
func add_terrain(cobbles: Dictionary, grass: Dictionary) -> void:
	for y: int in range(0, SIZE.y):
		for x: int in range(1, SIZE.x - 1):
			var cell: Vector2i = Vector2i(x, y)
			if _is_plaza(x, y):
				cobbles[cell] = true
				continue
			if y <= 2 or y >= SIZE.y - 1:
				continue
			var from_yard: Vector2 = (Vector2(cell) - (YARD[0] as Vector2)) / (YARD[1] as Vector2)
			if from_yard.length() >= 1.0:
				grass[cell] = true


func paint_torches(layer: TileMapLayer) -> void:
	for x: int in TORCH_COLUMNS:
		layer.set_cell(Vector2i(x, 1), 0, TORCH)


## Goods by the stall and the smithy, the tavern's tables and barrels between the south
## houses. The stall, the houses, the well and the lamps are HOUSES of world_layout.gd.
## The anvil at (24, 5) is the Forge node in the overworld scene (an interactable
## crafting station), so it isn't painted.
func paint_props(props: TileMapLayer) -> void:
	for cell: Vector2i in [Vector2i(2, 4), Vector2i(3, 4), Vector2i(2, 5)]:
		props.set_cell(cell, 0, BARREL)
	props.set_cell(Vector2i(7, 5), 0, CRATE)
	props.set_cell(Vector2i(26, 4), 0, CRATE)
	props.set_cell(Vector2i(27, 4), 0, BARREL)
	# Tavern tables (bottom left), by the fire.
	for cell: Vector2i in [Vector2i(4, 15), Vector2i(5, 17)]:
		props.set_cell(cell, 0, TABLE)
		props.set_cell(cell + Vector2i(-1, 0), 0, STOOL)
		props.set_cell(cell + Vector2i(1, 0), 0, STOOL)
	for cell: Vector2i in [Vector2i(23, 17), Vector2i(23, 16)]:
		props.set_cell(cell, 0, BARREL)


## The road between the gates through the town and the square in the center.
func _is_plaza(x: int, y: int) -> bool:
	if x in GATE_COLUMNS:
		return true
	for lane: Rect2i in LANES:
		if lane.has_point(Vector2i(x, y)):
			return true
	return x >= 11 and x <= 18 and y >= 8 and y <= 12
