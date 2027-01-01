class_name SeeThroughProps
extends TileMapLayer
## The open world's Props layer (set by LandBuilder): a tall picture (a tree, a
## house, a big rock) that stands in front of the hero turns see-through, so the
## hero is never lost behind a crown. Scenery pictures are one tile each, so the
## tile's modulate is changed at runtime (_tile_data_runtime_update).
## Pure tool-safe: no EventBus or GameState (the builder loads it).

## Scenery tiles (Scenery.SOURCE in the builder's tileset).
const SCENERY_SOURCE: int = 1
## Pictures shorter than this (cells) never hide the hero.
const MIN_TALL: int = 3
## How far around the hero to look for a picture's foot (cells; down, sideways).
const REACH: Vector2i = Vector2i(3, 7)
const FADE: float = 0.45
## Points on the hero's body, from its feet (px): a picture drawn over any of
## them hides the hero.
const PROBES: Array[Vector2] = [Vector2(0, -3), Vector2(-4, -8), Vector2(4, -8), Vector2(0, -14)]

static var _sheet: Image

var _player: Node2D
var _hero_cell: Vector2i = Vector2i(-99999, -99999)
## Foot cells of the pictures faded now.
var _faded: Dictionary[Vector2i, bool] = {}


func _process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"player") as Node2D
		if _player == null:
			return
	var at: Vector2 = to_local(_player.global_position)
	var cell: Vector2i = local_to_map(at)
	if cell == _hero_cell:
		return
	_hero_cell = cell
	var now: Dictionary[Vector2i, bool] = covering(at)
	if now != _faded:
		_faded = now
		notify_runtime_tile_data_update()


## Foot cells of tall pictures that cover a hero standing at `at` (local px):
## behind the picture's foot, with a drawn (not clear) pixel of the picture over
## the hero's body. Without the sheet's pixels (headless) the picture's box counts.
func covering(at: Vector2) -> Dictionary[Vector2i, bool]:
	var out: Dictionary[Vector2i, bool] = {}
	var feet: Vector2i = local_to_map(at)
	var source: TileSetAtlasSource = tile_set.get_source(SCENERY_SOURCE)
	if _sheet == null and source.texture != null:
		_sheet = source.texture.get_image()
	for dy: int in range(1, REACH.y + 1):
		for dx: int in range(-REACH.x, REACH.x + 1):
			var foot: Vector2i = feet + Vector2i(dx, dy)
			if get_cell_source_id(foot) != SCENERY_SOURCE:
				continue
			var slot: Vector2i = get_cell_atlas_coords(foot)
			var tall: Vector2i = source.get_tile_size_in_atlas(slot)
			if tall.y >= MIN_TALL and _hides(source, foot, slot, tall, at):
				out[foot] = true
	return out


func _hides(
	source: TileSetAtlasSource, foot: Vector2i, slot: Vector2i, tall: Vector2i, at: Vector2
) -> bool:
	var data: TileData = source.get_tile_data(slot, get_cell_alternative_tile(foot))
	var size: Vector2 = Vector2(tall * tile_set.tile_size)
	var corner: Vector2 = map_to_local(foot) - size / 2.0 - Vector2(data.texture_origin)
	var region: Vector2 = Vector2(slot * tile_set.tile_size)
	for probe: Vector2 in PROBES:
		var inside: Vector2 = at + probe - corner
		if inside.x < 0.0 or inside.y < 0.0 or inside.x >= size.x or inside.y >= size.y:
			continue
		if _sheet == null:
			return true
		var pixel: Vector2i = Vector2i(region + inside)
		if _sheet.get_pixelv(pixel).a > 0.5:
			return true
	return false


func _use_tile_data_runtime_update(coords: Vector2i) -> bool:
	return _faded.has(coords)


func _tile_data_runtime_update(_coords: Vector2i, tile_data: TileData) -> void:
	tile_data.modulate.a = FADE
