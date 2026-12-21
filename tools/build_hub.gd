extends SceneTree
## Paints the hub town's map (tiles + props) into src/world/hub/hub_map.tscn,
## using the tileset made by tools/build_test_room.gd. Actors (NPCs, gates)
## live in src/world/hub/hub.tscn.
##   godot --headless -s tools/build_hub.gd
## Re-running overwrites the map scene.

const Terrain = preload("res://tools/content/terrain_painter.gd")
const TILESET_PATH: String = "res://assets/tilesets/world_tiles.tres"
const SCENE_PATH: String = "res://src/world/hub/hub_map.tscn"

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
## Wall columns with a torch (clear of the banners at 9/20 and gates at 15/25).
const TORCH_COLUMNS: Array[int] = [3, 7, 12, 18, 23, 27]
## Grass patches: center cell and radius (in cells).
const GRASS: Array[Array] = [
	[Vector2i(2, 9), Vector2(2.5, 3.5)],
	[Vector2i(27, 10), Vector2(2.2, 3.0)],
	[Vector2i(14, 17), Vector2(5.0, 1.6)],
	[Vector2i(22, 13), Vector2(2.0, 1.5)],
	[Vector2i(6, 18), Vector2(3.0, 1.2)],
]
const PILLAR: Vector2i = Vector2i(4, 5)
const BARREL: Vector2i = Vector2i(6, 5)
const CRATE: Vector2i = Vector2i(7, 5)
const TABLE: Vector2i = Vector2i(0, 6)
const STOOL: Vector2i = Vector2i(1, 6)

## Town size in tiles.
const SIZE: Vector2i = Vector2i(30, 20)


func _init() -> void:
	var tile_set: TileSet = load(TILESET_PATH)
	if tile_set == null:
		push_error("Missing %s, run tools/build_test_room.gd first" % TILESET_PATH)
		quit(1)
		return
	var root: Node2D = Node2D.new()
	root.name = "HubMap"
	root.y_sort_enabled = true

	var ground: TileMapLayer = TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = tile_set
	ground.z_index = -2  # under the blended layers (z -1)
	_add(root, ground)
	_paint_ground(ground)
	_paint_blends(root, tile_set)

	var props: TileMapLayer = TileMapLayer.new()
	props.name = "Props"
	props.tile_set = tile_set
	props.y_sort_enabled = true
	_add(root, props)
	_place_props(props)

	var scene: PackedScene = PackedScene.new()
	var err: Error = scene.pack(root)
	if err == OK:
		err = ResourceSaver.save(scene, SCENE_PATH)
	root.free()
	print("Hub map built: %s" % error_string(err))
	quit(0 if err == OK else 1)


func _paint_ground(layer: TileMapLayer) -> void:
	var last: Vector2i = SIZE - Vector2i.ONE
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			var tile: Vector2i
			if y == 0:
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


## A stone path from the gate down the middle, and a square in the center.
func _is_plaza(x: int, y: int) -> bool:
	if x in [14, 15] and y >= 2:
		return true
	return x >= 11 and x <= 18 and y >= 8 and y <= 12


## Soft cobbles for the plaza and path, grass patches, torches on the wall.
func _paint_blends(root: Node2D, tile_set: TileSet) -> void:
	var plaza: Dictionary = {}
	var grass: Dictionary = {}
	for y: int in range(2, SIZE.y - 1):
		for x: int in range(1, SIZE.x - 1):
			if _is_plaza(x, y):
				plaza[Vector2i(x, y)] = true
			for patch: Array in GRASS:
				var d: Vector2 = (
					Vector2(Vector2i(x, y) - (patch[0] as Vector2i)) / (patch[1] as Vector2)
				)
				if y > 2 and d.length() < 1.0:
					grass[Vector2i(x, y)] = true
	var bounds: Rect2i = Rect2i(Vector2i.ZERO, SIZE)
	var cobbles: TileMapLayer = Terrain.make_layer("Cobbles", tile_set)
	_add(root, cobbles)
	Terrain.paint(cobbles, plaza, Terrain.COBBLE_ROW, bounds)
	var lawn: TileMapLayer = Terrain.make_layer("Grass", tile_set)
	_add(root, lawn)
	Terrain.paint(lawn, grass, Terrain.GRASS_ROW, bounds)
	var torches: TileMapLayer = TileMapLayer.new()
	torches.name = "Torches"
	torches.tile_set = tile_set
	torches.position = Vector2(0, 2)
	torches.z_index = -1
	_add(root, torches)
	for x: int in TORCH_COLUMNS:
		torches.set_cell(Vector2i(x, 1), 0, TORCH)


func _place_props(props: TileMapLayer) -> void:
	# Merchant corner (left): counter + goods.
	for cell: Vector2i in [Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6)]:
		props.set_cell(cell, 0, TABLE)
	for cell: Vector2i in [Vector2i(2, 4), Vector2i(3, 4), Vector2i(2, 5), Vector2i(8, 4)]:
		props.set_cell(cell, 0, BARREL)
	props.set_cell(Vector2i(7, 4), 0, CRATE)
	# Smithy corner (right). The anvil at (24, 5) is the Forge node in hub.tscn
	# (an interactable crafting station), so it isn't painted here.
	props.set_cell(Vector2i(26, 4), 0, CRATE)
	props.set_cell(Vector2i(27, 4), 0, BARREL)
	# Tavern tables (bottom left).
	for cell: Vector2i in [Vector2i(4, 14), Vector2i(8, 15)]:
		props.set_cell(cell, 0, TABLE)
		props.set_cell(cell + Vector2i(-1, 0), 0, STOOL)
		props.set_cell(cell + Vector2i(1, 0), 0, STOOL)
	# Pillars framing the plaza and the gate path.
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


func _add(parent: Node, child: Node) -> void:
	parent.add_child(child)
	child.owner = parent
