extends SceneTree
## Builds the side-view prototype levels from the ASCII layouts in LEVELS:
##   godot --headless -s tools/build_sideview.gd
## Writes src/sideview/levels/<id>_map.tscn (tiles) and <id>.tscn (player,
## enemies, hazards, shrines, exit door).
##
## Legend: # rock   = one-way ledge   ^ spikes   P start   C checkpoint shrine
##         D exit door   s spider (walks)   b bat   w wisp   h shade (fliers)
##         M the Brood Matron (boss; the exit stays sealed until she dies)
## Jump height is about 3.5 tiles, so ledges are at most 3 rows apart.
## Walls 3 tiles apart can be climbed with wall jumps.

const TILESET_PATH: String = "res://assets/tilesets/tiny_dungeon.tres"
const OUT_DIR: String = "res://src/sideview/levels/"
const TITLE_SCENE: String = "res://src/ui/title/title_screen.tscn"
const LEVELS: Array[Dictionary] = [
	{
		"id": "side_caverns",
		"title": "The Sunken Caverns",
		"exit_to": OUT_DIR + "side_den.tscn",
		"exit_prompt": "Descend",
	},
	{
		"id": "side_den",
		"title": "The Matron's Den",
		"exit_to": TITLE_SCENE,
		"exit_prompt": "Leave the depths",
		"enter_flag": "side_den_reached",
		"boss_flag": "side_matron_defeated",
	},
]
const TILE: int = 16

const BRICK: Vector2i = Vector2i(4, 3)
const ROCK: Array[Vector2i] = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2)]
const LEDGE_LEFT: Vector2i = Vector2i(0, 3)
const LEDGE_MID: Vector2i = Vector2i(1, 3)
const LEDGE_RIGHT: Vector2i = Vector2i(2, 3)
const LEDGE_SINGLE: Vector2i = Vector2i(3, 3)
const SPIKES: Vector2i = Vector2i(5, 3)
const BACK: Array[Vector2i] = [Vector2i(0, 4), Vector2i(0, 4), Vector2i(1, 4), Vector2i(6, 3)]
const BACK_TINT: Color = Color(0.2, 0.17, 0.26)
const SHRINE_REGION: Rect2 = Rect2(128, 16, 16, 32)
const DOOR_REGION: Rect2 = Rect2(160, 48, 32, 16)

const ENEMIES: Dictionary = {
	"s": ["Spider", "res://src/sideview/enemies/side_spider.tscn"],
	"b": ["Bat", "res://src/entities/enemies/cave_bat.tscn"],
	"w": ["Wisp", "res://src/entities/enemies/wisp.tscn"],
	"h": ["Shade", "res://src/entities/enemies/hollow_shade.tscn"],
	"M": ["Matron", "res://src/sideview/enemies/brood_matron.tscn"],
}

var _tile_set: TileSet


func _init() -> void:
	_tile_set = load(TILESET_PATH)
	var err: Error = OK
	for level: Dictionary in LEVELS:
		var grid: Array[String] = _normalized("res://tools/content/%s.txt" % level.id)
		err = _save_map(level, grid)
		if err == OK:
			err = _save_scene(level, grid)
		print("Side-view level %s built: %s" % [level.id, error_string(err)])
		if err != OK:
			break
	quit(0 if err == OK else 1)


## Reads a layout; pads/crops every row to the first row's width.
func _normalized(path: String) -> Array[String]:
	var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n", false)
	var width: int = lines[0].length()
	var rows: Array[String] = []
	for row: String in lines:
		rows.append(row.rpad(width).substr(0, width))
	return rows


func _at(grid: Array[String], x: int, y: int) -> String:
	if y < 0 or y >= grid.size() or x < 0 or x >= grid[0].length():
		return "#"
	return grid[y][x]


func _save_map(level: Dictionary, grid: Array[String]) -> Error:
	var root: Node2D = Node2D.new()
	root.name = "%sMap" % String(level.id).to_pascal_case()
	var back: TileMapLayer = _layer(root, "Background", -2)
	back.modulate = BACK_TINT
	back.collision_enabled = false
	var ground: TileMapLayer = _layer(root, "Ground", -1)
	var decor: TileMapLayer = _layer(root, "Decor", -1)
	decor.collision_enabled = false
	for y: int in grid.size():
		for x: int in grid[0].length():
			var cell: Vector2i = Vector2i(x, y)
			var c: String = grid[y][x]
			var h: int = posmod((x * 73856093) ^ (y * 19349663), 97)
			if c == "#":
				var exposed: bool = false
				for dir: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
					if _at(grid, x + dir.x, y + dir.y) != "#":
						exposed = true
				ground.set_cell(cell, 0, BRICK if exposed else ROCK[h % ROCK.size()])
				continue
			back.set_cell(cell, 0, BACK[h % BACK.size()])
			if c == "=":
				var left: bool = _at(grid, x - 1, y) == "="
				var right: bool = _at(grid, x + 1, y) == "="
				var tile: Vector2i = LEDGE_SINGLE
				if left and right:
					tile = LEDGE_MID
				elif right:
					tile = LEDGE_LEFT
				elif left:
					tile = LEDGE_RIGHT
				ground.set_cell(cell, 0, tile)
			elif c == "^":
				decor.set_cell(cell, 0, SPIKES)
	var scene: PackedScene = PackedScene.new()
	var err: Error = scene.pack(root)
	if err == OK:
		err = ResourceSaver.save(scene, OUT_DIR + level.id + "_map.tscn")
	root.free()
	return err


func _layer(root: Node2D, layer_name: String, z: int) -> TileMapLayer:
	var layer: TileMapLayer = TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = _tile_set
	layer.z_index = z
	root.add_child(layer)
	layer.owner = root
	return layer


func _save_scene(level: Dictionary, grid: Array[String]) -> Error:
	var ext: PackedStringArray = [
		'[ext_resource type="Script" path="res://src/sideview/levels/side_level.gd" id="level"]',
		'[ext_resource type="PackedScene" path="%s" id="map"]' % (OUT_DIR + level.id + "_map.tscn"),
		(
			'[ext_resource type="PackedScene" path="res://src/sideview/player/side_player.tscn"'
			+ ' id="player"]'
		),
		'[ext_resource type="PackedScene" path="res://src/world/travel_gate.tscn" id="gate"]',
		(
			'[ext_resource type="Script" path="res://src/sideview/levels/side_checkpoint.gd"'
			+ ' id="shrine"]'
		),
		'[ext_resource type="Script" path="res://src/sideview/levels/side_hazard.gd" id="hazard"]',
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
			'[ext_resource type="Texture2D" path="res://assets/tilesets/kenney_tiny_dungeon.png"'
			+ ' id="sheet"]'
		),
	]
	var used: String = "".join(grid)
	for key: String in ENEMIES:
		if key in used:
			ext.append(
				'[ext_resource type="PackedScene" path="%s" id="%s"]' % [ENEMIES[key][1], key]
			)
	var subs: PackedStringArray = [
		_atlas_sub("shrine_tex", SHRINE_REGION),
		_atlas_sub("door_tex", DOOR_REGION),
		'[sub_resource type="RectangleShape2D" id="shrine_shape"]\nsize = Vector2(20, 28)\n',
	]
	var nodes: PackedStringArray = [
		'[node name="%s" type="Node2D"]' % String(level.id).to_pascal_case(),
		'script = ExtResource("level")\ntitle = "%s"' % level.title,
		'enter_flag = &"%s"' % level.get("enter_flag", ""),
		'boss_flag = &"%s"\n' % level.get("boss_flag", ""),
		'[node name="World" type="Node2D" parent="."]\n',
		'[node name="Map" parent="World" instance=ExtResource("map")]\n',
		'[node name="Enemies" type="Node2D" parent="World"]\n',
		'[node name="Hazards" type="Node2D" parent="World"]\n',
	]
	var counts: Dictionary = {}
	var shrines: int = 0
	for y: int in grid.size():
		for x: int in grid[0].length():
			var c: String = grid[y][x]
			# Standing spot: bottom of the cell (feet on the tile below).
			var feet: Vector2 = Vector2(x * TILE + TILE / 2.0, (y + 1) * TILE)
			if c == "P":
				nodes.append(
					(
						'[node name="Player" parent="World" instance=ExtResource("player")]\n'
						+ "position = %s\n" % _v(feet - Vector2(0, 9))
					)
				)
			elif ENEMIES.has(c):
				counts[c] = counts.get(c, 0) + 1
				var label: String = "%s%d" % [ENEMIES[c][0], counts[c]]
				var at: Vector2 = feet - Vector2(0, 10 if c == "M" else 8)
				nodes.append(
					(
						(
							'[node name="%s" parent="World/Enemies" instance=ExtResource("%s")]\n'
							% [label, c]
						)
						+ "position = %s\n" % _v(at)
					)
				)
			elif c == "C":
				shrines += 1
				var path: String = "World/Shrine%d" % shrines
				nodes.append(
					(
						'[node name="Shrine%d" type="Area2D" parent="World"]\n' % shrines
						+ "position = %s\ncollision_layer = 0\ncollision_mask = 2\n" % _v(feet)
						+ 'script = ExtResource("shrine")\n'
					)
				)
				nodes.append(
					(
						'[node name="Sprite" type="Sprite2D" parent="%s"]\n' % path
						+ 'position = Vector2(0, -16)\ntexture = SubResource("shrine_tex")\n'
					)
				)
				nodes.append(
					(
						'[node name="Shape" type="CollisionShape2D" parent="%s"]\n' % path
						+ 'position = Vector2(0, -14)\nshape = SubResource("shrine_shape")\n'
					)
				)
			elif c == "D":
				nodes.append(
					(
						'[node name="Exit" parent="World" instance=ExtResource("gate")]\n'
						+ "position = %s\n" % _v(feet + Vector2(TILE / 2.0, 0))
						+ 'target_scene = "%s"\n' % level.exit_to
						+ 'prompt = "%s"\ntitle = "Exit"\n' % level.exit_prompt
						+ 'required_flag = &"%s"\n' % level.get("boss_flag", "")
						+ 'texture = SubResource("door_tex")\n'
					)
				)
	# One hazard area per horizontal run of spikes (bottom half of the cells).
	var runs: int = 0
	for y: int in grid.size():
		var x: int = 0
		while x < grid[0].length():
			if grid[y][x] != "^":
				x += 1
				continue
			var start: int = x
			while x < grid[0].length() and grid[y][x] == "^":
				x += 1
			runs += 1
			var width: int = (x - start) * TILE
			var shape_id: String = "spike_shape_%d" % runs
			subs.append(
				(
					'[sub_resource type="RectangleShape2D" id="%s"]\nsize = Vector2(%d, 14)\n'
					% [shape_id, width]
				)
			)
			var center: Vector2 = Vector2(start * TILE + width / 2.0, y * TILE + 10)
			var path: String = "World/Hazards/Spikes%d" % runs
			nodes.append(
				(
					'[node name="Spikes%d" type="Area2D" parent="World/Hazards"]\n' % runs
					+ "position = %s\ncollision_layer = 0\ncollision_mask = 2\n" % _v(center)
					+ 'script = ExtResource("hazard")\n'
				)
			)
			nodes.append(
				(
					'[node name="Shape" type="CollisionShape2D" parent="%s"]\n' % path
					+ 'shape = SubResource("%s")\n' % shape_id
				)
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
	var file: FileAccess = FileAccess.open(OUT_DIR + level.id + ".tscn", FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(text)
	file.close()
	return OK


func _atlas_sub(id: String, region: Rect2) -> String:
	return (
		'[sub_resource type="AtlasTexture" id="%s"]\natlas = ExtResource("sheet")\n' % id
		+ (
			"region = Rect2(%d, %d, %d, %d)\n"
			% [region.position.x, region.position.y, region.size.x, region.size.y]
		)
	)


func _v(v: Vector2) -> String:
	return "Vector2(%s, %s)" % [v.x, v.y]
