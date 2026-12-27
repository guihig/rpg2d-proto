extends RefCounted
## The Rimelands' part of the scenery sheet (see art_scenery.gd for the style): pines
## under snow, trees of ice, spires of the summit, log and turf houses, a bathhouse on a
## hot spring, a ship the lake kept, the first arch of the White Stair and the door that
## somebody left open. Slots are in scenery_sheet.gd.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const TILE: int = 16
const TREE: Vector2i = Vector2i(48, 64)
const PROP: Vector2i = Vector2i(32, 32)
const HOUSE: Vector2i = Vector2i(80, 80)
const BIG: Vector2i = Vector2i(144, 112)
const GLOW: Color = Color("ffcf6a")
const NIGHT: Color = Color("161232")
const AURORA: Array[Color] = [
	Color("3ec98a"), Color("5fe0c0"), Color("7fd8f0"), Color("9a8cf0"), Color("c884f0")
]
const STEEL: Array[Color] = [Color("4c5068"), Color("8a90a4"), Color("d4dae2")]
const GOLD: Array[Color] = [Color("8c5518"), Color("d9952b"), Color("ffd860")]

var _art: Object
var _props: Object
## art_scenery_amber.gd, for its ship and stall.
var _amber: Object


func _init(art: Object, props: Object, amber: Object) -> void:
	_art = art
	_props = props
	_amber = amber


func paint(sheet: Image) -> void:
	for i: int in 2:
		var letter: String = ["a", "b"][i]
		_put(sheet, "snowpine_" + letter, _pine(i))
		_put(sheet, "barepine_" + letter, _bare_pine(i))
		_put(sheet, "icetree_" + letter, _ice_tree(i))
		_put(sheet, "stairpine_" + letter, _wind_pine(i))
		_put(sheet, "stormspire_" + letter, _spire(i))
		_put(sheet, "snowdrift_" + letter, _drift(i))
		_put(sheet, "iceshard_" + letter, _shards(i))
		_put(sheet, "stormglass_" + letter, _storm_glass(i))
		_put(sheet, "prayercairn_" + letter, _cairn(i))
		_put(sheet, "frozenpilgrim_" + letter, _pilgrim(i))
	_put(sheet, "rimerock_a", _capped([[16, 22.5, 11, 7.5]], "rimerock"))
	_put(sheet, "rimerock_b", _capped([[20, 23, 8, 6.5], [10, 25.5, 6, 4]], "rimerock"))
	_put(sheet, "logpile_a", _log_pile())
	_put(sheet, "sled_a", _sled())
	_put(sheet, "snowman_a", _snowman())
	_put(sheet, "fishrack_a", _fish_rack())
	_plants(sheet)
	_put(sheet, "house_log", _house_log())
	_put(sheet, "house_sod", _house_turf())
	_put(sheet, "stall_fur", _amber.call(&"_stall", Color("4a78a8"), Color("eef4fa")))
	_put(sheet, "prayerpole", _prayer_pole())
	_put(sheet, "lamppole", _lamp_pole())
	_put(sheet, "icehut", _ice_hut())
	_put(sheet, "bathhouse", _bathhouse())
	_put(sheet, "ship_kettle", _amber.call(&"ship", Color("5f86b4"), Color("41628e"), &"kettle"))
	_put(sheet, "frozen_ship", _frozen_ship())
	_put(sheet, "stair_gate", _stair_gate())
	_put(sheet, "ice_light", _ice_light())
	_put(sheet, "winter_door", _winter_door())
	_put(sheet, "diving_hut", _diving_hut())


# --- Shorthands ----------------------------------------------------------------------


func _put(sheet: Image, name: String, image: Image) -> void:
	var at: Vector2i = Sheet.slot(StringName(name)) * TILE
	sheet.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), at)


func _canvas(size: Vector2i) -> Image:
	return Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)


func _color(ramp: String, step: int) -> Color:
	return _art.call(&"color", ramp, step)


func _dot(image: Image, x: int, y: int, value: Color) -> void:
	_art.call(&"dot", image, x, y, value)


func _filled(image: Image, x: int, y: int) -> bool:
	return _art.call(&"filled", image, x, y)


func _outline(image: Image, value: Color) -> void:
	_art.call(&"outline", image, value)


func _branch(image: Image, a: Vector2, b: Vector2, wide: float, thin: float, ramp: String) -> void:
	_art.call(&"branch", image, a, b, wide, thin, ramp)


func _block(image: Image, rect: Rect2i, value: Color) -> void:
	_props.call(&"_block", image, rect, value)


func _over(image: Image, top: Image) -> void:
	image.blend_rect(top, Rect2i(Vector2i.ZERO, top.get_size()), Vector2i.ZERO)


## Snow lying on whatever is drawn: the top `deep` pixels of every column, uneven.
func _snow_on(image: Image, deep: int, columns: Vector2i) -> void:
	for x: int in range(columns.x, columns.y):
		for y: int in image.get_height():
			if not _filled(image, x, y):
				continue
			var thick: int = deep + int(1.6 * sin(x * 0.7) + 1.2 * sin(x * 0.31 + 2.0))
			for i: int in maxi(1, thick):
				_dot(
					image,
					x,
					y + i,
					_color("snow", 5 if i < thick / 2 else (4 if i < thick - 1 else 2))
				)
			break


## An ellipse of snow, lit from the top left.
func _mound(image: Image, at: Vector2, r: Vector2, ramp: String = "snow") -> void:
	for y: int in range(floori(at.y - r.y), ceili(at.y + r.y) + 1):
		for x: int in range(floori(at.x - r.x), ceili(at.x + r.x) + 1):
			var u: Vector2 = (Vector2(x, y) - at) / r
			if u.length() > 1.0:
				continue
			var light: float = -0.45 * u.x - 0.75 * u.y
			_dot(
				image,
				x,
				y,
				_color(
					ramp,
					5 if light > 0.35 else (4 if light > -0.15 else (3 if light > -0.5 else 2))
				)
			)


## A splinter of ice from `foot` to `tip`, `wide` at the bottom.
func _shard(image: Image, foot: Vector2, tip: Vector2, wide: float, ramp: String = "ice") -> void:
	for y: int in range(floori(tip.y), ceili(foot.y) + 1):
		var t: float = clampf((y - tip.y) / maxf(1.0, foot.y - tip.y), 0.0, 1.0)
		var middle: float = lerpf(tip.x, foot.x, t)
		var half: float = lerpf(0.4, wide, pow(t, 0.8))
		for x: int in range(ceili(middle - half), floori(middle + half) + 1):
			var u: float = (x - middle) / maxf(half, 0.5)
			_dot(
				image,
				x,
				y,
				_color(
					ramp, 5 if absf(u + 0.35) < 0.16 else (4 if u < 0.0 else (3 if u < 0.45 else 2))
				)
			)


# --- Trees (48×64, the foot at y 61) -------------------------------------------------------


## One skirt of boughs: a ragged triangle with snow lying on its shoulders.
func _skirt(image: Image, at: Vector2, half: float, tall: float, lean: float, snow: float) -> void:
	for y: int in range(floori(at.y - tall), ceili(at.y) + 1):
		var t: float = clampf((y - at.y + tall) / tall, 0.0, 1.0)
		var middle: float = at.x - lean * (1.0 - t)
		var wide: float = half * pow(t, 0.85) + 0.8
		for x: int in range(ceili(middle - wide), floori(middle + wide) + 1):
			var u: float = (x - middle) / wide
			if t > 0.86 and posmod(x * 3 + int(at.y), 5) < 2:
				continue
			var step: int = 4 if u < -0.35 else (3 if u < 0.25 else 2)
			if t > 0.74:
				step -= 1
			if posmod(x + y * 2, 5) == 0:
				step -= 1
			_dot(image, x, y, _color("pineneedle", maxi(1, step)))
			var lies: float = snow * (0.52 + 0.1 * sin(x * 1.3 + at.y))
			if t < lies or (absf(u) > 0.62 and t < 0.8 * snow and u < 0.0):
				_dot(image, x, y, _color("snow", 5 if u < 0.15 else (4 if u < 0.6 else 2)))


func _pine(variant: int) -> Image:
	var trunk: Image = _canvas(TREE)
	_branch(trunk, Vector2(24, 61), Vector2(24, 46), 3.4, 2.8, "bark")
	var crown: Image = _canvas(TREE)
	var skirts: Array = [
		[[54, 18.0, 20.0], [41, 15.0, 18.0], [29, 11.0, 16.0], [18, 7.0, 14.0]],
		[[55, 15.0, 17.0], [45, 14.0, 16.0], [34, 11.5, 15.0], [24, 8.0, 14.0], [14, 5.0, 11.0]],
	][variant]
	for entry: Array in skirts:
		_skirt(crown, Vector2(24, entry[0]), entry[1], entry[2], 0.0, 1.0)
	return _art.call(&"_assemble", trunk, crown, "bark", "pineneedle")


## A pine the frost got to: a trunk, a few arms, a little snow on each.
func _bare_pine(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	_branch(image, Vector2(24, 61), Vector2(24 + variant * 2, 8), 3.4, 0.8, "bark")
	for i: int in 6:
		var y: float = 18.0 + i * 6.0
		var side: float = 1.0 if (i + variant) % 2 == 0 else -1.0
		var reach: float = 7.0 + i * 1.7
		var from: Vector2 = Vector2(24, y)
		var to: Vector2 = from + Vector2(side * reach, 3.0 + i * 0.4)
		_branch(image, from, to, 1.4, 0.7, "bark")
		if i % 2 == 1:
			_skirt(image, to + Vector2(0, 4), 5.0, 6.0, 0.0, 1.2)
	_outline(image, _color("bark", 0))
	for i: int in 6:
		var side: int = 1 if (i + variant) % 2 == 0 else -1
		for n: int in range(2, 6 + i):
			_dot(
				image,
				24 + side * n,
				17 + i * 6 + n * 3 / (8 + i),
				_color("snow", 5 if n % 3 > 0 else 4)
			)
	_mound(image, Vector2(24, 61), Vector2(9, 3))
	return image


## What grows on the lake when nothing can: a fountain that froze on the way up.
func _ice_tree(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var all: Array = [
		[
			[24, 6, 6.0],
			[14, 20, 4.5],
			[34, 16, 4.5],
			[8, 36, 3.6],
			[40, 34, 3.6],
			[19, 32, 3.4],
			[30, 38, 3.4]
		],
		[[21, 12, 6.0], [31, 8, 5.4], [12, 26, 4.2], [39, 28, 4.0], [25, 36, 3.4], [16, 42, 3.0]],
	][variant]
	for entry: Array in all:
		var foot: Vector2 = Vector2(lerpf(24.0, entry[0], 0.45), 59)
		_shard(image, foot, Vector2(entry[0], entry[1]), entry[2])
	_outline(image, _color("ice", 0))
	_mound(image, Vector2(24, 60), Vector2(13, 3.4))
	return image


## Pines of the Stair: all their boughs on the side the wind doesn't want.
func _wind_pine(variant: int) -> Image:
	var trunk: Image = _canvas(TREE)
	var top: Vector2 = Vector2(33 - variant * 3, 12 + variant * 4)
	_branch(trunk, Vector2(19, 61), Vector2(22, 38), 3.6, 2.6, "bark")
	_branch(trunk, Vector2(22, 38), top, 2.6, 0.8, "bark")
	_branch(trunk, Vector2(12, 61), Vector2(19, 56), 1.0, 2.0, "bark")
	var crown: Image = _canvas(TREE)
	for entry: Array in [[31, 47, 13.0], [34, 37, 12.0], [36, 27, 9.0], [36, 18, 6.0]]:
		_skirt(
			crown, Vector2(entry[0] - variant * 3, entry[1] + variant * 2), entry[2], 11.0, 5.0, 1.1
		)
	return _art.call(&"_assemble", trunk, crown, "bark", "pineneedle")


## Black rock the wind has sharpened, with the lights caught in its cracks.
func _spire(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var tall: Array = [[25, 5, 9.0], [12, 26, 6.0], [38, 32, 5.5]]
	var all: Array = tall if variant == 0 else [[19, 12, 8.0], [32, 20, 7.5]]
	for entry: Array in all:
		_shard(
			image,
			Vector2(entry[0] * 0.8 + 4.8, 60),
			Vector2(entry[0], entry[1]),
			entry[2],
			"stormrock"
		)
	_outline(image, _color("stormrock", 0))
	for i: int in 20:
		var x: int = all[0][0] + int(2.0 * sin(i * 0.9)) - 1
		var y: int = 24 + i * 3 / 2
		if _filled(image, x, y):
			_dot(image, x, y, AURORA[(i / 4 + variant * 2) % AURORA.size()])
			if i % 4 == 0:
				_dot(image, x + 1, y, AURORA[(i / 4 + variant * 2) % AURORA.size()])
	_mound(image, Vector2(24, 60.5), Vector2(15, 3.2))
	return image


# --- Props (32×32) ------------------------------------------------------------------------


func _drift(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var all: Array = [
		[[16, 25, 13, 5], [12, 21, 8, 5], [21, 22, 7, 4]], [[17, 25, 11, 5], [19, 20, 7, 5]]
	][variant]
	for entry: Array in all:
		_mound(image, Vector2(entry[0], entry[1]), Vector2(entry[2], entry[3]))
	_outline(image, _color("snow", 0))
	return image


func _shards(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var all: Array = [
		[[14, 3, 5.0], [23, 11, 4.0], [7, 15, 3.2]], [[20, 6, 5.0], [10, 12, 4.2], [27, 18, 2.6]]
	][variant]
	for entry: Array in all:
		_shard(
			image, Vector2(lerpf(16.0, entry[0], 0.8), 28), Vector2(entry[0], entry[1]), entry[2]
		)
	_outline(image, _color("ice", 0))
	_mound(image, Vector2(16, 28), Vector2(11, 2.4))
	return image


func _capped(rocks: Array, ramp: String) -> Image:
	var image: Image = _props.call(&"_boulders", rocks, ramp, false)
	_snow_on(image, 5, Vector2i(3, 29))
	_outline(image, _color(ramp, 0))
	return image


## Glass where lightning struck snow. The lights are still inside.
func _storm_glass(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	for i: int in 5:
		var angle: float = -PI * (0.18 + 0.16 * i) + variant * 0.12
		var reach: float = [13.0, 18.0, 23.0, 17.0, 12.0][i]
		var tip: Vector2 = Vector2(16, 27) + Vector2.from_angle(angle) * reach
		var tone: Color = AURORA[(i + variant) % AURORA.size()]
		for n: int in 24:
			var at: Vector2 = Vector2(16, 27).lerp(tip, n / 23.0)
			var half: int = 2 if n < 12 else (1 if n < 19 else 0)
			for x: int in range(-half, half + 1):
				_dot(
					image,
					int(at.x) + x,
					int(at.y),
					(
						tone.lightened(0.55)
						if x == -half
						else (tone if x < half else tone.darkened(0.35))
					)
				)
	_outline(image, _color("stormrock", 0))
	_mound(image, Vector2(16, 28), Vector2(10, 2.4))
	return image


## One stone for every pilgrim who turned back, and a bell for the last of them.
func _cairn(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var y: float = 27.0
	for i: int in 5 - variant:
		var r: Vector2 = Vector2(10.0 - i * 1.7, 3.6 - i * 0.35)
		_mound(image, Vector2(16 + [0, 1, -1, 1, 0][i], y), r, "rimerock")
		y -= r.y * 1.5
	_outline(image, _color("rimerock", 0))
	_mound(image, Vector2(16, y + 2), Vector2(4, 1.8))
	for i: int in 7:  # a strip of red cloth
		_block(
			image,
			Rect2i(8 + i * 2, 17 + posmod(i, 3) - variant, 2, 2),
			_color("banner", 3 if i % 2 == 0 else 4)
		)
	return image


## Someone who sat down for a moment.
func _pilgrim(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	_shard(image, Vector2(16, 29), Vector2(16 + variant * 2, 5), 11.0)
	for y: int in range(14, 28):
		var half: float = 3.0 + (y - 14) * 0.36
		for x: int in range(ceili(16 - half), floori(16 + half) + 1):
			_dot(image, x, y, _color("banner", 2 if x < 16 else 1).lerp(_color("ice", 3), 0.35))
	_mound(image, Vector2(16 + variant, 12), Vector2(3.4, 3.4), "stairsnow")
	for x: int in [15, 17]:
		_dot(image, x + variant, 12, _color("ice", 0))
	_outline(image, _color("ice", 0))
	for i: int in 9:
		_dot(image, 9 + i / 3, 26 - i * 2, _color("ice", 5))
	_mound(image, Vector2(16, 29), Vector2(12, 2.2))
	return image


func _log_pile() -> Image:
	var image: Image = _canvas(PROP)
	for entry: Array in [[8, 25], [16, 25], [24, 25], [12, 18], [20, 18], [16, 11]]:
		for y: int in range(-4, 5):
			for x: int in range(-4, 5):
				var d: float = Vector2(x, y).length()
				if d < 4.4:
					var step: int = 2 if d > 3.2 else (5 if int(d * 1.4) % 2 == 0 else 4)
					_dot(image, entry[0] + x, entry[1] + y, _color("bark", step))
	_snow_on(image, 3, Vector2i(3, 29))
	_outline(image, _color("bark", 0))
	return image


func _sled() -> Image:
	var image: Image = _canvas(PROP)
	_branch(image, Vector2(3, 28), Vector2(27, 28), 0.8, 0.8, "bark")
	_branch(image, Vector2(27, 28), Vector2(30, 22), 0.8, 0.6, "bark")
	for x: int in [7, 15, 23]:
		_block(image, Rect2i(x, 23, 2, 5), _color("bark", 3))
	_block(image, Rect2i(3, 21, 25, 3), _color("bark", 4))
	_block(image, Rect2i(3, 23, 25, 1), _color("bark", 2))
	for sack: Array in [[9, 16, 6, 5, "banner"], [19, 15, 6, 6, "slate"], [14, 9, 5, 4, "banner"]]:
		_mound(image, Vector2(sack[0], sack[1]), Vector2(sack[2], sack[3]), sack[4])
	_outline(image, _color("bark", 0))
	return image


func _snowman() -> Image:
	var image: Image = _canvas(PROP)
	_mound(image, Vector2(16, 24), Vector2(8, 6))
	_mound(image, Vector2(16, 14), Vector2(5.6, 5))
	_branch(image, Vector2(9, 21), Vector2(3, 15), 0.7, 0.5, "bark")
	_branch(image, Vector2(23, 21), Vector2(29, 16), 0.7, 0.5, "bark")
	_block(image, Rect2i(10, 18, 13, 2), _color("banner", 3))
	_block(image, Rect2i(20, 19, 2, 5), _color("banner", 4))
	_block(image, Rect2i(11, 8, 11, 2), _color("bark", 2))
	_block(image, Rect2i(13, 2, 7, 6), _color("bark", 3))
	_outline(image, _color("snow", 0))
	for x: int in [14, 18]:
		_block(image, Rect2i(x, 13, 1, 2), NIGHT)
	_block(image, Rect2i(16, 15, 3, 1), Color("e88a3a"))
	for y: int in [22, 25]:
		_dot(image, 16, y, NIGHT)
	return image


## Yesterday's catch. It will still be good next year.
func _fish_rack() -> Image:
	var image: Image = _canvas(PROP)
	for x: int in [4, 27]:
		_branch(image, Vector2(x, 29), Vector2(x, 6), 1.1, 0.9, "bark")
	_branch(image, Vector2(2, 9), Vector2(30, 8), 0.9, 0.9, "bark")
	for i: int in 5:
		var x: int = 7 + i * 4
		for y: int in range(11, 21 - i % 2):
			_dot(image, x, y, _color(["lakeice", "banner"][i % 2], 4))
			_dot(image, x + 1, y, _color(["lakeice", "banner"][i % 2], 2))
		_block(image, Rect2i(x - 1, 21 - i % 2, 4, 1), _color(["lakeice", "banner"][i % 2], 3))
	_outline(image, _color("bark", 0))
	_block(image, Rect2i(3, 6, 26, 1), _color("snow", 5))
	return image


# --- Ground plants (16×16) ------------------------------------------------------------------


func _plants(sheet: Image) -> void:
	_put(sheet, "tussock_a", _blades([[4, 5, -1], [6, 7, 0], [9, 5, 1]], "stubble", 13))
	_put(sheet, "tussock_b", _blades([[7, 6, 0], [10, 4, 1], [12, 5, 1]], "pineneedle", 12))
	_put(sheet, "pinetwig_a", _cones([Vector2i(5, 9), Vector2i(10, 6)]))
	_put(sheet, "pinetwig_b", _cones([Vector2i(8, 10)]))
	_put(sheet, "crack_a", _crack([[2, 4], [6, 6], [8, 10], [13, 12]], [[8, 10], [11, 5]]))
	_put(sheet, "crack_b", _crack([[3, 12], [6, 8], [12, 6]], [[6, 8], [4, 4]]))
	_put(sheet, "frostflower_a", _flowers([Vector2i(5, 6), Vector2i(11, 9)], "ice"))
	_put(sheet, "frostflower_b", _flowers([Vector2i(8, 7)], "ice"))
	_put(sheet, "tracks_a", _tracks(3, 2, 1))
	_put(sheet, "tracks_b", _tracks(12, 3, -1))
	_put(sheet, "ribbon_a", _ribbon(Vector2i(3, 9), 1))
	_put(sheet, "ribbon_b", _ribbon(Vector2i(12, 7), -1))
	_put(sheet, "glimmer_a", _glimmer([[4, 5, 0], [10, 8, 2], [7, 12, 4]]))
	_put(sheet, "glimmer_b", _glimmer([[8, 6, 1], [12, 11, 3]]))
	_put(sheet, "floe_a", _floe(Vector2(8, 8), Vector2(6, 4)))
	_put(sheet, "floe_b", _floe(Vector2(7, 9), Vector2(4, 3)))


func _blades(blades: Array, ramp: String, foot: int) -> Image:
	return _props.call(&"_blades", blades, ramp, foot)


func _tile() -> Image:
	return _canvas(Vector2i(TILE, TILE))


func _cones(spots: Array[Vector2i]) -> Image:
	var image: Image = _tile()
	for at: Vector2i in spots:
		_block(image, Rect2i(at.x, at.y, 3, 3), _color("bark", 3))
		_dot(image, at.x, at.y, _color("bark", 5))
		_dot(image, at.x + 1, at.y + 3, _color("bark", 1))
		_dot(image, at.x + 2, at.y + 2, _color("bark", 1))
		_block(image, Rect2i(at.x + 3, at.y + 1, 3, 1), _color("pineneedle", 3))
	return image


func _crack(line: Array, fork: Array) -> Image:
	var image: Image = _tile()
	for path: Array in [line, fork]:
		for i: int in path.size() - 1:
			var a: Vector2 = Vector2(path[i][0], path[i][1])
			var b: Vector2 = Vector2(path[i + 1][0], path[i + 1][1])
			for n: int in 9:
				var at: Vector2i = Vector2i(a.lerp(b, n / 8.0).round())
				_dot(image, at.x, at.y + 1, _color("lakeice", 5))
				_dot(image, at.x, at.y, _color("lakeice", 0))
	return image


func _flowers(spots: Array[Vector2i], ramp: String) -> Image:
	var image: Image = _tile()
	for at: Vector2i in spots:
		for i: int in 8:
			var way: Vector2 = Vector2.from_angle(i * PI / 4.0)
			for n: int in range(1, 4 if i % 2 == 0 else 3):
				var to: Vector2i = at + Vector2i((way * n).round())
				_dot(image, to.x, to.y, _color(ramp, 5 if n > 1 else 3))
		_dot(image, at.x, at.y, _color(ramp, 1))
		_dot(image, at.x + 1, at.y + 3, _color(ramp, 1))
	return image


func _tracks(x: int, y: int, side: int) -> Image:
	var image: Image = _tile()
	for i: int in 4:
		var at: Vector2i = Vector2i(x + side * (i * 2 + (i % 2) * 2), y + i * 3)
		_block(image, Rect2i(at, Vector2i(2, 2)), _color("snow", 1))
		_dot(image, at.x, at.y + 2, _color("snow", 5))
	return image


## A strip of prayer cloth the wind has let go of.
func _ribbon(from: Vector2i, side: int) -> Image:
	var image: Image = _tile()
	for i: int in 10:
		var y: int = from.y + int(1.8 * sin(i * 0.8))
		_dot(image, from.x + i * side, y, _color("banner", 4 if i % 4 < 2 else 3))
		_dot(image, from.x + i * side, y + 1, _color("banner", 2))
	return image


func _glimmer(spots: Array) -> Image:
	var image: Image = _tile()
	for spot: Array in spots:
		var tone: Color = AURORA[spot[2]]
		_dot(image, spot[0], spot[1], tone.lightened(0.6))
		for arm: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			_dot(image, spot[0] + arm.x, spot[1] + arm.y, tone)
	return image


func _floe(at: Vector2, r: Vector2) -> Image:
	var image: Image = _tile()
	_mound(image, at + Vector2(0, 1), r, "lakeice")
	_mound(image, at, r)
	return image


# --- Houses --------------------------------------------------------------------------------


func _window(image: Image, at: Vector2i, size: Vector2i) -> void:
	_block(image, Rect2i(at - Vector2i.ONE, size + Vector2i(2, 2)), _color("bark", 1))
	_block(image, Rect2i(at, size), GLOW)
	_block(image, Rect2i(at.x + size.x / 2, at.y, 1, size.y), _color("bark", 2))
	_block(image, Rect2i(at.x, at.y + size.y / 2, size.x, 1), _color("bark", 2))
	_block(image, Rect2i(at.x - 1, at.y + size.y + 1, size.x + 2, 1), _color("snow", 5))


func _door(image: Image, at: Rect2i, tone: Color) -> void:
	_block(image, at.grow_individual(2, 2, 2, 0), _color("bark", 1))
	_block(image, at, tone)
	_block(
		image,
		Rect2i(at.position.x + at.size.x / 2, at.position.y, 1, at.size.y),
		tone.darkened(0.3)
	)
	_dot(image, at.end.x - 2, at.position.y + at.size.y / 2, GOLD[2])


## A roof with more snow on it than roof under it.
func _snow_roof(image: Image, top: int, bottom: int, narrow: float, wide: float) -> void:
	var middle: float = image.get_width() / 2.0
	for y: int in range(top, bottom + 1):
		var t: float = float(y - top) / (bottom - top)
		var half: float = lerpf(narrow, wide, pow(t, 0.7))
		for x: int in range(ceili(middle - half), floori(middle + half) + 1):
			var hang: float = bottom - 4 + 2.0 * sin(x * 0.55) + 1.2 * sin(x * 0.23)
			var u: float = (x - middle) / half
			var step: int = 5 if u < -0.1 + 0.2 * sin(y * 0.4) else (4 if u < 0.6 else 3)
			if y > hang - 2:
				step = 2
			if y > hang:
				_dot(image, x, y, _color("bark", 2 if posmod(x, 5) > 0 else 1))
			else:
				_dot(image, x, y, _color("snow", step))
	for x: int in range(int(middle - wide) + 3, int(middle + wide) - 2, 5):
		for y: int in 2 + posmod(x * 7, 5):
			_dot(image, x, bottom + 1 + y, _color("ice", 5 if y < 2 else 3))


## Round logs, a stove that never goes out, a red door you can find in a blizzard.
func _house_log() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(42, 78):
		for x: int in range(10, 71):
			var row: int = posmod(y - 42, 6)
			var step: int = [4, 5, 4, 3, 2, 1][row] - (1 if x > 58 else 0)
			_dot(image, x, y, _color("bark", maxi(1, step)))
	for x: int in [10, 67]:  # the log ends
		for y: int in range(42, 78, 6):
			_block(image, Rect2i(x - 1, y, 5, 5), _color("bark", 4))
			_block(image, Rect2i(x, y + 1, 3, 3), _color("bark", 5))
	_door(image, Rect2i(35, 58, 12, 20), Color("b03a40"))
	_window(image, Vector2i(18, 54), Vector2i(9, 8))
	_window(image, Vector2i(54, 54), Vector2i(9, 8))
	for y: int in range(6, 24):  # the chimney, always first
		for x: int in range(54, 63):
			_dot(image, x, y, _color("rimerock", 4 if x < 57 else (3 if x < 60 else 2)))
	_block(image, Rect2i(53, 4, 11, 3), _color("snow", 5))
	_snow_roof(image, 12, 48, 12.0, 38.0)
	_outline(image, _color("bark", 0))
	return image


## Half a hill with a door in it: turf walls, warm all winter, which is good.
func _house_turf() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(22, 78):
		var half: float = 36.0 * sqrt(clampf((y - 16) / 44.0, 0.0, 1.0))
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var step: int = 4 if x < 30 else (3 if x < 56 else 2)
			if posmod(x * 3 + (y / 4) * 5, 11) < 2 or y % 6 == 5:
				step -= 1
			_dot(
				image,
				x,
				y,
				_color("fernleaf" if posmod(x / 3 + y / 4, 7) == 0 else "bark", maxi(1, step))
			)
	for y: int in range(16, 52):
		var half: float = 36.0 * sqrt(clampf((y - 14) / 44.0, 0.0, 1.0))
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var edge: float = 38.0 + absf(x - 40.0) * 0.3 + 3.0 * sin(x * 0.4)
			if y < edge:
				_dot(image, x, y, _color("snow", 2 if y > edge - 2 else (5 if x < 44 else 4)))
	for i: int in 22:  # the crossed boards over the door
		_block(image, Rect2i(18 + i, 54 - i, 3, 3), _color("bark", 4))
		_block(image, Rect2i(60 - i, 54 - i, 3, 3), _color("bark", 3))
	for y: int in range(38, 56):
		for x: int in range(40 - (y - 34) + 2, 40 + (y - 34) - 1):
			_dot(image, x, y, _color("bark", 3 if posmod(x, 4) > 0 else 2))
	_block(image, Rect2i(24, 55, 33, 23), _color("bark", 3))
	_door(image, Rect2i(35, 58, 12, 20), Color("3f6c94"))
	_window(image, Vector2i(26, 60), Vector2i(6, 7))
	_window(image, Vector2i(51, 60), Vector2i(5, 7))
	_block(image, Rect2i(39, 45, 3, 5), GLOW)
	_outline(image, _color("bark", 0))
	return image


## Cloth for every wish, tied where the wind will read it.
func _prayer_pole() -> Image:
	var image: Image = _canvas(Vector2i(48, 80))
	_branch(image, Vector2(24, 76), Vector2(24, 5), 1.8, 1.2, "bark")
	var tones: Array[Color] = [
		Color("c8443c"), Color("e8b040"), Color("f2f4f8"), Color("4f8fc0"), Color("5f9a5c")
	]
	for side: int in [-1, 1]:
		for i: int in 19:
			var y: int = 9 + i * 2 + int(0.06 * i * i)
			var x: int = 24 + side * (i + 2)
			_dot(image, x, y, _color("bark", 1))
			if i % 4 != 3:
				var tone: Color = tones[(i / 4 + (2 if side > 0 else 0)) % 5]
				for n: int in 6 - posmod(i, 4) % 2:
					_dot(image, x, y + 1 + n, tone if n < 4 else tone.darkened(0.25))
	_outline(image, _color("bark", 0))
	_block(image, Rect2i(22, 1, 5, 5), GOLD[1])
	_block(image, Rect2i(23, 1, 2, 3), GOLD[2])
	for stone: Array in [[24, 75, 9, 3.6], [19, 77, 5, 2.4], [30, 77, 5, 2.4]]:
		_mound(image, Vector2(stone[0], stone[1]), Vector2(stone[2], stone[3]), "rimerock")
	_mound(image, Vector2(24, 72), Vector2(6, 1.8))
	return image


## A lamp on a crooked pole: one for each boat that hasn't come back.
func _lamp_pole() -> Image:
	var image: Image = _canvas(Vector2i(48, 80))
	_branch(image, Vector2(21, 76), Vector2(23, 22), 2.0, 1.4, "bark")
	_branch(image, Vector2(23, 23), Vector2(35, 17), 1.4, 0.9, "bark")
	_outline(image, _color("bark", 0))
	_block(image, Rect2i(34, 18, 2, 6), STEEL[0])
	var lamp: Image = _canvas(Vector2i(48, 80))
	for y: int in range(24, 38):
		for x: int in range(29, 42):
			var d: float = Vector2((x - 35) / 6.0, (y - 31) / 7.0).length()
			if d <= 1.0:
				_dot(lamp, x, y, Color("fff6d0") if d < 0.45 else (GLOW if d < 0.8 else GOLD[1]))
	_block(lamp, Rect2i(31, 23, 9, 2), STEEL[0])
	_block(lamp, Rect2i(31, 37, 9, 2), STEEL[0])
	_outline(lamp, NIGHT)
	_over(image, lamp)
	_mound(image, Vector2(21, 76), Vector2(9, 3))
	_block(image, Rect2i(24, 15, 9, 2), _color("snow", 5))
	return image


## A fishing hut on runners: a stove, a stool, a hole in the floor.
func _ice_hut() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(36, 74):
		for x: int in range(17, 64):
			var step: int = 4 if x < 34 else (3 if x < 56 else 2)
			if posmod(x - 17, 6) == 5:
				step -= 2
			_dot(image, x, y, _color("banner" if y > 66 else "slate", step))
	_block(image, Rect2i(17, 66, 47, 1), _color("snow", 4))
	_door(image, Rect2i(42, 50, 12, 23), Color("d8a24a"))
	_window(image, Vector2i(24, 48), Vector2i(10, 8))
	for x: int in range(12, 69):
		_block(image, Rect2i(x, 74, 1, 3), _color("bark", 3 if x < 40 else 2))
	_branch(image, Vector2(68, 75), Vector2(74, 68), 1.4, 1.0, "bark")
	for y: int in range(10, 30):  # the stovepipe
		_block(image, Rect2i(50, y, 5, 1), STEEL[1 if y % 6 > 0 else 0])
	_block(image, Rect2i(48, 8, 9, 3), STEEL[0])
	_snow_roof(image, 20, 42, 20.0, 29.0)
	_outline(image, _color("bark", 0))
	return image


## The reason the town is here: water that comes out of the ground too hot.
func _bathhouse() -> Image:
	var image: Image = _canvas(Vector2i(96, 80))
	for y: int in range(24, 78):  # the pool, in a ring of stones
		for x: int in 96:
			var d: float = Vector2((x - 48) / 44.0, (y - 54) / 23.0).length()
			if d > 1.0:
				continue
			if d > 0.84:
				var step: int = 4 if posmod(x / 6 + y / 5, 3) > 0 else 3
				_dot(image, x, y, _color("rimerock", step if y < 54 else step - 1))
				if y < 40 or (d > 0.94 and y < 60):
					_dot(image, x, y, _color("snow", 5))
			else:
				var wave: bool = posmod(y + int(2.0 * sin(x * 0.3)), 7) == 0
				var tone: Color = Color("3fa8a8") if d > 0.62 else Color("5fd0c4")
				if d > 0.78:
					tone = Color("2f7f8c")
				_dot(image, x, y, tone.lightened(0.35) if wave else tone)
	_outline(image, _color("rimerock", 0))
	for post: int in [16, 78]:  # a little roof over the back, for the towels
		_branch(image, Vector2(post, 48), Vector2(post, 20), 1.4, 1.4, "bark")
	var roof: Image = _canvas(Vector2i(96, 80))
	_snow_roof(roof, 4, 24, 26.0, 44.0)
	_outline(roof, _color("bark", 0))
	_over(image, roof)
	for i: int in 3:
		_block(
			image,
			Rect2i(30 + i * 13, 26, 7, 9),
			[Color("c8443c"), Color("f2f4f8"), Color("4f8fc0")][i]
		)
	for puff: Array in [[34, 50, 6], [52, 42, 7], [64, 52, 5], [45, 58, 4]]:
		for y: int in range(-puff[2], puff[2] + 1):
			for x: int in range(-puff[2], puff[2] + 1):
				if Vector2(x, y * 1.5).length() <= puff[2] and posmod(x + y, 2) == 0:
					_dot(image, puff[0] + x, puff[1] + y, Color("f4fbff"))
	return image


## She came for one night, forty years ago. The lake liked her.
func _frozen_ship() -> Image:
	var image: Image = _canvas(BIG)
	_branch(image, Vector2(60, 80), Vector2(48, 8), 2.6, 1.6, "bark")
	_branch(image, Vector2(30, 28), Vector2(76, 18), 1.4, 1.2, "bark")
	_branch(image, Vector2(94, 78), Vector2(90, 26), 2.2, 1.4, "bark")
	for x: int in range(32, 74):  # what is left of the sail
		var hang: int = 22 + int(8.0 * sin(x * 0.5)) - posmod(x * 5, 9)
		for y: int in hang:
			if posmod(x * 3 + y, 17) > 1:
				_dot(
					image,
					x + y / 6,
					27 - (x - 32) / 5 + y,
					_color("stairsnow", 4 if posmod(x, 7) < 4 else 2)
				)
	for y: int in range(62, 104):  # the hull, down by the stern
		var t: float = (y - 62) / 41.0
		var left: float = lerpf(14.0, 34.0, t * t)
		var right: float = lerpf(134.0, 112.0, t)
		for x: int in range(int(left), int(right)):
			var deck: float = 62.0 + (x - 14) * 0.12
			if y < deck:
				continue
			var step: int = 4 if y < deck + 3 else (3 if posmod(y - int(deck), 7) > 0 else 1)
			_dot(image, x, y, _color("bark", step - (1 if x > 100 else 0)))
	for x: int in range(40, 110, 15):
		_block(image, Rect2i(x, 80, 5, 5), NIGHT)
	_outline(image, _color("bark", 0))
	for shard: Array in [
		[10, 70, 7.0],
		[28, 84, 8.0],
		[50, 90, 7.0],
		[72, 86, 9.0],
		[94, 90, 7.0],
		[116, 80, 9.0],
		[133, 72, 7.0]
	]:
		var part: Image = _canvas(BIG)
		_shard(part, Vector2(shard[0], 109), Vector2(shard[0] + 4, shard[1]), shard[2] + 3.0)
		_outline(part, _color("ice", 0))
		_over(image, part)
	for x: int in range(16, 132, 4):
		for y: int in posmod(x * 7, 8) + 2:
			_dot(image, x, 66 + (x - 14) / 8 + y, _color("ice", 5 if y < 3 else 4))
	_block(image, Rect2i(32, 25, 14, 2), _color("snow", 5))
	return image


## The first arch of the White Stair, and as many of its steps as fit.
func _stair_gate() -> Image:
	var image: Image = _canvas(BIG)
	for y: int in range(14, 109):  # the steps, going up into white
		var t: float = (y - 14) / 94.0
		var half: float = lerpf(9.0, 30.0, t)
		var tread: int = maxi(3, int(lerpf(3.0, 8.0, t)))
		for x: int in range(ceili(72 - half), floori(72 + half) + 1):
			var step: int = 5 if posmod(y, tread) < tread / 2 else 3
			if posmod(y, tread) == tread - 1:
				step = 1
			_dot(image, x, y, _color("stairsnow", step).lerp(Color.WHITE, 0.5 * (1.0 - t)))
	for side: int in [-1, 1]:
		for y: int in range(20, 109):  # two pillars, each one stone
			for x: int in range(-13, 14):
				var u: float = x / 13.0
				var step: int = 4 if u < -0.35 else (3 if u < 0.4 else 2)
				if y % 18 == 0:
					step -= 1
				_dot(image, 72 + side * 46 + x, y, _color("rimerock", step))
		_block(image, Rect2i(72 + side * 46 - 16, 100, 33, 9), _color("rimerock", 4))
		_block(image, Rect2i(72 + side * 46 - 16, 106, 33, 3), _color("rimerock", 2))
		for n: int in 5:  # their prayers, one under the other
			_block(image, Rect2i(72 + side * 46 - 4, 40 + n * 10, 9, 6), _color("rimerock", 1))
			_block(image, Rect2i(72 + side * 46 - 2, 42 + n * 10, 5 - n % 3, 1), Color("7fe0f0"))
	for y: int in range(10, 24):
		for x: int in range(6, 138):
			_dot(
				image,
				x,
				y - int(4.0 * pow((x - 72) / 66.0, 2.0)) * -1,
				_color("rimerock", 4 if y < 14 else (3 if y < 20 else 1))
			)
	_outline(image, _color("rimerock", 0))
	_snow_on(image, 6, Vector2i(5, 139))
	for i: int in 11:  # bells under the lintel
		var x: int = 34 + i * 7
		if absi(x - 72) < 12:
			continue
		_block(image, Rect2i(x, 26, 1, 4), _color("bark", 1))
		_block(image, Rect2i(x - 2, 30, 5, 5), GOLD[1])
		_block(image, Rect2i(x - 1, 29, 2, 4), GOLD[2])
	return image


## The Tenhole light: ice blocks around a fire that has to be small.
func _ice_light() -> Image:
	var image: Image = _canvas(Vector2i(80, 112))
	for y: int in range(30, 108):
		var half: float = lerpf(11.0, 21.0, pow((y - 30) / 77.0, 1.3))
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var u: float = (x - 40.0) / half
			var row: int = (y - 30) / 9
			var step: int = 5 if u < -0.45 else (4 if u < 0.1 else (3 if u < 0.6 else 2))
			if (y - 30) % 9 == 8 or posmod(x + row * 7, 14) == 0:
				step -= 1
			_dot(image, x, y, _color("ice", step))
	for y: int in range(14, 32):
		for x: int in range(29, 52):
			var d: float = Vector2((x - 40) / 11.0, (y - 23) / 10.0).length()
			if d < 1.0:
				_dot(image, x, y, Color("fff6d0") if d < 0.4 else (GLOW if d < 0.7 else GOLD[1]))
	for x: int in [30, 40, 50]:
		_block(image, Rect2i(x, 14, 1, 18), STEEL[0])
	_block(image, Rect2i(26, 31, 29, 3), STEEL[1])
	_door(image, Rect2i(35, 90, 11, 18), Color("3f6c94"))
	for y: int in range(4, 15):
		var half: float = (y - 3) * 1.25
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			_dot(image, x, y, _color("snow", 5 if x < 43 else 3))
	_outline(image, _color("ice", 0))
	_mound(image, Vector2(22, 107), Vector2(9, 3))
	_mound(image, Vector2(59, 107), Vector2(10, 3))
	return image


## The door at the top of the world. Somebody left it open.
func _winter_door() -> Image:
	var image: Image = _canvas(BIG)
	for y: int in range(4, 109):  # the last rock of the mountain
		var half: float = lerpf(30.0, 70.0, pow((y - 4) / 104.0, 0.75)) + 3.0 * sin(y * 0.45)
		for x: int in range(maxi(1, ceili(72 - half)), mini(142, floori(72 + half)) + 1):
			var u: float = (x - 72.0) / half
			var step: int = 4 if u < -0.5 else (3 if u < 0.3 else 2)
			if posmod(x + y / 3 * 5, 17) < 2 or posmod(x * 2 - y, 23) == 0:
				step -= 1
			_dot(image, x, y, _color("stormrock", maxi(1, step)))
	_outline(image, _color("stormrock", 0))
	_snow_on(image, 7, Vector2i(3, 141))
	for y: int in range(22, 109):  # the frame: pale ice, taller than anyone
		for x: int in range(44, 101):
			var from: Vector2 = Vector2((x - 72) / 28.0, (y - 50) / 28.0)
			if y < 50 and from.length() > 1.0:
				continue
			var inner: Vector2 = Vector2((x - 72) / 20.0, (y - 50) / 20.0)
			var inside: bool = absi(x - 72) < 20 if y >= 50 else inner.length() < 1.0
			if not inside:
				_dot(image, x, y, _color("ice", 5 if x < 50 else (4 if x < 92 else 2)))
				continue
			# What is behind it: a very long night, and its lights.
			var wave: float = sin(x * 0.22 + y * 0.05) * 7.0
			var band: int = int((y + wave - 34) / 7.0)
			var tone: Color = NIGHT
			if band >= 0 and band < 5 and posmod(x * 3 + y, 4) > 0:
				tone = NIGHT.lerp(AURORA[band], 0.65 - 0.09 * band)
			elif posmod(x * x * 7 + y * y * 13 + x * y, 83) == 0:
				tone = Color.WHITE
			_dot(image, x, y, tone)
	for y: int in range(30, 109):  # the door itself, swung wide, ice and iron
		var lean: int = (y - 30) / 12
		for x: int in range(92, 112):
			if y < 38 and x > 104 + y - 30:
				continue
			var step: int = 4 if x < 98 else (3 if x < 106 else 2)
			_dot(
				image, x, y + lean / 3, _color("stormfrost", step - (1 if posmod(x, 6) == 0 else 0))
			)
	for y: int in [44, 70, 96]:
		_block(image, Rect2i(92, y, 20, 3), STEEL[1])
		_block(image, Rect2i(92, y + 2, 20, 1), STEEL[0])
	for side: Array in [[92, 1], [111, 1]]:
		_block(image, Rect2i(side[0], 34, side[1], 75), _color("stormrock", 0))
	_block(image, Rect2i(96, 74, 3, 7), GOLD[1])
	for shard: Array in [[38, 64, 7.0], [28, 84, 6.0], [118, 78, 6.0], [128, 90, 5.0]]:
		var part: Image = _canvas(BIG)
		_shard(part, Vector2(shard[0], 109), Vector2(shard[0] - 3, shard[1]), shard[2])
		_outline(part, _color("ice", 0))
		_over(image, part)
	for i: int in 14:  # the snow that blows out
		_mound(image, Vector2(52 + i * 3, 107 + posmod(i, 2)), Vector2(5, 2.4))
	return image


## Somebody built a porch over a ladder, so the ladder would not get cold. A diving helmet
## hangs over the way in, with a lamp where the diver was.
func _diving_hut() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(34, 78):
		for x: int in range(12, 69):
			var step: int = 4 if x < 30 else (3 if x < 56 else 2)
			_dot(image, x, y, _color("bark", step - (2 if posmod(y - 34, 6) == 5 else 0)))
	for y: int in range(42, 78):  # the way down: dark, wet, and a ladder in it
		var half: int = 13 if y > 50 else 13 - (50 - y) / 2
		for x: int in range(40 - half - 2, 41 + half + 2):
			var frame: bool = absi(x - 40) >= half
			_dot(image, x, y, _color("bark", 5) if frame else _color("breath", 0 if y < 66 else 1))
	for x: int in [34, 46]:
		_block(image, Rect2i(x, 52, 2, 26), _color("bark", 4))
	for y: int in range(56, 78, 5):
		_block(image, Rect2i(35, y, 12, 1), _color("bark", 5))
	for x: int in range(28, 53):  # the lake's own light comes up the hole
		if posmod(x * 5, 7) < 4:
			_dot(image, x, 76 + posmod(x, 2), _color("breath", 5))
	for y: int in range(30, 44):
		for x: int in range(33, 48):
			var off: Vector2 = Vector2((x - 40) / 7.0, (y - 36.5) / 7.0)
			if off.length() < 1.0:
				_dot(
					image, x, y, GOLD[2] if off.x < -0.3 else (GOLD[1] if off.x < 0.5 else GOLD[0])
				)
			if off.length() < 0.5:
				_dot(image, x, y, Color.WHITE if off.x < -0.1 and off.y < -0.1 else GLOW)
	_block(image, Rect2i(9, 76, 63, 2), _color("bark", 2))
	_snow_roof(image, 8, 32, 14.0, 34.0)
	_outline(image, _color("bark", 0))
	return image
