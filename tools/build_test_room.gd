extends SceneTree
## Builds the TileSet from the generated atlas (collision + light occluders)
## and paints the test room's map (tiles + props only; actors live in src/world/test_room.tscn).
##   godot --headless --import && godot --headless -s tools/build_test_room.gd
## Re-running overwrites src/world/test_room_map.tscn. Once you paint the map in
## the editor, stop running this script (or change the layout here first).

const TEXTURE_PATH: String = "res://assets/tilesets/world_atlas.png"
const TILESET_PATH: String = "res://assets/tilesets/world_tiles.tres"
const SCENE_PATH: String = "res://src/world/test_room_map.tscn"

const TILE: int = 16
const SHEET: Vector2i = Vector2i(16, 45)
## Physics layer 1 = "world" (see [layer_names] in project.godot).
const WORLD_LAYER: int = 1

# Atlas coords in the sheet.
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
const FLOOR_STONES: Vector2i = Vector2i(6, 3)
const FLOOR_SHADOW: Vector2i = Vector2i(2, 4)
const PILLAR: Vector2i = Vector2i(4, 5)
const BARREL: Vector2i = Vector2i(6, 5)
const CHEST: Vector2i = Vector2i(5, 7)

## Tiles with a full-tile collider.
const SOLID: Array[Vector2i] = [
	RIM_TL,
	RIM_T,
	RIM_TR,
	SIDE_L,
	SIDE_R,
	RIM_BL,
	RIM_B,
	RIM_BR,
	WALL_FACE,
	WALL_BANNER,
	# Rock "ceiling" between rooms in generated dungeons.
	Vector2i(0, 0),
	Vector2i(0, 1),
	Vector2i(0, 2),
]
## Rock that blocks light (cave lights cast shadows, see CaveLighting): the
## whole tile, except the cliff rock that build_dungeons.gd places above a
## floor, which blocks only its top half so its cliff face still catches light.
const OCCLUDE_FULL: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 2)]
const OCCLUDE_TOP_HALF: Array[Vector2i] = [Vector2i(0, 1)]
## Props: collider on the bottom part only, so characters can overlap their tops.
## Outdoors: bush (6,26), rock (8,26), stump (9,26), signpost (9,27).
## Forest: log (6,29), campfire (7,29). Ridge: obsidian (2,41), charred stump
## (5,41).
const PROPS: Array[Vector2i] = [
	PILLAR,
	BARREL,
	CHEST,
	Vector2i(6, 26),
	Vector2i(8, 26),
	Vector2i(9, 26),
	Vector2i(9, 27),
	Vector2i(6, 29),
	Vector2i(7, 29),
	Vector2i(2, 41),
	Vector2i(5, 41),
]
## Fence and fence post: a full-width collider on the bottom half.
const FENCES: Array[Vector2i] = [Vector2i(10, 26), Vector2i(11, 26)]
## Invisible blockers the world builder paints on its Blockers layer: a full
## tile (water) and a trunk (under trees, whose big tiles have no collider).
const BLOCK_FULL: Vector2i = Vector2i(15, 26)
const BLOCK_TRUNK: Vector2i = Vector2i(15, 27)
## Big tiles (trees): first cell -> size in cells. Drawn with their foot on
## the cell (texture_origin), y-sorted by the foot.
const BIG: Dictionary[Vector2i, Vector2i] = {
	Vector2i(0, 26): Vector2i(2, 3),
	Vector2i(2, 26): Vector2i(2, 3),
	Vector2i(4, 26): Vector2i(2, 3),
	Vector2i(0, 29): Vector2i(2, 3),
	Vector2i(2, 29): Vector2i(2, 3),
	Vector2i(0, 33): Vector2i(2, 3),
	Vector2i(0, 42): Vector2i(2, 3),
}

## Animated tiles: first frame -> [frame count, seconds per frame]. The other
## frames sit to its right in the atlas and are not tiles of their own.
const ANIMATED: Dictionary[Vector2i, Array] = {
	Vector2i(12, 15): [4, 0.12], Vector2i(7, 29): [4, 0.11]
}

## Room size in tiles (bigger than the 30×17 screen so the camera scrolls).
const ROOM: Vector2i = Vector2i(40, 26)


func _init() -> void:
	var texture: Texture2D = load(TEXTURE_PATH)
	if texture == null:
		push_error("Missing %s, run `godot --headless --import` first" % TEXTURE_PATH)
		quit(1)
		return
	var tile_set: TileSet = _build_tile_set(texture)
	var err: Error = ResourceSaver.save(tile_set, TILESET_PATH)
	if err != OK:
		push_error("Saving tileset failed: %s" % error_string(err))
		quit(1)
		return
	tile_set = load(TILESET_PATH)
	err = _build_scene(tile_set)
	print("Test room map built: %s" % error_string(err))
	quit(0 if err == OK else 1)


func _build_tile_set(texture: Texture2D) -> TileSet:
	var tile_set: TileSet = TileSet.new()
	tile_set.tile_size = Vector2i(TILE, TILE)
	tile_set.add_physics_layer()
	tile_set.set_physics_layer_collision_layer(0, WORLD_LAYER)
	tile_set.set_physics_layer_collision_mask(0, 0)
	tile_set.add_occlusion_layer()

	var source: TileSetAtlasSource = TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(TILE, TILE)
	tile_set.add_source(source, 0)

	var half: float = TILE / 2.0
	var full: PackedVector2Array = [
		Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)
	]
	var base: PackedVector2Array = [
		Vector2(-6, 0), Vector2(6, 0), Vector2(6, half), Vector2(-6, half)
	]
	var skip: Dictionary[Vector2i, bool] = {}
	for first: Vector2i in ANIMATED:
		for i: int in range(1, ANIMATED[first][0]):
			skip[first + Vector2i(i, 0)] = true
	for first: Vector2i in BIG:
		for dy: int in BIG[first].y:
			for dx: int in BIG[first].x:
				if dx != 0 or dy != 0:
					skip[first + Vector2i(dx, dy)] = true
	for y: int in SHEET.y:
		for x: int in SHEET.x:
			var coords: Vector2i = Vector2i(x, y)
			if skip.has(coords):
				continue
			source.create_tile(coords, BIG.get(coords, Vector2i.ONE))
			if BIG.has(coords):
				# Foot on the cell: the texture's bottom row sits 6 px below its center.
				var big: Vector2i = BIG[coords] * TILE
				source.get_tile_data(coords, 0).texture_origin = Vector2i(
					0, big.y / 2 - TILE / 2 - 6
				)
			if ANIMATED.has(coords):
				source.set_tile_animation_columns(coords, ANIMATED[coords][0])
				source.set_tile_animation_frames_count(coords, ANIMATED[coords][0])
				for i: int in ANIMATED[coords][0]:
					source.set_tile_animation_frame_duration(coords, i, ANIMATED[coords][1])
			var shape: PackedVector2Array = []
			if coords in SOLID or coords == BLOCK_FULL:
				shape = full
			elif coords in PROPS:
				shape = base
			elif coords in FENCES:
				shape = [
					Vector2(-half, 0), Vector2(half, 0), Vector2(half, half), Vector2(-half, half)
				]
			elif coords == BLOCK_TRUNK:
				shape = [Vector2(-4, -2), Vector2(4, -2), Vector2(4, 6), Vector2(-4, 6)]
			if not shape.is_empty():
				var data: TileData = source.get_tile_data(coords, 0)
				data.add_collision_polygon(0)
				data.set_collision_polygon_points(0, 0, shape)
			var occluder: PackedVector2Array = []
			if coords in OCCLUDE_FULL:
				occluder = full
			elif coords in OCCLUDE_TOP_HALF:
				occluder = [
					Vector2(-half, -half), Vector2(half, -half), Vector2(half, 0), Vector2(-half, 0)
				]
			if not occluder.is_empty():
				var polygon: OccluderPolygon2D = OccluderPolygon2D.new()
				polygon.polygon = occluder
				var tile: TileData = source.get_tile_data(coords, 0)
				tile.set_occluder_polygons_count(0, 1)
				tile.set_occluder_polygon(0, 0, polygon)
	return tile_set


func _build_scene(tile_set: TileSet) -> Error:
	var root: Node2D = Node2D.new()
	root.name = "TestRoomMap"
	# Y-sorted so props interleave with actors placed next to this map.
	root.y_sort_enabled = true

	var ground: TileMapLayer = TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = tile_set
	ground.z_index = -2
	_add(root, ground, root)
	_paint_room(ground)

	var props: TileMapLayer = TileMapLayer.new()
	props.name = "Props"
	props.tile_set = tile_set
	props.y_sort_enabled = true
	_add(root, props, root)
	for cell: Vector2i in [
		Vector2i(8, 7), Vector2i(31, 7), Vector2i(8, 18), Vector2i(31, 18), Vector2i(19, 12)
	]:
		props.set_cell(cell, 0, PILLAR)
	for cell: Vector2i in [Vector2i(2, 3), Vector2i(3, 3), Vector2i(2, 4), Vector2i(36, 22)]:
		props.set_cell(cell, 0, BARREL)
	props.set_cell(Vector2i(37, 3), 0, CHEST)

	var scene: PackedScene = PackedScene.new()
	var err: Error = scene.pack(root)
	if err == OK:
		err = ResourceSaver.save(scene, SCENE_PATH)
	root.free()
	return err


func _paint_room(layer: TileMapLayer) -> void:
	var last: Vector2i = ROOM - Vector2i.ONE
	for y: int in ROOM.y:
		for x: int in ROOM.x:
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
				tile = WALL_FACE
			elif y == 2:
				tile = FLOOR_SHADOW
			else:
				tile = _floor_variant(x, y)
			layer.set_cell(Vector2i(x, y), 0, tile)


## Deterministic sprinkle of floor details (same room every build).
func _floor_variant(x: int, y: int) -> Vector2i:
	var h: int = (x * 73856093) ^ (y * 19349663)
	match posmod(h, 23):
		0:
			return FLOOR_STONES
		1, 2:
			return FLOOR_SPECKS
	return FLOOR


func _add(parent: Node, child: Node, scene_owner: Node) -> void:
	parent.add_child(child)
	child.owner = scene_owner
