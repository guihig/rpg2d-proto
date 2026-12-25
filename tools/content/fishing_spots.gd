extends RefCounted
## Finds where ripples can show (FishingWater) for the map builders: a water cell and,
## a cell or two away in a straight line, ground the hero can walk to. A layout's
## FISHING rows are [kind (data/gathering/<kind>.tres), water, ripples, rect]; the
## builder says which cells that water has.

## Cells between two spots of one water.
const APART: float = 5.0
## Spots kept for each ripple, so it has somewhere to move.
const PER_RIPPLE: int = 4
## Nobody casts in the middle of an enemy camp.
const CAMP_ROOM: float = 5.0
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
const TILE: float = 16.0


## [[water cell, stand cell], ..] inside `rect`. `water` and `ground` are sets of cells.
static func find(
	water: Dictionary, ground: Dictionary, rect: Rect2i, ripples: int, camps: Array[Vector2i]
) -> Array[Array]:
	var found: Array[Array] = []
	# Two cells out first: there the rings are clear of the bank.
	for reach: int in [2, 1]:
		for y: int in range(rect.position.y, rect.end.y):
			for x: int in range(rect.position.x, rect.end.x):
				var cell: Vector2i = Vector2i(x, y)
				var spot: Array = _spot(cell, reach, water, ground, camps)
				if not spot.is_empty():
					found.append(spot)
		found.sort_custom(func(a: Array, b: Array) -> bool: return hash(a[0]) < hash(b[0]))
		var picked: Array[Array] = _spread(found, ripples * PER_RIPPLE)
		if picked.size() > ripples or reach == 1:
			return picked
	return []


## Every cell of `open` that can be walked to from `start`.
static func reachable(start: Vector2i, open: Callable) -> Dictionary:
	var seen: Dictionary = {start: true}
	var edge: Array[Vector2i] = [start]
	while not edge.is_empty():
		var cell: Vector2i = edge.pop_back()
		for side: Vector2i in SIDES:
			var next: Vector2i = cell + side
			if not seen.has(next) and open.call(next):
				seen[next] = true
				edge.append(next)
	return seen


## The properties of a FishingWater node in a scene file.
static func lines(ripples: int, spots: Array[Array]) -> Array[String]:
	return [
		"count = %d" % ripples,
		"spots = %s" % _points(spots, 0),
		"stands = %s" % _points(spots, 1),
	]


static func _spot(
	cell: Vector2i, reach: int, water: Dictionary, ground: Dictionary, camps: Array[Vector2i]
) -> Array:
	if not water.has(cell):
		return []
	for side: Vector2i in SIDES:
		var stand: Vector2i = cell + side * reach
		if not ground.has(stand) or (reach == 2 and not water.has(cell + side)):
			continue
		var near_camp: Callable = func(c: Vector2i) -> bool:
			return Vector2(c).distance_to(Vector2(stand)) < CAMP_ROOM
		if not camps.any(near_camp):
			return [cell, stand]
	return []


static func _spread(found: Array[Array], most: int) -> Array[Array]:
	var picked: Array[Array] = []
	for spot: Array in found:
		var crowded: Callable = func(other: Array) -> bool:
			return Vector2(other[0]).distance_to(Vector2(spot[0])) < APART
		if picked.size() < most and not picked.any(crowded):
			picked.append(spot)
	return picked


static func _points(spots: Array[Array], which: int) -> String:
	var parts: PackedStringArray = []
	for spot: Array in spots:
		var at: Vector2 = Vector2(spot[which] as Vector2i) * TILE + Vector2(TILE, TILE) / 2.0
		parts.append("%d, %d" % [at.x, at.y])
	return "PackedVector2Array(%s)" % ", ".join(parts)
