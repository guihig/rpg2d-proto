extends RefCounted
## Writes the playable scene of an open dungeon as text, for
## tools/content/open_dungeon_builder.gd (which has carved the map and placed the
## props): people, camps, lairs with their bosses, the seal gate, waystones,
## gates, spawn markers and the screens.

const ArtPuppets = preload("res://tools/content/art_puppets.gd")
const FishingSpots = preload("res://tools/content/fishing_spots.gd")
const TILE: int = 16
const GATHER_DIR: String = "res://data/gathering/"
const CHEST: Rect2i = Rect2i(5, 7, 1, 1)
## The regions' reach is their mean radius times this (so names change where
## you'd expect, between areas).
const REACH: float = 0.5

var _b: Object
var _layout: Object
var _ext: PackedStringArray = []
var _subs: PackedStringArray = []
var _nodes: PackedStringArray = []


func _init(builder: Object) -> void:
	_b = builder
	_layout = builder.layout


func write() -> Error:
	_ext_resources()
	_root()
	_node("World", "Node2D", ".", ["y_sort_enabled = true"])
	_instance("Map", "map", "World", [])
	_instance("Player", "player", "World", [_at(_layout.SPAWNS["Default"])])
	for i: int in _b.props.size():
		_prop(i, _b.props[i][0], _b.props[i][1])
	for i: int in _layout.BANNERS.size():
		_banner(i, _layout.BANNERS[i])
	_people()
	for i: int in _layout.CAMPS.size():
		_camp(i, _layout.CAMPS[i])
	for i: int in _layout.VEINS.size():
		_vein(i, _layout.VEINS[i])
	_fishing()
	for lair: Array in _layout.LAIRS:
		_lair(lair)
	_seal_gate()
	for stone: Array in _layout.WAYSTONES:
		var lines: Array[String] = [_at(stone[2]), 'script = ExtResource("waystone")']
		lines.append('id = &"%s"\ntitle = "%s"' % [stone[0], stone[1]])
		if stone[3]:
			lines.append("known_from_start = true")
		_node(_marker(stone[0]), "Node2D", "World", lines)
	for place: Array in _layout.LANDMARKS:
		var lines: Array[String] = [_at(place[2]), 'script = ExtResource("landmark")']
		lines.append('id = &"%s"\ntitle = "%s"\nradius = 120.0' % [place[0], place[1]])
		_node(String(place[0]).to_pascal_case() + "Place", "Node2D", "World", lines)
	_node("Rest", "Node2D", "World", [_at(_layout.REST), 'script = ExtResource("rest")'])
	for gate: Array in _layout.GATES:
		_gate(gate)
	_spawns()
	_node("Projectiles", "Node2D", ".", ['script = ExtResource("pool")'])
	_instance("HUD", "hud", ".", [])
	_instance("InventoryScreen", "inventory", ".", [])
	for screen: Array in [
		["ShopScreen", "shop"], ["StashScreen", "stash"], ["DungeonMapScreen", "dungeon_map"]
	]:
		_node(screen[0], "CanvasLayer", ".", ['script = ExtResource("%s")' % screen[1]])
	return _store()


func _store() -> Error:
	var file: FileAccess = FileAccess.open(_b.scene_path(), FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(
		(
			"[gd_scene format=3]\n\n%s\n\n%s\n%s\n"
			% ["\n".join(_ext), "\n".join(_subs), "\n".join(_nodes)]
		)
	)
	file.close()
	return OK


func _ext_resources() -> void:
	var paths: Array[Array] = [
		["Script", "res://src/world/dungeons/open_dungeon.gd", "dungeon"],
		["Script", "res://src/world/dungeons/boss_lair.gd", "lair"],
		["Script", "res://src/world/dungeons/seal_gate.gd", "seal_gate"],
		["Script", "res://src/world/dungeons/dungeon_prop.gd", "prop"],
		["PackedScene", "res://src/world/dungeons/barrier.tscn", "barrier"],
		["Script", "res://src/world/overworld/camp.gd", "camp"],
		["Script", "res://src/world/overworld/waystone.gd", "waystone"],
		["Script", "res://src/world/overworld/landmark.gd", "landmark"],
		["Script", "res://src/world/overworld/rest_spot.gd", "rest"],
		["Script", "res://src/world/overworld/gather_node.gd", "gather"],
		["PackedScene", _b.map_path(), "map"],
		["PackedScene", "res://src/entities/player/player.tscn", "player"],
		["PackedScene", "res://src/entities/npcs/npc.tscn", "npc"],
		["PackedScene", "res://src/world/travel_gate.tscn", "gate"],
		["Script", "res://src/combat/projectiles/projectile_pool.gd", "pool"],
		["PackedScene", "res://src/ui/hud/hud.tscn", "hud"],
		["PackedScene", "res://src/ui/inventory/inventory_screen.tscn", "inventory"],
		["Script", "res://src/ui/shop/shop_screen.gd", "shop"],
		["Script", "res://src/ui/stash/stash_screen.gd", "stash"],
		["Script", "res://src/ui/world_map/dungeon_map_screen.gd", "dungeon_map"],
		["Resource", _layout.SHOP, "shop_data"],
		["Texture2D", _layout.ATLAS, "sheet"],
	]
	for kind: String in _layout.ENEMIES:
		paths.append(["PackedScene", _layout.ENEMIES[kind], "enemy_%s" % kind])
	var kinds: Array[StringName] = []
	for vein: Array in _layout.VEINS:
		if vein[1] not in kinds:
			kinds.append(vein[1])
			paths.append(["Resource", GATHER_DIR + "%s.tres" % vein[1], "gather_%s" % vein[1]])
	for row: Array in _fishing_rows():
		if row[0] not in kinds:
			kinds.append(row[0])
			paths.append(["Resource", GATHER_DIR + "%s.tres" % row[0], "gather_%s" % row[0]])
			paths.append(["Script", "res://src/world/fishing/fishing_water.gd", "fishing"])
	for entry: Array in paths:
		_ext.append('[ext_resource type="%s" path="%s" id="%s"]' % entry)


func _root() -> void:
	var names: PackedStringArray = []
	var centers: PackedStringArray = []
	var reach: PackedStringArray = []
	for region: Array in _layout.REGIONS:
		names.append('"%s"' % region[0])
		var at: Vector2 = _b.center(region[1])
		centers.append("%d, %d" % [at.x, at.y])
		reach.append("%.1f" % (((region[2] as Vector2).x + (region[2] as Vector2).y) * REACH))
	for lair: Array in _layout.LAIRS:
		var rect: Rect2i = lair[2]
		names.append('"%s"' % lair[1])
		var at: Vector2 = _b.center(rect.get_center())
		centers.append("%d, %d" % [at.x, at.y])
		reach.append("%.1f" % ((rect.size.x + rect.size.y) * REACH / 2.0))
	var lieutenants: PackedStringArray = []
	for id: String in _layout.LIEUTENANTS:
		lieutenants.append('&"%s"' % id)
	_nodes.append('[node name="%s" type="Node2D"]' % String(_layout.ID).capitalize())
	_nodes.append('script = ExtResource("dungeon")')
	_nodes.append('title = "%s"' % _layout.TITLE)
	_nodes.append('enter_flag = &"%s"' % _layout.FLAG)
	_nodes.append('exit_spawn = &"%s"' % _layout.EXIT)
	_nodes.append('dungeon_id = &"%s"' % _layout.ID)
	_nodes.append("level_range = Vector2i(%d, %d)" % [_layout.LEVELS.x, _layout.LEVELS.y])
	_nodes.append("region_names = PackedStringArray(%s)" % ", ".join(names))
	_nodes.append("region_centers = PackedVector2Array(%s)" % ", ".join(centers))
	_nodes.append("region_reach = PackedFloat32Array(%s)" % ", ".join(reach))
	_nodes.append("lieutenants = Array[StringName]([%s])" % ", ".join(lieutenants))
	_nodes.append('final_boss = &"%s"' % _layout.FINAL)
	if _layout.DAILY:
		_nodes.append("daily = true")
	_nodes.append('shop = ExtResource("shop_data")')
	_nodes.append('map_picture = "%s"\n' % _b.picture_path())


func _people() -> void:
	for npc: Array in _layout.NPCS:
		var row: int = ArtPuppets.new().row_of(npc[3])
		var lines: Array[String] = [_at(npc[2]), 'display_name = "%s"' % npc[1]]
		lines.append("sheet_row = %d" % row)
		if not (npc[4] as Array).is_empty():
			var quoted: Array = npc[4].map(func(line: String) -> String: return '"%s"' % line)
			lines.append("lines = PackedStringArray(%s)" % ", ".join(quoted))
		_instance(npc[0], "npc", "World", lines)
	var chest: Array[String] = [_at(_layout.STASH), 'display_name = "Stash"', 'prompt = "Open"']
	chest.append("bob = false\ntexture = %s" % _atlas("StashChest", CHEST))
	_instance("StashChest", "npc", "World", chest)
	# The run stone's picture is a prop; this is only the hand on it.
	_instance(
		"RunStone",
		"npc",
		"World",
		[
			_at(_layout.RUN_STONE),
			'display_name = "Forgetting stone"',
			'prompt = "Touch"',
			"bob = false"
		]
	)


func _prop(index: int, kind: String, cell: Vector2i) -> void:
	var def: Array = _layout.PROPS[kind]
	var art: Rect2i = def[0]
	var foot: Vector2 = _b.center(cell) + Vector2(0, 5)
	var flat: bool = kind in _layout.FLAT_PROPS
	if flat:
		foot = _b.center(cell)
	var lines: Array[String] = [
		"position = %s" % _v(foot), 'script = ExtResource("prop")', "region = %s" % _rect(art)
	]
	if def[1] != Vector2.ZERO:
		lines.append("solid = %s" % _v(def[1]))
	if flat:
		lines.append("flat = true")
	if def.size() > 2:
		var tint: Color = def[4]
		lines.append("frames = %d\nglow_radius = %d" % [def[2], def[3]])
		lines.append("glow_tint = Color(%s, %s, %s, 1)" % [tint.r, tint.g, tint.b])
		lines.append("glow_height = %s" % def[5])
	_node("%s%d" % [kind.to_pascal_case(), index + 1], "Node2D", "World", lines)


## Hangs on the wall over `cell`, behind everything on the floor.
func _banner(index: int, cell: Vector2i) -> void:
	_node(
		"Banner%d" % (index + 1),
		"Sprite2D",
		"World",
		[
			"z_index = -1",
			"position = %s" % _v(_b.center(cell) + Vector2(0, -16)),
			"texture = %s" % _atlas("banner%d" % index, _layout.PROPS[_layout.BANNER][0])
		]
	)


func _camp(index: int, camp: Array) -> void:
	var members: PackedStringArray = []
	for kind: String in camp[2]:
		members.append('ExtResource("enemy_%s")' % kind)
	var lines: Array[String] = [
		_at(camp[0]),
		'script = ExtResource("camp")',
		"members = Array[PackedScene]([%s])" % ", ".join(members),
		"level = %d" % camp[1],
		"once = true",
		"spread = %s" % (30.0 if camp[3] is String and camp[3] == "tents" else 24.0),
	]
	if camp[3] is Array:
		var points: PackedStringArray = []
		for cell: Vector2i in camp[3]:
			var at: Vector2 = _b.center(cell)
			points.append("%d, %d" % [at.x, at.y])
		lines.append("route = PackedVector2Array(%s)" % ", ".join(points))
	_node("Camp%d" % (index + 1), "Node2D", "World", lines)


## A rich vein, there once a run (OpenDungeon._wire_vein).
func _vein(index: int, vein: Array) -> void:
	var lines: Array[String] = [_at(vein[0]), 'script = ExtResource("gather")']
	lines.append('data = ExtResource("gather_%s")\nonce = true' % vein[1])
	_node("Vein%d" % (index + 1), "Node2D", "World", lines)


## The FISHING of a layout that has any (see fishing_spots.gd).
func _fishing() -> void:
	var ground: Dictionary = {}
	for cell: Vector2i in _b.floors:
		if not _b.water.has(cell) and not _b.is_covered(cell):
			ground[cell] = true
	var camps: Array[Vector2i] = []
	for camp: Array in _layout.CAMPS:
		camps.append(camp[0])
	var waters: Array = _fishing_rows()
	for i: int in waters.size():
		var row: Array = waters[i]
		var spots: Array[Array] = FishingSpots.find(_b.water, ground, row[3], row[2], camps)
		if spots.size() < row[2]:
			push_warning("%s: too few places for %s in %s" % [_layout.ID, row[0], row[3]])
		var lines: Array[String] = ['script = ExtResource("fishing")']
		lines.append('data = ExtResource("gather_%s")' % row[0])
		lines.append_array(FishingSpots.lines(row[2], spots))
		_node("Fishing%d" % (i + 1), "Node2D", "World", lines)


func _fishing_rows() -> Array:
	return _layout.get_script().get_script_constant_map().get("FISHING", [])


func _lair(lair: Array) -> void:
	var rect: Rect2i = lair[2]
	var path: String = "World/%s" % lair[0]
	var px: Rect2i = Rect2i(rect.position * TILE, rect.size * TILE)
	_node(
		lair[0],
		"Node2D",
		"World",
		[
			"y_sort_enabled = true",
			'script = ExtResource("lair")',
			(
				"room_rect = Rect2(%d, %d, %d, %d)"
				% [px.position.x, px.position.y, px.size.x, px.size.y]
			)
		]
	)
	_node("Enemies", "Node2D", path, ["y_sort_enabled = true"])
	_instance(
		String(lair[3]).to_pascal_case(),
		"enemy_%s" % lair[3],
		path + "/Enemies",
		[_at(lair[5]), "level = %d" % lair[4]]
	)
	_node("Barriers", "Node2D", path, [])
	var mouths: Array[Rect2i] = _b.openings(rect)
	for i: int in mouths.size():
		_instance(
			"Barrier%d" % (i + 1),
			"barrier",
			path + "/Barriers",
			[
				"position = %s" % _v(Vector2(mouths[i].position * TILE)),
				"cells = Vector2i(%d, %d)" % [mouths[i].size.x, mouths[i].size.y]
			]
		)


func _seal_gate() -> void:
	var corner: Vector2 = Vector2(_layout.SEAL_CELL * TILE)
	var posts: PackedStringArray = []
	for cell: Vector2i in _layout.SEAL_POSTS:
		var at: Vector2 = _b.center(cell) - corner
		posts.append("%d, %d" % [at.x, at.y])
	var seals: PackedStringArray = []
	for id: String in _layout.LIEUTENANTS:
		seals.append('&"%s"' % id)
	_node(
		"SealGate",
		"Node2D",
		"World",
		[
			"position = %s" % _v(corner),
			'script = ExtResource("seal_gate")',
			'title = "%s"' % _layout.SEAL_TITLE,
			"seals = Array[StringName]([%s])" % ", ".join(seals),
			"needed = %d" % _layout.SEALS_NEEDED,
			"cells = Vector2i(%d, %d)" % [_layout.SEAL_CELLS.x, _layout.SEAL_CELLS.y],
			"posts = PackedVector2Array(%s)" % ", ".join(posts)
		]
	)


## [name, cell, art, target, spawn, prompt, title, unlock room, locked message]
func _gate(gate: Array) -> void:
	var art: Rect2i = gate[2]
	var lines: Array[String] = [_at(gate[1])]
	if gate[3] != "":
		lines.append('target_scene = "%s"' % gate[3])
	lines.append('target_spawn = &"%s"\nprompt = "%s"\ntitle = "%s"' % [gate[4], gate[5], gate[6]])
	lines.append("texture = %s" % _atlas(gate[0], art))
	if art.size.x > 1:
		lines.append("frames = 4")
	if art.size.x == 4:
		lines.append("loop = true")
	if gate[7] != "":
		lines.append('unlock_room = NodePath("../%s")' % gate[7])
	if gate[8] != "":
		lines.append('locked_message = "%s"' % gate[8])
	_instance(gate[0], "gate", "World", lines)


func _spawns() -> void:
	_node("Spawns", "Node2D", ".", [])
	var spots: Dictionary[String, Vector2i] = _layout.SPAWNS.duplicate()
	for stone: Array in _layout.WAYSTONES:
		spots[_marker(stone[0])] = stone[2] + Vector2i(0, 1)
	for spot: String in spots:
		_node(spot, "Marker2D", "Spawns", [_at(spots[spot])])


## Same rule as Waystone.marker_for (which can't be loaded here).
func _marker(id: String) -> String:
	return "Waystone%s" % id.to_pascal_case()


func _node(node_name: String, type: String, parent: String, lines: Array[String]) -> void:
	_nodes.append('[node name="%s" type="%s" parent="%s"]' % [node_name, type, parent])
	_nodes.append("\n".join(PackedStringArray(lines)) + "\n")


func _instance(node_name: String, ext: String, parent: String, lines: Array[String]) -> void:
	_nodes.append(
		'[node name="%s" parent="%s" instance=ExtResource("%s")]' % [node_name, parent, ext]
	)
	_nodes.append("\n".join(PackedStringArray(lines)) + "\n")


## Adds an AtlasTexture of `art` (in tiles) and returns the reference to it.
func _atlas(id: String, art: Rect2i) -> String:
	_subs.append(
		(
			'[sub_resource type="AtlasTexture" id="tex_%s"]\n' % id
			+ 'atlas = ExtResource("sheet")\nregion = %s\n' % _rect(art)
		)
	)
	return 'SubResource("tex_%s")' % id


func _at(cell: Vector2i) -> String:
	return "position = %s" % _v(_b.center(cell))


func _rect(tiles: Rect2i) -> String:
	var px: Rect2i = Rect2i(tiles.position * TILE, tiles.size * TILE)
	return "Rect2(%d, %d, %d, %d)" % [px.position.x, px.position.y, px.size.x, px.size.y]


func _v(at: Vector2) -> String:
	return "Vector2(%d, %d)" % [roundi(at.x), roundi(at.y)]
