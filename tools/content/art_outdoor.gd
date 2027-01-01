extends RefCounted
## Open water for tools/build_art.gd (the open world, docs/OPEN_WORLD.md),
## blended "dual grid" terrain (see art_terrain.gd), one variant each:
##   row 24: water, row 37: bog water (Mirefen), row 39: lava (Ashen Ridge),
##   row 171: the Gullet's bile, 225: the Honeyed Door's honey, 226: the Rootvault's sap,
##   289: the Crownless Hall's wine, 277: open sky under the Skyfold's islands,
##   214: the night that has spilled in the Hundred Nights.
## Row 94: the boards of a pier (2), the posts under it, packed desert earth (2).
## A wet earth bank, a dark lip below the north shore, a light line along the
## others. Trees, rocks and plants are in art_scenery.gd; small props (fences,
## crops, signs) and the meadow enemies are pixel maps in
## assets/_source/art/outdoor.txt.

const TILE: int = 16
const WATER_ROW: int = 24
const BOG_ROW: int = 37
const LAVA_ROW: int = 39
const BILE_ROW: int = 171
const HONEY_ROW: int = 225
const SAP_ROW: int = 226
const WINE_ROW: int = 289
const SKY_ROW: int = 277
const NIGHT_ROW: int = 214
const BOARDS_ROW: int = 94
## The rock that hangs under a floating island's south edge: (depth * 4 + ends, row), where ends
## has 1 for a left end and 2 for a right end (land_builder places them).
const UNDERSIDE_ROW: int = 33
## Bank shadow, shallow rim, open water, ripple (scenery.gpl).
const WATER_KEYS: Array[String] = ["water0", "water3", "water2", "water4"]
const BOG_KEYS: Array[String] = ["mud0", "mud3", "mud2", "mud4"]
const LAVA_KEYS: Array[String] = ["lava0", "lava4", "lava2", "lava3"]
const BILE_KEYS: Array[String] = ["bile0", "bile1", "bile2", "bile3"]
const HONEY_KEYS: Array[String] = ["honey0", "honey1", "honey2", "honey3"]
const SAP_KEYS: Array[String] = ["sap0", "sap1", "sap2", "sap3"]
const WINE_KEYS: Array[String] = ["wine0", "wine1", "wine2", "wine3"]
const NIGHT_KEYS: Array[String] = ["night0", "night3", "night1", "night2"]
## Stars in the spilled night: x, y.
const STARS: Array[Vector2i] = [Vector2i(4, 9), Vector2i(12, 4), Vector2i(10, 13)]
## The island's underside (dark, earth), deep sky, sky, cloud (scenery.gpl).
const SKY_KEYS: Array[String] = ["6", "7", "sky1", "sky2"]
## Ripples: x, y, length.
const RIPPLES: Array[Vector3i] = [Vector3i(3, 5, 4), Vector3i(10, 12, 3)]

var _b: Object


func _init(builder: Object) -> void:
	_b = builder


func paint() -> void:
	for mask: int in 16:
		_water(mask, WATER_ROW, WATER_KEYS)
		_water(mask, BOG_ROW, BOG_KEYS)
		_water(mask, LAVA_ROW, LAVA_KEYS)
		_water(mask, BILE_ROW, BILE_KEYS)
		_water(mask, HONEY_ROW, HONEY_KEYS)
		_water(mask, SAP_ROW, SAP_KEYS)
		_water(mask, WINE_ROW, WINE_KEYS)
		_sky(mask)
		_water(mask, NIGHT_ROW, NIGHT_KEYS)
	for depth: int in 3:
		for ends: int in 4:
			_underside(depth, ends)
	for variant: int in 2:
		_boards(variant)
		_packed_earth(variant)
	_posts()


# --- Water ------------------------------------------------------------------------


## Water amount (0..1, edge at 0.5) at pixel (x, y) of the tile for `mask`.
func _field(mask: int, x: int, y: int) -> float:
	var u: float = (x + 0.5) / TILE
	var v: float = (y + 0.5) / TILE
	var top: float = lerpf(mask & 1, (mask >> 1) & 1, u)
	var bottom: float = lerpf((mask >> 2) & 1, (mask >> 3) & 1, u)
	var window: float = clampf(mini(x, TILE - 1 - x) / 3.0, 0.0, 1.0)
	window *= clampf(mini(y, TILE - 1 - y) / 3.0, 0.0, 1.0)
	return lerpf(top, bottom, v) + 0.14 * window * _b.call(&"wave", x, y, 31)


func _water(mask: int, row: int, keys: Array[String]) -> void:
	var slot: Vector2i = Vector2i(mask, row)
	for y: int in TILE:
		for x: int in TILE:
			var f: float = _field(mask, x, y)
			if f <= 0.5:
				# Wet earth along the shore, nothing further out.
				if f > 0.43:
					_b.call(&"put", slot, x, y, "7")
				else:
					_b.call(&"put_color", slot, x, y, Color(0, 0, 0, 0))
				continue
			var above: float = _field(mask, x, y - 2) if y >= 2 else 1.0
			var key: String
			if above <= 0.5:
				key = keys[0]  # the bank's shadow on the water
			elif f < 0.56:
				key = keys[1]  # shallow rim
			else:
				# Calm open water with two short ripples.
				key = keys[2]
				if row == NIGHT_ROW:
					key = keys[3] if Vector2i(x, y) in STARS else key
					_b.call(&"put", slot, x, y, key)
					continue
				for ripple: Vector3i in RIPPLES:
					if y == ripple.y and x >= ripple.x and x < ripple.x + ripple.z:
						key = keys[3]
			_b.call(&"put", slot, x, y, key)


## Open sky below an island's edge: under the north rim the island's underside of earth hangs
## down a few pixels, further out the sky is lighter, with a wisp of cloud.
func _sky(mask: int) -> void:
	var slot: Vector2i = Vector2i(mask, SKY_ROW)
	for y: int in TILE:
		for x: int in TILE:
			var f: float = _field(mask, x, y)
			if f <= 0.5:
				_b.call(&"put_color", slot, x, y, Color(0, 0, 0, 0))
				continue
			var key: String = SKY_KEYS[3]
			if y >= 1 and _field(mask, x, y - 1) <= 0.5:
				key = SKY_KEYS[1]
			elif y >= 3 and _field(mask, x, y - 3) <= 0.5:
				key = SKY_KEYS[0]
			elif y >= 6 and _field(mask, x, y - 6) <= 0.5:
				key = SKY_KEYS[2]
			_b.call(&"put", slot, x, y, key)


## How far (px, from the island's edge) the rock under it hangs at column `x` of a tile; it
## repeats every tile so neighbours meet, and narrows to a point at an end.
func _hang(x: int, ends: int) -> float:
	var u: float = (x + 0.5) / TILE * TAU
	var h: float = 30.0 + 5.0 * sin(u) + 3.0 * sin(3.0 * u + 1.0)
	if ends & 1:
		h *= pow(clampf((x + 0.5) / 15.0, 0.0, 1.0), 0.8)
	if ends & 2:
		h *= pow(clampf((TILE - x - 0.5) / 15.0, 0.0, 1.0), 0.8)
	return h


## One tile of an island's underside: earth and roots at the top, banded rock below, darker
## toward its jagged bottom, a root or two hanging out of it.
func _underside(depth: int, ends: int) -> void:
	var slot: Vector2i = Vector2i(depth * 4 + ends, UNDERSIDE_ROW)
	for y: int in TILE:
		for x: int in TILE:
			var h: float = _hang(x, ends)
			var at: int = y + depth * TILE
			var key: String = ""
			if at < h:
				key = "2"
				if at >= h - 1.0:
					key = "k"
				elif at >= h - 4.0:
					key = "1"
				elif at < 4:
					key = "6" if (x * 5 + at) % 7 == 0 else "7"
				elif (at + (x * 3) % 5) % 7 == 0:
					key = "1"
				elif x % 5 == 0 and at % 4 == 1:
					key = "3"
			elif ends == 0 and x in [3, 11] and at < h + 4.0 + (x % 3):
				key = "6"
			if key == "":
				_b.call(&"put_color", slot, x, y, Color(0, 0, 0, 0))
			else:
				_b.call(&"put", slot, x, y, key)


# --- Piers and roads -----------------------------------------------------------------


## Two boards running across the pier, a nail at each end.
func _boards(variant: int) -> void:
	var slot: Vector2i = Vector2i(variant, BOARDS_ROW)
	for y: int in TILE:
		for x: int in TILE:
			var row: int = y % 8
			var key: String = "l"
			if row == 7:
				key = "n"
			elif row == 0:
				key = "j"
			elif row == 6 or _b.call(&"hash01", x / 4, y + variant * 40, 71) < 0.16:
				key = "m"
			if row == 3 and x == (3 if variant == 0 else 12):
				key = "n"
			# The joint where one board ends.
			if x == [5, 11][variant] and y / 8 == variant and row != 7:
				key = "n"
			_b.call(&"put", slot, x, y, key)


## The pier's south edge over the water: a beam, two posts and its shade.
func _posts() -> void:
	var slot: Vector2i = Vector2i(2, BOARDS_ROW)
	for y: int in TILE:
		for x: int in TILE:
			var post: bool = x in [2, 3, 4, 11, 12, 13] and y < 11
			if y < 3:
				_b.call(&"put", slot, x, y, "m" if y < 2 else "n")
			elif post:
				_b.call(&"put", slot, x, y, "l" if x in [2, 11] else ("m" if x in [3, 12] else "n"))
			else:
				_b.call(&"put_color", slot, x, y, Color(0.08, 0.04, 0.12, 0.32 if y < 8 else 0.0))


## Trodden desert ground: paler than the earth of the Hearthlands.
func _packed_earth(variant: int) -> void:
	var slot: Vector2i = Vector2i(3 + variant, BOARDS_ROW)
	for y: int in TILE:
		for x: int in TILE:
			var key: String = "9"
			if _b.call(&"hash01", x / 3, y / 2, 73 + variant) < 0.07:
				key = "0"
			if variant == 1 and _b.call(&"hash01", x / 2, y / 2, 74) < 0.05:
				key = "8"
			_b.call(&"put", slot, x, y, key)
