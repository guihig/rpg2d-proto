extends RefCounted
## Paints the bullets (assets/sprites/projectiles.png) for tools/build_art.gd from the
## maps in assets/_source/projectiles.txt: each one turned ProjectileLooks.ANGLES ways
## with crisp pixels, outlined dark for the hero's and red for enemies'.

const SOURCE: String = "res://assets/_source/projectiles.txt"
const HERO_RIM: String = "k"
const ENEMY_RIM: String = "R"
## Enemy bullets get a dark line around the red one, to read on red ground.
const ENEMY_EDGE: String = "k"

var errors: int = 0
var _art: Object
## Look -> its frames, each an Array of rows.
var _maps: Dictionary[StringName, Array] = {}


func _init(art: Object) -> void:
	_art = art


func build_sheet() -> Image:
	_read()
	var size: Vector2i = ProjectileLooks.sheet_size()
	var sheet: Image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for look: StringName in ProjectileLooks.LOOKS:
		if not _maps.has(look):
			push_error("Projectiles: no drawing for '%s'" % look)
			errors += 1
			continue
		for frame: int in ProjectileLooks.FRAMES:
			var rows: Array = _maps[look][frame % _maps[look].size()]
			for turn: int in ProjectileLooks.ANGLES:
				var angle: float = TAU * turn / ProjectileLooks.ANGLES
				var plain: Image = _turned(rows, angle)
				for enemy: bool in [false, true]:
					var done: Image = _rimmed(plain, ENEMY_RIM if enemy else HERO_RIM)
					if enemy:
						done = _rimmed(done, ENEMY_EDGE)
					var at: Vector2i = ProjectileLooks.region(look, angle, frame, enemy).position
					sheet.blit_rect(done, Rect2i(Vector2i.ZERO, done.get_size()), at)
	return sheet


func _read() -> void:
	var frames: Array = []
	for raw: String in FileAccess.get_file_as_string(SOURCE).split("\n"):
		var line: String = raw.strip_edges()
		if line == "" or line.begins_with("#"):
			continue
		if line.begins_with("="):
			frames = [[]]
			_maps[StringName(line.trim_prefix("=").strip_edges())] = frames
		elif line == "-":
			frames.append([])
		elif line.begins_with("+"):
			_recolor(line.trim_prefix("+").strip_edges().split(" ", false))
		else:
			frames.back().append(line)


func _recolor(words: PackedStringArray) -> void:
	var swaps: Dictionary[String, String] = {}
	for pair: String in words[2].trim_prefix("swap=").split(","):
		swaps[pair[0]] = pair[1]
	var frames: Array = []
	for frame: Array in _maps[StringName(words[1].trim_prefix("from="))]:
		var rows: Array = []
		for row: String in frame:
			var made: String = ""
			for key: String in row:
				made += swaps.get(key, key)
			rows.append(made)
		frames.append(rows)
	_maps[StringName(words[0])] = frames


func _turned(rows: Array, angle: float) -> Image:
	var cell: int = ProjectileLooks.CELL
	var out: Image = Image.create_empty(cell, cell, false, Image.FORMAT_RGBA8)
	var width: int = 0
	for row: String in rows:
		width = maxi(width, row.length())
	var middle: Vector2 = Vector2(width, rows.size()) / 2.0
	for y: int in cell:
		for x: int in cell:
			var from: Vector2 = Vector2(x + 0.5, y + 0.5) - Vector2.ONE * cell / 2.0
			# A hair off center, so no pixel lands exactly between two.
			var at: Vector2 = from.rotated(-angle) + middle + Vector2(0.01, 0.01)
			var spot: Vector2i = Vector2i(at.floor())
			if spot.y < 0 or spot.y >= rows.size() or spot.x < 0:
				continue
			if spot.x < (rows[spot.y] as String).length():
				out.set_pixel(x, y, _art.call(&"color", rows[spot.y][spot.x]))
	return out


func _rimmed(from: Image, key: String) -> Image:
	var out: Image = from.duplicate()
	var rim: Color = _art.call(&"color", key)
	var size: int = from.get_width()
	for y: int in size:
		for x: int in size:
			if from.get_pixel(x, y).a > 0.0:
				continue
			for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var near: Vector2i = Vector2i(x, y) + side
				if near.x < 0 or near.y < 0 or near.x >= size or near.y >= size:
					continue
				if from.get_pixelv(near).a > 0.0:
					out.set_pixel(x, y, rim)
					break
	return out
