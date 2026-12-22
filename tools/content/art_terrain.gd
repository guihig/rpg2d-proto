extends RefCounted
## Blended terrain transitions for tools/build_art.gd ("dual grid" autotiling).
##
## A transition layer sits half a tile up-left of the map. Each of its tiles
## covers the corner between four map cells, and its look depends on which of
## those four cells hold the terrain: 16 cases, one tile each, in one atlas row
## (column = mask: top-left 1, top-right 2, bottom-left 4, bottom-right 8).
## The edge follows a smooth field (corners blended + wrapping noise), so
## neighbouring tiles always meet without seams and edges look organic.
##   rows 12 / 17: rock over floor (cliff face on the south side, soft shadow)
##   rows 13 / 18: cobblestones over earth (loose stones along the edge)
##   rows 14 / 19: grass over earth (tufts, a dark overhang and a soft shadow)
##   row 36: marsh moss over earth (Mirefen's grass; one variant)
##   row 38: ash over earth (Ashen Ridge's ground; grey, ember specks)
##   row 40: ashen plateau (Ashen Ridge's cliffs: the plateau with an ash top)
##   row 25: grassy plateau over earth (the outdoor cliffs: rock's cliff face
##           with grass on top instead of dark cave rock; one variant)
## Each terrain has two variants (VARIANT_OFFSET rows apart) with different
## noise. The noise fades out near tile borders, so any variant meets any other
## without a seam and the painter can mix them freely.
## The map generators place these with tools/content/terrain_painter.gd.

const TILE: int = 16
const ROCK_ROW: int = 12
const COBBLE_ROW: int = 13
const GRASS_ROW: int = 14
const VARIANT_OFFSET: int = 5
const VARIANTS: int = 2
const PLATEAU_ROW: int = 25
const MOSS_ROW: int = 36
const ASH_ROW: int = 38
const ASH_PLATEAU_ROW: int = 40
## Plateau tops: [ramp, edge lip, speck].
const MEADOW_TOP: Array[String] = ["gGh", "g", "H"]
const ASH_TOP: Array[String] = ["234", "1", "q"]
const CLIFF: int = 8

var _b: Object
var _salt: int = 0
## Painting the plateau: rock's top surface becomes grass.
var _grassy: bool = false
var _top: Array[String] = MEADOW_TOP


func _init(builder: Object) -> void:
	_b = builder


func paint() -> void:
	for variant: int in VARIANTS:
		_salt = variant * 100
		var shift: int = variant * VARIANT_OFFSET
		for mask: int in 16:
			_rock(Vector2i(mask, ROCK_ROW + shift), mask)
			_cobble(mask, shift)
			_grass(mask, shift)
	_salt = 0
	_grassy = true
	for mask: int in 16:
		_rock(Vector2i(mask, PLATEAU_ROW), mask)
		_grass(mask, MOSS_ROW - GRASS_ROW, "gGG", "y")
		_grass(mask, ASH_ROW - GRASS_ROW, "234", "q", "1", "3")
	_top = ASH_TOP
	for mask: int in 16:
		_rock(Vector2i(mask, ASH_PLATEAU_ROW), mask)
	_top = MEADOW_TOP
	_grassy = false


## Terrain amount (0..1, edge at 0.5) at pixel (x, y) of the tile for `mask`.
func _field(mask: int, x: int, y: int, salt: int, amp: float) -> float:
	var u: float = (x + 0.5) / TILE
	var v: float = (y + 0.5) / TILE
	var top: float = lerpf(mask & 1, (mask >> 1) & 1, u)
	var bottom: float = lerpf((mask >> 2) & 1, (mask >> 3) & 1, u)
	# Noise is 0 on the border pixels and fades in over 3 px, so neighbouring
	# tiles (and variants) always line up.
	var window: float = clampf(mini(x, TILE - 1 - x) / 3.0, 0.0, 1.0)
	window *= clampf(mini(y, TILE - 1 - y) / 3.0, 0.0, 1.0)
	return lerpf(top, bottom, v) + amp * window * _b.call(&"wave", x, y, salt + _salt)


func _inside(mask: int, x: int, y: int, salt: int, amp: float) -> bool:
	if x < 0 or y < 0 or x >= TILE or y >= TILE:
		return false
	return _field(mask, x, y, salt, amp) > 0.5


func _shadow(amount: float) -> Color:
	return Color(0.08, 0.04, 0.12, amount)


# --- Rock ------------------------------------------------------------------------


func _rock(slot: Vector2i, mask: int) -> void:
	for y: int in TILE:
		for x: int in TILE:
			if _inside(mask, x, y, 1, 0.16):
				_b.call(&"put", slot, x, y, _rock_key(mask, x, y))
				continue
			# Floor: soft shadow below the rock, a faint one along its sides.
			var above: int = _distance(mask, x, y, Vector2i.UP, 6)
			var side: int = mini(
				_distance(mask, x, y, Vector2i.LEFT, 2), _distance(mask, x, y, Vector2i.RIGHT, 2)
			)
			var amount: float = 0.0
			if above > 0:
				amount = 0.5 * (1.0 - (above - 1) / 6.0)
			if side > 0:
				amount = maxf(amount, 0.22 / side)
			_b.call(&"put_color", slot, x, y, _shadow(amount))


func _rock_key(mask: int, x: int, y: int) -> String:
	var below: int = _distance(mask, x, y, Vector2i.DOWN, CLIFF)
	if below > 0:
		# Cliff face: darker toward its foot, strata every few pixels, lit top.
		if (
			not _inside(mask, x, y - 1, 1, 0.16)
			or _distance(mask, x, y - 1, Vector2i.DOWN, CLIFF) == 0
		):
			return "5"
		var tone: float = 0.15 + 0.75 * (below / float(CLIFF))
		if (y + int(2.0 * _b.call(&"wave", x, 0, 2))) % 4 == 0:
			tone -= 0.3
		return _b.call(&"ramp_key", "1234", tone, x, y, true)
	if _grassy:
		return _plateau_top_key(mask, x, y)
	# Top surface: dark rock with soft patches; lit rim on edges facing up/left.
	if not _inside(mask, x, y - 1, 1, 0.16) or not _inside(mask, x - 1, y, 1, 0.16):
		if _touches_floor(mask, x, y):
			return "3"
	if not _inside(mask, x + 1, y, 1, 0.16) and _touches_floor(mask, x, y):
		return "2"
	return _b.call(&"ramp_key", "KK1", 0.35 + 0.3 * _b.call(&"wave", x, y, 21), x, y, true)


## Plateau top: meadow grass, a light lip where it meets the cliff or the edge.
func _plateau_top_key(mask: int, x: int, y: int) -> String:
	if _distance(mask, x, y, Vector2i.DOWN, CLIFF + 1) == CLIFF + 1:
		return _top[2]
	if _touches_floor(mask, x, y):
		return _top[1]  # a dark lip so the plateau's edge reads against the ground
	var tone: float = 0.45 + 0.3 * _b.call(&"wave", x, y, 6)
	if _b.call(&"hash01", x, y, 13) < 0.05:
		return _top[2]
	return _b.call(&"ramp_key", _top[0], tone, x, y, true)


## True if the pixel is at the tile's open edge rather than the tile border.
func _touches_floor(mask: int, x: int, y: int) -> bool:
	for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var n: Vector2i = Vector2i(x, y) + d
		if (
			n.x >= 0
			and n.y >= 0
			and n.x < TILE
			and n.y < TILE
			and not _inside(mask, n.x, n.y, 1, 0.16)
		):
			return true
	return false


## Steps from (x, y) in `dir` to the nearest pixel on the other side of the edge
## (rock <-> floor), up to `limit`; 0 if none within the tile.
func _distance(mask: int, x: int, y: int, dir: Vector2i, limit: int) -> int:
	var start: bool = _inside(mask, x, y, 1, 0.16)
	for step: int in range(1, limit + 1):
		var p: Vector2i = Vector2i(x, y) + dir * step
		if p.x < 0 or p.y < 0 or p.x >= TILE or p.y >= TILE:
			return 0
		if _inside(mask, p.x, p.y, 1, 0.16) != start:
			return step
	return 0


# --- Cobblestones ------------------------------------------------------------------


func _cobble(mask: int, shift: int) -> void:
	var slot: Vector2i = Vector2i(mask, COBBLE_ROW + shift)
	for y: int in TILE:
		for x: int in TILE:
			var f: float = _field(mask, x, y, 3, 0.2)
			var key: String = _b.call(&"cobble_key", x, y)
			if f > 0.5:
				_b.call(&"put", slot, x, y, key)
			elif f > 0.36 and key != "7" and _b.call(&"hash01", x / 3, y / 3, 9) < 0.45:
				# Loose stones scattered just past the edge.
				_b.call(&"put", slot, x, y, key)
			else:
				_b.call(&"put", slot, x, y, ".")


# --- Grass -------------------------------------------------------------------------


func _grass(
	mask: int,
	shift: int,
	ramp: String = "gGh",
	speck: String = "H",
	lip: String = "g",
	tuft: String = "G"
) -> void:
	var slot: Vector2i = Vector2i(mask, GRASS_ROW + shift)
	for y: int in TILE:
		for x: int in TILE:
			var f: float = _field(mask, x, y, 5, 0.22)
			if f > 0.5:
				var below: float = _field(mask, x, y + 1, 5, 0.22) if y < TILE - 1 else f
				var tone: float = 0.45 + 0.3 * _b.call(&"wave", x, y, 6 + _salt)
				var key: String = _b.call(&"ramp_key", ramp, tone, x, y, true)
				if below <= 0.5:
					key = lip  # overhang: dark lip on the south edge
				elif _b.call(&"hash01", x, y, 11 + _salt) < 0.05:
					key = speck
				_b.call(&"put", slot, x, y, key)
			elif f > 0.42 and x % 3 == 1 and _field(mask, x, y + 1, 5, 0.22) > 0.5:
				# Tufts poking out of the top edge.
				_b.call(&"put", slot, x, y, tuft)
			else:
				var above: float = _field(mask, x, y - 2, 5, 0.22) if y >= 2 else 0.0
				_b.call(&"put_color", slot, x, y, _shadow(0.28 if above > 0.5 else 0.0))
