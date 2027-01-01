extends RefCounted
## Places blended terrain ("dual grid") for the map generators. A transition
## layer sits half a tile up-left of the map; its tile at (x, y) covers the
## corner shared by map cells (x-1, y-1), (x, y-1), (x-1, y) and (x, y), and
## shows the atlas tile whose column is the mask of which of them hold the
## terrain (top-left 1, top-right 2, bottom-left 4, bottom-right 8). The tiles
## themselves come from tools/content/art_terrain.gd.

const Scenery = preload("res://tools/content/scenery_sheet.gd")
const ROCK_ROW: int = 12
const COBBLE_ROW: int = 13
const GRASS_ROW: int = 14
## Water over earth (tools/content/art_outdoor.gd): one variant.
const WATER_ROW: int = 24
## Grassy top of the outdoor cliffs (art_terrain.gd): one variant.
const PLATEAU_ROW: int = 25
## The Amberlands: sand, red earth, oasis grass and their hilltops.
const SAND_ROW: int = 86
const RED_ROW: int = 87
const OASIS_ROW: int = 88
const SAND_PLATEAU_ROW: int = 89
const RED_PLATEAU_ROW: int = 90
const TURF_ROW: int = 132
const HEATH_ROW: int = 133
const SHINGLE_ROW: int = 134
const TURF_PLATEAU_ROW: int = 135
const SHINGLE_PLATEAU_ROW: int = 136
const JUNGLE_PLATEAU_ROW: int = 204
const THUNDER_PLATEAU_ROW: int = 206
const BLOOM_PLATEAU_ROW: int = 207
const MOULD_PLATEAU_ROW: int = 208
const SNOW_PLATEAU_ROW: int = 308
const LAKEICE_PLATEAU_ROW: int = 310
const STAIRSNOW_PLATEAU_ROW: int = 311
const STORMFROST_PLATEAU_ROW: int = 312
const CORALSAND_PLATEAU_ROW: int = 348
const PEARLSAND_PLATEAU_ROW: int = 350
const WRECKSILT_PLATEAU_ROW: int = 351
const OOZE_PLATEAU_ROW: int = 352
const BLACKSAND_PLATEAU_ROW: int = 396
const MOTHMOSS_PLATEAU_ROW: int = 398
const GLASSDUST_PLATEAU_ROW: int = 399
const HUSHGRASS_PLATEAU_ROW: int = 400
const VERDIGRIS_PLATEAU_ROW: int = 464
const SOOT_PLATEAU_ROW: int = 466
const RUSTDUST_PLATEAU_ROW: int = 467
const CLINKER_PLATEAU_ROW: int = 468
const FELLGRASS_PLATEAU_ROW: int = 508
const MARROW_PLATEAU_ROW: int = 510
const BONEDUST_PLATEAU_ROW: int = 511
const VEINRED_PLATEAU_ROW: int = 184
const CLOUDMOSS_PLATEAU_ROW: int = 390
const STORMSLATE_PLATEAU_ROW: int = 303
const AUBURN_PLATEAU_ROW: int = 260
const STUBBLE_PLATEAU_ROW: int = 262
const CROWSOIL_PLATEAU_ROW: int = 263
const CRIMSON_PLATEAU_ROW: int = 264
const TILE: int = 16
## Rows between a terrain's variants (see art_terrain.gd).
const VARIANT_OFFSET: int = 5
const VARIANTS: int = 2


## A TileMapLayer for one terrain, already offset half a tile.
static func make_layer(layer_name: String, tile_set: TileSet) -> TileMapLayer:
	var layer: TileMapLayer = TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = tile_set
	layer.position = Vector2(-TILE / 2.0, -TILE / 2.0)
	layer.z_index = -1
	return layer


static func mask_at(cells: Dictionary, cell: Vector2i) -> int:
	var mask: int = 0
	if cells.has(cell + Vector2i(-1, -1)):
		mask |= 1
	if cells.has(cell + Vector2i(0, -1)):
		mask |= 2
	if cells.has(cell + Vector2i(-1, 0)):
		mask |= 4
	if cells.has(cell):
		mask |= 8
	return mask


## Paints `cells` (a set of map cells) as terrain `row` over `bounds` (in map
## cells; one extra row and column are covered for the far edges).
## `variants`: how many variant rows the terrain has (VARIANT_OFFSET apart); `column`:
## where its 16 masks start (16 for terrain in the right half of the atlas).
static func paint(
	layer: TileMapLayer,
	cells: Dictionary,
	row: int,
	bounds: Rect2i,
	variants: int = VARIANTS,
	column: int = 0
) -> void:
	for y: int in range(bounds.position.y, bounds.end.y + 1):
		for x: int in range(bounds.position.x, bounds.end.x + 1):
			var mask: int = mask_at(cells, Vector2i(x, y))
			if mask != 0:
				var variant: int = posmod((x * 73856093) ^ (y * 19349663), 7) % variants
				var at: Vector2i = Vector2i(column + mask, row + variant * VARIANT_OFFSET)
				layer.set_cell(Vector2i(x, y), 0, at)


## Paints the cliff faces of `cells` (all outdoor rock) from the scenery sheet;
## the plateau layer goes over it.
static func paint_cliffs(
	layer: TileMapLayer, cells: Dictionary, ramp: StringName, bounds: Rect2i
) -> void:
	var phase: int = Scenery.CLIFF_PHASE
	for y: int in range(bounds.position.y, bounds.end.y + 1):
		for x: int in range(bounds.position.x, bounds.end.x + 1):
			var mask: int = mask_at(cells, Vector2i(x, y))
			if mask != 0:
				var row: int = posmod(y, phase) * phase + posmod(x, phase)
				var slot: Vector2i = Scenery.CLIFFS[ramp] + Vector2i(mask, row)
				layer.set_cell(Vector2i(x, y), Scenery.SOURCE, slot)
