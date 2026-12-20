extends SceneTree
## Builds the placeholder TileSet (Kenney Tiny Dungeon, CC0) and paints the test room.
##   godot --headless --import && godot --headless -s tools/build_test_room.gd
## Re-running overwrites src/world/test_room.tscn. After that, edit the room in the
## editor and stop running this script (or change the layout here first).

const TEXTURE_PATH: String = "res://assets/tilesets/kenney_tiny_dungeon.png"
const TILESET_PATH: String = "res://assets/tilesets/tiny_dungeon.tres"
const SCENE_PATH: String = "res://src/world/test_room.tscn"
const ROOM_SCRIPT: String = "res://src/world/test_room.gd"

const TILE: int = 16
const SHEET: Vector2i = Vector2i(12, 11)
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
const FLOOR: Vector2i = Vector2i(0, 4)
const FLOOR_SPECKS: Vector2i = Vector2i(1, 4)
const FLOOR_STONES: Vector2i = Vector2i(6, 3)
const FLOOR_SHADOW: Vector2i = Vector2i(2, 4)
const PILLAR: Vector2i = Vector2i(4, 5)
const BARREL: Vector2i = Vector2i(6, 5)
const CHEST: Vector2i = Vector2i(5, 7)
const KNIGHT: Vector2i = Vector2i(0, 8)
const SPIDER: Vector2i = Vector2i(2, 10)

## Tiles with a full-tile collider.
const SOLID: Array[Vector2i] = [
	RIM_TL, RIM_T, RIM_TR, SIDE_L, SIDE_R, RIM_BL, RIM_B, RIM_BR, WALL_FACE
]
## Props: collider on the bottom part only, so characters can overlap their tops.
const PROPS: Array[Vector2i] = [PILLAR, BARREL, CHEST]

## Room size in tiles (480×270 screen = 30×16.9 tiles).
const ROOM: Vector2i = Vector2i(30, 17)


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
	err = _build_scene(tile_set, texture)
	print("Test room built: %s" % error_string(err))
	quit(0 if err == OK else 1)


func _build_tile_set(texture: Texture2D) -> TileSet:
	var tile_set: TileSet = TileSet.new()
	tile_set.tile_size = Vector2i(TILE, TILE)
	tile_set.add_physics_layer()
	tile_set.set_physics_layer_collision_layer(0, WORLD_LAYER)
	tile_set.set_physics_layer_collision_mask(0, 0)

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
	for y: int in SHEET.y:
		for x: int in SHEET.x:
			var coords: Vector2i = Vector2i(x, y)
			source.create_tile(coords)
			var shape: PackedVector2Array = []
			if coords in SOLID:
				shape = full
			elif coords in PROPS:
				shape = base
			if not shape.is_empty():
				var data: TileData = source.get_tile_data(coords, 0)
				data.add_collision_polygon(0)
				data.set_collision_polygon_points(0, 0, shape)
	return tile_set


func _build_scene(tile_set: TileSet, texture: Texture2D) -> Error:
	var root: Node2D = Node2D.new()
	root.name = "TestRoom"
	root.set_script(load(ROOM_SCRIPT))

	var ground: TileMapLayer = TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = tile_set
	_add(root, ground, root)
	_paint_room(ground)

	var props: TileMapLayer = TileMapLayer.new()
	props.name = "Props"
	props.tile_set = tile_set
	_add(root, props, root)
	for cell: Vector2i in [Vector2i(6, 6), Vector2i(23, 6), Vector2i(6, 12), Vector2i(23, 12)]:
		props.set_cell(cell, 0, PILLAR)
	for cell: Vector2i in [Vector2i(2, 3), Vector2i(3, 3), Vector2i(2, 4)]:
		props.set_cell(cell, 0, BARREL)
	props.set_cell(Vector2i(27, 3), 0, CHEST)

	# Placeholder characters (static sprites until the player/enemy scenes exist).
	_add(root, _sprite("Player", texture, KNIGHT, Vector2(240, 144)), root)
	_add(root, _sprite("Spider", texture, SPIDER, Vector2(360, 200)), root)

	var ui: CanvasLayer = CanvasLayer.new()
	ui.name = "UI"
	_add(root, ui, root)
	var info: Label = Label.new()
	info.name = "Info"
	info.position = Vector2(4, 252)
	info.add_theme_font_size_override("font_size", 8)
	_add(ui, info, root)
	info.unique_name_in_owner = true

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


func _sprite(node_name: String, texture: Texture2D, coords: Vector2i, pos: Vector2) -> Sprite2D:
	var region: AtlasTexture = AtlasTexture.new()
	region.atlas = texture
	region.region = Rect2(coords * TILE, Vector2(TILE, TILE))
	var sprite: Sprite2D = Sprite2D.new()
	sprite.name = node_name
	sprite.texture = region
	sprite.position = pos
	return sprite


func _add(parent: Node, child: Node, scene_owner: Node) -> void:
	parent.add_child(child)
	child.owner = scene_owner
