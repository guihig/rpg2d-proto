class_name HomePlan
extends RefCounted
## The floor plan of a house with these rooms, in cells: which are floor, which show a wall,
## and where furniture may stand. Pure (no nodes), so it can be tested.

const TILE: int = 16
## A wall shows this many cells above the floor behind it.
const WALL_ROWS: int = 2

## Floor cell -> stone? (rooms and the ways between them)
var floors: Dictionary[Vector2i, bool] = {}
## Wall cell -> [stone?, the row that touches the floor?]
var walls: Dictionary[Vector2i, Array] = {}
## Cells in a doorway or one step beside it: always free.
var ways: Dictionary[Vector2i, bool] = {}
## Doorway cells that belong to no room.
var _doors: Dictionary[Vector2i, bool] = {}


func _init(rooms: Array[HomeRoomData]) -> void:
	for room: HomeRoomData in rooms:
		for cell: Vector2i in cells_of(room.floor_area):
			floors[cell] = room.stone
	for room: HomeRoomData in rooms:
		for cell: Vector2i in cells_of(room.doorway):
			floors[cell] = false
			_doors[cell] = true
	for cell: Vector2i in _doors:
		for step: Vector2i in [
			Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT
		]:
			if floors.has(cell + step):
				ways[cell + step] = true
	for cell: Vector2i in floors:
		if floors.has(cell + Vector2i.UP):
			continue
		for up: int in range(1, WALL_ROWS + 1):
			var above: Vector2i = cell - Vector2i(0, up)
			if floors.has(above):
				break
			walls[above] = [floors[cell], up == 1]


static func cells_of(area: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y: int in range(area.position.y, area.end.y):
		for x: int in range(area.position.x, area.end.x):
			out.append(Vector2i(x, y))
	return out


## Why something can't stand on `area` (px): "" = it can. `taken` are the things that are
## there already.
func problem(area: Rect2, taken: Array[Rect2]) -> String:
	var from: Vector2i = Vector2i((area.position / TILE).floor())
	var to: Vector2i = Vector2i(((area.end - Vector2.ONE) / TILE).floor())
	for cell: Vector2i in cells_of(Rect2i(from, to - from + Vector2i.ONE)):
		if not floors.has(cell) or _doors.has(cell):
			return "Needs floor under it"
		if ways.has(cell):
			return "Keep the doorway clear"
	for other: Rect2 in taken:
		if other.intersects(area):
			return "Something is in the way"
	return ""
