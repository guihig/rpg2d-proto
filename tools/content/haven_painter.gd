extends RefCounted
## Haven, the walled town, for tools/build_world.gd. Haven sits at map cells
## (0, 0)–(29, 19) of the open world; its walls have two gates (north and
## south) onto Hearthmeadow. Paints Haven's ground tiles and props, and adds
## its plaza cobbles and lawn to the world's blended terrain sets.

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
const PILLAR: Vector2i = Vector2i(4, 5)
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
## Grass patches: center cell and radius (in cells).
const GRASS: Array[Array] = [
	[Vector2i(2, 9), Vector2(2.5, 3.5)],
	[Vector2i(27, 10), Vector2(2.2, 3.0)],
	[Vector2i(14, 17), Vector2(5.0, 1.6)],
	[Vector2i(22, 13), Vector2(2.0, 1.5)],
	[Vector2i(6, 18), Vector2(3.0, 1.2)],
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


## Adds the plaza + gate road (cobbles) and the lawns (grass).
func add_terrain(cobbles: Dictionary, grass: Dictionary) -> void:
	for y: int in range(0, SIZE.y):
		for x: int in range(1, SIZE.x - 1):
			var cell: Vector2i = Vector2i(x, y)
			if _is_plaza(x, y):
				cobbles[cell] = true
			if y <= 2 or y >= SIZE.y - 1:
				continue
			for patch: Array in GRASS:
				var d: Vector2 = Vector2(cell - (patch[0] as Vector2i)) / (patch[1] as Vector2)
				if d.length() < 1.0 and not _is_plaza(x, y):
					grass[cell] = true


func paint_torches(layer: TileMapLayer) -> void:
	for x: int in TORCH_COLUMNS:
		layer.set_cell(Vector2i(x, 1), 0, TORCH)


func paint_props(props: TileMapLayer) -> void:
	# Merchant corner (left): counter + goods.
	for cell: Vector2i in [Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6)]:
		props.set_cell(cell, 0, TABLE)
	for cell: Vector2i in [Vector2i(2, 4), Vector2i(3, 4), Vector2i(2, 5), Vector2i(8, 4)]:
		props.set_cell(cell, 0, BARREL)
	props.set_cell(Vector2i(7, 4), 0, CRATE)
	# Smithy corner (right). The anvil at (24, 5) is the Forge node in the
	# overworld scene (an interactable crafting station), so it isn't painted.
	props.set_cell(Vector2i(26, 4), 0, CRATE)
	props.set_cell(Vector2i(27, 4), 0, BARREL)
	# Tavern tables (bottom left).
	for cell: Vector2i in [Vector2i(4, 14), Vector2i(8, 15)]:
		props.set_cell(cell, 0, TABLE)
		props.set_cell(cell + Vector2i(-1, 0), 0, STOOL)
		props.set_cell(cell + Vector2i(1, 0), 0, STOOL)
	# Pillars framing the plaza and the gate road.
	for cell: Vector2i in [
		Vector2i(10, 7),
		Vector2i(19, 7),
		Vector2i(10, 13),
		Vector2i(19, 13),
		Vector2i(12, 3),
		Vector2i(17, 3),
	]:
		props.set_cell(cell, 0, PILLAR)
	for cell: Vector2i in [Vector2i(26, 16), Vector2i(27, 16), Vector2i(27, 15)]:
		props.set_cell(cell, 0, BARREL)


## The road between the gates through the town and the square in the center.
func _is_plaza(x: int, y: int) -> bool:
	if x in GATE_COLUMNS:
		return true
	return x >= 11 and x <= 18 and y >= 8 and y <= 12
