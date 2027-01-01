extends SceneTree
## Builds the TileSet from the generated atlas (collision + light occluders)
## and paints the test room's map (tiles + props only; actors live in src/world/test_room.tscn).
##   godot --headless --import && godot --headless -s tools/build_test_room.gd
## Re-running overwrites src/world/test_room_map.tscn. Once you paint the map in
## the editor, stop running this script (or change the layout here first).

const Scenery = preload("res://tools/content/scenery_sheet.gd")
const TEXTURE_PATH: String = "res://assets/tilesets/world_atlas.png"
const TILESET_PATH: String = "res://assets/tilesets/world_tiles.tres"
const SCENE_PATH: String = "res://src/world/test_room_map.tscn"

const TILE: int = 16
const COLUMNS: int = 16
## Rows that have tiles in all 32 columns (terrain in the right half of the atlas).
const WIDE: Array[Vector2i] = [Vector2i(487, 495), Vector2i(216, 223)]
## The atlas rows with tiles (the rest are icons): first, last.
const ROWS: Array[Vector2i] = [
	Vector2i(0, 44),
	Vector2i(86, 94),
	Vector2i(100, 108),
	Vector2i(132, 137),
	Vector2i(152, 160),
	Vector2i(171, 171),
	Vector2i(200, 208),
	Vector2i(216, 226),
	Vector2i(240, 241),
	Vector2i(244, 246),
	Vector2i(256, 264),
	Vector2i(280, 289),
	Vector2i(303, 312),
	Vector2i(320, 328),
	Vector2i(368, 376),
	Vector2i(344, 352),
	Vector2i(389, 400),
	Vector2i(407, 416),
	Vector2i(440, 448),
	Vector2i(460, 468),
	Vector2i(487, 495),
	Vector2i(504, 511),
	Vector2i(184, 184),
	Vector2i(273, 275),
	Vector2i(277, 279),
	Vector2i(214, 214)
]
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
	# The same in the dungeons with stone of their own.
	Vector2i(0, 104),
	Vector2i(1, 104),
	Vector2i(2, 104),
	Vector2i(8, 104),
	Vector2i(9, 104),
	Vector2i(10, 104),
	Vector2i(0, 156),
	Vector2i(1, 156),
	Vector2i(2, 156),
	Vector2i(8, 156),
	Vector2i(9, 156),
	Vector2i(10, 156),
	Vector2i(0, 220),
	Vector2i(1, 220),
	Vector2i(2, 220),
	Vector2i(8, 220),
	Vector2i(9, 220),
	Vector2i(10, 220),
	Vector2i(0, 244),
	Vector2i(1, 244),
	Vector2i(2, 244),
	Vector2i(0, 284),
	Vector2i(1, 284),
	Vector2i(2, 284),
	Vector2i(8, 284),
	Vector2i(9, 284),
	Vector2i(10, 284),
	Vector2i(0, 324),
	Vector2i(1, 324),
	Vector2i(2, 324),
	Vector2i(8, 324),
	Vector2i(9, 324),
	Vector2i(10, 324),
	Vector2i(0, 372),
	Vector2i(1, 372),
	Vector2i(2, 372),
	Vector2i(8, 372),
	Vector2i(9, 372),
	Vector2i(10, 372),
	Vector2i(0, 412),
	Vector2i(1, 412),
	Vector2i(2, 412),
	Vector2i(8, 412),
	Vector2i(9, 412),
	Vector2i(10, 412),
	Vector2i(0, 444),
	Vector2i(1, 444),
	Vector2i(2, 444),
	Vector2i(8, 444),
	Vector2i(9, 444),
	Vector2i(10, 444),
	Vector2i(0, 491),
	Vector2i(1, 491),
	Vector2i(2, 491),
	Vector2i(8, 491),
	Vector2i(9, 491),
	Vector2i(10, 491),
	Vector2i(16, 491),
	Vector2i(17, 491),
	Vector2i(18, 491),
	Vector2i(24, 491),
	Vector2i(25, 491),
	Vector2i(26, 491),
	Vector2i(16, 220),
	Vector2i(17, 220),
	Vector2i(18, 220),
	Vector2i(0, 275),
	Vector2i(1, 275),
	Vector2i(2, 275),
]
## Rock that blocks light (cave lights cast shadows, see CaveLighting): the
## whole tile, except the cliff rock that build_dungeons.gd places above a
## floor, which blocks only its top half so its cliff face still catches light.
const OCCLUDE_FULL: Array[Vector2i] = [
	Vector2i(0, 0),
	Vector2i(0, 2),
	Vector2i(0, 104),
	Vector2i(2, 104),
	Vector2i(8, 104),
	Vector2i(10, 104),
	Vector2i(0, 156),
	Vector2i(2, 156),
	Vector2i(8, 156),
	Vector2i(10, 156),
	Vector2i(0, 220),
	Vector2i(2, 220),
	Vector2i(8, 220),
	Vector2i(10, 220),
	Vector2i(0, 244),
	Vector2i(2, 244),
	Vector2i(0, 284),
	Vector2i(2, 284),
	Vector2i(8, 284),
	Vector2i(10, 284),
	Vector2i(0, 324),
	Vector2i(2, 324),
	Vector2i(8, 324),
	Vector2i(10, 324),
	Vector2i(0, 372),
	Vector2i(2, 372),
	Vector2i(8, 372),
	Vector2i(10, 372),
	Vector2i(0, 412),
	Vector2i(2, 412),
	Vector2i(8, 412),
	Vector2i(10, 412),
	Vector2i(0, 444),
	Vector2i(2, 444),
	Vector2i(8, 444),
	Vector2i(10, 444),
	Vector2i(0, 491),
	Vector2i(2, 491),
	Vector2i(8, 491),
	Vector2i(10, 491),
	Vector2i(16, 491),
	Vector2i(18, 491),
	Vector2i(24, 491),
	Vector2i(26, 491),
	Vector2i(16, 220),
	Vector2i(18, 220),
	Vector2i(0, 275),
	Vector2i(2, 275),
]
const OCCLUDE_TOP_HALF: Array[Vector2i] = [
	Vector2i(0, 1),
	Vector2i(1, 104),
	Vector2i(9, 104),
	Vector2i(1, 156),
	Vector2i(9, 156),
	Vector2i(1, 220),
	Vector2i(9, 220),
	Vector2i(1, 244),
	Vector2i(1, 284),
	Vector2i(9, 284),
	Vector2i(1, 324),
	Vector2i(9, 324),
	Vector2i(1, 372),
	Vector2i(9, 372),
	Vector2i(1, 412),
	Vector2i(9, 412),
	Vector2i(1, 444),
	Vector2i(9, 444),
	Vector2i(1, 491),
	Vector2i(9, 491),
	Vector2i(17, 491),
	Vector2i(25, 491),
	Vector2i(17, 220),
	Vector2i(1, 275)
]
## Props: collider on the bottom part only, so characters can overlap their tops.
## Outdoors: signpost (9,27), campfire (7,29). Trees, bushes and rocks are in
## the scenery sheet (_add_scenery).
const PROPS: Array[Vector2i] = [
	PILLAR,
	BARREL,
	CHEST,
	Vector2i(9, 27),
	Vector2i(7, 29),
]
## Fence and fence post: a full-width collider on the bottom half.
const FENCES: Array[Vector2i] = [Vector2i(10, 26), Vector2i(11, 26)]
## Invisible blocker the world builder paints on its Blockers layer (water).
const BLOCK_FULL: Vector2i = Vector2i(15, 26)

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
	var rows: Array = []
	for part: Vector2i in ROWS:
		rows.append_array(range(part.x, part.y + 1))
	var wide: Array = []
	for part: Vector2i in WIDE:
		wide.append_array(range(part.x, part.y + 1))
	for y: int in rows:
		for x: int in COLUMNS * 2 if y in wide else COLUMNS:
			var coords: Vector2i = Vector2i(x, y)
			if skip.has(coords):
				continue
			source.create_tile(coords)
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
	_add_scenery(tile_set)
	return tile_set


## The scenery sheet as the tileset's second source: trees and props stand with
## their foot on the cell and carry their own collider; trees also come in
## alternatives nudged off the grid (Scenery.JITTER).
func _add_scenery(tile_set: TileSet) -> void:
	var source: TileSetAtlasSource = TileSetAtlasSource.new()
	source.texture = load(Scenery.PATH)
	source.texture_region_size = Vector2i(TILE, TILE)
	tile_set.add_source(source, Scenery.SOURCE)
	for name: StringName in Scenery.SPRITES:
		var slot: Vector2i = Scenery.slot(name)
		var tall: Vector2i = Scenery.size(name)
		source.create_tile(slot, tall)
		var kind: Scenery.Kind = Scenery.kind(name)
		# The picture's bottom edge sits on the cell's bottom edge.
		var origin: Vector2i = Vector2i(0, (tall.y - 1) * TILE / 2)
		var reach: float = 5.0 if kind == Scenery.Kind.TREE else 9.0
		_stand(source.get_tile_data(slot, 0), kind, origin, reach, Vector2i.ZERO)
		if kind != Scenery.Kind.TREE and name != &"tree_shadow":
			continue
		for i: int in Scenery.JITTER.size():
			source.create_alternative_tile(slot, i + 1)
			var data: TileData = source.get_tile_data(slot, i + 1)
			_stand(data, kind, origin, reach, Scenery.JITTER[i])
	for ramp: StringName in Scenery.CLIFFS:
		for y: int in Scenery.CLIFF_PHASE * Scenery.CLIFF_PHASE:
			for x: int in 16:
				source.create_tile(Scenery.CLIFFS[ramp] + Vector2i(x, y))


func _stand(
	data: TileData, kind: Scenery.Kind, origin: Vector2i, reach: float, nudge: Vector2i
) -> void:
	if kind == Scenery.Kind.SHADOW:
		nudge += Vector2i(2, 5)  # under the foot, falling away from the light
	data.texture_origin = origin - nudge
	if kind == Scenery.Kind.HOUSE:
		data.y_sort_origin = 0  # the builder blocks its footprint
	if kind != Scenery.Kind.TREE and kind != Scenery.Kind.SOLID:
		return
	data.y_sort_origin = 4 + nudge.y
	var at: Vector2 = Vector2(nudge)
	data.add_collision_polygon(0)
	data.set_collision_polygon_points(
		0,
		0,
		[
			at + Vector2(-reach, -2),
			at + Vector2(reach, -2),
			at + Vector2(reach, 6),
			at + Vector2(-reach, 6)
		]
	)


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
