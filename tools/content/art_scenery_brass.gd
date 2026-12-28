extends RefCounted
## The Brass Reach's part of the scenery sheet (see art_scenery.gd for the style): a city
## that winds itself. Copper pipes and green-brass willows along the canals of Cogwater,
## chimneys and dead black pines on the Smokeflats, cranes over the stopped factories of
## the Idle Works, steam vents in the hot brick of Boilerheart. Slots are in
## scenery_sheet.gd.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const TILE: int = 16
const TREE: Vector2i = Vector2i(48, 64)
const PROP: Vector2i = Vector2i(32, 32)
const HOUSE: Vector2i = Vector2i(80, 80)
const POLE: Vector2i = Vector2i(48, 80)
const TALL: Vector2i = Vector2i(80, 112)
const BIG: Vector2i = Vector2i(144, 112)
const GLOW: Color = Color("ffcf6a")
const FIRE: Array[Color] = [Color("b8402a"), Color("ff8a3a"), Color("ffe0a0")]
const GLASS: Array[Color] = [Color("2a4a5a"), Color("4a8a9a"), Color("bfe8e8")]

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
		_put(sheet, "pipetree_" + letter, _pipe_tree(i))
		_put(sheet, "canalwillow_" + letter, _canal_willow(i))
		_put(sheet, "smokestack_" + letter, _smoke_stack(i))
		_put(sheet, "sootpine_" + letter, _soot_pine(i))
		_put(sheet, "gantry_" + letter, _gantry(i))
		_put(sheet, "ventstack_" + letter, _vent_stack(i))
		_put(sheet, "cogpile_" + letter, _cog_pile(i))
		_put(sheet, "slagheap_" + letter, _slag_heap(i))
		_put(sheet, "gearwreck_" + letter, _gear_wreck(i))
		_put(sheet, "steamvent_" + letter, _steam_vent(i))
	_put(sheet, "coalcart_a", _coal_cart())
	_put(sheet, "automaton_a", _automaton())
	_put(sheet, "gauge_a", _gauge())
	_put(sheet, "brickstone_a", _boulders([[16, 22.5, 11, 7.5]], "brickrock"))
	_put(sheet, "brickstone_b", _boulders([[20, 23, 8, 6.5], [10, 25.5, 6, 4]], "brickrock"))
	_put(sheet, "ruststone_a", _boulders([[15, 22, 10, 8.5]], "rustrock"))
	_put(sheet, "ruststone_b", _boulders([[11, 23, 8, 6.5], [22, 25.5, 6, 4]], "rustrock"))
	_plants(sheet)
	_put(sheet, "house_cog", _house_cog())
	_put(sheet, "house_plate", _house_plate())
	_put(sheet, "house_tank", _house_tank())
	_put(sheet, "stall_brass", _amber.call(&"_stall", Color("8a5a1c"), Color("e8c070")))
	_put(sheet, "gaslamp", _gaslamp())
	_put(sheet, "town_clock", _town_clock())
	_put(sheet, "tall_stack", _tall_stack())
	_put(sheet, "ship_brass", _amber.call(&"ship", Color("6a4a2a"), Color("4a3020"), &"gear"))
	_put(sheet, "great_wheel", _great_wheel())
	_put(sheet, "the_foreman", _the_foreman())
	_put(sheet, "the_boiler", _the_boiler())
	_put(sheet, "assembly_hall", _assembly_hall())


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


func _boulders(rocks: Array, ramp: String) -> Image:
	return _props.call(&"_boulders", rocks, ramp, false)


## An ellipse of `ramp`, lit from the top left.
func _mound(image: Image, at: Vector2, r: Vector2, ramp: String) -> void:
	for y: int in range(floori(at.y - r.y), ceili(at.y + r.y) + 1):
		for x: int in range(floori(at.x - r.x), ceili(at.x + r.x) + 1):
			var u: Vector2 = (Vector2(x, y) - at) / r
			if u.length() > 1.0:
				continue
			var light: float = -0.5 * u.x - 0.7 * u.y + 0.15
			var step: int = 5 if light > 0.62 else (4 if light > 0.22 else 3)
			if light < -0.2:
				step = 2
			if light < -0.55:
				step = 1
			_dot(image, x, y, _color(ramp, step))


## A disc of light with a bright heart.
func _lamp(image: Image, at: Vector2, r: float, tones: Array[Color]) -> void:
	for y: int in range(floori(at.y - r), ceili(at.y + r) + 1):
		for x: int in range(floori(at.x - r), ceili(at.x + r) + 1):
			var d: float = Vector2(x, y).distance_to(at) / r
			if d <= 1.0:
				_dot(image, x, y, tones[2] if d < 0.45 else (tones[1] if d < 0.8 else tones[0]))


## An upright pipe from `foot` up to `top`, `half` wide, round-shaded, with collars.
func _pipe(image: Image, foot: Vector2i, top: int, half: int, ramp: String) -> void:
	for y: int in range(top, foot.y + 1):
		for x: int in range(foot.x - half, foot.x + half + 1):
			var u: float = float(x - foot.x) / maxf(half, 1)
			var step: int = 4 if u < -0.4 else (3 if u < 0.3 else 2)
			if posmod(y - top, 9) == 0:
				step = mini(step + 1, 5)
			_dot(image, x, y, _color(ramp, step))
	_block(image, Rect2i(foot.x - half - 1, top, half * 2 + 3, 2), _color(ramp, 4))


## A gear: `teeth` teeth round a disc of `r`, a hub of the dark tone.
func _gear(image: Image, at: Vector2, r: float, teeth: int, ramp: String) -> void:
	for y: int in range(floori(at.y - r - 2), ceili(at.y + r + 2) + 1):
		for x: int in range(floori(at.x - r - 2), ceili(at.x + r + 2) + 1):
			var from: Vector2 = Vector2(x, y) - at
			var d: float = from.length()
			var tooth: bool = posmod(int((from.angle() + TAU) / TAU * teeth * 2.0), 2) == 0
			if d > r + (1.8 if tooth else 0.0) or d < r * 0.3:
				continue
			var light: float = -0.5 * from.x / r - 0.7 * from.y / r
			var step: int = 4 if light > 0.3 else (3 if light > -0.3 else 2)
			if d < r * 0.55 and d > r * 0.42:
				step = 1
			_dot(image, x, y, _color(ramp, step))


## A soft round puff of steam or smoke.
func _puff(image: Image, at: Vector2, r: float, ramp: String) -> void:
	for y: int in range(floori(at.y - r), ceili(at.y + r) + 1):
		for x: int in range(floori(at.x - r), ceili(at.x + r) + 1):
			var u: Vector2 = (Vector2(x, y) - at) / r
			if u.length() > 1.0:
				continue
			var light: float = -0.4 * u.x - 0.8 * u.y
			_dot(image, x, y, _color(ramp, 4 if light > 0.3 else (3 if light > -0.3 else 2)))


## Rivets in a row along a plate's edge.
func _rivets(image: Image, from: Vector2i, to: Vector2i, every: int, ramp: String) -> void:
	var length: int = maxi(absi(to.x - from.x), absi(to.y - from.y))
	for i: int in range(0, length + 1, every):
		var at: Vector2i = Vector2i(Vector2(from).lerp(Vector2(to), float(i) / maxf(length, 1)))
		_dot(image, at.x, at.y, _color(ramp, 5))
		_dot(image, at.x + 1, at.y + 1, _color(ramp, 1))


# --- Trees (48×64, the foot at y 61) -------------------------------------------------------


## Pipes that came up out of the ground and kept going: copper and green brass, valve
## wheels, and a breath of steam at the top.
func _pipe_tree(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var pipes: Array = [
		[[24, 14, 4, "copper"], [15, 28, 3, "greenbrass"], [33, 22, 3, "copper"]],
		[[21, 18, 4, "greenbrass"], [31, 12, 3, "copper"], [13, 32, 2, "copper"]],
	][variant]
	for pipe: Array in pipes:
		var part: Image = _canvas(TREE)
		_pipe(part, Vector2i(pipe[0], 60), pipe[1], pipe[2], pipe[3])
		_outline(part, _color(pipe[3], 0))
		_over(image, part)
	var valve: Vector2i = Vector2i(pipes[0][0], pipes[0][1] + 14)
	for i: int in 8:
		var spoke: Vector2 = Vector2.from_angle(i * TAU / 8.0) * 4.0
		_dot(image, valve.x + roundi(spoke.x), valve.y + roundi(spoke.y), Color("c83a2a"))
	_dot(image, valve.x, valve.y, Color("ff7a5a"))
	var top: Vector2 = Vector2(pipes[1][0], pipes[1][1] - 4)
	_puff(image, top, 4.0, "steam")
	_puff(image, top + Vector2(3, -5), 3.0, "steam")
	_mound(image, Vector2(24, 60.5), Vector2(9, 2.4), "verdigris")
	return image


## A willow by the canal whose leaves came out the color of old brass, and stayed.
func _canal_willow(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [1.4, -1.6][variant]
	_branch(image, Vector2(24, 61), Vector2(24 + lean, 24), 3.6, 2.4, "bark")
	_branch(image, Vector2(24 + lean, 30), Vector2(11, 19), 1.6, 1.0, "bark")
	_branch(image, Vector2(24 + lean, 27), Vector2(37, 18), 1.6, 1.0, "bark")
	_outline(image, _color("bark", 0))
	var crown: Image = _canvas(TREE)
	_mound(crown, Vector2(24 + lean, 17), Vector2(16, 10), "greenbrass")
	for i: int in 14:  # fronds down to the water
		var x: float = 9.0 + i * 2.2 + variant
		var length: int = 12 + posmod(i * 5 + variant * 4, 15)
		for y: int in length:
			var sway: float = sin(y * 0.3 + i * 1.3) * 0.7
			var step: int = 4 if posmod(i, 3) == 0 else (3 if y < length - 3 else 2)
			_dot(crown, roundi(x + sway), 20 + y, _color("greenbrass", step))
	for spot: Vector2i in [Vector2i(16, 12), Vector2i(30, 15), Vector2i(22, 24)]:
		_dot(crown, spot.x + variant * 2, spot.y, _color("lampbrass", 4))
	_outline(crown, _color("greenbrass", 0))
	_over(image, crown)
	_mound(image, Vector2(24, 60.5), Vector2(9, 2.4), "verdigris")
	return image


## A chimney with no house left under it, still smoking.
func _smoke_stack(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var top: int = [20, 26][variant]
	for y: int in range(top, 61):
		var t: float = float(y - top) / (61 - top)
		var half: float = 4.0 + 2.5 * t
		for x: int in range(ceili(24 - half), floori(24 + half) + 1):
			var row: int = (y - top) / 3
			var brick: bool = posmod(x + row * 3, 6) == 0 or posmod(y - top, 3) == 0
			var u: float = (x - 24) / half
			var step: int = (4 if u < -0.3 else 3) if not brick else 1
			_dot(image, x, y, _color("brick", step))
	_block(image, Rect2i(18, top - 2, 13, 3), _color("soot", 2))
	_outline(image, _color("brick", 0))
	var smoke: Image = _canvas(TREE)
	for puff: Array in [[24, top - 6, 5.0], [28 - variant * 6, top - 13, 6.0], [21, top - 20, 4.5]]:
		_puff(smoke, Vector2(puff[0], maxf(puff[1], 5.0)), puff[2], "soot")
	_outline(smoke, _color("soot", 0))
	_over(image, smoke)
	_mound(image, Vector2(24, 60.5), Vector2(8, 2.4), "soot")
	return image


## A pine that was green once. The smoke got to it first.
func _soot_pine(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [0.8, -1.0][variant]
	_branch(image, Vector2(24, 61), Vector2(24 + lean, 8), 2.6, 1.0, "char")
	for i: int in 9:
		var y: float = 16.0 + i * 4.6
		var reach: float = 4.0 + i * 1.5
		var droop: float = 3.0 + i * 0.3
		var at: Vector2 = Vector2(24 + lean * (61.0 - y) / 53.0, y)
		var side: int = 1 if posmod(i + variant, 2) == 0 else -1
		_branch(image, at, at + Vector2(reach * side, droop), 1.2, 0.6, "char")
		_branch(image, at, at + Vector2(-reach * 0.7 * side, droop * 0.8), 1.0, 0.5, "char")
	_outline(image, _color("soot", 0))
	_mound(image, Vector2(24, 60.5), Vector2(8, 2.4), "soot")
	return image


## A crane over the stopped works, its hook still hanging where it was when they stopped.
func _gantry(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var arm: int = [1, -1][variant]
	for y: int in range(14, 61):  # the lattice mast
		_dot(image, 21, y, _color("rustrock", 3))
		_dot(image, 27, y, _color("rustrock", 2))
		var t: int = posmod(y - 14, 8)
		_dot(image, 21 + mini(t, 6), y, _color("rustrock", 4))
		_dot(image, 27 - mini(t, 6), y, _color("rustrock", 2))
	var tip: int = 24 + arm * 20
	_branch(image, Vector2(24, 15), Vector2(tip, 14), 1.4, 1.2, "rustrock")
	_branch(image, Vector2(24, 9), Vector2(tip, 14), 0.8, 0.6, "rustrock")
	_branch(image, Vector2(24, 9), Vector2(24 - arm * 8, 16), 0.8, 0.6, "rustrock")
	_block(image, Rect2i(24 - arm * 9 - 3, 15, 6, 5), _color("gunmetal", 2))
	_block(image, Rect2i(19, 10, 10, 5), _color("rustdust", 3))
	_outline(image, _color("rustrock", 0))
	var hook: int = tip - arm * 3
	for y: int in range(15, 36):
		_dot(image, hook, y, _color("gunmetal", 3 if posmod(y, 2) == 0 else 2))
	_block(image, Rect2i(hook - 2, 36, 5, 2), _color("gunmetal", 3))
	_dot(image, hook + 2, 38, _color("gunmetal", 3))
	_dot(image, hook + 1, 39, _color("gunmetal", 3))
	_mound(image, Vector2(24, 60.5), Vector2(9, 2.4), "rustdust")
	return image


## A vent stack over the boilers, breathing out steam whenever the ground breathes in.
func _vent_stack(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var top: int = [24, 30][variant]
	var part: Image = _canvas(TREE)
	_pipe(part, Vector2i(24, 60), top, 5, "copper")
	_block(part, Rect2i(17, top + 10, 15, 3), _color("gunmetal", 3))
	_block(part, Rect2i(17, top + 24, 15, 3), _color("gunmetal", 3))
	_outline(part, _color("copper", 0))
	_over(image, part)
	_rivets(image, Vector2i(18, top + 11), Vector2i(30, top + 11), 3, "gunmetal")
	_rivets(image, Vector2i(18, top + 25), Vector2i(30, top + 25), 3, "gunmetal")
	var steam: Image = _canvas(TREE)
	var drift: float = [2.0, -3.0][variant]
	for i: int in 4:
		var at: Vector2 = Vector2(24 + drift * i, top - 5 - i * 6)
		_puff(steam, Vector2(at.x, maxf(at.y, 6.0)), 5.5 - i * 0.6, "steam")
	_outline(steam, _color("steam", 1))
	_over(image, steam)
	_mound(image, Vector2(24, 60.5), Vector2(9, 2.4), "clinker")
	return image


# --- Props (32×32) ----------------------------------------------------------------------


## Spare gears, stacked to be wanted later. Nobody has wanted them yet.
func _cog_pile(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var gears: Array = [
		[[11, 22, 7.0, 10, "lampbrass"], [22, 23, 6.0, 9, "gunmetal"], [16, 14, 5.0, 8, "copper"]],
		[[14, 21, 8.0, 12, "gunmetal"], [23, 16, 5.0, 8, "lampbrass"]],
	][variant]
	for g: Array in gears:
		var part: Image = _canvas(PROP)
		_gear(part, Vector2(g[0], g[1]), g[2], g[3], g[4])
		_outline(part, _color(g[4], 0))
		_over(image, part)
	return image


## Slag from the smelters, dumped and left, still warm in the middle.
func _slag_heap(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	_mound(image, Vector2(16, 22), Vector2(13 - variant * 2, 8 + variant), "soot")
	_mound(image, Vector2(13 + variant * 5, 17), Vector2(7, 5), "slag")
	for spot: Vector2i in [Vector2i(10, 23), Vector2i(19, 20), Vector2i(15, 26), Vector2i(23, 24)]:
		if posmod(spot.x + variant, 3) != 0:
			_dot(image, spot.x, spot.y, FIRE[1])
			_dot(image, spot.x + 1, spot.y, FIRE[0])
	_outline(image, _color("soot", 0))
	return image


## A coal cart that came off its rails on the flats, and stayed off.
func _coal_cart() -> Image:
	var image: Image = _canvas(PROP)
	for y: int in range(12, 24):
		var inset: int = (y - 12) / 4
		for x: int in range(5 + inset, 27 - inset):
			var step: int = 3 if x < 14 else 2
			if y == 12 or posmod(x - 5, 7) == 0:
				step = 4
			_dot(image, x, y, _color("gunmetal", step))
	_mound(image, Vector2(16, 12), Vector2(10, 3.5), "char")
	for x: int in [9, 23]:
		_mound(image, Vector2(x, 25), Vector2(3, 3), "rustrock")
		_dot(image, x, 25, _color("gunmetal", 4))
	_rivets(image, Vector2i(6, 14), Vector2i(26, 14), 4, "gunmetal")
	_outline(image, _color("gunmetal", 0))
	return image


## What is left of a machine: a wheel, a plate, a spring that will not stop trying.
func _gear_wreck(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var part: Image = _canvas(PROP)
	_gear(part, Vector2(12 + variant * 8, 20), 8.0, 11, "rustdust")
	_outline(part, _color("rustdust", 0))
	_over(image, part)
	var plate: Image = _canvas(PROP)
	for y: int in range(18, 28):
		for x: int in range(16 - variant * 10, 30 - variant * 10):
			if x + (y - 18) * (1 - variant * 2) < 30:
				_dot(plate, x, y, _color("rustrock", 3 if y < 21 else 2))
	_rivets(plate, Vector2i(18 - variant * 10, 20), Vector2i(27 - variant * 10, 20), 3, "rustrock")
	_outline(plate, _color("rustrock", 0))
	_over(image, plate)
	for i: int in 10:  # a coil spring
		_dot(image, 22 - variant * 14 + posmod(i, 2) * 2, 8 + i, _color("gunmetal", 4))
	return image


## A little worker machine, sat down where it was when the works stopped. Its eye is dark.
func _automaton() -> Image:
	var image: Image = _canvas(PROP)
	_mound(image, Vector2(16, 18), Vector2(7, 7), "rustdust")
	_mound(image, Vector2(16, 8), Vector2(5, 4.5), "rustdust")
	_block(image, Rect2i(14, 7, 5, 3), _color("gunmetal", 1))
	_dot(image, 15, 8, _color("gunmetal", 3))
	for side: int in [-1, 1]:
		_branch(image, Vector2(16 + side * 6, 16), Vector2(16 + side * 9, 24), 1.4, 1.2, "rustrock")
		_branch(image, Vector2(16 + side * 3, 24), Vector2(16 + side * 7, 28), 1.6, 1.4, "rustrock")
	_rivets(image, Vector2i(11, 18), Vector2i(21, 18), 3, "rustdust")
	_outline(image, _color("rustrock", 0))
	return image


## A grate over a vent; the ground breathes out through it.
func _steam_vent(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	_mound(image, Vector2(16, 26), Vector2(11, 4), "clinker")
	_block(image, Rect2i(8, 24, 17, 4), _color("gunmetal", 1))
	for x: int in range(9, 25, 3):
		_block(image, Rect2i(x, 24, 1, 4), _color("gunmetal", 3))
	var steam: Image = _canvas(PROP)
	var drift: float = [1.5, -2.0][variant]
	for i: int in 3:
		_puff(steam, Vector2(16 + drift * i, 19 - i * 6), 5.0 - i * 0.8, "steam")
	_outline(steam, _color("steam", 1))
	_over(image, steam)
	return image


## A pressure gauge on a stand of pipe. The needle is in the red. It always is.
func _gauge() -> Image:
	var image: Image = _canvas(PROP)
	_pipe(image, Vector2i(16, 29), 15, 2, "copper")
	_lamp(
		image, Vector2(16, 10), 8.0, [_color("lampbrass", 2), _color("lampbrass", 3), Color.WHITE]
	)
	_lamp(image, Vector2(16, 10), 6.0, [Color("f4ecd8"), Color("f4ecd8"), Color("fffaf0")])
	for i: int in 3:
		var mark: Vector2 = Vector2.from_angle(PI * (0.8 + i * 0.35)) * 5.0
		_dot(image, 16 + roundi(mark.x), 10 + roundi(mark.y), _color("soot", 1))
	for x: int in range(19, 22):
		_dot(image, x, 7 + (x - 19), Color("c83a2a"))
	_branch(image, Vector2(16, 10), Vector2(20, 6), 0.6, 0.5, "soot")
	_outline(image, _color("lampbrass", 0))
	return image


# --- Ground (16×16) ----------------------------------------------------------------------


func _plants(sheet: Image) -> void:
	_put(sheet, "rivets_a", _bits([[4, 5], [10, 9], [6, 12], [13, 4]], "gunmetal"))
	_put(sheet, "rivets_b", _bits([[7, 7], [11, 11]], "lampbrass"))
	_put(sheet, "copperreed_a", _reeds([[4, 8, -1], [7, 10, 0], [11, 7, 1]]))
	_put(sheet, "copperreed_b", _reeds([[6, 9, 0], [10, 7, 1]]))
	_put(sheet, "sootgrass_a", _blades([[3, 5, -1], [6, 6, 0], [9, 4, 0], [12, 5, 1]], "soot"))
	_put(sheet, "sootgrass_b", _blades([[5, 5, -1], [8, 6, 0], [11, 4, 1]], "soot"))
	_put(sheet, "cinders_a", _embers([[4, 6], [10, 9], [6, 12]]))
	_put(sheet, "cinders_b", _embers([[8, 8], [12, 12]]))
	_put(sheet, "springs_a", _springs([Vector2i(5, 9), Vector2i(11, 12)]))
	_put(sheet, "springs_b", _springs([Vector2i(8, 10)]))
	_put(sheet, "steamwisp_a", _wisps([Vector2(5, 9), Vector2(11, 6)]))
	_put(sheet, "steamwisp_b", _wisps([Vector2(8, 8)]))
	_put(sheet, "oilslick_a", _slick(Vector2(8, 8), 5.0))
	_put(sheet, "oilslick_b", _slick(Vector2(7, 9), 3.5))


func _tile() -> Image:
	return _canvas(Vector2i(TILE, TILE))


func _blades(blades: Array, ramp: String) -> Image:
	return _props.call(&"_blades", blades, ramp, 13)


## Bolts and rivets, dropped and never missed.
func _bits(spots: Array, ramp: String) -> Image:
	var image: Image = _tile()
	for spot: Array in spots:
		_dot(image, spot[0], spot[1], _color(ramp, 4))
		_dot(image, spot[0] + 1, spot[1], _color(ramp, 2))
		_dot(image, spot[0], spot[1] + 1, _color(ramp, 1))
	return image


## Canal reeds with a copper bloom: they drink the water the pipes leak.
func _reeds(blades: Array) -> Image:
	var image: Image = _props.call(&"_blades", blades, "greenbrass", 13)
	for blade: Array in blades:
		var tip: Vector2i = Vector2i(blade[0] + blade[2], 13 - blade[1])
		_dot(image, tip.x, tip.y, _color("copper", 4))
		_dot(image, tip.x, tip.y + 1, _color("copper", 2))
	return image


func _embers(spots: Array) -> Image:
	var image: Image = _tile()
	for spot: Array in spots:
		_dot(image, spot[0], spot[1], FIRE[1])
		_dot(image, spot[0] + 1, spot[1], FIRE[0])
		_dot(image, spot[0], spot[1] - 1, FIRE[2])
		_dot(image, spot[0] - 1, spot[1] + 1, _color("soot", 2))
	return image


func _springs(spots: Array[Vector2i]) -> Image:
	var image: Image = _tile()
	for at: Vector2i in spots:
		for i: int in 5:
			_dot(image, at.x + posmod(i, 2) * 2 - 1, at.y - i, _color("gunmetal", 4 - posmod(i, 2)))
		_dot(image, at.x, at.y + 1, _color("gunmetal", 1))
	return image


func _wisps(spots: Array[Vector2]) -> Image:
	var image: Image = _tile()
	for at: Vector2 in spots:
		_puff(image, at, 2.6, "steam")
	return image


## A film of oil on the water, with all the colors in it.
func _slick(at: Vector2, r: float) -> Image:
	var image: Image = _tile()
	var tones: Array[Color] = [Color("5a3a7a"), Color("3a6a8a"), Color("6a8a3a"), Color("8a6a2a")]
	for y: int in TILE:
		for x: int in TILE:
			var d: float = Vector2(x, y).distance_to(at) / r
			if d < 1.0 and posmod(x + y, 2) == 0:
				_dot(image, x, y, tones[mini(int(d * 4.0), 3)])
	return image


# --- Houses ------------------------------------------------------------------------------


## A round window with a brass rim and a warm light.
func _porthole(image: Image, at: Vector2, r: float) -> void:
	_lamp(
		image, at, r + 1.6, [_color("lampbrass", 1), _color("lampbrass", 3), _color("lampbrass", 3)]
	)
	_lamp(image, at, r, [Color("d9952b"), GLOW, Color("fff0b8")])
	_block(image, Rect2i(int(at.x), int(at.y - r) + 1, 1, int(r * 2.0)), _color("lampbrass", 2))
	_block(image, Rect2i(int(at.x - r) + 1, int(at.y), int(r * 2.0), 1), _color("lampbrass", 2))


func _door(image: Image, at: Rect2i, ramp: String) -> void:
	_block(image, at.grow(2), _color("gunmetal", 1))
	for y: int in range(at.position.y, at.end.y):
		for x: int in range(at.position.x, at.end.x):
			_dot(image, x, y, _color(ramp, 2 if posmod(x - at.position.x, 4) > 0 else 1))
	_rivets(image, at.position + Vector2i(1, 2), Vector2i(at.end.x - 2, at.position.y + 2), 3, ramp)
	_block(image, Rect2i(at.end.x - 4, at.position.y + at.size.y / 2, 2, 2), GLOW)


## Brick walls between `from` and `to` (y), in courses.
func _bricks(image: Image, rect: Rect2i, ramp: String) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var row: int = (y - rect.position.y) / 5
			var mortar: bool = posmod(y - rect.position.y, 5) == 0 or posmod(x + row * 4, 10) == 0
			_dot(image, x, y, _color(ramp, 1 if mortar else (3 if row % 2 == 0 else 2)))


## A slate roof over `rect`, with eaves.
func _roof(image: Image, rect: Rect2i, ramp: String) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		var t: float = float(y - rect.position.y) / rect.size.y
		var half: float = lerpf(4.0, rect.size.x / 2.0 + 3.0, t)
		var middle: float = rect.position.x + rect.size.x / 2.0
		for x: int in range(ceili(middle - half), floori(middle + half) + 1):
			var step: int = 2 if posmod(y, 4) == 0 else (3 if x < middle else 1)
			_dot(image, x, y, _color(ramp, step))


## A tinker's house of red brick, a gear on the gable and a copper pipe for a chimney.
func _house_cog() -> Image:
	var image: Image = _canvas(HOUSE)
	_bricks(image, Rect2i(12, 36, 56, 42), "brick")
	_roof(image, Rect2i(8, 10, 64, 28), "slate")
	_pipe(image, Vector2i(56, 26), 2, 3, "copper")
	_puff(image, Vector2(58, 4), 3.0, "steam")
	var gear: Image = _canvas(HOUSE)
	_gear(gear, Vector2(40, 24), 6.0, 10, "lampbrass")
	_outline(gear, _color("lampbrass", 0))
	_over(image, gear)
	_door(image, Rect2i(34, 58, 12, 20), "copper")
	_porthole(image, Vector2(22, 52), 4.5)
	_porthole(image, Vector2(58, 52), 4.5)
	_outline(image, _color("brick", 0))
	return image


## A house of iron plate, riveted like a boiler, with a little stack of its own.
func _house_plate() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(30, 78):
		for x: int in range(10, 70):
			var plate: bool = posmod(x - 10, 15) == 0 or posmod(y - 30, 12) == 0
			_dot(image, x, y, _color("gunmetal", 1 if plate else (3 if x < 40 else 2)))
	for y: int in range(31, 78, 12):
		_rivets(image, Vector2i(12, y + 1), Vector2i(68, y + 1), 3, "gunmetal")
	for y: int in range(12, 31):  # a low curved roof
		var half: float = 30.0 + 4.0 * sqrt(clampf((y - 12) / 18.0, 0.0, 1.0))
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			_dot(image, x, y, _color("greenbrass", 3 if y < 20 else 2))
	_block(image, Rect2i(18, 4, 7, 14), _color("soot", 2))
	_puff(image, Vector2(21, 3), 3.0, "soot")
	_door(image, Rect2i(34, 56, 12, 22), "gunmetal")
	_porthole(image, Vector2(22, 48), 5.0)
	_porthole(image, Vector2(58, 48), 5.0)
	_outline(image, _color("gunmetal", 0))
	return image


## An old boiler laid on its side with a door cut in the end. Warm in winter.
func _house_tank() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(26, 76):
		for x: int in range(6, 74):
			var v: float = (y - 51) / 25.0
			if absf(v) > 1.0:
				continue
			var step: int = 4 if v < -0.5 else (3 if v < 0.2 else 2)
			if posmod(x - 6, 17) == 0:
				step = 1
			_dot(image, x, y, _color("copper", step))
	for x: int in range(6, 74, 17):
		_rivets(image, Vector2i(x + 2, 30), Vector2i(x + 2, 72), 4, "copper")
	for x: int in [8, 70]:
		_block(image, Rect2i(x - 2, 72, 5, 6), _color("gunmetal", 2))
	_pipe(image, Vector2i(54, 28), 8, 3, "gunmetal")
	_puff(image, Vector2(55, 6), 3.0, "steam")
	_door(image, Rect2i(34, 56, 12, 20), "gunmetal")
	_porthole(image, Vector2(20, 46), 4.5)
	_porthole(image, Vector2(60, 46), 4.5)
	_outline(image, _color("copper", 0))
	return image


## A gas lamp of black iron with a little brass gear that winds it.
func _gaslamp() -> Image:
	var image: Image = _canvas(POLE)
	_branch(image, Vector2(24, 78), Vector2(24, 22), 1.8, 1.4, "gunmetal")
	_block(image, Rect2i(20, 74, 9, 4), _color("gunmetal", 1))
	_lamp(image, Vector2(24, 15), 6.0, [GLASS[1], GLOW, Color("fff8e0")])
	_block(image, Rect2i(17, 7, 15, 2), _color("gunmetal", 2))
	_block(image, Rect2i(17, 21, 15, 2), _color("gunmetal", 2))
	for x: int in [17, 30]:
		_block(image, Rect2i(x, 8, 2, 14), _color("gunmetal", 1))
	_block(image, Rect2i(21, 4, 7, 3), _color("lampbrass", 3))
	var gear: Image = _canvas(POLE)
	_gear(gear, Vector2(28, 40), 3.0, 8, "lampbrass")
	_over(image, gear)
	_outline(image, _color("gunmetal", 0))
	return image


## Tinwhistle's clock: it tells the time to the whole Reach, and the Reach does as it says.
func _town_clock() -> Image:
	var image: Image = _canvas(TALL)
	_bricks(image, Rect2i(22, 30, 36, 80), "brick")
	_bricks(image, Rect2i(16, 96, 48, 14), "brickrock")
	_roof(image, Rect2i(18, 2, 44, 22), "greenbrass")
	_block(image, Rect2i(18, 24, 44, 6), _color("lampbrass", 2))
	_lamp(
		image, Vector2(40, 44), 13.0, [_color("lampbrass", 2), _color("lampbrass", 4), Color.WHITE]
	)
	_lamp(image, Vector2(40, 44), 11.0, [Color("f4ecd8"), Color("f4ecd8"), Color("fffaf0")])
	for i: int in 12:
		var mark: Vector2 = Vector2.from_angle(i * TAU / 12.0) * 9.0
		_dot(image, 40 + roundi(mark.x), 44 + roundi(mark.y), _color("soot", 1))
	_branch(image, Vector2(40, 44), Vector2(40, 36), 1.0, 0.6, "soot")
	_branch(image, Vector2(40, 44), Vector2(46, 47), 1.0, 0.6, "soot")
	var gears: Image = _canvas(TALL)
	_gear(gears, Vector2(31, 70), 6.0, 10, "lampbrass")
	_gear(gears, Vector2(45, 76), 5.0, 8, "copper")
	_outline(gears, _color("lampbrass", 0))
	_over(image, gears)
	_door(image, Rect2i(34, 92, 12, 18), "copper")
	_outline(image, _color("brick", 0))
	return image


## The Tall Stack: the chimney of the first works, taller than anything else that stands.
func _tall_stack() -> Image:
	var image: Image = _canvas(TALL)
	for y: int in range(22, 110):
		var t: float = (y - 22) / 88.0
		var half: float = 8.0 + 10.0 * t
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var u: float = (x - 40) / half
			var row: int = (y - 22) / 4
			var mortar: bool = posmod(y - 22, 4) == 0 or posmod(x + row * 3, 7) == 0
			var band: bool = posmod(y - 22, 26) < 3
			var step: int = 4 if u < -0.4 else (3 if u < 0.3 else 2)
			if mortar:
				step = 1
			_dot(image, x, y, _color("clinker" if band else "brick", step))
	_block(image, Rect2i(28, 18, 25, 5), _color("soot", 2))
	_outline(image, _color("brick", 0))
	var smoke: Image = _canvas(TALL)
	for puff: Array in [[40, 12, 8.0], [50, 5, 7.0], [30, 4, 6.0], [60, 8, 5.0]]:
		_puff(smoke, Vector2(puff[0], puff[1]), puff[2], "soot")
	_outline(smoke, _color("soot", 0))
	_over(image, smoke)
	_door(image, Rect2i(34, 94, 12, 16), "gunmetal")
	return image


## The Great Wheel: the canal turns it, and it turns everything in Cogwater.
func _great_wheel() -> Image:
	var image: Image = _canvas(BIG)
	_bricks(image, Rect2i(84, 42, 52, 68), "brick")
	_roof(image, Rect2i(80, 18, 60, 26), "slate")
	_door(image, Rect2i(104, 88, 14, 22), "copper")
	_porthole(image, Vector2(96, 64), 5.0)
	_porthole(image, Vector2(126, 64), 5.0)
	var wheel: Image = _canvas(BIG)
	var hub: Vector2 = Vector2(46, 62)
	for y: int in BIG.y:
		for x: int in 96:
			var from: Vector2 = Vector2(x, y) - hub
			var d: float = from.length()
			var spoke: bool = posmod(int((from.angle() + TAU) / TAU * 48.0), 6) == 0
			if d < 42.0 and d > 37.0 or (d < 37.0 and spoke) or d < 6.0:
				_dot(wheel, x, y, _color("bark", 3 if from.y < 0 else 2))
			elif d < 45.0 and d >= 42.0 and posmod(int((from.angle() + TAU) * 30.0), 6) < 3:
				_dot(wheel, x, y, _color("bark", 4))  # the paddles
	_outline(wheel, _color("bark", 0))
	_over(image, wheel)
	_gear(image, hub, 6.0, 8, "lampbrass")
	_branch(image, hub, Vector2(84, 62), 2.0, 2.0, "gunmetal")
	for x: int in range(8, 86):  # the race of water under it
		for y: int in range(100, 108):
			if posmod(x * 3 + y * 7, 11) > 2:
				_dot(image, x, y, Color("3a74c0") if posmod(x + y, 5) > 0 else Color("bfe8f8"))
	return image


## The Foreman: a giant of the works, stopped mid-stride a long time ago. Workers built a
## ladder up its leg; they say if you put your ear to it you can hear it counting.
func _the_foreman() -> Image:
	var image: Image = _canvas(BIG)
	var body: Image = _canvas(BIG)
	_mound(body, Vector2(72, 46), Vector2(26, 22), "rustdust")
	_mound(body, Vector2(72, 18), Vector2(14, 12), "rustdust")
	_branch(body, Vector2(56, 60), Vector2(44, 108), 7.0, 6.0, "rustrock")
	_branch(body, Vector2(88, 60), Vector2(104, 100), 7.0, 6.0, "rustrock")
	_branch(body, Vector2(48, 36), Vector2(24, 70), 5.0, 4.0, "rustrock")
	_branch(body, Vector2(96, 36), Vector2(122, 54), 5.0, 4.0, "rustrock")
	_mound(body, Vector2(44, 106), Vector2(10, 4), "gunmetal")
	_mound(body, Vector2(106, 98), Vector2(10, 4), "gunmetal")
	_outline(body, _color("rustrock", 0))
	_over(image, body)
	_block(image, Rect2i(62, 14, 21, 6), _color("gunmetal", 1))  # the eye slit, dark
	_rivets(image, Vector2i(50, 40), Vector2i(94, 40), 4, "rustdust")
	_rivets(image, Vector2i(52, 56), Vector2i(92, 56), 4, "rustdust")
	var gear: Image = _canvas(BIG)
	_gear(gear, Vector2(72, 46), 9.0, 12, "lampbrass")
	_outline(gear, _color("lampbrass", 0))
	_over(image, gear)
	for y: int in range(64, 108, 4):  # the workers' ladder
		_block(image, Rect2i(36 + (108 - y) / 5, y, 10, 1), _color("bark", 4))
	return image


## The Boiler: the heart of the Reach. It has been getting hotter.
func _the_boiler() -> Image:
	var image: Image = _canvas(BIG)
	var tank: Image = _canvas(BIG)
	for y: int in range(20, 104):
		var t: float = (y - 20) / 84.0
		var half: float = 54.0 * sqrt(clampf(t * 3.0, 0.0, 1.0)) if t < 0.33 else 54.0
		for x: int in range(ceili(72 - half), floori(72 + half) + 1):
			var u: float = (x - 72) / maxf(half, 1.0)
			var step: int = 4 if u < -0.45 else (3 if u < 0.25 else 2)
			if posmod(y - 20, 14) == 0:
				step = 1
			_dot(tank, x, y, _color("copper", step))
	_outline(tank, _color("copper", 0))
	_over(image, tank)
	for y: int in range(34, 104, 14):
		_rivets(image, Vector2i(22, y + 1), Vector2i(122, y + 1), 4, "copper")
	for pipe: Array in [[30, 4, 4], [112, 10, 3], [96, 0, 3]]:
		var part: Image = _canvas(BIG)
		_pipe(part, Vector2i(pipe[0], 40), pipe[1], pipe[2], "gunmetal")
		_outline(part, _color("gunmetal", 0))
		_over(image, part)
	_block(image, Rect2i(56, 72, 32, 32), _color("gunmetal", 1))  # the firebox
	_lamp(image, Vector2(72, 90), 12.0, FIRE)
	for x: int in range(58, 88, 5):
		_block(image, Rect2i(x, 74, 2, 30), _color("gunmetal", 2))
	var steam: Image = _canvas(BIG)
	for puff: Array in [[30, 3, 5.0], [96, 2, 4.0], [104, 6, 5.0]]:
		_puff(steam, Vector2(puff[0], puff[1] + 3), puff[2], "steam")
	_over(image, steam)
	return image


## The Assembly's front: a long brick shed under a sawtooth roof, the line's great doors open
## a crack, and a cog over them that still turns.
func _assembly_hall() -> Image:
	var image: Image = _canvas(BIG)
	_bricks(image, Rect2i(10, 44, 124, 60), "brick")
	for tooth: int in 4:  # the sawtooth roof: a steep glazed face and a long slope
		var left: int = 10 + tooth * 31
		for y: int in range(18, 45):
			var t: float = (y - 18) / 26.0
			for x: int in range(left, left + 32):
				var u: float = (x - left) / 31.0
				if u < 1.0 - t * 1.0 and x > left + 8:
					continue
				var glass: bool = x <= left + 8
				var step: int = (
					(4 if posmod(y, 3) > 0 else 3) if glass else (2 if posmod(x, 4) else 1)
				)
				_dot(image, x, y, _color("lampbrass" if glass else "gunmetal", step))
	_block(image, Rect2i(8, 43, 128, 3), _color("gunmetal", 3))
	for x: int in [26, 118]:  # windows, lit
		_block(image, Rect2i(x - 7, 58, 14, 18), _color("gunmetal", 1))
		_block(image, Rect2i(x - 6, 59, 12, 16), GLOW)
		_block(image, Rect2i(x - 1, 59, 1, 16), _color("gunmetal", 2))
		_block(image, Rect2i(x - 6, 66, 12, 1), _color("gunmetal", 2))
	_door(image, Rect2i(54, 70, 36, 34), "gunmetal")
	_block(image, Rect2i(70, 70, 4, 34), _color("gunmetal", 0))
	_block(image, Rect2i(71, 72, 2, 30), Color("ff8a3a"))  # the crack: the line's own light
	var cog: Image = _canvas(BIG)
	_gear(cog, Vector2(72, 57), 8.0, 10, "lampbrass")
	_outline(cog, _color("lampbrass", 0))
	_over(image, cog)
	for pipe: Array in [[20, 2, 3], [124, 6, 3]]:
		var part: Image = _canvas(BIG)
		_pipe(part, Vector2i(pipe[0], 40), pipe[1] + 8, pipe[2], "gunmetal")
		_outline(part, _color("gunmetal", 0))
		_over(image, part)
	var steam: Image = _canvas(BIG)
	for puff: Array in [[20, 7, 5.0], [124, 11, 4.0], [129, 5, 3.0]]:
		_puff(steam, Vector2(puff[0], puff[1]), puff[2], "soot")
	_over(image, steam)
	_outline(image, _color("brick", 0))
	return image
