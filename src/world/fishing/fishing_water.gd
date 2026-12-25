class_name FishingWater
extends Node2D
## A stretch of water with fish: keeps `count` ripples on it, each at one of `spots`,
## and moves one to another spot when it has given its catches. The spots come from
## the map builders (tools/content/fishing_spots.gd), which find the water beside
## ground you can stand on.

## No two ripples closer than this.
const APART: float = 56.0

@export var data: FishingData
@export var count: int = 2
## Water cells to show rings on (global pixels), and where to stand for each.
@export var spots: PackedVector2Array
@export var stands: PackedVector2Array


func _ready() -> void:
	for i: int in mini(count, spots.size()):
		var ripple: Ripple = Ripple.new()
		ripple.name = "Ripple%d" % (i + 1)
		ripple.data = data
		add_child(ripple)
		ripple.spent.connect(_move.bind(ripple))
		_move(ripple)


## To a random spot that is neither the last one nor beside another ripple, also one of
## other fish in the same water.
func _move(ripple: Ripple) -> void:
	var free: Array[int] = []
	for i: int in spots.size():
		if _is_free(spots[i]):
			free.append(i)
	var pick: int = 0
	if free.is_empty():
		pick = GameState.rng.randi_range(0, spots.size() - 1)
	else:
		pick = free[GameState.rng.randi_range(0, free.size() - 1)]
	ripple.appear(spots[pick], stands[pick])


func _is_free(at: Vector2) -> bool:
	for node: Node in get_tree().get_nodes_in_group(&"gather_nodes"):
		if node is Ripple and (node as Ripple).global_position.distance_to(at) < APART:
			return false
	return true
