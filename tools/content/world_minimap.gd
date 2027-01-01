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
	&"midwater_isle": Color("6a9c4c"),
	&"driftholm": Color("7ba353"),
	&"kelpmoor": Color("8a6b86"),
	&"bellcliff": Color("8fb36a"),
	&"stormshoal": Color("6c7688"),
	&"fernreach": Color("3a7f3e"),
	&"blossomdeep": Color("b58a9c"),
	&"drumhollow": Color("4f5c3e"),
	&"thunderroot": Color("4f7186"),
	&"applemere": Color("b0823c"),
	&"bannerfield": Color("cbb06a"),
	&"crowgate": Color("5e5260"),
	&"broken_crown": Color("a84a3c"),
	&"pinefall": Color("cfdcec"),
	&"glasswater": Color("8fc0da"),
	&"white_stair": Color("b4b8ca"),
	&"stormcrown": Color("6f7cac"),
	&"coral_steps": Color("e2ab92"),
	&"pearlfields": Color("bcbcda"),
	&"wreckwall": Color("756d58"),
	&"long_trench": Color("2b3b74"),
	&"lanternless_shore": Color("3a3a50"),
	&"mothwood": Color("74808a"),
	&"shatterfields": Color("a49cc2"),
	&"the_quiet": Color("646266"),
	&"cogwater": Color("5e9a80"),
	&"smokeflats": Color("4e4846"),
	&"idle_works": Color("96582c"),
	&"boilerheart": Color("a0402c"),
	&"ribgate": Color("8a9058"),
	&"marrowmoor": Color("9a5a6a"),
	&"skullcap": Color("c4bca8"),
	&"heartpit": Color("7a2430"),
	&"kite_isles": Color("7aa85a"),
	&"cloud_gardens": Color("c8d8c8"),
	&"tempest_stair": Color("5a6470"),
	&"zenith": Color("d8b850"),
	&"open_blue": Color("a0c0d8"),
}
## Pools per atlas row (bog, lava); other water is WATER, the sea darkens
## away from the shore.
const POOLS: Dictionary[int, Color] = {37: Color("24585a"), 39: Color("c0453b")}
const WATER: Color = Color("3a74c0")
const DEEP: Color = Color("1f3f80")
const SHORE: Color = Color("d8b67c")
## A land in the sky (layout SEA_ROW = the sky row) shows open air instead of sea.
const SKY_ROW: int = 277
const SKY: Color = Color("96c4ec")
const SKY_DEEP: Color = Color("6a9ad0")
const SKY_SHORE: Color = Color("e2eefa")
## Cells from the shore to the deepest blue.
const SHELF: int = 5
## The sea chart: map cells per pixel, its paper and ink.
const CHART_CELL: int = 4
const CHART_PAPER: Color = Color("e8c98c")
const CHART_INK: Color = Color("4a3228")
const PIER: Color = Color("6b4a35")

var _town: Rect2i
var _walled: bool
var _houses: Dictionary = {}
var _sky: bool = false


## `b` is the world builder: its world, zones and cell sets (rock, water,
## path, cobbles, field, trees).
func save(b: Object, path: String) -> Error:
	var layout: Object = b.get(&"_layout")
	_town = layout.TOWN.RECT
	_walled = layout.TOWN.WALLED
	_sky = layout.get(&"SEA_ROW") == SKY_ROW
	for house: Array in layout.HOUSES:
		for cell: Vector2i in Scenery.footprint(house[1], house[0]):
			_houses[cell] = true
	var world: Rect2i = b.get(&"world")
	var image: Image = Image.create_empty(world.size.x, world.size.y, false, Image.FORMAT_RGBA8)
	for y: int in range(world.position.y, world.end.y):
		for x: int in range(world.position.x, world.end.x):
			var cell: Vector2i = Vector2i(x, y)
			image.set_pixelv(cell - world.position, _color(b, cell))
	var err: Error = image.save_png(path)
	return _save_chart(b, image) if err == OK else err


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
			[_coast(b, cell), SKY_SHORE if _sky else SHORE],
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
				return (SKY if _sky else WATER).lerp(
					SKY_DEEP if _sky else DEEP, float(reach - 1) / SHELF
				)
	return SKY_DEEP if _sky else DEEP


## The land as the sea chart shows it (SeaChartScreen): CHART_CELL cells per pixel, clear
## where most of them are sea, in fewer and warmer colors, with an inked shore.
func _save_chart(b: Object, map: Image) -> Error:
	var sea: Dictionary = b.get(&"sea")
	var origin: Vector2i = (b.get(&"world") as Rect2i).position
	# A layout may draw itself smaller (CHART_CELL of its own): the chart is filling up.
	var own: Variant = b.get(&"_layout").get(&"CHART_CELL")
	var step: int = own if own != null else CHART_CELL
	var size: Vector2i = map.get_size() / step + Vector2i(2, 2)
	var chart: Image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y: int in range(1, size.y - 1):
		for x: int in range(1, size.x - 1):
			var mix: Color = Color(0, 0, 0, 0)
			var dry: int = 0
			for i: int in step * step:
				var part: Vector2i = Vector2i(i % step, i / step)
				var at: Vector2i = Vector2i(x - 1, y - 1) * step + part
				if not sea.has(origin + at):
					dry += 1
					mix += map.get_pixelv(at)
			if dry * 2 >= step * step:
				var tone: Color = (mix / dry).lerp(CHART_PAPER, 0.35)
				chart.set_pixel(x, y, Color(tone, 1.0))
	var dry_land: Image = chart.duplicate()
	for y: int in range(1, size.y - 1):
		for x: int in range(1, size.x - 1):
			if dry_land.get_pixel(x, y).a <= 0.0:
				continue
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var shore: Vector2i = Vector2i(x, y) + d
				if dry_land.get_pixelv(shore).a <= 0.0:
					chart.set_pixelv(shore, CHART_INK)
	var path: String = Lands.CHART_PICTURE % b.get(&"land")
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	return chart.save_png(path)
