extends SceneTree
## Generates the dungeons from the layouts below: for each one a tile map scene
## (<id>_map.tscn, painted from rooms + corridors) and the playable scene
## (<id>.tscn: player, EncounterRooms with enemies and barriers, gates, spawns).
##   godot --headless -s tools/build_dungeons.gd
## Re-running OVERWRITES src/world/dungeons/<id>*.tscn. Tweak layouts here.
## NOTE: the playable scene is written as text, because loading the game's
## scripts here would fail (autoloads don't exist in -s mode).

const Terrain = preload("res://tools/content/terrain_painter.gd")
const TILESET_PATH: String = "res://assets/tilesets/world_tiles.tres"
const OUT_DIR: String = "res://src/world/dungeons/"
const TILE: int = 16
const CORRIDOR_WIDTH: int = 3

const FLOOR: Vector2i = Vector2i(0, 4)
const FLOOR_SPECKS: Vector2i = Vector2i(1, 4)
## Rock between rooms (solid, blocks light). The blended Rock layer draws over it.
const VOID_TILES: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 2)]
## Rock right above a floor: blocks light only in its top half, so the cliff
## face drawn there (by the Rock layer) is lit from the room.
const CLIFF_ROCK: Vector2i = Vector2i(0, 1)
## Animated wall torch (4 frames, see tools/build_test_room.gd).
const TORCH: Vector2i = Vector2i(12, 15)
## Torches hang on the wall every this many tiles along a room's top edge.
const TORCH_EVERY: int = 6
## Where a torch's light sits in its cell: just under the flame, so it pools
## on the floor in front of the wall.
const TORCH_LIGHT_OFFSET: Vector2 = Vector2(8, 16)
const CAVE_LIGHTING: String = "res://src/world/lighting/cave_lighting.gd"
const TORCH_LIGHT: String = "res://src/world/lighting/flicker_light.gd"
const PILLAR: Vector2i = Vector2i(4, 5)
const BARREL: Vector2i = Vector2i(6, 5)
const BONES: Vector2i = Vector2i(5, 4)

const ENEMIES: Dictionary = {
	"spider": "res://src/entities/enemies/cave_spider.tscn",
	"bat": "res://src/entities/enemies/cave_bat.tscn",
	"wisp": "res://src/entities/enemies/wisp.tscn",
	"shade": "res://src/entities/enemies/hollow_shade.tscn",
	"warden": "res://src/entities/enemies/boss/hollow_warden.tscn",
}
## Exits lead back out to the open world, to the spawn at the entrance.
const HUB: String = "res://src/world/overworld/overworld.tscn"
## Atlas regions (in tiles) for gate sprites: the waystone's 4 glow frames,
## the stairs, the door's 4 opening frames.
const WAYSTONE: Rect2i = Rect2i(8, 15, 4, 1)
const STAIRS: Rect2i = Rect2i(9, 3, 1, 1)
const DOOR: Rect2i = Rect2i(0, 15, 8, 1)

var _tile_set: TileSet


func _layouts() -> Array[Dictionary]:
	return [
		{
			"id": "burrows",
			"exit": "FromBurrows",
			"title": "The Burrows",
			"flag": "reached_burrows",
			"rooms":
			[
				{"name": "Entrance", "rect": Rect2i(2, 2, 14, 10)},
				{"name": "Nest", "rect": Rect2i(22, 2, 18, 12), "enemies": {"spider": 3}},
				{
					"name": "Gallery",
					"rect": Rect2i(22, 20, 20, 13),
					"enemies": {"spider": 3, "bat": 2},
				},
				{
					"name": "DeepNest",
					"rect": Rect2i(2, 18, 16, 14),
					"enemies": {"spider": 3, "bat": 2, "wisp": 1},
				},
			],
			"corridors": [[0, 1], [1, 2], [2, 3]],
			"spawns": {"Default": [0, Vector2(0, 2)], "FromHub": [0, Vector2(0, 2)]},
			"gates":
			[
				{
					"name": "WaystoneEntrance",
					"room": 0,
					"at": Vector2(-4, -3),
					"sprite": WAYSTONE,
					"target": HUB,
					"spawn": "FromBurrows",
					"prompt": "Return",
					"title": "Waystone: back outside",
				},
				{
					"name": "StairsDown",
					"room": 3,
					"at": Vector2(-4, -5),
					"sprite": STAIRS,
					"target": OUT_DIR + "hollow.tscn",
					"spawn": "FromAbove",
					"prompt": "Descend",
					"title": "Down to the Hollow",
					"unlock": 3,
					"locked": "Bars block the way. Clear the nest first.",
				},
				{
					"name": "WaystoneDeep",
					"room": 3,
					"at": Vector2(4, -5),
					"sprite": WAYSTONE,
					"target": HUB,
					"spawn": "FromBurrows",
					"prompt": "Return",
					"title": "Waystone: back outside",
					"unlock": 3,
					"locked": "The waystone is dark. Clear the nest first.",
				},
			],
		},
		{
			"id": "hollow",
			"exit": "FromHollow",
			"title": "The Hollow",
			"flag": "reached_hollow",
			"rooms":
			[
				{"name": "Landing", "rect": Rect2i(2, 2, 12, 10)},
				{"name": "Drift", "rect": Rect2i(20, 2, 18, 12), "enemies": {"wisp": 2, "bat": 3}},
				{
					"name": "Shrine",
					"rect": Rect2i(20, 20, 20, 14),
					"enemies": {"shade": 1, "wisp": 2, "bat": 2},
				},
				{
					"name": "Sanctum",
					"rect": Rect2i(2, 20, 14, 14),
					"enemies": {"shade": 2, "wisp": 1},
				},
			],
			"corridors": [[0, 1], [1, 2], [2, 3]],
			"spawns":
			{
				"Default": [0, Vector2(0, 2)],
				"FromAbove": [0, Vector2(0, 2)],
				"FromHub": [0, Vector2(0, 2)],
			},
			"gates":
			[
				{
					"name": "StairsUp",
					"room": 0,
					"at": Vector2(-3, -3),
					"sprite": STAIRS,
					"target": OUT_DIR + "burrows.tscn",
					"spawn": "Default",
					"prompt": "Climb",
					"title": "Up to the Burrows",
				},
				{
					"name": "WaystoneLanding",
					"room": 0,
					"at": Vector2(3, -3),
					"sprite": WAYSTONE,
					"target": HUB,
					"spawn": "FromHollow",
					"prompt": "Return",
					"title": "Waystone: back outside",
				},
				{
					"name": "HeartDoor",
					"room": 3,
					"at": Vector2(0, -6),
					"sprite": DOOR,
					"target": "",
					"prompt": "Open",
					"title": "The Heart of the Hollow",
					"unlock": 99,
					"locked": "Sealed by old stone. The Heart lies far beneath Ashen Ridge now.",
				},
				{
					"name": "WaystoneSanctum",
					"room": 3,
					"at": Vector2(4, 4),
					"sprite": WAYSTONE,
					"target": HUB,
					"spawn": "FromHollow",
					"prompt": "Return",
					"title": "Waystone: back outside",
					"unlock": 3,
					"locked": "The waystone is dark. Clear the sanctum first.",
				},
			],
		},
		{
			"id": "heart",
			"exit": "FromHeart",
			"title": "The Heart of the Hollow",
			# Much deeper dark than the other caves (CaveLighting.DARK), so the
			# torches, the lantern and the Warden's glow pool in it.
			"darkness": Color(0.2, 0.17, 0.29),
			"flag": "reached_heart",
			"rooms":
			[
				{
					"name": "Arena",
					"rect": Rect2i(2, 2, 26, 18),
					"enemies": {"warden": 1},
					# A raid: the Warden fights at level 9 here (EnemyScaling) with six
					# times the HP, so a level 8 hero needs about a minute.
					"levels": {"warden": 9},
					"hp_scale": {"warden": 6.0},
					# Fixed spots (tiles from the room center) instead of random ones.
					"at": {"warden": [Vector2(0, -4)]},
				},
			],
			"corridors": [],
			"spawns": {"Default": [0, Vector2(0, 7)], "FromRidge": [0, Vector2(0, 7)]},
			"gates":
			[
				{
					"name": "StairsUp",
					"room": 0,
					"at": Vector2(-11, 7),
					"sprite": STAIRS,
					"target": HUB,
					"spawn": "FromHeart",
					"prompt": "Flee",
					"title": "Back up to the ridge",
				},
				{
					"name": "WaystoneHeart",
					"room": 0,
					"at": Vector2(0, -6),
					"sprite": WAYSTONE,
					"target": HUB,
					"spawn": "FromHeart",
					"prompt": "Return",
					"title": "Waystone: back outside",
					"unlock": 0,
					"locked": "The waystone is dark while the Warden lives.",
				},
			],
		},
	]


func _init() -> void:
	_tile_set = load(TILESET_PATH)
	if _tile_set == null:
		push_error("Missing %s, run tools/build_test_room.gd first" % TILESET_PATH)
		quit(1)
		return
	for layout: Dictionary in _layouts():
		var err: Error = _build(layout)
		print("Dungeon %s: %s" % [layout.id, error_string(err)])
		if err != OK:
			quit(1)
			return
	quit(0)


func _build(layout: Dictionary) -> Error:
	var floor_cells: Dictionary[Vector2i, bool] = {}
	var rooms: Array[Rect2i] = []
	for room: Dictionary in layout.rooms:
		rooms.append(room.rect)
		_fill(floor_cells, room.rect)
	for pair: Array in layout.corridors:
		_corridor(floor_cells, rooms[pair[0]], rooms[pair[1]])
	var bounds: Rect2i = rooms[0]
	for rect: Rect2i in rooms:
		bounds = bounds.merge(rect)
	bounds = bounds.grow(2)
	var err: Error = _save_map(layout, floor_cells, bounds, rooms)
	if err != OK:
		return err
	return _save_scene(layout, floor_cells, rooms)


func _fill(cells: Dictionary[Vector2i, bool], rect: Rect2i) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			cells[Vector2i(x, y)] = true


## L-shaped corridor between room centers: horizontal first, then vertical.
func _corridor(cells: Dictionary[Vector2i, bool], a: Rect2i, b: Rect2i) -> void:
	var from: Vector2i = a.get_center()
	var to: Vector2i = b.get_center()
	var half: int = CORRIDOR_WIDTH / 2
	for x: int in range(mini(from.x, to.x) - half, maxi(from.x, to.x) + half + 1):
		for w: int in range(-half, half + 1):
			cells[Vector2i(x, from.y + w)] = true
	for y: int in range(mini(from.y, to.y) - half, maxi(from.y, to.y) + half + 1):
		for w: int in range(-half, half + 1):
			cells[Vector2i(to.x + w, y)] = true


# --- Map ------------------------------------------------------------------


func _save_map(
	layout: Dictionary, cells: Dictionary[Vector2i, bool], bounds: Rect2i, rooms: Array[Rect2i]
) -> Error:
	var root: Node2D = Node2D.new()
	root.name = "%sMap" % String(layout.id).capitalize()
	root.y_sort_enabled = true
	var ground: TileMapLayer = TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = _tile_set
	ground.z_index = -2  # under the blended layers (z -1)
	root.add_child(ground)
	ground.owner = root
	var props: TileMapLayer = TileMapLayer.new()
	props.name = "Props"
	props.tile_set = _tile_set
	props.y_sort_enabled = true
	root.add_child(props)
	props.owner = root

	var rock: Dictionary = {}
	for y: int in range(bounds.position.y, bounds.end.y):
		for x: int in range(bounds.position.x, bounds.end.x):
			var cell: Vector2i = Vector2i(x, y)
			var h: int = posmod((x * 73856093) ^ (y * 19349663), 97)
			var tile: Vector2i = FLOOR_SPECKS if h % 9 == 0 else FLOOR
			if not cells.has(cell):
				tile = VOID_TILES[h % VOID_TILES.size()]
				if cells.has(cell + Vector2i.DOWN):
					tile = CLIFF_ROCK
				rock[cell] = true
			ground.set_cell(cell, 0, tile)
	_paint_blends(root, rock, cells, bounds, rooms)
	if layout.has("darkness"):
		root.get_node(^"Darkness").set(&"dark", layout.darkness)

	# Pillars in the corners of big rooms, bones scattered by hash.
	for rect: Rect2i in rooms:
		if rect.size.x >= 16 and rect.size.y >= 12:
			for corner: Vector2i in [
				rect.position + Vector2i(2, 3),
				Vector2i(rect.end.x - 3, rect.position.y + 3),
				Vector2i(rect.position.x + 2, rect.end.y - 3),
				rect.end - Vector2i(3, 3),
			]:
				props.set_cell(corner, 0, PILLAR)
		var bones: Vector2i = rect.position + Vector2i(rect.size.x / 3, rect.size.y - 2)
		props.set_cell(bones, 0, BONES)
		props.set_cell(rect.position + Vector2i(1, 2), 0, BARREL)

	var scene: PackedScene = PackedScene.new()
	var err: Error = scene.pack(root)
	if err == OK:
		err = ResourceSaver.save(scene, _map_path(layout))
	root.free()
	return err


## Soft terrain over the hard grid (tools/content/terrain_painter.gd): worn
## cobbles in the middle of big rooms, moss in corners, rock with a cliff face
## and shadow around everything, then torches on the walls.
func _paint_blends(
	root: Node2D,
	rock: Dictionary,
	cells: Dictionary[Vector2i, bool],
	bounds: Rect2i,
	rooms: Array[Rect2i]
) -> void:
	var cobble: Dictionary = {}
	var moss: Dictionary = {}
	for rect: Rect2i in rooms:
		if rect.size.x >= 12 and rect.size.y >= 9:
			_blob(cobble, rect.get_center(), Vector2(rect.size) * 0.3, cells)
		var corner: Vector2i = Vector2i(rect.end.x - 2, rect.position.y + 1)
		if posmod(rect.position.x * 31 + rect.position.y, 2) == 0:
			corner = Vector2i(rect.position.x + 1, rect.end.y - 2)
		_blob(moss, corner, Vector2(2.6, 2.2), cells)
	var layers: Array = [["Cobbles", cobble, Terrain.COBBLE_ROW], ["Moss", moss, Terrain.GRASS_ROW]]
	layers.append(["Rock", rock, Terrain.ROCK_ROW])
	for entry: Array in layers:
		var layer: TileMapLayer = Terrain.make_layer(entry[0], _tile_set)
		root.add_child(layer)
		layer.owner = root
		Terrain.paint(layer, entry[1], entry[2], bounds)
	var torches: TileMapLayer = TileMapLayer.new()
	torches.name = "Torches"
	torches.tile_set = _tile_set
	torches.position = Vector2(0, 5)  # hang on the cliff face, not its top
	torches.z_index = -1
	root.add_child(torches)
	torches.owner = root
	for rect: Rect2i in rooms:
		for x: int in range(rect.position.x + 2, rect.end.x - 1, TORCH_EVERY):
			var wall: Vector2i = Vector2i(x, rect.position.y - 1)
			if rock.has(wall) and cells.has(wall + Vector2i.DOWN):
				torches.set_cell(wall, 0, TORCH)
	_add_lights(root, torches)


## The cave's darkness (CaveLighting) and a FlickerLight per torch.
func _add_lights(root: Node2D, torches: TileMapLayer) -> void:
	var darkness: CanvasModulate = CanvasModulate.new()
	darkness.name = "Darkness"
	darkness.set_script(load(CAVE_LIGHTING))
	root.add_child(darkness)
	darkness.owner = root
	var lights: Node2D = Node2D.new()
	lights.name = "TorchLights"
	root.add_child(lights)
	lights.owner = root
	for cell: Vector2i in torches.get_used_cells():
		var light: PointLight2D = PointLight2D.new()
		light.name = "Torch%d_%d" % [cell.x, cell.y]
		light.set_script(load(TORCH_LIGHT))
		light.position = torches.position + Vector2(cell * TILE) + TORCH_LIGHT_OFFSET
		lights.add_child(light)
		light.owner = root


## Marks floor cells inside an ellipse with a wobbly edge.
func _blob(
	into: Dictionary, center: Vector2i, radius: Vector2, cells: Dictionary[Vector2i, bool]
) -> void:
	for y: int in range(center.y - ceili(radius.y) - 1, center.y + ceili(radius.y) + 2):
		for x: int in range(center.x - ceili(radius.x) - 1, center.x + ceili(radius.x) + 2):
			var cell: Vector2i = Vector2i(x, y)
			var d: Vector2 = Vector2(cell - center) / radius
			var wobble: float = 0.25 * (posmod((x * 7349) ^ (y * 1931), 7) / 6.0)
			if cells.has(cell) and d.length() < 1.0 + wobble:
				into[cell] = true


func _map_path(layout: Dictionary) -> String:
	return OUT_DIR + "%s_map.tscn" % layout.id


# --- Scene (written as text) -----------------------------------------------


func _save_scene(
	layout: Dictionary, cells: Dictionary[Vector2i, bool], rooms: Array[Rect2i]
) -> Error:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(layout.id)
	var ext: PackedStringArray = [
		'[ext_resource type="Script" path="res://src/world/dungeons/dungeon.gd" id="dungeon"]',
		'[ext_resource type="Script" path="res://src/world/dungeons/encounter_room.gd" id="room"]',
		'[ext_resource type="PackedScene" path="%s" id="map"]' % _map_path(layout),
		'[ext_resource type="PackedScene" path="res://src/entities/player/player.tscn" id="player"]',
		'[ext_resource type="PackedScene" path="res://src/world/travel_gate.tscn" id="gate"]',
		'[ext_resource type="PackedScene" path="res://src/world/dungeons/barrier.tscn" id="barrier"]',
		(
			'[ext_resource type="Script" path="res://src/combat/projectiles/projectile_pool.gd"'
			+ ' id="pool"]'
		),
		'[ext_resource type="PackedScene" path="res://src/ui/hud/hud.tscn" id="hud"]',
		(
			'[ext_resource type="PackedScene" path="res://src/ui/inventory/inventory_screen.tscn"'
			+ ' id="inventory"]'
		),
		(
			'[ext_resource type="Texture2D" path="res://assets/tilesets/world_atlas.png"'
			+ ' id="sheet"]'
		),
	]
	for key: String in ENEMIES:
		ext.append('[ext_resource type="PackedScene" path="%s" id="%s"]' % [ENEMIES[key], key])

	var subs: PackedStringArray = []
	var nodes: PackedStringArray = []
	nodes.append('[node name="%s" type="Node2D"]' % String(layout.id).capitalize())
	nodes.append('script = ExtResource("dungeon")')
	nodes.append('title = "%s"' % layout.title)
	nodes.append('enter_flag = &"%s"' % layout.flag)
	nodes.append('exit_spawn = &"%s"\n' % layout.exit)
	nodes.append('[node name="World" type="Node2D" parent="."]\ny_sort_enabled = true\n')
	nodes.append('[node name="Map" parent="World" instance=ExtResource("map")]\n')
	var start: Vector2 = _px(rooms[0].get_center()) + Vector2(0, 2 * TILE)
	nodes.append(
		(
			'[node name="Player" parent="World" instance=ExtResource("player")]\nposition = %s\n'
			% _v(start)
		)
	)

	for i: int in layout.rooms.size():
		var room: Dictionary = layout.rooms[i]
		var rect: Rect2i = room.rect
		var path: String = "World/%s" % room.name
		var px_rect: Rect2 = Rect2(_px(rect.position), Vector2(rect.size * TILE))
		nodes.append('[node name="%s" type="Node2D" parent="World"]' % room.name)
		nodes.append("y_sort_enabled = true")
		nodes.append('script = ExtResource("room")')
		nodes.append(
			(
				"room_rect = Rect2(%d, %d, %d, %d)\n"
				% [px_rect.position.x, px_rect.position.y, px_rect.size.x, px_rect.size.y]
			)
		)
		nodes.append(
			'[node name="Enemies" type="Node2D" parent="%s"]\ny_sort_enabled = true\n' % path
		)
		var placed: Array[Vector2] = []
		var enemies: Dictionary = room.get("enemies", {})
		var fixed: Dictionary = room.get("at", {})
		var levels: Dictionary = room.get("levels", {})
		var hp_scales: Dictionary = room.get("hp_scale", {})
		for kind: String in enemies:
			for n: int in enemies[kind]:
				var pos: Vector2 = _free_spot(rect, placed, rng)
				if fixed.has(kind) and n < fixed[kind].size():
					pos = _px(rect.get_center()) + (fixed[kind][n] as Vector2) * TILE
				placed.append(pos)
				var text: String = (
					'[node name="%s%d" parent="%s/Enemies" instance=ExtResource("%s")]\n'
					% [kind.capitalize(), n + 1, path, kind]
				)
				text += "position = %s\n" % _v(pos)
				if levels.has(kind):
					text += "level = %d\n" % levels[kind]
				if hp_scales.has(kind):
					text += "hp_scale = %s\n" % hp_scales[kind]
				nodes.append(text)
		nodes.append('[node name="Barriers" type="Node2D" parent="%s"]\n' % path)
		if not enemies.is_empty():
			var b: int = 0
			for opening: Rect2i in _openings(cells, rect):
				b += 1
				(
					nodes
					. append(
						(
							(
								'[node name="Barrier%d" parent="%s/Barriers" instance=ExtResource("barrier")]\n'
								+ "position = %s\ncells = Vector2i(%d, %d)\n"
							)
							% [b, path, _v(_px(opening.position)), opening.size.x, opening.size.y]
						)
					)
				)

	for gate: Dictionary in layout.gates:
		var rect: Rect2i = rooms[gate.room]
		var pos: Vector2 = _px(rect.get_center()) + gate.at * TILE
		var region: Rect2i = gate.sprite
		var sub_id: String = "tex_%s" % gate.name
		(
			subs
			. append(
				(
					(
						'[sub_resource type="AtlasTexture" id="%s"]\natlas = ExtResource("sheet")\n'
						+ "region = Rect2(%d, %d, %d, %d)\n"
					)
					% [
						sub_id,
						region.position.x * TILE,
						region.position.y * TILE,
						region.size.x * TILE,
						region.size.y * TILE,
					]
				)
			)
		)
		nodes.append('[node name="%s" parent="World" instance=ExtResource("gate")]' % gate.name)
		nodes.append("position = %s" % _v(pos))
		if gate.target != "":
			nodes.append('target_scene = "%s"' % gate.target)
		nodes.append('target_spawn = &"%s"' % gate.get("spawn", "Default"))
		nodes.append('prompt = "%s"' % gate.prompt)
		nodes.append('title = "%s"' % gate.title)
		nodes.append('texture = SubResource("%s")' % sub_id)
		if region == WAYSTONE or region == DOOR:
			nodes.append("frames = 4")
		if region == WAYSTONE:
			nodes.append("loop = true")
		if gate.has("unlock"):
			var room_index: int = gate.unlock
			# 99 = never unlocks (points at a node that doesn't exist yet).
			var room_name: String = (
				layout.rooms[room_index].name if room_index < layout.rooms.size() else "BossRoom"
			)
			nodes.append('unlock_room = NodePath("../%s")' % room_name)
			nodes.append('locked_message = "%s"' % gate.get("locked", "Sealed."))
		nodes.append("")

	nodes.append('[node name="Spawns" type="Node2D" parent="."]\n')
	for spawn: String in layout.spawns:
		var entry: Array = layout.spawns[spawn]
		var pos: Vector2 = _px(rooms[entry[0]].get_center()) + (entry[1] as Vector2) * TILE
		nodes.append(
			'[node name="%s" type="Marker2D" parent="Spawns"]\nposition = %s\n' % [spawn, _v(pos)]
		)
	nodes.append(
		'[node name="Projectiles" type="Node2D" parent="."]\nscript = ExtResource("pool")\n'
	)
	nodes.append('[node name="HUD" parent="." instance=ExtResource("hud")]\n')
	nodes.append('[node name="InventoryScreen" parent="." instance=ExtResource("inventory")]')

	var text: String = (
		"[gd_scene format=3]\n\n%s\n\n%s\n%s\n"
		% ["\n".join(ext), "\n".join(subs), "\n".join(nodes)]
	)
	var file: FileAccess = FileAccess.open(OUT_DIR + "%s.tscn" % layout.id, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(text)
	file.close()
	return OK


## Corridor mouths: floor cells just outside the room's edge, grouped into runs.
func _openings(cells: Dictionary[Vector2i, bool], rect: Rect2i) -> Array[Rect2i]:
	var result: Array[Rect2i] = []
	# Top and bottom edges: horizontal runs.
	for y: int in [rect.position.y - 1, rect.end.y]:
		var run_start: int = -1
		for x: int in range(rect.position.x, rect.end.x + 1):
			var open: bool = x < rect.end.x and cells.has(Vector2i(x, y))
			if open and run_start < 0:
				run_start = x
			elif not open and run_start >= 0:
				result.append(Rect2i(run_start, y, x - run_start, 1))
				run_start = -1
	# Left and right edges: vertical runs.
	for x: int in [rect.position.x - 1, rect.end.x]:
		var run_start: int = -1
		for y: int in range(rect.position.y, rect.end.y + 1):
			var open: bool = y < rect.end.y and cells.has(Vector2i(x, y))
			if open and run_start < 0:
				run_start = y
			elif not open and run_start >= 0:
				result.append(Rect2i(x, run_start, 1, y - run_start))
				run_start = -1
	return result


## A spot in the room's inner area, at least 20 px from the others.
func _free_spot(rect: Rect2i, placed: Array[Vector2], rng: RandomNumberGenerator) -> Vector2:
	var inner: Rect2 = Rect2(_px(rect.position), Vector2(rect.size * TILE)).grow(-3 * TILE)
	var pos: Vector2 = inner.get_center()
	for attempt: int in 30:
		pos = (
			Vector2(
				rng.randf_range(inner.position.x, inner.end.x),
				rng.randf_range(inner.position.y, inner.end.y)
			)
			. round()
		)
		var ok: bool = true
		for other: Vector2 in placed:
			if other.distance_to(pos) < 20.0:
				ok = false
				break
		if ok:
			break
	return pos


func _px(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE)


func _v(v: Vector2) -> String:
	return "Vector2(%d, %d)" % [roundi(v.x), roundi(v.y)]
