class_name TalentWheel
extends Resource
## The talent wheel every class shares: where each talent sits and what it
## links to. Built by tools/content/talent_wheel_layout.gd into
## data/talents/wheel.tres. Spots are indices; saves use their `keys`.

const PATH: String = "res://data/talents/wheel.tres"

@export var keys: Array[StringName] = []
@export var talents: Array[TalentData] = []
@export var positions: PackedVector2Array = []
## Wedge index of each spot.
@export var wedges: PackedInt32Array = []
## Pairs of linked spots: a0, b0, a1, b1…
@export var links: PackedInt32Array = []
## Per link: radius of the ring it follows (0 = a straight line).
@export var link_radii: PackedFloat32Array = []
@export_group("Wedges")
@export var wedge_names: PackedStringArray = []
@export var wedge_themes: PackedStringArray = []
@export var wedge_colors: PackedColorArray = []
## Class that starts in each wedge.
@export var wedge_classes: Array[StringName] = []

var _neighbors: Array[PackedInt32Array] = []


static func main() -> TalentWheel:
	return load(PATH)


func size() -> int:
	return keys.size()


func neighbors(spot: int) -> PackedInt32Array:
	if _neighbors.is_empty():
		_neighbors.resize(size())
		for i: int in range(0, links.size(), 2):
			_neighbors[links[i]].append(links[i + 1])
			_neighbors[links[i + 1]].append(links[i])
	return _neighbors[spot]


func class_of(spot: int) -> StringName:
	return wedge_classes[wedges[spot]]


func start_of(class_id: StringName) -> int:
	return keys.find(StringName("start_%s" % class_id))


## Can `class_id` ever take this spot? Class talents are for their own class.
func is_open_to(spot: int, class_id: StringName) -> bool:
	var talent: TalentData = talents[spot]
	if not talent.finished:
		return false
	if talent.kind == TalentData.Kind.CLASS or talent.kind == TalentData.Kind.START:
		return class_of(spot) == class_id
	return true


## Shortest way from the `taken` spots to `goal`: the spots to take, in order
## ([] if taken already or out of reach).
func path_to(goal: int, taken: Dictionary[int, bool], class_id: StringName) -> PackedInt32Array:
	var path: PackedInt32Array = []
	var came_from: Dictionary[int, int] = {}
	var queue: Array[int] = []
	for spot: int in taken:
		came_from[spot] = -1
		queue.append(spot)
	var head: int = 0
	while head < queue.size() and not came_from.has(goal):
		var spot: int = queue[head]
		head += 1
		for next: int in neighbors(spot):
			if not came_from.has(next) and is_open_to(next, class_id):
				came_from[next] = spot
				queue.append(next)
	var step: int = goal if came_from.has(goal) else -1
	while step >= 0 and not taken.has(step):
		path.append(step)
		step = came_from[step]
	path.reverse()
	return path


## The `taken` spots still linked to `start` once `without` is gone.
func still_linked(
	taken: Dictionary[int, bool], start: int, without: int = -1
) -> Dictionary[int, bool]:
	var reached: Dictionary[int, bool] = {start: true}
	var stack: Array[int] = [start]
	while not stack.is_empty():
		for next: int in neighbors(stack.pop_back()):
			if next != without and taken.has(next) and not reached.has(next):
				reached[next] = true
				stack.append(next)
	var kept: Dictionary[int, bool] = {}
	for spot: int in taken:  # keeps the order they were taken in
		if reached.has(spot):
			kept[spot] = true
	return kept
