class_name HeroPieces
extends RefCounted
## The hand-drawn pixel pieces heroes are assembled from (heads, hair, helms,
## torsos, cloaks…), one per view, read from assets/_source/heroes/*.txt.
## Pieces are tinted with palette ramps and cached as small Images. HeroSheet
## puts them together. No autoloads here (the art builder uses it too).

const FILES: Array[String] = [
	"res://assets/_source/heroes/body.txt",
	"res://assets/_source/heroes/gear.txt",
	"res://assets/_source/heroes/gear_loot.txt",
	"res://assets/_source/heroes/gear_hollow.txt",
	"res://assets/_source/heroes/gear_deep.txt",
	"res://assets/_source/heroes/gear_amber.txt",
	"res://assets/_source/heroes/gear_tombs.txt",
	"res://assets/_source/heroes/gear_forge.txt",
	"res://assets/_source/heroes/gear_hide.txt",
	"res://assets/_source/heroes/gear_skerry.txt",
	"res://assets/_source/heroes/gear_deeps.txt",
	"res://assets/_source/heroes/gear_maw.txt",
	"res://assets/_source/heroes/gear_undermaw.txt",
	"res://assets/_source/heroes/gear_kiln.txt",
	"res://assets/_source/heroes/gear_marches.txt",
	"res://assets/_source/heroes/gear_rime.txt",
	"res://assets/_source/heroes/gear_winter.txt",
	"res://assets/_source/heroes/gear_tide.txt",
	"res://assets/_source/heroes/gear_underneath.txt",
	"res://assets/_source/heroes/gear_dusk.txt",
	"res://assets/_source/heroes/gear_lantern.txt",
	"res://assets/_source/heroes/gear_oldwar.txt",
	"res://assets/_source/heroes/gear_brass.txt",
	"res://assets/_source/heroes/gear_works.txt",
	"res://assets/_source/heroes/gear_giant.txt",
	"res://assets/_source/heroes/gear_bone.txt",
	"res://assets/_source/heroes/gear_dark.txt",
	"res://assets/_source/heroes/gear_gyre.txt",
	"res://assets/_source/heroes/gear_sky.txt",
]
## Which way the character looks: at the camera (walking down), away from it
## (walking up) or right (mirrored for left).
const FRONT: int = 0
const BACK: int = 1
const SIDE: int = 2
const VIEW_NAMES: Array[String] = ["front", "back", "side"]
## Slots a look can fill in, i.e. the first part of a piece's name.
const GEAR_SLOTS: Array[String] = [
	"cloak", "torso", "prop", "shoulders", "mantle", "circlet", "head_gear"
]

## "piece view" -> {at: Vector2i, rows: PackedStringArray, tint, alpha: String}
static var _pieces: Dictionary[String, Dictionary] = {}
static var _images: Dictionary[String, Image] = {}


static func has(piece: String, view: int) -> bool:
	return _all().has(_key(piece, view))


## Top-left corner of the piece on the frame.
static func position_of(piece: String, view: int) -> Vector2i:
	return _all()[_key(piece, view)].at


## What colors a tinted piece takes: "SKIN", "HAIR" or "" (its own colors).
static func tint_of(piece: String, view: int) -> String:
	return _all()[_key(piece, view)].tint


## The piece as an image; `ramp` colors the tones 1-3 of a tinted piece.
static func image_of(piece: String, view: int, ramp: String = "") -> Image:
	var key: String = _key(piece, view) + "|" + ramp
	if not _images.has(key):
		var entry: Dictionary = _all()[_key(piece, view)]
		_images[key] = _paint(entry.rows, ramp if entry.tint != "" else "", float(entry.alpha))
	return _images[key]


## Every piece, for tests: "piece view" keys.
static func keys() -> Array[String]:
	return _all().keys()


## Color of tone 1 (dark), 2 or 3 (light) of a palette ramp of any length.
static func tone(ramp: String, level: int) -> Color:
	var steps: String = ""
	for letter: String in ramp:
		if not steps.ends_with(letter):
			steps += letter
	var index: int = clampi(steps.length() - 4 + level, 0, steps.length() - 1)
	return PuppetRenderer.palette_color(steps[index])


## Reads more pieces (the art builder adds the enemies').
static func add_file(path: String) -> void:
	_all()
	_parse(FileAccess.get_file_as_string(path))


static func _key(piece: String, view: int) -> String:
	return piece + " " + VIEW_NAMES[view]


static func _paint(rows: PackedStringArray, ramp: String, alpha: float) -> Image:
	var image: Image = Image.create_empty(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y: int in rows.size():
		for x: int in rows[y].length():
			var letter: String = rows[y][x]
			if letter == ".":
				continue
			var color: Color
			if ramp != "":
				color = tone(ramp, int(letter))
			else:
				color = PuppetRenderer.palette_color(letter)
			image.set_pixel(x, y, Color(color, alpha))
	return image


static func _all() -> Dictionary[String, Dictionary]:
	if _pieces.is_empty():
		for path: String in FILES:
			_parse(FileAccess.get_file_as_string(path))
	return _pieces


static func _parse(text: String) -> void:
	var rows: PackedStringArray = []
	var header: PackedStringArray = []
	for line: String in (text + "\n\n").split("\n"):
		line = line.strip_edges()
		if line.begins_with("@"):
			header = line.split(" ", false)
			rows = []
		elif line == "" and not header.is_empty():
			_add(header, rows)
			header = []
		elif not header.is_empty():
			rows.append(line)


static func _add(header: PackedStringArray, rows: PackedStringArray) -> void:
	var views: Array[String] = [header[2]]
	if header[2] == "all":
		views = VIEW_NAMES
	if header[3].begins_with("from="):
		for view: String in views:
			_copy(header, view)
		return
	var width: int = 0
	for row: String in rows:
		width = maxi(width, row.length())
	for i: int in rows.size():
		rows[i] = rows[i].rpad(width, ".")
	var entry: Dictionary = {
		"at": Vector2i(int(header[3]), int(header[4])), "rows": rows, "tint": "", "alpha": "1"
	}
	for option: String in header.slice(5):
		entry[option.get_slice("=", 0)] = option.get_slice("=", 1)
	for view: String in views:
		_pieces[header[1] + " " + view] = entry


## "from=<piece>[:<view>] [swap=ab,cd]": an earlier piece with letters swapped.
## Views the source doesn't have are skipped.
static func _copy(header: PackedStringArray, view: String) -> void:
	var from: PackedStringArray = header[3].trim_prefix("from=").split(":")
	var source: String = from[0] + " " + (from[1] if from.size() > 1 else view)
	if not _pieces.has(source):
		if header[2] != "all":
			push_error("HeroPieces: %s copies the unknown piece %s" % [header[1], source])
		return
	var swap: Dictionary[String, String] = {}
	if header.size() > 4:
		for pair: String in header[4].trim_prefix("swap=").split(","):
			swap[pair[0]] = pair[1]
	var entry: Dictionary = _pieces[source].duplicate()
	var rows: PackedStringArray = []
	for row: String in entry.rows:
		var swapped: String = ""
		for letter: String in row:
			swapped += swap.get(letter, letter)
		rows.append(swapped)
	entry.rows = rows
	_pieces[header[1] + " " + view] = entry
