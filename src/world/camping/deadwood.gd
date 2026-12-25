class_name Deadwood
extends GatherNode
## Branches to pick up beside a stump, a fallen log, driftwood or some of the dead trees
## (firewood). Nothing places them by hand: `spots()` finds them on any land's map.

const DATA: String = "res://data/gathering/deadwood.tres"
## Scenery sheet slots that leave branches: all of these…
const LYING: Array[Vector2i] = [Vector2i(14, 8), Vector2i(16, 8), Vector2i(18, 8), Vector2i(20, 26)]
## …and one in TREE_SHARE of these.
const TREES: Array[Vector2i] = [
	Vector2i(15, 4), Vector2i(18, 4), Vector2i(21, 4), Vector2i(24, 4), Vector2i(21, 22)
]
const TREE_SHARE: int = 3
const SCENERY: int = 1
const TILE: int = 16
## Open tiles that must be within reach of a pile.
const WAY_OUT: int = 400
## Where the branches lie: in front of it, else beside it.
const BESIDE: Array[Vector2i] = [Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(2, 0)]


## World positions for the branches of the land with these `props`. `open` says whether a
## position can be stood on.
static func spots(props: TileMapLayer, open: Callable) -> PackedVector2Array:
	var out: PackedVector2Array = []
	var outside: Dictionary[Vector2, bool] = {}
	for cell: Vector2i in props.get_used_cells():
		if props.get_cell_source_id(cell) != SCENERY:
			continue
		var slot: Vector2i = props.get_cell_atlas_coords(cell)
		var tree: bool = slot in TREES and posmod(hash(cell), TREE_SHARE) == 0
		if not (slot in LYING or tree):
			continue
		for side: Vector2i in BESIDE:
			var at: Vector2 = Vector2(cell + side) * TILE + Vector2(8, 8)
			var free: bool = props.get_cell_source_id(cell + side) < 0 and open.call(at)
			if free and _leads_out(at, open, outside):
				out.append(at)
				break
	return out


## Whether you can walk away from `at`: some gaps between trees and water are closed off.
## `outside` remembers the ground already known to lead out.
static func _leads_out(at: Vector2, open: Callable, outside: Dictionary[Vector2, bool]) -> bool:
	var seen: Dictionary[Vector2, bool] = {at: true}
	var edge: Array[Vector2] = [at]
	while not edge.is_empty() and seen.size() < WAY_OUT:
		var from: Vector2 = edge.pop_front()
		for step: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			var next: Vector2 = from + step * TILE
			if outside.has(next):
				outside.merge(seen)
				return true
			if not seen.has(next) and open.call(next):
				seen[next] = true
				edge.append(next)
	if seen.size() < WAY_OUT:
		return false
	outside.merge(seen)
	return true


func _init() -> void:
	data = load(DATA)
