extends RefCounted
## Writes a land's scene (src/world/overworld/overworld.tscn) as text for land_builder.gd
## (like tools/build_dungeons.gd does for dungeons): the Overworld root with
## its zones, the map, townsfolk, camps, waystones, landmarks, lights,
## instance entrances, spawn markers and the UI. Scripts that need autoloads are only referenced
## by path, never loaded here (tool scripts run before autoloads exist).

const Scenery = preload("res://tools/content/scenery_sheet.gd")
const FishingSpots = preload("res://tools/content/fishing_spots.gd")
const ZONE_DIR: String = "res://data/zones/"
const GATHER_DIR: String = "res://data/gathering/"
const TILE: int = 16

var _land: StringName
var _ext: PackedStringArray = []
var _subs: PackedStringArray = []
var _nodes: PackedStringArray = []


## `map_origin`: the world's top-left cell (the world map picture starts there).
## `fishing`: [kind, ripples, spots] of every stretch of water with fish.
func write(land: StringName, layout: Object, map_origin: Vector2i, fishing: Array[Array]) -> Error:
	_land = land
	_ext_resources(layout)
	_root(layout)
	_nodes.append('[node name="World" type="Node2D" parent="."]\ny_sort_enabled = true\n')
	_nodes.append('[node name="Map" parent="World" instance=ExtResource("map")]\n')
	_nodes.append(
		(
			'[node name="Player" parent="World" instance=ExtResource("player")]\nposition = %s\n'
			% _v(layout.PLAYER_START)
		)
	)
	for npc: Dictionary in layout.NPCS:
		_npc(npc)
	for i: int in layout.CAMPS.size():
		_camp(i, layout.CAMPS[i])
	for stone: Dictionary in layout.WAYSTONES:
		_waystone(stone)
	for place: Dictionary in layout.LANDMARKS:
		_landmark(place)
	for i: int in layout.LIGHTS.size():
		_light(i, layout.LIGHTS[i])
	for i: int in layout.GATHER.size():
		_gather(i, layout.GATHER[i])
	for i: int in fishing.size():
		var lines: Array[String] = [
			'[node name="Fishing%d" type="Node2D" parent="World"]' % (i + 1),
			'script = ExtResource("fishing")',
			'data = ExtResource("gather_%s")' % fishing[i][0],
		]
		lines.append_array(FishingSpots.lines(fishing[i][1], fishing[i][2]))
		_nodes.append("\n".join(lines) + "\n")
	for i: int in layout.RESTS.size():
		var lines: PackedStringArray = [
			'[node name="Rest%d" type="Node2D" parent="World"]' % (i + 1),
			"position = %s" % _v(_center(Vector2(layout.RESTS[i]))),
			'script = ExtResource("rest")\n',
		]
		_nodes.append("\n".join(lines))
	for gate: Dictionary in layout.ENTRANCES:
		_entrance(gate)
	for ferry: Dictionary in layout.FERRIES:
		_ferry(ferry)
	_nodes.append(
		(
			(
				'[node name="HomePlot" type="Node2D" parent="World"]\nposition = %s\n'
				+ 'script = ExtResource("plot")\nland = &"%s"\n'
			)
			% [_v(Vector2(layout.PLOT * TILE)), _land]
		)
	)
	_spawns(layout)
	_ui(map_origin)
	var text: String = (
		"[gd_scene format=3]\n\n%s\n\n%s\n%s\n"
		% ["\n".join(_ext), "\n".join(_subs), "\n".join(_nodes)]
	)
	var file: FileAccess = FileAccess.open(Lands.scene(land), FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(text)
	file.close()
	return OK


func _ext_resources(layout: Object) -> void:
	var paths: Array[Array] = [
		["Script", "res://src/world/overworld/overworld.gd", "overworld"],
		["Script", "res://src/world/overworld/zone_data.gd", "zone_script"],
		["Script", "res://src/world/overworld/camp.gd", "camp"],
		["Script", "res://src/world/overworld/waystone.gd", "waystone"],
		["Script", "res://src/world/overworld/landmark.gd", "landmark"],
		["Script", "res://src/world/overworld/gather_node.gd", "gather"],
		["Script", "res://src/world/fishing/fishing_water.gd", "fishing"],
		["Script", "res://src/world/overworld/rest_spot.gd", "rest"],
		["Script", "res://src/world/lighting/flicker_light.gd", "light"],
		["Script", "res://src/home/home_plot.gd", "plot"],
		["PackedScene", layout.MAP_PATH, "map"],
		["PackedScene", "res://src/entities/player/player.tscn", "player"],
		["PackedScene", "res://src/entities/npcs/npc.tscn", "npc"],
		["PackedScene", "res://src/world/travel_gate.tscn", "gate"],
		["Script", "res://src/world/overworld/ferry.gd", "ferry"],
		["Script", "res://src/ui/world_map/sea_chart_screen.gd", "sea_chart"],
		["Script", "res://src/combat/projectiles/projectile_pool.gd", "pool"],
		["PackedScene", "res://src/ui/hud/hud.tscn", "hud"],
		["PackedScene", "res://src/ui/inventory/inventory_screen.tscn", "inventory"],
		["Script", "res://src/ui/shop/shop_screen.gd", "shop"],
		["Script", "res://src/ui/stash/stash_screen.gd", "stash"],
		["Script", "res://src/ui/crafting/craft_screen.gd", "craft"],
		["Script", "res://src/ui/world_map/world_map_screen.gd", "world_map"],
		["Resource", layout.SHOP, "shop_data"],
		["Resource", layout.FORGE, "forge_data"],
		["Resource", layout.CAULDRON, "cauldron_data"],
		["Resource", layout.WORKBENCH, "workbench_data"],
		["Texture2D", "res://assets/tilesets/world_atlas.png", "sheet"],
		["Texture2D", Scenery.PATH, "scenery"],
	]
	for zone: Dictionary in layout.ZONES:
		paths.append(["Resource", ZONE_DIR + "%s.tres" % zone.id, "zone_%s" % zone.id])
	var kinds: Array[StringName] = []
	for spot: Array in layout.GATHER:
		if spot[1] not in kinds:
			kinds.append(spot[1])
	for entry: Array in layout.FISHING:
		if entry[0] not in kinds:
			kinds.append(entry[0])
	for kind: StringName in kinds:
		paths.append(["Resource", GATHER_DIR + "%s.tres" % kind, "gather_%s" % kind])
	for id: StringName in layout.ENEMY_SCENES:
		paths.append(["PackedScene", layout.ENEMY_SCENES[id], "enemy_%s" % id])
	for entry: Array in paths:
		_ext.append('[ext_resource type="%s" path="%s" id="%s"]' % entry)


func _root(layout: Object) -> void:
	var zones: PackedStringArray = []
	for zone: Dictionary in layout.ZONES:
		zones.append('ExtResource("zone_%s")' % zone.id)
	_nodes.append('[node name="Overworld" type="Node2D"]')
	_nodes.append('script = ExtResource("overworld")')
	_nodes.append('land = &"%s"' % _land)
	_nodes.append('merchant_shop = ExtResource("shop_data")')
	_nodes.append('forge_recipes = ExtResource("forge_data")')
	_nodes.append('cauldron_recipes = ExtResource("cauldron_data")')
	_nodes.append('workbench_recipes = ExtResource("workbench_data")')
	_nodes.append('zones = Array[ExtResource("zone_script")]([%s])\n' % ", ".join(zones))


func _npc(npc: Dictionary) -> void:
	var lines: PackedStringArray = [
		'[node name="%s" parent="World" instance=ExtResource("npc")]' % npc.name,
		"position = %s" % _v(npc.pos),
		'display_name = "%s"' % npc.display,
	]
	if npc.has("row"):
		lines.append("sheet_row = %d" % npc.row)
	if npc.get("flip", false):
		lines.append("flip = true")
	if npc.has("texture"):
		var sub_id: String = "tex_%s" % npc.name
		_subs.append(
			(
				(
					'[sub_resource type="AtlasTexture" id="%s"]\natlas = ExtResource("sheet")\n'
					% sub_id
				)
				+ "region = %s\n" % _rect(npc.texture)
			)
		)
		lines.append('texture = SubResource("%s")' % sub_id)
	if npc.has("prompt"):
		lines.append('prompt = "%s"' % npc.prompt)
	if npc.get("still", false):
		lines.append("bob = false")
	if npc.has("lines"):
		var quoted: PackedStringArray = []
		for line: String in npc.lines:
			quoted.append('"%s"' % line)
		lines.append("lines = PackedStringArray(%s)" % ", ".join(quoted))
	_nodes.append("\n".join(lines) + "\n")


func _camp(index: int, camp: Dictionary) -> void:
	var members: PackedStringArray = []
	for id: StringName in camp.members:
		members.append('ExtResource("enemy_%s")' % id)
	var lines: PackedStringArray = [
		'[node name="Camp%d" type="Node2D" parent="World"]' % (index + 1),
		"position = %s" % _v(_center(Vector2(camp.cell))),
		'script = ExtResource("camp")',
		"members = Array[PackedScene]([%s])" % ", ".join(members),
		"level = %d" % camp.level,
	]
	if camp.get("night", false):
		lines.append("night_only = true")
	if camp.has("route"):
		var points: PackedStringArray = []
		for cell: Vector2i in camp.route:
			var at: Vector2 = _center(Vector2(cell))
			points.append("%s, %s" % [at.x, at.y])
		lines.append("route = PackedVector2Array(%s)" % ", ".join(points))
	_nodes.append("\n".join(lines) + "\n")


func _waystone(stone: Dictionary) -> void:
	var lines: PackedStringArray = [
		'[node name="%s" type="Node2D" parent="World"]' % _marker(stone.id),
		"position = %s" % _v(_center(Vector2(stone.cell))),
		'script = ExtResource("waystone")',
		'id = &"%s"' % stone.id,
		'title = "%s"' % stone.title,
	]
	if stone.get("known", false):
		lines.append("known_from_start = true")
	_nodes.append("\n".join(lines) + "\n")


func _landmark(place: Dictionary) -> void:
	var lines: PackedStringArray = [
		'[node name="%s" type="Node2D" parent="World"]' % String(place.id).to_pascal_case(),
		"position = %s" % _v(_center(Vector2(place.cell))),
		'script = ExtResource("landmark")',
		'id = &"%s"' % place.id,
		'title = "%s"' % place.title,
	]
	if place.has("radius"):
		lines.append("radius = %s" % place.radius)
	_nodes.append("\n".join(lines) + "\n")


## A herb patch or ore vein: [cell, kind].
func _gather(index: int, spot: Array) -> void:
	var lines: PackedStringArray = [
		'[node name="Gather%d" type="Node2D" parent="World"]' % (index + 1),
		"position = %s" % _v(_center(Vector2(spot[0]))),
		'script = ExtResource("gather")',
		'data = ExtResource("gather_%s")\n' % spot[1],
	]
	_nodes.append("\n".join(lines))


## A flickering light: [cell, radius, color].
func _light(index: int, light: Array) -> void:
	var tint: Color = light[2]
	(
		_nodes
		. append(
			(
				"\n"
				. join(
					[
						'[node name="Light%d" type="PointLight2D" parent="World"]' % (index + 1),
						"position = %s" % _v(_center(Vector2(light[0]))),
						'script = ExtResource("light")',
						"radius = %d" % light[1],
						"tint = Color(%s, %s, %s, 1)\n" % [tint.r, tint.g, tint.b],
					]
				)
			)
		)
	)


## (or the door of one of the layout's HOUSES, which has its own picture.)
func _entrance(gate: Dictionary) -> void:
	var lines: PackedStringArray = [
		'[node name="%s" parent="World" instance=ExtResource("gate")]' % gate.name,
		"position = %s" % _v(_center(Vector2(gate.cell))),
		'target_scene = "%s"' % gate.scene,
		'target_spawn = &"%s"' % gate.spawn,
		'prompt = "Enter"',
		'title = "%s"' % gate.title,
		"behind = false",
	]
	if not gate.has("house"):
		var sub_id: String = "tex_%s" % gate.name
		_subs.append(
			(
				'[sub_resource type="AtlasTexture" id="%s"]\n' % sub_id
				+ 'atlas = ExtResource("scenery")\n'
				+ "region = %s\n" % _rect(Scenery.cave_region(gate.cave))
			)
		)
		lines.append('texture = SubResource("%s")' % sub_id)
	if gate.has("flag"):
		lines.append('required_flag = &"%s"' % gate.flag)
		lines.append('locked_message = "%s"' % gate.locked)
	lines.append_array(_instance_lines(gate.scene))
	_nodes.append("\n".join(lines) + "\n")


## The levels and kind of the dungeon behind an entrance, from its layout
## (tools/content/<id>_layout.gd), for the map's marks. Nothing for other doors.
func _instance_lines(scene: String) -> PackedStringArray:
	var path: String = "res://tools/content/%s_layout.gd" % scene.get_file().get_basename()
	if not scene.begins_with("res://src/world/dungeons/") or not ResourceLoader.exists(path):
		return PackedStringArray()
	var constants: Dictionary = (load(path) as GDScript).get_script_constant_map()
	var levels: Vector2i = constants.get("LEVELS", Vector2i.ZERO)
	var lines: PackedStringArray = ["instance_levels = Vector2i(%d, %d)" % [levels.x, levels.y]]
	if constants.get("DAILY", false):
		lines.append("raid = true")
	return lines


## A ship at the end of a pier: the picture is one of the layout's HOUSES.
func _ferry(ferry: Dictionary) -> void:
	var lines: PackedStringArray = [
		'[node name="%s" parent="World" instance=ExtResource("gate")]' % ferry.name,
		"position = %s" % _v(_center(Vector2(ferry.cell))),
		'script = ExtResource("ferry")',
		'prompt = "Sail"',
		'title = "%s"' % ferry.title,
		"behind = false",
	]
	_nodes.append("\n".join(lines) + "\n")


func _spawns(layout: Object) -> void:
	_nodes.append('[node name="Spawns" type="Node2D" parent="."]\n')
	var spots: Dictionary[String, Vector2] = layout.SPAWNS.duplicate()
	for stone: Dictionary in layout.WAYSTONES:
		spots[String(_marker(stone.id))] = Vector2(stone.cell + Vector2i(0, 1))
	for spot: String in spots:
		_nodes.append(
			(
				'[node name="%s" type="Marker2D" parent="Spawns"]\nposition = %s\n'
				% [spot, _v(_center(spots[spot]))]
			)
		)


func _ui(map_origin: Vector2i) -> void:
	_nodes.append(
		'[node name="Projectiles" type="Node2D" parent="."]\nscript = ExtResource("pool")\n'
	)
	_nodes.append('[node name="HUD" parent="." instance=ExtResource("hud")]\n')
	_nodes.append('[node name="InventoryScreen" parent="." instance=ExtResource("inventory")]\n')
	for screen: Array in [
		["ShopScreen", "shop"],
		["StashScreen", "stash"],
		["CraftScreen", "craft"],
		["SeaChartScreen", "sea_chart"],
	]:
		_nodes.append(
			'[node name="%s" type="CanvasLayer" parent="."]\nscript = ExtResource("%s")\n' % screen
		)
	_nodes.append(
		(
			'[node name="WorldMapScreen" type="CanvasLayer" parent="."]\n'
			+ (
				'script = ExtResource("world_map")\nland = &"%s"\nmap_origin = Vector2i(%d, %d)\n'
				% [_land, map_origin.x, map_origin.y]
			)
		)
	)


## Spawn marker / node name of a waystone (same rule as Waystone.marker_for,
## which can't be loaded here).
func _marker(id: StringName) -> String:
	return "Waystone%s" % String(id).to_pascal_case()


## Pixel center of a cell (Vector2 cells may be fractional).
func _center(cell: Vector2) -> Vector2:
	return cell * TILE + Vector2(TILE, TILE) / 2.0


func _v(at: Vector2) -> String:
	return "Vector2(%s, %s)" % [at.x, at.y]


func _rect(r: Rect2) -> String:
	return "Rect2(%d, %d, %d, %d)" % [r.position.x, r.position.y, r.size.x, r.size.y]
