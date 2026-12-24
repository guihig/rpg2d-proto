extends RefCounted
## One of the game's pixel fonts, read from assets/_source/fonts/*.txt (the format
## is in lantern.txt) and written as a BMFont: a .fnt list and its .png page.

## Accented letters: each mark's own sign, then letter-and-result pairs.
const ACCENTS: Dictionary[String, String] = {
	"´": "aáeéiíoóuúyýAÁEÉIÍOÓUÚYÝ",
	"`": "aàeèiìoòuùAÀEÈIÌOÒUÙ",
	"ˆ": "aâeêiîoôuûAÂEÊIÎOÔUÛ",
	"˜": "aãnñoõAÃNÑOÕ",
	"¨": "aäeëiïoöuüyÿAÄEËIÏOÖUÜ",
	"˚": "aåAÅ",
	"¸": "cçCÇ",
}
const BELOW: String = "¸"
const PAGE_WIDTH: int = 256

var size: int = 0
var ascent: int = 0
var descent: int = 0
var caps: int = 0
var space: int = 0
## Pixel rows of each sign, from `tops` rows above the baseline down.
var glyphs: Dictionary[String, PackedStringArray] = {}
var tops: Dictionary[String, int] = {}
var errors: int = 0


func read(path: String) -> void:
	var names: PackedStringArray = []
	for line: String in FileAccess.get_file_as_string(path).split("\n"):
		if names.is_empty() and line.begins_with("# "):
			continue
		var words: PackedStringArray = line.split(" ", false)
		if words.is_empty():
			names = []
		elif not names.is_empty():
			_add_row(path, names, words)
		elif words[0] == ">":
			names = words.slice(1)
			for sign: String in names:
				if glyphs.has(sign):
					_fail("%s: '%s' is drawn twice" % [path, sign])
				glyphs[sign] = PackedStringArray()
				tops[sign] = caps
		else:
			set(words[0], int(words[1]))


func _add_row(path: String, names: PackedStringArray, cells: PackedStringArray) -> void:
	if cells.size() != names.size():
		_fail("%s: a row under '%s' has %d cells" % [path, " ".join(names), cells.size()])
		return
	for i: int in names.size():
		var rows: PackedStringArray = glyphs[names[i]]
		if not rows.is_empty() and rows[0].length() != cells[i].length():
			_fail("%s: the rows of '%s' differ in width" % [path, names[i]])
		rows.append(cells[i])
		glyphs[names[i]] = rows


func _fail(text: String) -> void:
	push_error("Fonts: " + text)
	errors += 1


## Takes the signs this font lacks from `other`, twice as big.
func borrow_doubled(other: RefCounted) -> void:
	for sign: String in other.glyphs:
		if glyphs.has(sign):
			continue
		var rows: PackedStringArray = []
		for row: String in other.glyphs[sign]:
			var wide: String = ""
			for dot: String in row:
				wide += dot + dot
			rows.append_array([wide, wide])
		glyphs[sign] = rows
		tops[sign] = other.tops[sign] * 2


## Puts the accented letters together: marks sit one row clear of the letter,
## the cedilla hangs right under it.
func add_accents() -> void:
	for mark: String in ACCENTS:
		var pairs: String = ACCENTS[mark]
		for i: int in range(0, pairs.length(), 2):
			_compose(pairs[i + 1], "ı" if pairs[i] == "i" else pairs[i], mark)


func _compose(result: String, letter: String, mark: String) -> void:
	var body: Dictionary[Vector2i, bool] = _dots(letter)
	var sign: Dictionary[Vector2i, bool] = _dots(mark)
	var body_box: Rect2i = _bounds(body)
	var sign_box: Rect2i = _bounds(sign)
	var at: Vector2i = Vector2i(
		body_box.position.x + floori((body_box.size.x - sign_box.size.x) / 2.0),
		body_box.end.y if mark == BELOW else body_box.position.y - 1 - sign_box.size.y
	)
	for dot: Vector2i in sign:
		body[dot - sign_box.position + at] = true
	var box: Rect2i = _bounds(body)
	var rows: PackedStringArray = []
	for y: int in range(box.position.y, box.end.y):
		var row: String = ""
		for x: int in range(box.position.x, box.end.x):
			row += "#" if body.has(Vector2i(x, y)) else "."
		rows.append(row)
	glyphs[result] = rows
	tops[result] = -box.position.y


## A sign's ink; y counts down from the baseline (the row above it is -1).
func _dots(sign: String) -> Dictionary[Vector2i, bool]:
	var found: Dictionary[Vector2i, bool] = {}
	var rows: PackedStringArray = glyphs[sign]
	for y: int in rows.size():
		for x: int in rows[y].length():
			if rows[y][x] == "#":
				found[Vector2i(x, y - tops[sign])] = true
	return found


func _bounds(dots: Dictionary[Vector2i, bool]) -> Rect2i:
	var first: Vector2i = dots.keys()[0]
	var box: Rect2i = Rect2i(first, Vector2i.ONE)
	for dot: Vector2i in dots:
		box = box.merge(Rect2i(dot, Vector2i.ONE))
	return box


## Writes <path>.png and <path>.fnt.
func save(path: String, face: String) -> Error:
	var places: Dictionary[String, Rect2i] = {}
	var pen: Vector2i = Vector2i.ONE
	var tallest: int = 0
	for sign: String in glyphs:
		var extent: Vector2i = Vector2i(glyphs[sign][0].length(), glyphs[sign].size())
		if pen.x + extent.x + 1 > PAGE_WIDTH:
			pen = Vector2i(1, pen.y + tallest + 1)
			tallest = 0
		places[sign] = Rect2i(pen, extent)
		pen.x += extent.x + 1
		tallest = maxi(tallest, extent.y)
	var page: Image = Image.create_empty(
		PAGE_WIDTH, nearest_po2(pen.y + tallest + 1), false, Image.FORMAT_RGBA8
	)
	page.fill(Color(1, 1, 1, 0))
	var lines: PackedStringArray = [
		'info face="%s" size=%d bold=0 italic=0 unicode=1' % [face, size],
		(
			"common lineHeight=%d base=%d scaleW=%d scaleH=%d pages=1 packed=0"
			% [ascent + descent, ascent, PAGE_WIDTH, page.get_height()]
		),
		'page id=0 file="%s.png"' % path.get_file(),
		"chars count=%d" % (glyphs.size() + 2),
	]
	for blank: int in [32, 160]:
		lines.append(_char_line(blank, Rect2i(0, 0, 0, 0), 0, space))
	for sign: String in glyphs:
		var place: Rect2i = places[sign]
		for y: int in place.size.y:
			for x: int in place.size.x:
				if glyphs[sign][y][x] == "#":
					page.set_pixelv(place.position + Vector2i(x, y), Color.WHITE)
		var advance: int = place.size.x + 1
		lines.append(_char_line(sign.unicode_at(0), place, ascent - tops[sign], advance))
	var err: Error = page.save_png(ProjectSettings.globalize_path(path + ".png"))
	if err != OK:
		return err
	var file: FileAccess = FileAccess.open(path + ".fnt", FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string("\n".join(lines) + "\n")
	return OK


func _char_line(id: int, place: Rect2i, drop: int, advance: int) -> String:
	return (
		"char id=%d x=%d y=%d width=%d height=%d xoffset=0 yoffset=%d xadvance=%d page=0 chnl=15"
		% [id, place.position.x, place.position.y, place.size.x, place.size.y, drop, advance]
	)
