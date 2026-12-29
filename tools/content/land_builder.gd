extends RefCounted
## Builds one land of the open world from its layout for tools/build_world.gd:
## plans which cell is what (sea, rock, water, paths, ground), paints the map and
## saves it with its zones, map picture and playable scene. A layout is a script of
## constants; world_layout.gd (the Hearthlands) explains each of them. Its town is
## painted by the layout's TOWN script (haven_painter.gd, port_painter.gd).

const Terrain = preload("res://tools/content/terrain_painter.gd")
const SceneWriter = preload("res://tools/content/world_scene_writer.gd")
const SceneryPlanner = preload("res://tools/content/scenery_planner.gd")
const Scenery = preload("res://tools/content/scenery_sheet.gd")
## The Props layer's script: tall pictures fade when the hero is behind them.
const SEE_THROUGH: Script = preload("res://src/world/overworld/see_through_props.gd")
const Minimap = preload("res://tools/content/world_minimap.gd")
const FishingSpots = preload("res://tools/content/fishing_spots.gd")

const TILESET_PATH: String = "res://assets/tilesets/world_tiles.tres"
const ZONE_DIR: String = "res://data/zones/"

const ROCK: Vector2i = Vector2i(0, 0)
const CLIFF_ROCK: Vector2i = Vector2i(0, 1)
const FENCE: Vector2i = Vector2i(10, 26)
const POST: Vector2i = Vector2i(11, 26)
const SIGNPOST: Vector2i = Vector2i(9, 27)
const WHEAT: Vector2i = Vector2i(6, 28)
const CABBAGES: Vector2i = Vector2i(7, 28)
## Cells of the plot for sale (HomePlot.SIZE, which can't be loaded here).
const PLOT_SIZE: Vector2i = Vector2i(12, 9)
const BLOCK_FULL: Vector2i = Vector2i(15, 26)
## What a layout's FISHING calls each kind of pool.
const WATER_NAMES: Dictionary[int, String] = {Terrain.WATER_ROW: "fresh", 37: "bog", 39: "lava"}
## How far (cells) a hilltop looks when it picks its look.
const HILL_REACH: int = 6
const LAVA_ROW: int = 39
## Plateau atlas row -> its cliff face in scenery_sheet.gd CLIFFS.
const CLIFF_LOOKS: Dictionary[int, StringName] = {
	Terrain.PLATEAU_ROW: &"cliff",
	40: &"slag",
	Terrain.SAND_PLATEAU_ROW: &"sandstone",
	Terrain.RED_PLATEAU_ROW: &"redrock",
	Terrain.TURF_PLATEAU_ROW: &"chalk",
	Terrain.SHINGLE_PLATEAU_ROW: &"skerry",
	Terrain.JUNGLE_PLATEAU_ROW: &"mossrock",
	Terrain.BLOOM_PLATEAU_ROW: &"mossrock",
	Terrain.MOULD_PLATEAU_ROW: &"mossrock",
	Terrain.THUNDER_PLATEAU_ROW: &"ruinstone",
	Terrain.SNOW_PLATEAU_ROW: &"rimerock",
	Terrain.LAKEICE_PLATEAU_ROW: &"rimerock",
	Terrain.STAIRSNOW_PLATEAU_ROW: &"rimerock",
	Terrain.STORMFROST_PLATEAU_ROW: &"stormrock",
	Terrain.CORALSAND_PLATEAU_ROW: &"reefrock",
	Terrain.PEARLSAND_PLATEAU_ROW: &"reefrock",
	Terrain.WRECKSILT_PLATEAU_ROW: &"trenchrock",
	Terrain.OOZE_PLATEAU_ROW: &"trenchrock",
	Terrain.BLACKSAND_PLATEAU_ROW: &"duskrock",
	Terrain.MOTHMOSS_PLATEAU_ROW: &"duskrock",
	Terrain.GLASSDUST_PLATEAU_ROW: &"glassrock",
	Terrain.HUSHGRASS_PLATEAU_ROW: &"duskrock",
	Terrain.VERDIGRIS_PLATEAU_ROW: &"brickrock",
	Terrain.SOOT_PLATEAU_ROW: &"rustrock",
	Terrain.RUSTDUST_PLATEAU_ROW: &"rustrock",
	Terrain.CLINKER_PLATEAU_ROW: &"brickrock",
	Terrain.FELLGRASS_PLATEAU_ROW: &"ribrock",
	Terrain.MARROW_PLATEAU_ROW: &"ribrock",
	Terrain.BONEDUST_PLATEAU_ROW: &"ribrock",
	Terrain.VEINRED_PLATEAU_ROW: &"veinrock",
	Terrain.CLOUDMOSS_PLATEAU_ROW: &"cloudrock",
	Terrain.STORMSLATE_PLATEAU_ROW: &"stormrock",
	Terrain.AUBURN_PLATEAU_ROW: &"marchrock",
	Terrain.STUBBLE_PLATEAU_ROW: &"marchrock",
	Terrain.CROWSOIL_PLATEAU_ROW: &"marchrock",
	Terrain.CRIMSON_PLATEAU_ROW: &"crownrock",
}
## Boards of a pier, and the posts under its south edge.
const PLANKS: Array[Vector2i] = [Vector2i(0, 94), Vector2i(1, 94)]
const PIER_FRONT: Vector2i = Vector2i(2, 94)
## Open sky (art_outdoor.gd SKY_ROW) and the rock hanging under an island over it (UNDERSIDE_ROW).
const SKY_ROW: int = 277
const UNDERSIDE_ROW: int = 33
const UNDERSIDE_DEPTH: int = 3

## A region's ground or water shows where its share of a cell, nudged by noise,
## passes this. Water wants a surer place, so lava never sits in a meadow.
const GROUND_SHARE: float = 0.5
## The smallest pool that _tidy_pools keeps, in cells.
const MIN_POOL: int = 12
const POOL_SHARE: float = 0.72

## Signposts (cells).
var signs: Array[Vector2i] = []
## Outdoor regions (layout ZONES with a "style"), in RegionField order.
var zones: Array[Dictionary] = []
var land: StringName
var world: Rect2i
var rock: Dictionary = {}
var water: Dictionary = {}
var path: Dictionary = {}
var cobbles: Dictionary = {}
var grass: Dictionary = {}
var field: Dictionary = {}
## Cells kept clear of trees and clutter.
var reserved: Dictionary = {}
var trees: Dictionary = {}
## Cliff shapes and everything that stands on the ground.
var scenery: SceneryPlanner
## Cells of the open sea (also in `water`).
var sea: Dictionary = {}
## Marsh and lava pools (also in `water`): cell -> atlas row.
var pools: Dictionary = {}
## Cells with boards to walk on, over land or sea.
var pier: Dictionary = {}
var field_of: RegionField
## Region weights per cell (PackedFloat32Array), filled as they are needed.
var _weights: Dictionary = {}
## Plateau row of every rock cell by its region alone, filled by `_row_for`.
var _hill_rows: Dictionary[Vector2i, int] = {}
var _noise: FastNoiseLite = FastNoiseLite.new()
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
## The land being built (a layout script's instance) and its town's painter.
var _layout: Object
var _town: Object


func _init(id: StringName, layout: Object) -> void:
	land = id
	_layout = layout
	_town = layout.TOWN.new()
	signs.assign(layout.SIGNS)


func build() -> Error:
	var tile_set: TileSet = load(TILESET_PATH)
	if tile_set == null:
		push_error("Missing %s, run tools/build_test_room.gd first" % TILESET_PATH)
		return ERR_FILE_NOT_FOUND
	var data: Array[ZoneData] = []
	for zone: Dictionary in _layout.ZONES:
		if zone.has("style"):
			zones.append(zone)
			data.append(_zone_data(zone))
	field_of = RegionField.new(data)
	world = _layout.WORLD
	_noise.seed = _layout.SEED
	_noise.frequency = 0.08
	_rng.seed = _layout.SEED
	scenery = SceneryPlanner.new(self, _layout)
	trees = scenery.trees
	_plan()
	var err: Error = _save_map(tile_set)
	if err == OK:
		err = _save_zones()
	if err == OK:
		err = Minimap.new().save(self, Lands.picture(land))
	if err == OK:
		err = SceneWriter.new().write(land, _layout, world.position, _find_fishing())
	return err


# --- Planning: which cell is what ----------------------------------------------------


func _plan() -> void:
	var town_zone: Rect2i = _town.RECT.grow(1)
	_plan_sea()
	_plan_rock(town_zone)
	# A harbor town may stand right on the shore: its own cells stay dry.
	for cell: Vector2i in sea.keys():
		if _town.RECT.has_point(cell):
			sea.erase(cell)
	water.merge(sea)
	for pond: Array in _layout.PONDS:
		_fill_ellipse(water, pond[0], pond[1], 0.18)
	for creek: Dictionary in _layout.CREEKS:
		_fill_line(water, _curve(creek.points), creek.width, 0.6)
	for line: Dictionary in _layout.PATHS:
		var points: Array = line.points if line.get("straight", false) else _curve(line.points)
		_fill_line(path, points, line.get("width", 2.4), 0.35)
	_plan_pools()
	for cell: Vector2i in water.keys():
		if rock.has(cell) or town_zone.has_point(cell):
			water.erase(cell)
	for cell: Vector2i in path.keys():
		if sea.has(cell):
			path.erase(cell)
			continue
		rock.erase(cell)
		water.erase(cell)
		if _town.RECT.has_point(cell):
			path.erase(cell)
		elif _town.is_gate_road(cell):
			cobbles[cell] = true
	for deck: Rect2i in _layout.PIERS:
		for y: int in range(deck.position.y, deck.end.y):
			for x: int in range(deck.position.x, deck.end.x):
				pier[Vector2i(x, y)] = true
				rock.erase(Vector2i(x, y))
	for entry: Dictionary in _layout.FIELDS:
		var rect: Rect2i = entry.rect
		for y: int in range(rect.position.y, rect.end.y):
			for x: int in range(rect.position.x, rect.end.x):
				field[Vector2i(x, y)] = true
	_clear_houses()
	_clear_plot()
	scenery.shape_cliffs()
	for spot: Vector2i in _hand_placed():
		if path.has(spot):
			push_warning("%s: the prop or house at %s stands on a path" % [land, spot])
	_town.add_terrain(cobbles, grass)
	_plan_grass(town_zone)
	_plan_reserved()
	for spot: Array in _layout.GATHER:
		var at: Vector2i = spot[0]
		if rock.has(at) or water.has(at) or _zone_of(at).is_empty():
			push_warning("Gathering node %s at %s is not on open ground" % [spot[1], at])
	for camp: Dictionary in _layout.CAMPS:
		for cell: Vector2i in [camp.cell] + camp.get("route", []):
			if rock.has(cell) or water.has(cell) or _zone_of(cell).is_empty():
				push_warning("Camp at %s is not on open ground" % cell)


## The layout's FISHING as [kind, ripples, spots (fishing_spots.gd)]. Call it when the
## map is painted: trees and props are in the way too.
func _find_fishing() -> Array[Array]:
	var closed: Dictionary = {}
	for house: Array in _layout.HOUSES:
		for cell: Vector2i in Scenery.footprint(house[1], house[0]):
			closed[cell] = true
	var open: Callable = func(cell: Vector2i) -> bool:
		if not world.has_point(cell) or rock.has(cell) or closed.has(cell):
			return false
		return pier.has(cell) or not (water.has(cell) or scenery.used.has(cell))
	var start: Vector2i = Vector2i((_layout.PLAYER_START as Vector2) / 16.0)
	var ground: Dictionary = FishingSpots.reachable(start, open)
	var camps: Array[Vector2i] = []
	for camp: Dictionary in _layout.CAMPS:
		camps.append(camp.cell)
	var kinds: Dictionary[String, Dictionary] = {}
	for cell: Vector2i in water:
		if pier.has(cell) or pier.has(cell + Vector2i.UP):
			continue
		var kind: String = "sea" if sea.has(cell) else "fresh"
		if pools.has(cell):
			kind = WATER_NAMES[pools[cell]]
		if not kinds.has(kind):
			kinds[kind] = {}
		kinds[kind][cell] = true
	var out: Array[Array] = []
	for entry: Array in _layout.FISHING:
		var spots: Array[Array] = FishingSpots.find(
			kinds.get(entry[1], {}), ground, entry[3], entry[2], camps
		)
		if spots.size() <= entry[2]:
			push_warning("%s: too few places for %s in %s" % [land, entry[0], entry[3]])
		out.append([entry[0], entry[2], spots])
	return out


## Cells under the layout's props and the pictures of its houses.
func _hand_placed() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for prop: Array in _layout.PROPS:
		out.append(prop[0])
	for house: Array in _layout.HOUSES:
		out.append_array(Scenery.footprint(house[1], house[0]))
	return out


## No cliff behind a house, no pool at its feet (ships lie in the water).
func _clear_houses() -> void:
	for house: Array in _layout.HOUSES:
		if sea.has(house[0]):
			continue
		var around: Rect2i = Scenery.picture_cells(house[1], house[0]).grow(1)
		for y: int in range(around.position.y, around.end.y):
			for x: int in range(around.position.x, around.end.x):
				for cells: Dictionary in [rock, water, pools]:
					cells.erase(Vector2i(x, y))


## Flat, empty ground where the hero can build a house.
func _clear_plot() -> void:
	var plot: Rect2i = Rect2i(_layout.PLOT, PLOT_SIZE).grow(1)
	for y: int in range(plot.position.y, plot.end.y):
		for x: int in range(plot.position.x, plot.end.x):
			for cells: Dictionary in [rock, water, pools]:
				cells.erase(Vector2i(x, y))
			reserved[Vector2i(x, y)] = true
			scenery.keep[Vector2i(x, y)] = true


## The outdoor region `cell` belongs to most, or {} at sea.
func _zone_of(cell: Vector2i) -> Dictionary:
	if sea.has(cell) or not world.has_point(cell):
		return {}
	var shares: PackedFloat32Array = weights_at(cell)
	var best: int = 0
	for i: int in shares.size():
		if shares[i] > shares[best]:
			best = i
	return zones[best]


## Each region's share of `cell` (RegionField.weights, kept).
func weights_at(cell: Vector2i) -> PackedFloat32Array:
	if not _weights.has(cell):
		_weights[cell] = field_of.weights(Vector2(cell))
	return _weights[cell]


## The style (trees, clutter, decor) for `cell`. Where regions meet, each cell
## picks one of them by its share, so their trees and plants mingle.
func _style_at(cell: Vector2i) -> Dictionary:
	var roll: float = posmod(hash(cell), 1000) / 1000.0
	var shares: PackedFloat32Array = weights_at(cell)
	for i: int in shares.size():
		roll -= shares[i]
		if roll < 0.0:
			return zones[i].style
	return zones[0].style


## The atlas row a terrain uses at `cell`: the region's own (style `key`) in
## soft-edged patches that thin out toward its neighbors, else `default_row`.
func _row_at(cell: Vector2i, key: String, default_row: int) -> int:
	var shares: PackedFloat32Array = weights_at(cell)
	var ragged: float = 0.5 * _noise.get_noise_2d(cell.x * 1.6 - 700.0, cell.y * 1.6 + 200.0)
	ragged += 0.35 * _noise.get_noise_2d(cell.x * 4.0 + 300.0, cell.y * 4.0)
	for i: int in shares.size():
		if zones[i].style.has(key) and shares[i] + ragged > GROUND_SHARE:
			return zones[i].style[key]
	return default_row


## `_row_at`, but hills follow the rock around them, so a hilltop near a border
## has one look (and one cliff) instead of small patches of the other.
func _row_for(cell: Vector2i, key: String, default_row: int) -> int:
	if key != "plateau_row":
		return _row_at(cell, key, default_row)
	if _hill_rows.is_empty():
		for at: Vector2i in rock:
			_hill_rows[at] = _row_at(at, key, default_row)
	var votes: Dictionary[int, int] = {default_row: 0}
	for dy: int in range(-HILL_REACH, HILL_REACH + 1):
		for dx: int in range(-HILL_REACH, HILL_REACH + 1):
			var row: int = _hill_rows.get(cell + Vector2i(dx, dy), -1)
			if row >= 0:
				votes[row] = votes.get(row, 0) + 1
	var best: int = default_row
	for row: int in votes:
		if votes[row] > votes[best]:
			best = row
	return best


## Everything past the coast (its line roughened by noise), except islands. A land of
## several big islands lists the others in MORE_COASTS.
func _plan_sea() -> void:
	var coasts: Array[PackedVector2Array] = [_layout.COAST]
	var constants: Dictionary = (_layout.get_script() as GDScript).get_script_constant_map()
	coasts.append_array(constants.get("MORE_COASTS", []))
	for y: int in range(world.position.y, world.end.y):
		for x: int in range(world.position.x, world.end.x):
			var at: Vector2 = Vector2(x, y)
			var inland: float = -INF
			for line: PackedVector2Array in coasts:
				inland = maxf(inland, _inland(at, line))
			inland += 6.0 * _noise.get_noise_2d(x * 0.7, y * 0.7)
			inland += 2.0 * _noise.get_noise_2d(x * 2.5 + 80.0, y * 2.5)
			if inland < 0.0:
				sea[Vector2i(x, y)] = true
	for island: Array in _layout.ISLANDS:
		var land: Dictionary = {}
		_fill_ellipse(land, island[0], island[1], 0.4)
		for cell: Vector2i in land:
			sea.erase(cell)


## How far `at` lies inside the closed coast `line` (negative: out at sea).
func _inland(at: Vector2, line: PackedVector2Array) -> float:
	var shore: float = INF
	for i: int in line.size():
		var near: Vector2 = Geometry2D.get_closest_point_to_segment(
			at, line[i], line[(i + 1) % line.size()]
		)
		shore = minf(shore, at.distance_to(near))
	return shore if Geometry2D.is_point_in_polygon(at, line) else -shore


## Rock: mountain ranges and outcrops, with noisy outlines.
func _plan_rock(town_zone: Rect2i) -> void:
	for chain: Dictionary in _layout.RANGES:
		_fill_line(rock, _curve(chain.points), chain.width, 5.0)
	for outcrop: Array in _layout.OUTCROPS:
		_fill_ellipse(rock, outcrop[0], outcrop[1], 0.25)
	for cell: Vector2i in rock.keys():
		if town_zone.has_point(cell) or _near(sea, cell, 2):
			rock.erase(cell)


## Pools: styles with "pools" (a noise threshold) get water wherever the noise
## is above it, deep enough inside their region and clear of other water.
## "pool_grain" sets their size: a smaller grain makes fewer, larger pools.
func _plan_pools() -> void:
	for y: int in range(world.position.y, world.end.y):
		for x: int in range(world.position.x, world.end.x):
			var cell: Vector2i = Vector2i(x, y)
			var style: Dictionary = _zone_of(cell).get("style", {})
			if not style.has("pools") or rock.has(cell) or _share(cell) < POOL_SHARE:
				continue
			var grain: float = style.get("pool_grain", 1.7)
			var n: float = _noise.get_noise_2d(x * grain + 900.0, y * grain - 300.0)
			if n > style.pools and not _near(water, cell, 3):
				pools[cell] = style.water_row
	if _layout.TIDY_POOLS:
		_tidy_pools()
	# Keep dry ground around everything placed in the world.
	var spots: Array[Vector2i] = []
	for entry: Dictionary in _layout.CAMPS + _layout.WAYSTONES + _layout.LANDMARKS:
		spots.append(entry.cell)
	for entry: Array in _layout.PROPS + _layout.GATHER:
		spots.append(entry[0])
	for npc: Dictionary in _layout.NPCS:
		spots.append(Vector2i((npc.pos as Vector2) / 16.0))
	for spot: Vector2i in spots:
		for y: int in range(-3, 4):
			for x: int in range(-3, 4):
				if Vector2(x, y).length() < 3.5:
					pools.erase(spot + Vector2i(x, y))
	water.merge(pools)


## Rounds the pools off, away from the paths: fills their pinholes, then drops loose
## cells and puddles.
func _tidy_pools() -> void:
	for cell: Vector2i in pools.keys():
		if _near(path, cell, 2):
			pools.erase(cell)
	for pass_index: int in 3:
		var next: Dictionary = {}
		for cell: Vector2i in pools:
			for y: int in range(-1, 2):
				for x: int in range(-1, 2):
					var spot: Vector2i = cell + Vector2i(x, y)
					if not next.has(spot) and not rock.has(spot) and _pools_around(spot) >= 5:
						next[spot] = pools[cell]
		pools = next
	var seen: Dictionary = {}
	for start: Vector2i in pools.keys():
		if seen.has(start):
			continue
		var pool: Array[Vector2i] = [start]
		seen[start] = true
		var index: int = 0
		while index < pool.size():
			for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				var spot: Vector2i = pool[index] + step
				if pools.has(spot) and not seen.has(spot):
					seen[spot] = true
					pool.append(spot)
			index += 1
		if pool.size() < MIN_POOL:
			for cell: Vector2i in pool:
				pools.erase(cell)


func _pools_around(cell: Vector2i) -> int:
	var count: int = 0
	for y: int in range(-1, 2):
		for x: int in range(-1, 2):
			count += int(pools.has(cell + Vector2i(x, y)))
	return count


## The strongest region's share of `cell`.
func _share(cell: Vector2i) -> float:
	var best: float = 0.0
	for share: float in weights_at(cell):
		best = maxf(best, share)
	return best


func _plan_grass(town_zone: Rect2i) -> void:
	for y: int in range(world.position.y, world.end.y):
		for x: int in range(world.position.x, world.end.x):
			var cell: Vector2i = Vector2i(x, y)
			if (
				_zone_of(cell).is_empty()
				or town_zone.has_point(cell)
				or rock.has(cell)
				or path.has(cell)
				or field.has(cell)
			):
				continue
			grass[cell] = true


func _plan_reserved() -> void:
	for cell: Vector2i in path:
		_reserve(cell, 1)
	for cell: Vector2i in water:
		_reserve(cell, 1)
	for cell: Vector2i in field:
		_reserve(cell, 1)
	var town: Rect2i = _town.RECT.grow(3)
	for y: int in range(town.position.y, town.end.y):
		for x: int in range(town.position.x, town.end.x):
			reserved[Vector2i(x, y)] = true
	for cell: Vector2i in pier:
		_reserve(cell, 1)
	for house: Array in _layout.HOUSES:
		var picture: Rect2i = Scenery.picture_cells(house[1], house[0])
		for y: int in range(picture.position.y - 1, picture.end.y + 1):
			for x: int in range(picture.position.x - 1, picture.end.x + 1):
				reserved[Vector2i(x, y)] = true
	for camp: Dictionary in _layout.CAMPS:
		_reserve(camp.cell, 4)
		# Patrols walk straight from point to point: no trees in their way.
		var lane: Dictionary = {}
		_fill_line(lane, camp.get("route", []), 2.0, 0.0)
		for cell: Vector2i in lane:
			reserved[cell] = true
	for stone: Dictionary in _layout.WAYSTONES:
		_reserve(stone.cell, 3)
	for gate: Dictionary in _layout.ENTRANCES:
		_reserve(gate.cell + Vector2i(0, 2), 4)
	for spot: Vector2 in _layout.SPAWNS.values():
		_reserve(Vector2i(spot), 2)
	for sign: Vector2i in signs:
		_reserve(sign, 1)
	for spot: Array in _layout.PROPS:
		_reserve(spot[0], 2)
	for place: Dictionary in _layout.LANDMARKS:
		_reserve(place.cell, 2)
	for spot: Array in _layout.GATHER:
		_reserve(spot[0], 1)
	for npc: Dictionary in _layout.NPCS:
		_reserve(Vector2i((npc.pos as Vector2) / 16.0), 2)


func _reserve(center: Vector2i, radius: int) -> void:
	for y: int in range(-radius, radius + 1):
		for x: int in range(-radius, radius + 1):
			reserved[center + Vector2i(x, y)] = true


func _near(cells: Dictionary, cell: Vector2i, radius: int) -> bool:
	for y: int in range(-radius, radius + 1):
		for x: int in range(-radius, radius + 1):
			if cells.has(cell + Vector2i(x, y)):
				return true
	return false


func _fill_ellipse(cells: Dictionary, center: Vector2, radii: Vector2, wobble: float) -> void:
	for y: int in range(floori(center.y - radii.y - 2), ceili(center.y + radii.y + 2)):
		for x: int in range(floori(center.x - radii.x - 2), ceili(center.x + radii.x + 2)):
			var d: Vector2 = (Vector2(x, y) - center) / radii
			if d.length() + wobble * _noise.get_noise_2d(x * 4.0, y * 4.0) < 1.0:
				cells[Vector2i(x, y)] = true


## The polyline as a smooth curve through the same points.
func _curve(points: Array) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i: int in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var before: Vector2 = points[maxi(i - 1, 0)]
		var after: Vector2 = points[mini(i + 2, points.size() - 1)]
		var steps: int = maxi(1, ceili(a.distance_to(b) / 3.0))
		for step: int in steps:
			out.append(a.cubic_interpolate(b, before, after, float(step) / steps))
	out.append(points.back())
	return out


func _fill_line(cells: Dictionary, points: Array, width: float, wobble: float) -> void:
	for i: int in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var lo: Vector2i = Vector2i(a.min(b).floor()) - Vector2i(3, 3)
		var hi: Vector2i = Vector2i(a.max(b).ceil()) + Vector2i(3, 3)
		for y: int in range(lo.y, hi.y + 1):
			for x: int in range(lo.x, hi.x + 1):
				var p: Vector2 = Vector2(x, y)
				var closest: Vector2 = Geometry2D.get_closest_point_to_segment(p, a, b)
				var reach: float = width / 2.0 + wobble * _noise.get_noise_2d(x * 5.0, y * 5.0)
				if p.distance_to(closest) < reach:
					cells[Vector2i(x, y)] = true


# --- Painting --------------------------------------------------------------------------


func _save_map(tile_set: TileSet) -> Error:
	var root: Node2D = Node2D.new()
	root.name = "WorldMap"
	root.y_sort_enabled = true
	var ground: TileMapLayer = _layer(root, "Ground", tile_set)
	ground.z_index = -2
	_paint_ground(ground)
	# Regions may swap the grass and water terrains (style "grass_row" and
	# "water_row"): each terrain gets its own layer. Moss and ash lie on top of
	# grass that runs on under their edges, so patches blend without a seam.
	var terrains: Array[Array] = [["Cobbles", cobbles, Terrain.COBBLE_ROW, Terrain.VARIANTS]]
	var ground_cover: Dictionary = scenery.under_cliffs(grass)
	terrains.append_array(
		_split(ground_cover, _layout.GROUND, "grass_row", _layout.GROUND_ROW, Terrain.VARIANTS)
	)
	terrains.append_array(_split_water())
	_paint_terrains(root, tile_set, terrains)
	var constants: Dictionary = (_layout.get_script() as GDScript).get_script_constant_map()
	if constants.get("SEA_ROW", 0) == SKY_ROW:
		var underside: TileMapLayer = _layer(root, "Underside", tile_set)
		underside.z_index = -1
		_paint_undersides(underside)
	# Outdoor rock: a stone face two cells tall with a plateau on top, drawn over
	# the ground. Where two looks meet, both layers overlap a cell so no seam shows.
	_paint_cliffs(root, tile_set)
	terrains = _split(scenery.tops, "Plateau", "plateau_row", _layout.PLATEAU, 1)
	_paint_terrains(root, tile_set, terrains)
	if not pier.is_empty():
		_paint_pier(_layer(root, "Pier", tile_set))
	var shadows: TileMapLayer = _layer(root, "Shadows", tile_set)
	shadows.z_index = -1
	var decor: TileMapLayer = _layer(root, "Decor", tile_set)
	decor.z_index = -1
	var torches: TileMapLayer = _layer(root, "Torches", tile_set)
	torches.position = Vector2(0, 2)
	torches.z_index = -1
	_town.paint_torches(torches)
	var props: TileMapLayer = _layer(root, "Props", tile_set)
	props.y_sort_enabled = true
	props.set_script(SEE_THROUGH)
	var blockers: TileMapLayer = _layer(root, "Blockers", tile_set)
	_town.paint_props(props)
	_paint_fields(props, decor)
	for sign: Vector2i in signs:
		props.set_cell(sign, 0, SIGNPOST)
	scenery.paint(props, decor, shadows)
	for cell: Vector2i in water:
		if not pier.has(cell):
			blockers.set_cell(cell, 0, BLOCK_FULL)
	for house: Array in _layout.HOUSES:
		props.set_cell(house[0], Scenery.SOURCE, Scenery.slot(house[1]))
		for cell: Vector2i in Scenery.footprint(house[1], house[0]):
			blockers.set_cell(cell, 0, BLOCK_FULL)
	var scene: PackedScene = PackedScene.new()
	var err: Error = scene.pack(root)
	if err == OK:
		err = ResourceSaver.save(scene, _layout.MAP_PATH)
	root.free()
	return err


## Boards, and the posts standing in the water south of them.
func _paint_pier(layer: TileMapLayer) -> void:
	layer.z_index = -1
	for cell: Vector2i in pier:
		layer.set_cell(cell, 0, PLANKS[posmod(cell.x + cell.y, PLANKS.size())])
		if not pier.has(cell + Vector2i.DOWN):
			layer.set_cell(cell + Vector2i.DOWN, 0, PIER_FRONT)


func _paint_terrains(root: Node2D, tile_set: TileSet, terrains: Array[Array]) -> void:
	for entry: Array in terrains:
		var blend: TileMapLayer = Terrain.make_layer(entry[0], tile_set)
		_add(root, blend)
		Terrain.paint(blend, entry[1], entry[2], world, entry[3])
		if entry[2] == LAVA_ROW:
			# Lava glows through the night (unshaded: no darkness, no tint).
			var glow: CanvasItemMaterial = CanvasItemMaterial.new()
			glow.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
			blend.material = glow


## One layer of cliff faces per look, chosen by the plateau on top.
func _paint_cliffs(root: Node2D, tile_set: TileSet) -> void:
	var by_look: Dictionary[StringName, Dictionary] = {}
	for cell: Vector2i in rock:
		var look: StringName = CLIFF_LOOKS[_row_for(cell, "plateau_row", _layout.PLATEAU)]
		if not by_look.has(look):
			by_look[look] = {}
		for d: Vector2i in [
			Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN
		]:
			if rock.has(cell + d):
				by_look[look][cell + d] = true
	for look: StringName in by_look:
		var layer: TileMapLayer = Terrain.make_layer("Cliff_%s" % look, tile_set)
		_add(root, layer)
		Terrain.paint_cliffs(layer, by_look[look], look, world)


## [layer name, cells, row, variants] per terrain row used by `cells`: the
## region's `key` row, or `default_row` (with `variants`) when it has none. The
## default comes first and runs on under the others' edges.
func _split(
	cells: Dictionary, layer_name: String, key: String, default_row: int, variants: int
) -> Array[Array]:
	var by_row: Dictionary[int, Dictionary] = {default_row: {}}
	var rows: Dictionary[Vector2i, int] = {}
	for cell: Vector2i in cells:
		var row: int = _row_for(cell, key, default_row)
		rows[cell] = row
		if not by_row.has(row):
			by_row[row] = {}
		by_row[row][cell] = true
	for cell: Vector2i in cells:
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				var other: Vector2i = cell + Vector2i(dx, dy)
				if cells.has(other) and rows[other] != rows[cell]:
					by_row[default_row][cell] = true
	var out: Array[Array] = []
	for row: int in by_row:
		var name: String = layer_name if row == default_row else "%s%d" % [layer_name, row]
		out.append([name, by_row[row], row, variants if row == default_row else 1])
	return out


## Sea, rivers and ponds in one layer, then a layer per kind of pool.
func _split_water() -> Array[Array]:
	var open: Dictionary = {}
	var by_row: Dictionary[int, Dictionary] = {}
	for cell: Vector2i in water:
		if not pools.has(cell):
			open[cell] = true
			continue
		if not by_row.has(pools[cell]):
			by_row[pools[cell]] = {}
		by_row[pools[cell]][cell] = true
	var constants: Dictionary = (_layout.get_script() as GDScript).get_script_constant_map()
	var sea_row: int = constants.get("SEA_ROW", Terrain.WATER_ROW)
	var out: Array[Array] = [["Water", open, sea_row, 1]]
	for row: int in by_row:
		out.append(["Water%d" % row, by_row[row], row, 1])
	return out


## Rock hanging under each island's south edge, over the open sky (not under bridges).
func _paint_undersides(layer: TileMapLayer) -> void:
	for cell: Vector2i in water:
		var depth: int = _underside_depth(cell)
		if depth == 0:
			continue
		var ends: int = 0
		if _underside_depth(cell + Vector2i.LEFT) != depth:
			ends |= 1
		if _underside_depth(cell + Vector2i.RIGHT) != depth:
			ends |= 2
		layer.set_cell(cell, 0, Vector2i((depth - 1) * 4 + ends, UNDERSIDE_ROW))


## How many cells below an island's edge an open-sky cell is (1 = right under it), or 0.
func _underside_depth(cell: Vector2i) -> int:
	if not water.has(cell) or pools.has(cell):
		return 0
	for depth: int in range(1, UNDERSIDE_DEPTH + 1):
		var above: Vector2i = cell + Vector2i.UP * depth
		if not world.has_point(above):
			return 0
		if not water.has(above):
			return 0 if pier.has(above) else depth
	return 0


func _paint_ground(layer: TileMapLayer) -> void:
	_town.paint_ground(layer)
	for y: int in range(world.position.y, world.end.y):
		for x: int in range(world.position.x, world.end.x):
			var cell: Vector2i = Vector2i(x, y)
			if _town.RECT.has_point(cell):
				continue
			if rock.has(cell):
				var cliff: bool = not rock.has(cell + Vector2i.DOWN)
				layer.set_cell(cell, 0, CLIFF_ROCK if cliff else ROCK)
			else:
				var specks: bool = posmod((x * 7349) ^ (y * 1931), 11) == 0
				layer.set_cell(cell, 0, _layout.EARTH[1 if specks else 0])


func _paint_fields(props: TileMapLayer, decor: TileMapLayer) -> void:
	for entry: Dictionary in _layout.FIELDS:
		var rect: Rect2i = entry.rect
		var gap: Array = entry.get("gap", [])
		for y: int in range(rect.position.y, rect.end.y):
			for x: int in range(rect.position.x, rect.end.x):
				var cell: Vector2i = Vector2i(x, y)
				var top_or_bottom: bool = y == rect.position.y or y == rect.end.y - 1
				var side: bool = x == rect.position.x or x == rect.end.x - 1
				if cell in gap:
					continue
				if top_or_bottom:
					props.set_cell(cell, 0, FENCE)
				elif side:
					props.set_cell(cell, 0, POST)
				else:
					var west: bool = x < rect.position.x + rect.size.x / 2
					decor.set_cell(cell, 0, WHEAT if west else CABBAGES)


func _layer(root: Node2D, layer_name: String, tile_set: TileSet) -> TileMapLayer:
	var layer: TileMapLayer = TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = tile_set
	_add(root, layer)
	return layer


func _add(parent: Node, child: Node) -> void:
	parent.add_child(child)
	child.owner = parent


# --- Zones -----------------------------------------------------------------------------


func _save_zones() -> Error:
	DirAccess.make_dir_recursive_absolute(ZONE_DIR)
	for entry: Dictionary in _layout.ZONES:
		var err: Error = ResourceSaver.save(_zone_data(entry), ZONE_DIR + "%s.tres" % entry.id)
		if err != OK:
			return err
	return OK


func _zone_data(entry: Dictionary) -> ZoneData:
	var zone: ZoneData = ZoneData.new()
	zone.id = entry.id
	zone.display_name = entry.name
	zone.rect = entry.get("rect", Rect2i())
	zone.hearts = PackedVector3Array(entry.get("hearts", []))
	zone.label = entry.get("label", Vector2i.ZERO)
	zone.level_min = entry.levels.x
	zone.level_max = entry.levels.y
	zone.tint = entry.get("tint", Color.WHITE)
	zone.fog = entry.get("fog", 0.0)
	zone.snow = entry.get("snow", 0.0)
	zone.sea = entry.get("sea", 0.0)
	zone.clouds = entry.get("clouds", 0.0)
	zone.dusk = entry.get("dusk", 0.0)
	return zone
