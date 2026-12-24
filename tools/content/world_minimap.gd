extends RefCounted
## Draws a land's map picture for land_builder.gd: one pixel per map
## cell over the whole world rect, saved where Lands.picture says (the
## M screen, WorldMapScreen, shows it). Generated: never hand-edit the PNG.

const Scenery = preload("res://tools/content/scenery_sheet.gd")
const PATH_COLOR: Color = Color("a37b58")
const TOWN: Color = Color("8a87a0")
const TOWN_WALL: Color = Color("45435a")
const FIELD: Color = Color("c9a57a")
## Ground per region id, mixed by each cell's shares.
const GROUND: Dictionary[StringName, Color] = {
	&"hearthmeadow": Color("4f8f43"),
	&"whisperwood": Color("2f6240"),
	&"mirefen": Color("5a6e3e"),
	&"ashen_ridge": Color("6b6680"),
	&"saltwind_coast": Color("cfb27a"),
	&"palmshade": Color("7f9a4c"),
	&"gildsand": Color("dcb062"),
	&"redstep_mesa": Color("b06a48"),
}
## Pools per atlas row (bog, lava); other water is WATER, the sea darkens
## away from the shore.
const POOLS: Dictionary[int, Color] = {37: Color("24585a"), 39: Color("c0453b")}
const WATER: Color = Color("3a74c0")
const DEEP: Color = Color("1f3f80")
const SHORE: Color = Color("d8b67c")
## Cells from the shore to the deepest blue.
const SHELF: int = 5
const PIER: Color = Color("6b4a35")

var _town: Rect2i
var _walled: bool
var _houses: Dictionary = {}


## `b` is the world builder: its world, zones and cell sets (rock, water,
## path, cobbles, field, trees).
func save(b: Object, path: String) -> Error:
	var layout: Object = b.get(&"_layout")
	_town = layout.TOWN.RECT
	_walled = layout.TOWN.WALLED
	for house: Array in layout.HOUSES:
		for cell: Vector2i in Scenery.footprint(house[1], house[0]):
			_houses[cell] = true
	var world: Rect2i = b.get(&"world")
	var image: Image = Image.create_empty(world.size.x, world.size.y, false, Image.FORMAT_RGBA8)
	for y: int in range(world.position.y, world.end.y):
		for x: int in range(world.position.x, world.end.x):
			var cell: Vector2i = Vector2i(x, y)
			image.set_pixelv(cell - world.position, _color(b, cell))
	return image.save_png(path)


func _color(b: Object, cell: Vector2i) -> Color:
	if _walled and _town.has_point(cell):
		return TOWN if _town.grow(-1).has_point(cell) else TOWN_WALL
	var built: Array[Array] = [[_houses, TOWN_WALL], [b.get(&"pier"), PIER]]
	var rock: Dictionary = b.get(&"rock")
	var trees: Dictionary = b.get(&"trees")
	if _first(built, cell).a > 0.0:
		return _first(built, cell)
	if rock.has(cell):
		if not rock.has(cell + Vector2i.DOWN):
			return _ground(b, cell).darkened(0.72)
		return _ground(b, cell).darkened(0.6 if trees.has(cell) else 0.42)
	if (b.get(&"water") as Dictionary).has(cell):
		return _water_color(b, cell)
	var found: Color = _first(
		[
			[b.get(&"path"), PATH_COLOR],
			[b.get(&"cobbles"), PATH_COLOR],
			[b.get(&"field"), FIELD],
			[trees, _ground(b, cell).darkened(0.35)],
			[_coast(b, cell), SHORE],
		],
		cell
	)
	return found if found.a > 0.0 else _ground(b, cell)


## The color of the first [cells, color] that has `cell`; clear if none.
func _first(entries: Array[Array], cell: Vector2i) -> Color:
	for entry: Array in entries:
		if (entry[0] as Dictionary).has(cell):
			return entry[1]
	return Color.TRANSPARENT


## {cell: true} if `cell` touches the sea, else {}.
func _coast(b: Object, cell: Vector2i) -> Dictionary:
	for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if (b.get(&"sea") as Dictionary).has(cell + d):
			return {cell: true}
	return {}


func _water_color(b: Object, cell: Vector2i) -> Color:
	if (b.get(&"sea") as Dictionary).has(cell):
		return _sea_color(b, cell)
	return POOLS.get((b.get(&"pools") as Dictionary).get(cell, -1), WATER)


## The regions' ground colors mixed by their shares of `cell`.
func _ground(b: Object, cell: Vector2i) -> Color:
	var shares: PackedFloat32Array = b.call(&"weights_at", cell)
	var ground: Color = Color(0, 0, 0)
	for i: int in shares.size():
		ground += GROUND[b.get(&"zones")[i].id] * shares[i]
	ground.a = 1.0
	return ground


func _sea_color(b: Object, cell: Vector2i) -> Color:
	var sea: Dictionary = b.get(&"sea")
	var world: Rect2i = b.get(&"world")
	for reach: int in range(1, SHELF + 1):
		for angle: int in 8:
			var at: Vector2i = (
				cell + Vector2i((Vector2.from_angle(angle * TAU / 8.0) * reach).round())
			)
			if world.has_point(at) and not sea.has(at):
				return WATER.lerp(DEEP, float(reach - 1) / SHELF)
	return DEEP
