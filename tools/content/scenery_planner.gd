extends RefCounted
## Shapes the outdoor cliffs and places trees, props and plants for
## tools/build_world.gd. It reads the builder's finished cell sets (rock,
## water, path, field, grass) and the style of each cell, so it works on any
## layout. The rules that keep the scenery from running into itself:
##   - Rock is at least MIN_TALL × MIN_WIDE cells, so every cliff has room for
##     its two-row face and a top.
##   - Around everything placed by hand there is open ground (_clear_spots).
##   - An entrance always sits in a flat stretch of cliff face: if the layout
##     has no hill there, one is raised (_seat_entrances).
##   - A tree or prop never covers a cliff face, a path, a field, water or
##     anything placed by hand; trees on a plateau stay inside its edge.
##   - Nothing stands where a tree or prop would hide it.

const Scenery = preload("res://tools/content/scenery_sheet.gd")
const FACE_ROWS: int = 2
const MIN_TALL: int = 4
const MIN_WIDE: int = 3
## The hill raised around an entrance: columns to each side, rows up.
const HILL_SIDE: int = 5
const HILL_ROWS: int = 6
## Open ground in front of an entrance: columns to each side, rows down.
const APRON: Vector2i = Vector2i(3, 4)
const HIGHLAND_TREES: float = 0.4

## Rock cells that show the cliff's top / its face.
var tops: Dictionary = {}
var faces: Dictionary = {}
## Tree cells (also drawn on the map picture).
var trees: Dictionary = {}
## Cells that must stay in view: no tree or prop may cover them.
var keep: Dictionary = {}
## Cells with a prop on them, and cells hidden behind a tree or prop.
var used: Dictionary = {}
var hidden: Dictionary = {}
var _b: Object
var _layout: Object
var _noise: FastNoiseLite = FastNoiseLite.new()
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(builder: Object, layout: Object) -> void:
	_b = builder
	_layout = layout
	_noise.seed = layout.SEED + 1
	_noise.frequency = 0.11
	_rng.seed = layout.SEED


func _cells(name: StringName) -> Dictionary:
	return _b.get(name)


# --- Cliffs ------------------------------------------------------------------------------


## Cleans up the builder's rock and splits it into tops and faces. Call it when
## rock, water and paths are final, before the grass is planned.
func shape_cliffs() -> void:
	_clear_spots()
	_seat_entrances()
	_drop_thin_rock()
	var rock: Dictionary = _cells(&"rock")
	for cell: Vector2i in rock:
		var face: bool = false
		for down: int in range(1, FACE_ROWS + 1):
			face = face or not _is_rock(cell + Vector2i(0, down))
		if face:
			faces[cell] = true
		else:
			tops[cell] = true


## `ground` plus the rock cells beside it, for painting: the ground runs on
## under the cliffs, so no bare edge shows around them.
func under_cliffs(ground: Dictionary) -> Dictionary:
	var out: Dictionary = ground.duplicate()
	for cell: Vector2i in _cells(&"rock"):
		if _near(ground, cell, 1):
			out[cell] = true
	return out


## Rock, or past the edge of the world.
func _is_rock(cell: Vector2i) -> bool:
	return _cells(&"rock").has(cell) or not (_b.get(&"world") as Rect2i).has_point(cell)


## Everything placed by hand (entrances aside): the cells it stands on.
func spots() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for entry: Dictionary in _layout.WAYSTONES + _layout.LANDMARKS:
		out.append(entry.cell)
	for entry: Array in _layout.PROPS + _layout.GATHER:
		out.append(entry[0])
	for npc: Dictionary in _layout.NPCS:
		out.append(Vector2i(((npc.pos as Vector2) / Scenery.TILE).floor()))
	out.append_array(_b.get(&"signs"))
	for house: Array in _layout.HOUSES:
		out.append_array(Scenery.footprint(house[1], house[0]))
	return out


func _clear_spots() -> void:
	var rock: Dictionary = _cells(&"rock")
	for spot: Vector2i in spots():
		for y: int in range(-1, 2):
			for x: int in range(-1, 2):
				rock.erase(spot + Vector2i(x, y))


func _seat_entrances() -> void:
	var rock: Dictionary = _cells(&"rock")
	for gate: Dictionary in _layout.ENTRANCES:
		if gate.has("house"):
			continue
		var door: Vector2i = gate.cell
		for x: int in range(-HILL_SIDE, HILL_SIDE + 1):
			# Rounded shoulders: the outer columns are shorter.
			var rows: int = HILL_ROWS - maxi(0, absi(x) - HILL_SIDE + 2)
			for up: int in rows:
				var cell: Vector2i = door + Vector2i(x, -up)
				rock[cell] = true
				for other: StringName in [&"water", &"pools", &"path", &"cobbles", &"field"]:
					_cells(other).erase(cell)
		for x: int in range(-APRON.x, APRON.x + 1):
			for down: int in range(1, APRON.y + 1):
				rock.erase(door + Vector2i(x, down))
				_cells(&"water").erase(door + Vector2i(x, down))
				_cells(&"pools").erase(door + Vector2i(x, down))
		# Worn ground on the doorstep, so the road always reaches the door.
		for x: int in range(-1, 2):
			for down: int in range(1, 3):
				_cells(&"path")[door + Vector2i(x, down)] = true


func _drop_thin_rock() -> void:
	var rock: Dictionary = _cells(&"rock")
	for i: int in 8:
		var thin: Array[Vector2i] = []
		for cell: Vector2i in rock:
			if (
				_run(cell, Vector2i.DOWN, MIN_TALL) < MIN_TALL
				or _run(cell, Vector2i.RIGHT, MIN_WIDE) < MIN_WIDE
			):
				thin.append(cell)
		if thin.is_empty():
			return
		for cell: Vector2i in thin:
			rock.erase(cell)


## How many rock cells line up through `cell` along `dir`, up to `limit`.
func _run(cell: Vector2i, dir: Vector2i, limit: int) -> int:
	var count: int = 1
	for side: Vector2i in [dir, -dir]:
		var at: Vector2i = cell + side
		while count < limit and _is_rock(at):
			count += 1
			at += side
	return count


# --- Placement -----------------------------------------------------------------------------


## Paints trees, props and plants. `layers`: props, decor, shadows.
func paint(props: TileMapLayer, decor: TileMapLayer, shadows: TileMapLayer) -> void:
	_plan_keep()
	for spot: Array in _layout.PROPS:
		if spot[1] is Vector2i:
			props.set_cell(spot[0], 0, spot[1])
			continue
		var sprite: StringName = _variant(spot[1])
		if Scenery.kind(sprite) == Scenery.Kind.DECOR:
			# Placed plants lie flat on the ground like the planner's own: no shadow.
			decor.set_cell(spot[0], Scenery.SOURCE, Scenery.slot(sprite))
			used[spot[0]] = true
		else:
			_stand(props, shadows, spot[0], sprite)
	var world: Rect2i = _b.get(&"world")
	# Trees first, over the whole map: what they hide stays empty.
	for y: int in range(world.position.y, world.end.y):
		for x: int in range(world.position.x, world.end.x):
			_try_tree(props, shadows, Vector2i(x, y))
	for y: int in range(world.position.y, world.end.y):
		for x: int in range(world.position.x, world.end.x):
			_try_plants(props, decor, shadows, Vector2i(x, y))


func _plan_keep() -> void:
	for cells: StringName in [&"path", &"cobbles", &"field", &"water"]:
		keep.merge(_cells(cells))
	keep.merge(_cells(&"pier"))
	keep.merge(faces)
	for house: Array in _layout.HOUSES:
		var picture: Rect2i = Scenery.picture_cells(house[1], house[0])
		for y: int in range(picture.position.y, picture.end.y):
			for x: int in range(picture.position.x, picture.end.x):
				keep[Vector2i(x, y)] = true
	for spot: Vector2i in spots():
		used[spot] = true
		for y: int in range(-1, 2):
			for x: int in range(-1, 2):
				keep[spot + Vector2i(x, y)] = true
	for gate: Dictionary in _layout.ENTRANCES:
		if gate.has("house"):
			continue
		for y: int in range(-FACE_ROWS, APRON.y + 1):
			for x: int in range(-APRON.x, APRON.x + 1):
				keep[(gate.cell as Vector2i) + Vector2i(x, y)] = true


func _try_tree(props: TileMapLayer, shadows: TileMapLayer, cell: Vector2i) -> void:
	var highland: bool = tops.has(cell)
	if highland:
		if not tops.has(cell + Vector2i.DOWN):
			return
	elif not _cells(&"grass").has(cell) or _cells(&"reserved").has(cell):
		return
	for y: int in range(-2, 1):
		for x: int in range(-1, 2):
			if trees.has(cell + Vector2i(x, y)):
				return
	if trees.has(cell + Vector2i.LEFT * 2) and _rng.randf() < 0.5:
		return
	var style: Dictionary = _b.call(&"_style_at", cell)
	if _rng.randf() >= (HIGHLAND_TREES if highland else _tree_chance(cell, style)):
		return
	var tree: StringName = _variant(_weighted(style.trees))
	for offset: Vector2i in Scenery.cover(tree):
		var over: Vector2i = cell + offset
		if keep.has(over) or used.has(over) or (tops.has(over) != highland and _in_world(over)):
			return
	trees[cell] = true
	_stand(props, shadows, cell, tree)


func _in_world(cell: Vector2i) -> bool:
	return (_b.get(&"world") as Rect2i).has_point(cell)


## Dense near the cliffs, groves where the noise is high, a few strays.
func _tree_chance(cell: Vector2i, style: Dictionary) -> float:
	if _near(_cells(&"rock"), cell, 4):
		return style.tree_edge
	if _noise.get_noise_2d(cell.x * 0.9 + 400.0, cell.y * 0.9) > 0.18:
		return style.tree_grove
	return style.tree_base


func _try_plants(
	props: TileMapLayer, decor: TileMapLayer, shadows: TileMapLayer, cell: Vector2i
) -> void:
	if _cells(&"water").has(cell):
		_float_plant(decor, cell)
		return
	if _cells(&"pier").has(cell):
		return
	if not _cells(&"grass").has(cell) or used.has(cell) or hidden.has(cell):
		return
	var style: Dictionary = _b.call(&"_style_at", cell)
	var clutter: StringName = _pick(style.clutter, _rng.randf())
	if clutter != &"" and not _cells(&"reserved").has(cell):
		var prop: StringName = _variant(clutter)
		if _fits(cell, prop):
			_stand(props, shadows, cell, prop)
			return
	# Plants grow in patches, with bare ground between them.
	var patch: float = _noise.get_noise_2d(cell.x * 2.0 - 700.0, cell.y * 2.0)
	var plant: StringName = _pick(style.decor, _rng.randf() / (2.6 if patch > 0.1 else 0.5))
	if plant != &"" and not decor.get_cell_source_id(cell + Vector2i.LEFT) >= 0:
		var at: Vector2i = Scenery.slot(_variant(plant))
		decor.set_cell(cell, Scenery.SOURCE, at)


## A low prop needs free ground around it: no rock, prop, tree or kept cell.
func _fits(cell: Vector2i, prop: StringName) -> bool:
	for y: int in range(-1, 2):
		for x: int in range(-1, 2):
			var at: Vector2i = cell + Vector2i(x, y)
			if used.has(at) or hidden.has(at) or _is_rock(at) or _cells(&"water").has(at):
				return false
	for offset: Vector2i in Scenery.cover(prop):
		if keep.has(cell + offset):
			return false
	return true


## Lily pads and the like ("water_decor") on pools, away from the banks.
func _float_plant(decor: TileMapLayer, cell: Vector2i) -> void:
	if not _cells(&"pools").has(cell):
		return
	var entries: Array = _b.call(&"_style_at", cell).get("water_decor", [])
	if entries.is_empty() or decor.get_cell_source_id(cell + Vector2i.LEFT) >= 0:
		return
	for y: int in range(-1, 2):
		for x: int in range(-1, 2):
			if not _cells(&"water").has(cell + Vector2i(x, y)):
				return
	var plant: StringName = _pick(entries, _rng.randf())
	if plant != &"":
		decor.set_cell(cell, Scenery.SOURCE, Scenery.slot(_variant(plant)))


## Puts a tree or prop and its shadow on `cell`, and books the cells it hides.
func _stand(props: TileMapLayer, shadows: TileMapLayer, cell: Vector2i, sprite: StringName) -> void:
	var tree: bool = Scenery.kind(sprite) == Scenery.Kind.TREE
	var nudge: int = _rng.randi_range(0, Scenery.JITTER.size()) if tree else 0
	props.set_cell(cell, Scenery.SOURCE, Scenery.slot(sprite), nudge)
	var shadow: StringName = &"tree_shadow" if tree else &"prop_shadow"
	shadows.set_cell(cell, Scenery.SOURCE, Scenery.slot(shadow), nudge)
	used[cell] = true
	for offset: Vector2i in Scenery.cover(sprite):
		hidden[cell + offset] = true


func _near(cells: Dictionary, cell: Vector2i, radius: int) -> bool:
	for y: int in range(-radius, radius + 1):
		for x: int in range(-radius, radius + 1):
			if cells.has(cell + Vector2i(x, y)):
				return true
	return false


func _variant(group: StringName) -> StringName:
	var names: Array[StringName] = Scenery.variants(group)
	return names[_rng.randi_range(0, names.size() - 1)]


## The group whose slice of the [group, chance] list `roll` (0..1) falls in, or
## an empty name for none.
func _pick(entries: Array, roll: float) -> StringName:
	var total: float = 0.0
	for entry: Array in entries:
		total += entry[1]
		if roll < total:
			return entry[0]
	return &""


## A group from a [group, weight] list.
func _weighted(entries: Array) -> StringName:
	var total: float = 0.0
	for entry: Array in entries:
		total += entry[1]
	var group: StringName = _pick(entries, _rng.randf() * total)
	return group if group != &"" else entries[0][0]
