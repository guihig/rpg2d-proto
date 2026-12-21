extends SceneTree
## Builds the game's own art atlas, assets/tilesets/world_atlas.png (16×16 grid
## of 16 px tiles), from:
##   - assets/_source/palette.gpl: the project palette. The first word of each
##     color's name is its key ("k outline" -> 'k'). '.' is transparent.
##   - procedural tiles painted below (floors, rock, wall tops, bricks, slabs),
##     seeded, so every run gives the same pixels;
##   - pixel maps in assets/_source/art/*.txt, drawn on top:
##       = <name> <col> <row> [<w>x<h>] [outline] [over] [from=<name>] [swap=ab,cd]
##       <h*16 rows of w*16 keys>
##     outline: add a 1 px 'k' outline around the shape (leave a 1 px margin).
##     over: draw over what is there (keep the tile underneath) instead of
##     clearing the slot. from + swap: copy another sprite, swapping keys
##     (a->b, c->d), e.g. a recolored item.
## Slots keep the roles of the old placeholder atlas (see docs/ART_PIPELINE.md),
## so maps, items and scenes find the same things at the same coordinates.
##   godot --headless -s tools/build_art.gd
## Re-running OVERWRITES the atlas. Edit the pixel maps or this file instead.

const PALETTE_PATH: String = "res://assets/_source/palette.gpl"
const ART_DIR: String = "res://assets/_source/art/"
const OUT_PATH: String = "res://assets/tilesets/world_atlas.png"
const TILE: int = 16
const SHEET: Vector2i = Vector2i(16, 16)

var _palette: Dictionary[String, Color] = {}
var _image: Image
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _sprites: Array[Dictionary] = []
var _by_name: Dictionary[String, Dictionary] = {}
var _errors: int = 0


func _init() -> void:
	_load_palette()
	_image = Image.create_empty(SHEET.x * TILE, SHEET.y * TILE, false, Image.FORMAT_RGBA8)
	_rng.seed = 20261221
	_paint_tiles()
	for file: String in DirAccess.get_files_at(ART_DIR):
		if file.ends_with(".txt"):
			_parse(ART_DIR + file)
	for sprite: Dictionary in _sprites:
		_draw_sprite(sprite)
	var err: Error = _image.save_png(ProjectSettings.globalize_path(OUT_PATH))
	print("Art: %d sprites, %d errors, save %s" % [_sprites.size(), _errors, error_string(err)])
	quit(0 if err == OK and _errors == 0 else 1)


# --- Palette and pixels ------------------------------------------------------


func _load_palette() -> void:
	var text: String = FileAccess.get_file_as_string(PALETTE_PATH)
	for line: String in text.split("\n"):
		var words: PackedStringArray = line.replace("\t", " ").split(" ", false)
		if words.size() < 4 or not words[0].is_valid_int():
			continue
		_palette[words[3]] = Color8(int(words[0]), int(words[1]), int(words[2]))


func _put(slot: Vector2i, x: int, y: int, key: String) -> void:
	if key == ".":
		_image.set_pixel(slot.x * TILE + x, slot.y * TILE + y, Color(0, 0, 0, 0))
		return
	if not _palette.has(key):
		push_error("Art: unknown palette key '%s'" % key)
		_errors += 1
		return
	_image.set_pixel(slot.x * TILE + x, slot.y * TILE + y, _palette[key])


func _pixel(slot: Vector2i, x: int, y: int) -> Color:
	return _image.get_pixel(slot.x * TILE + x, slot.y * TILE + y)


## A stable 0..1 value per pixel, so tiles look the same on every run.
func _noise(slot: Vector2i, x: int, y: int, salt: int = 0) -> float:
	var h: int = (slot.x * 73856093) ^ (slot.y * 19349663) ^ (x * 83492791) ^ (y * 2654435)
	h = (h ^ (salt * 668265263)) & 0x7fffffff
	h = ((h >> 13) ^ h) * 1274126177 & 0x7fffffff
	return float(h % 10007) / 10007.0


# --- Procedural tiles ----------------------------------------------------------


func _paint_tiles() -> void:
	# Rock between rooms (top-down void, side-view solid ground).
	_rock(Vector2i(0, 0), 0)
	_rock(Vector2i(0, 1), 1)
	_rock(Vector2i(0, 2), 2)
	# Wall tops: the side that faces the room gets a lit lip.
	_cap(Vector2i(1, 0), [], [Vector2i(1, 1)])  # top-left corner
	_cap(Vector2i(2, 0), [Vector2i.DOWN], [])
	_cap(Vector2i(3, 0), [], [Vector2i(-1, 1)])
	_cap(Vector2i(1, 1), [Vector2i.RIGHT], [])
	_cap(Vector2i(2, 1), [], [])
	_cap(Vector2i(3, 1), [Vector2i.LEFT], [])
	_cap(Vector2i(1, 2), [], [Vector2i(1, -1)])
	_cap(Vector2i(2, 2), [Vector2i.UP], [])
	_cap(Vector2i(3, 2), [], [Vector2i(-1, -1)])
	# Wall fronts (the banner is drawn over (5, 2) by a pixel map).
	_bricks(Vector2i(4, 3))
	_bricks(Vector2i(5, 2))
	# Floors.
	_floor(Vector2i(0, 4), 0, 3)
	_floor(Vector2i(1, 4), 3, 4)
	_floor(Vector2i(2, 4), 0, 3)
	_shade_top(Vector2i(2, 4))
	_slabs(Vector2i(6, 3))


func _rock(slot: Vector2i, variant: int) -> void:
	for y: int in TILE:
		for x: int in TILE:
			var n: float = _noise(slot, x, y)
			_put(slot, x, y, "1" if n < 0.025 else "K")
	if variant == 0:
		return
	# Rubble: a few lit chunks (variant 1) or a long crack (variant 2).
	_rng.seed = 100 + variant
	if variant == 1:
		for i: int in 4:
			var at: Vector2i = Vector2i(_rng.randi_range(1, 12), _rng.randi_range(1, 12))
			_put(slot, at.x, at.y, "2")
			_put(slot, at.x + 1, at.y, "1")
			_put(slot, at.x, at.y + 1, "1")
	else:
		var x: int = 4
		for y: int in range(2, 14):
			_put(slot, x, y, "k")
			if _rng.randf() < 0.4:
				x = clampi(x + (1 if _rng.randf() < 0.6 else -1), 1, 14)
			_put(slot, x + 1, y, "1")


## Top of a wall seen from above: dark stone, a lit lip toward the room.
func _cap(slot: Vector2i, lips: Array[Vector2i], corners: Array[Vector2i]) -> void:
	for y: int in TILE:
		for x: int in TILE:
			var n: float = _noise(slot, x, y)
			_put(slot, x, y, "1" if n < 0.03 else ("3" if n > 0.985 else "2"))
	for lip: Vector2i in lips:
		for i: int in TILE:
			var edge: Vector2i = _edge_pixel(lip, i, 0)
			var inner: Vector2i = _edge_pixel(lip, i, 1)
			_put(slot, edge.x, edge.y, "4")
			_put(slot, inner.x, inner.y, "3")
	for corner: Vector2i in corners:
		var cx: int = 15 if corner.x > 0 else 0
		var cy: int = 15 if corner.y > 0 else 0
		_put(slot, cx, cy, "4")
		_put(slot, cx - corner.x, cy, "3")
		_put(slot, cx, cy - corner.y, "3")


## Pixel `i` along the edge facing `side`, `depth` pixels in from it.
func _edge_pixel(side: Vector2i, i: int, depth: int) -> Vector2i:
	if side == Vector2i.DOWN:
		return Vector2i(i, 15 - depth)
	if side == Vector2i.UP:
		return Vector2i(i, depth)
	if side == Vector2i.RIGHT:
		return Vector2i(15 - depth, i)
	return Vector2i(depth, i)


## Wall front: rows of 4 px bricks, offset every other row.
func _bricks(slot: Vector2i) -> void:
	for y: int in TILE:
		var row: int = y / 4
		var in_row: int = y % 4
		var offset: int = 4 if row % 2 == 1 else 0
		for x: int in TILE:
			var bx: int = (x + offset) % 8
			var brick: int = (x + offset) / 8 + row * 3
			var key: String = "3"
			if in_row == 3 or bx == 7:
				key = "1"
			elif in_row == 0:
				key = "4"
			elif in_row == 2 or bx == 6:
				key = "2"
			elif _noise(slot, brick, row, 7) < 0.3:
				key = "2" if _noise(slot, x, y, 3) < 0.5 else "3"
			_put(slot, x, y, key)
	# Dark foot where the wall meets the floor.
	for x: int in TILE:
		_put(slot, x, 15, "1")


## Packed earth with a few pebbles and specks.
func _floor(slot: Vector2i, pebbles: int, specks: int) -> void:
	for y: int in TILE:
		for x: int in TILE:
			var n: float = _noise(slot, x, y)
			var key: String = "8"
			if n < 0.025:
				key = "7"
			elif n > 0.985:
				key = "9"
			_put(slot, x, y, key)
	_rng.seed = slot.x * 31 + slot.y * 7 + 1
	for i: int in pebbles:
		var at: Vector2i = Vector2i(_rng.randi_range(1, 12), _rng.randi_range(1, 12))
		_put(slot, at.x, at.y, "0")
		_put(slot, at.x + 1, at.y, "9")
		_put(slot, at.x, at.y + 1, "9")
		_put(slot, at.x + 1, at.y + 1, "9")
		_put(slot, at.x + 1, at.y + 2, "7")
		_put(slot, at.x + 2, at.y + 1, "7")
	for i: int in specks:
		_put(slot, _rng.randi_range(0, 15), _rng.randi_range(0, 15), "7")


## Shadow cast by the wall above: the top rows go one step darker.
func _shade_top(slot: Vector2i) -> void:
	var darker: Dictionary[Color, String] = {
		_palette["9"]: "8", _palette["8"]: "7", _palette["7"]: "6", _palette["0"]: "9"
	}
	for y: int in 6:
		for x: int in TILE:
			if y >= 3 and (x + y) % 2 == 1 and y != 3:
				continue
			if y == 5 and x % 4 != 0:
				continue
			var key: String = darker.get(_pixel(slot, x, y), "6")
			_put(slot, x, y, key if y > 0 else "6")


## Cobblestones (town plaza, dungeon floor patches): irregular warm stones
## from a wrapping Voronoi pattern, so the tile repeats without seams.
func _slabs(slot: Vector2i) -> void:
	_rng.seed = 6303
	var centers: Array[Vector2] = []
	for i: int in 5:
		centers.append(Vector2(_rng.randf_range(0, TILE), _rng.randf_range(0, TILE)))
	var cell: Array[int] = []
	cell.resize(TILE * TILE)
	var edge: Array[bool] = []
	edge.resize(TILE * TILE)
	for y: int in TILE:
		for x: int in TILE:
			var best: float = INF
			var second: float = INF
			var owner_index: int = 0
			for i: int in centers.size():
				var d: Vector2 = (Vector2(x + 0.5, y + 0.5) - centers[i]).abs()
				d = Vector2(minf(d.x, TILE - d.x), minf(d.y, TILE - d.y))
				var dist: float = d.length()
				if dist < best:
					second = best
					best = dist
					owner_index = i
				elif dist < second:
					second = dist
			cell[y * TILE + x] = owner_index
			edge[y * TILE + x] = second - best < 0.9
	for y: int in TILE:
		for x: int in TILE:
			var key: String = "9"
			if edge[y * TILE + x]:
				key = "7"
			elif edge[posmod(y - 1, TILE) * TILE + x] or edge[y * TILE + posmod(x - 1, TILE)]:
				key = "0"
			elif edge[posmod(y + 1, TILE) * TILE + x] or edge[y * TILE + posmod(x + 1, TILE)]:
				key = "8"
			_put(slot, x, y, key)


# --- Pixel maps ----------------------------------------------------------------


func _parse(path: String) -> void:
	var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
	var current: Dictionary = {}
	for raw: String in lines:
		var line: String = raw.strip_edges()
		if line.begins_with("#"):
			continue
		if line.begins_with("="):
			current = _header(line, path)
			_sprites.append(current)
			_by_name[current.name] = current
		elif not line.is_empty() and not current.is_empty():
			(current.rows as Array).append(line)


func _header(line: String, path: String) -> Dictionary:
	var words: PackedStringArray = line.substr(1).split(" ", false)
	var sprite: Dictionary = {
		"name": words[0],
		"slot": Vector2i(int(words[1]), int(words[2])),
		"size": Vector2i.ONE,
		"outline": false,
		"over": false,
		"from": "",
		"swap": {},
		"rows": [],
		"file": path.get_file(),
	}
	for word: String in words.slice(3):
		if word.contains("x") and word.split("x")[0].is_valid_int():
			sprite.size = Vector2i(int(word.split("x")[0]), int(word.split("x")[1]))
		elif word == "outline" or word == "over":
			sprite[word] = true
		elif word.begins_with("from="):
			sprite.from = word.substr(5)
		elif word.begins_with("swap="):
			for pair: String in word.substr(5).split(","):
				sprite.swap[pair[0]] = pair[1]
	return sprite


func _draw_sprite(sprite: Dictionary) -> void:
	var rows: Array = sprite.rows
	if sprite.from != "":
		var source: Dictionary = _by_name.get(sprite.from, {})
		if source.is_empty():
			_fail(sprite, "unknown from=%s" % sprite.from)
			return
		rows = source.rows
		if not sprite.outline:
			sprite.outline = source.outline
	var size: Vector2i = (sprite.size as Vector2i) * TILE
	if rows.size() != size.y:
		_fail(sprite, "has %d rows, needs %d" % [rows.size(), size.y])
		return
	var slot: Vector2i = sprite.slot
	var mask: Array[PackedByteArray] = []
	for y: int in size.y:
		var row: String = rows[y]
		if row.length() != size.x:
			_fail(sprite, "row %d is %d wide, needs %d" % [y, row.length(), size.x])
			return
		var bits: PackedByteArray = PackedByteArray()
		bits.resize(size.x)
		for x: int in size.x:
			var key: String = sprite.swap.get(row[x], row[x])
			bits[x] = 0 if key == "." else 1
			if key != "." or not sprite.over:
				_put(slot, x, y, key)
		mask.append(bits)
	if sprite.outline:
		_outline(slot, size, mask)


## 1 px outline on every empty pixel next to (4-way) a filled one.
func _outline(slot: Vector2i, size: Vector2i, mask: Array[PackedByteArray]) -> void:
	for y: int in size.y:
		for x: int in size.x:
			if mask[y][x] == 1:
				continue
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var n: Vector2i = Vector2i(x, y) + d
				if n.x >= 0 and n.y >= 0 and n.x < size.x and n.y < size.y and mask[n.y][n.x]:
					_put(slot, x, y, "k")
					break


func _fail(sprite: Dictionary, why: String) -> void:
	push_error("Art: %s (%s) %s" % [sprite.name, sprite.file, why])
	_errors += 1
