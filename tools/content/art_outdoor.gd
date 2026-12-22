extends RefCounted
## Outdoor art for tools/build_art.gd (the open world, docs/OPEN_WORLD.md):
##   row 24: water over earth, blended "dual grid" terrain (see art_terrain.gd);
##           one variant. A wet earth bank and a dark lip below the north shore.
##   rows 26–28: trees (2×3 slots: oak (0,26), round oak (2,26), pine (4,26)),
##           bush (6,26), rock (8,26), stump (9,26).
##   row 29: Whisperwood trees (2×3): dark oak (0,29), dead tree (2,29).
##   row 37: bog water over earth (Mirefen; murky green, one variant).
##   rows 33–35: Mirefen willow (2×3) at (0,33).
##   row 39: lava over earth (Ashen Ridge; one variant).
##   rows 42–44: burnt tree (2×3) at (0,42).
## Trees and the like are built from shaded shapes with PuppetRenderer.prop.
## Small props (flowers, fences, crops, cave mouth) and the meadow enemies are
## pixel maps in assets/_source/art/outdoor.txt.

const TILE: int = 16
const WATER_ROW: int = 24
const BOG_ROW: int = 37
## Water keys: bank shadow, shallow rim, open water, glint.
const WATER_KEYS: String = "bcBc"
const BOG_KEYS: String = "gGtG"
const LAVA_ROW: int = 39
const LAVA_KEYS: String = "rYRz"
const OAK: Vector2i = Vector2i(0, 26)
const ROUND_OAK: Vector2i = Vector2i(2, 26)
const PINE: Vector2i = Vector2i(4, 26)
const BUSH: Vector2i = Vector2i(6, 26)
const ROCK: Vector2i = Vector2i(8, 26)
const STUMP: Vector2i = Vector2i(9, 26)
const DARK_OAK: Vector2i = Vector2i(0, 29)
const DEAD_TREE: Vector2i = Vector2i(2, 29)
const WILLOW: Vector2i = Vector2i(0, 33)
const BURNT_TREE: Vector2i = Vector2i(0, 42)
const LEAVES: String = "gGhH"
const BARK: String = "nml"

var _b: Object


func _init(builder: Object) -> void:
	_b = builder


func paint(atlas: Image) -> void:
	for mask: int in 16:
		_water(mask, WATER_ROW, WATER_KEYS)
		_water(mask, BOG_ROW, BOG_KEYS)
		_water(mask, LAVA_ROW, LAVA_KEYS)
	var renderer: PuppetRenderer = PuppetRenderer.new()
	_blit(atlas, renderer.prop(_oak(), Vector2i(32, 48)), OAK)
	_blit(atlas, renderer.prop(_round_oak(), Vector2i(32, 48)), ROUND_OAK)
	_blit(atlas, renderer.prop(_pine(), Vector2i(32, 48)), PINE)
	_blit(atlas, renderer.prop(_bush(), Vector2i(16, 16)), BUSH)
	_blit(atlas, renderer.prop(_rock(), Vector2i(16, 16)), ROCK)
	_blit(atlas, renderer.prop(_stump(), Vector2i(16, 16)), STUMP)
	_blit(atlas, renderer.prop(_dark_oak(), Vector2i(32, 48)), DARK_OAK)
	_blit(atlas, renderer.prop(_dead_tree(), Vector2i(32, 48)), DEAD_TREE)
	_blit(atlas, renderer.prop(_willow(), Vector2i(32, 48)), WILLOW)
	_blit(atlas, renderer.prop(_burnt_tree(), Vector2i(32, 48)), BURNT_TREE)


func _blit(atlas: Image, image: Image, slot: Vector2i) -> void:
	atlas.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), slot * TILE)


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


func _water(mask: int, row: int, keys: String) -> void:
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
				# Calm open water with a few darker patches and rare glints.
				key = keys[2]
				if _b.call(&"hash01", x / 2, y, 35) < 0.04 and y % 5 == 2:
					key = keys[3]
			_b.call(&"put", slot, x, y, key)


# --- Props (PuppetParts shapes) ---------------------------------------------------------


func _trunk(top: float, radius: float) -> Array[Dictionary]:
	return [
		PuppetParts.limb(
			"trunk", 0, [Vector2(16, 46), Vector2(16, top)], Vector2(radius, radius - 0.6), BARK
		),
		PuppetParts.ball("roots", 1, Vector2(16, 45.5), Vector2(radius + 2.5, 1.6), BARK),
	]


func _oak() -> Array[Dictionary]:
	var parts: Array[Dictionary] = _trunk(26.0, 3.0)
	for blob: Array in [
		[Vector2(10, 24), Vector2(7, 6)],
		[Vector2(22, 24), Vector2(7.5, 6)],
		[Vector2(16, 18), Vector2(12, 10)],
		[Vector2(11, 12), Vector2(7, 6)],
		[Vector2(20, 10), Vector2(7.5, 6.5)],
	]:
		parts.append(PuppetParts.ball("leaves", 10 + parts.size(), blob[0], blob[1], LEAVES))
	return parts


## Whisperwood's old trees: a wide, dark crown hanging low.
func _dark_oak() -> Array[Dictionary]:
	var parts: Array[Dictionary] = _trunk(28.0, 3.4)
	for blob: Array in [
		[Vector2(8, 22), Vector2(7, 6)],
		[Vector2(24, 22), Vector2(7, 6)],
		[Vector2(16, 17), Vector2(13, 10)],
		[Vector2(10, 10), Vector2(7, 6)],
		[Vector2(21, 9), Vector2(8, 6.5)],
		[Vector2(15, 5), Vector2(6, 4.5)],
	]:
		parts.append(PuppetParts.ball("leaves", 10 + parts.size(), blob[0], blob[1], "kgGh"))
	return parts


## Mirefen's willow: a leaning trunk under a drooping, grey-green crown with
## long hanging strands.
func _willow() -> Array[Dictionary]:
	var parts: Array[Dictionary] = _trunk(22.0, 3.0)
	for blob: Array in [
		[Vector2(16, 14), Vector2(12, 7)],
		[Vector2(9, 12), Vector2(6, 5)],
		[Vector2(23, 12), Vector2(6, 5)],
		[Vector2(16, 8), Vector2(8, 5)],
	]:
		parts.append(PuppetParts.ball("crown", 10 + parts.size(), blob[0], blob[1], "gGh"))
	for x: float in [5.0, 9.0, 13.0, 19.0, 23.0, 27.0]:
		var drop: float = 26.0 + fmod(x * 7.0, 6.0)
		parts.append(
			PuppetParts.limb(
				"strand",
				20 + parts.size(),
				[Vector2(x, 15), Vector2(x, drop)],
				Vector2(1.1, 0.8),
				"gG"
			)
		)
	return parts


## Ashen Ridge: a charred trunk with a few stubby, blackened branches.
func _burnt_tree() -> Array[Dictionary]:
	var parts: Array[Dictionary] = [
		PuppetParts.limb("trunk", 0, [Vector2(16, 46), Vector2(16, 16)], Vector2(3.0, 2.2), "K12"),
		PuppetParts.ball("roots", 1, Vector2(16, 45.5), Vector2(5.0, 1.6), "K12"),
	]
	for branch: Array in [
		[Vector2(16, 26), Vector2(9, 18), 1.3],
		[Vector2(16, 22), Vector2(23, 14), 1.2],
		[Vector2(16, 17), Vector2(13, 9), 1.0],
	]:
		parts.append(
			PuppetParts.limb(
				"branch", 5, [branch[0], branch[1]], Vector2(branch[2], branch[2] * 0.7), "K12"
			)
		)
	return parts


## Bare and twisted: a trunk and a few branches.
func _dead_tree() -> Array[Dictionary]:
	var parts: Array[Dictionary] = _trunk(14.0, 2.8)
	for branch: Array in [
		[Vector2(16, 24), Vector2(7, 14), 1.4],
		[Vector2(16, 20), Vector2(25, 11), 1.3],
		[Vector2(16, 15), Vector2(12, 5), 1.1],
		[Vector2(8, 15), Vector2(4, 12), 0.9],
		[Vector2(23, 13), Vector2(27, 7), 0.9],
	]:
		parts.append(
			PuppetParts.limb(
				"branch", 5, [branch[0], branch[1]], Vector2(branch[2], branch[2] * 0.7), BARK
			)
		)
	return parts


func _round_oak() -> Array[Dictionary]:
	var parts: Array[Dictionary] = _trunk(28.0, 2.6)
	parts.append(PuppetParts.ball("leaves", 10, Vector2(16, 19), Vector2(13, 12.5), LEAVES))
	parts.append(PuppetParts.ball("leaves", 11, Vector2(13, 14), Vector2(7, 6), LEAVES))
	# A few red fruits.
	for at: Vector2 in [Vector2(9, 20), Vector2(21, 16), Vector2(17, 26), Vector2(23, 23)]:
		parts.append(PuppetParts.ball("fruit", 20, at, Vector2(1.6, 1.6), "rRq", {"seam": false}))
	return parts


func _pine() -> Array[Dictionary]:
	var parts: Array[Dictionary] = _trunk(36.0, 2.4)
	var tiers: Array[Array] = [
		[Vector2(16, 20), Vector2(16, 40), Vector2(3, 14)],
		[Vector2(16, 11), Vector2(16, 30), Vector2(2, 11)],
		[Vector2(16, 3), Vector2(16, 20), Vector2(0.5, 8)],
	]
	for tier: Array in tiers:
		parts.append(
			PuppetParts.cone("needles", 10 + parts.size(), [tier[0], tier[1]], tier[2], "kgG", 2.0)
		)
	return parts


func _bush() -> Array[Dictionary]:
	return [
		PuppetParts.ball("leaves", 0, Vector2(4.5, 10), Vector2(4, 3.5), LEAVES),
		PuppetParts.ball("leaves", 1, Vector2(11.5, 10), Vector2(4, 3.5), LEAVES),
		PuppetParts.ball("leaves", 2, Vector2(8, 9), Vector2(6, 5), LEAVES),
	]


func _rock() -> Array[Dictionary]:
	return [
		PuppetParts.ball("stone", 0, Vector2(10.5, 11), Vector2(4, 3), "2345"),
		PuppetParts.ball("stone", 1, Vector2(6.5, 10), Vector2(5.5, 4.5), "12345"),
	]


func _stump() -> Array[Dictionary]:
	return [
		PuppetParts.limb("trunk", 0, [Vector2(8, 13), Vector2(8, 9)], Vector2(4.5, 4.5), BARK),
		PuppetParts.ball("cut", 1, Vector2(8, 8), Vector2(4.5, 2.2), "l9j0", {"seam": false}),
	]
