class_name FallenTree
extends GatherNode
## A trunk the wind brought down, to be chopped into timber. Nothing places them by hand:
## `spots()` finds some of a land's trees that have room beside them.

const DATA: String = "res://data/gathering/fallen_tree.tres"
## One in this many trees has one lying by it.
const SHARE: int = 24
const TREE_SIZE: Vector2i = Vector2i(3, 4)
## Slots of that size with no timber in them: cacti, rock spires, menhirs, giant flowers.
const NO_WOOD: Array[Vector2i] = [
	Vector2i(15, 22),
	Vector2i(18, 22),
	Vector2i(24, 22),
	Vector2i(27, 22),
	Vector2i(15, 55),
	Vector2i(18, 55),
	Vector2i(12, 80),
	Vector2i(15, 80)
]
const TILE: int = 16
## The left one of the two cells the trunk lies on, from the tree's foot.
const BESIDE: Array[Vector2i] = [Vector2i(1, 1), Vector2i(-2, 1), Vector2i(2, 0), Vector2i(-3, 0)]


## World positions (between the two cells) for the land with these `props`. `open` says
## whether a position can be stood on.
static func spots(props: TileMapLayer, open: Callable) -> PackedVector2Array:
	var out: PackedVector2Array = []
	var outside: Dictionary[Vector2, bool] = {}
	for cell: Vector2i in props.get_used_cells():
		var wood: bool = _is_tree(props, cell) and posmod(hash(cell * 3), SHARE) == 0
		if not wood or props.get_cell_atlas_coords(cell) in NO_WOOD:
			continue
		for side: Vector2i in BESIDE:
			var left: Vector2i = cell + side
			if not _is_free(props, left, open):
				continue
			var at: Vector2 = Vector2(left) * TILE + Vector2(8, 8)
			if Deadwood.leads_out(at, open, outside):
				out.append(at + Vector2(TILE / 2.0, 0))
				break
	return out


static func _is_tree(props: TileMapLayer, cell: Vector2i) -> bool:
	if props.get_cell_source_id(cell) != Deadwood.SCENERY:
		return false
	var source: TileSetAtlasSource = props.tile_set.get_source(Deadwood.SCENERY)
	return source.get_tile_size_in_atlas(props.get_cell_atlas_coords(cell)) == TREE_SIZE


## Both cells empty, with no crown in front of them.
static func _is_free(props: TileMapLayer, left: Vector2i, open: Callable) -> bool:
	for x: int in 2:
		var cell: Vector2i = left + Vector2i(x, 0)
		if props.get_cell_source_id(cell) >= 0:
			return false
		if not open.call(Vector2(cell) * TILE + Vector2(8, 8)):
			return false
	for y: int in range(1, TREE_SIZE.y):
		for x: int in range(-1, 3):
			if _is_tree(props, left + Vector2i(x, y)):
				return false
	return true


func _init() -> void:
	data = load(DATA)
