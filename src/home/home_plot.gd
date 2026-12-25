class_name HomePlot
extends Node2D
## A plot of land in the world (a layout's PLOT): stakes and a sign while it is for sale,
## then a fence, and the hero's house once they have built it here. The space beside the
## house is for a garden. Its position is the plot's top left corner.

const GROUP: StringName = &"home_plots"
## The spawn marker in front of the door.
const MARKER: StringName = &"HomeDoor"
const HOME_SCENE: String = "res://src/home/home.tscn"
const TILE: int = 16
const SIZE: Vector2i = Vector2i(12, 9)
## Everything stands on its feet, from the plot's corner (px).
const HOUSE_AT: Vector2 = Vector2(64, 96)
const DOOR_AT: Vector2 = Vector2(64, 98)
const WAKE_AT: Vector2 = Vector2(64, 112)
const SIGN_AT: Vector2 = Vector2(92, 124)
const STAKES: Array[Vector2] = [
	Vector2(8, 14), Vector2(184, 14), Vector2(8, 142), Vector2(184, 142)
]
## The gap in the fence.
const GATE: Array[Vector2i] = [Vector2i(3, 8), Vector2i(4, 8)]
const FENCE: Vector2i = Vector2i(10, 26)
const POST: Vector2i = Vector2i(11, 26)
## Middles of the garden beds, in the order they are dug, and who watches over them.
const BEDS: Array[Vector2] = [
	Vector2(128, 78),
	Vector2(160, 78),
	Vector2(128, 106),
	Vector2(160, 106),
	Vector2(128, 50),
	Vector2(160, 50)
]
const SCARECROW_AT: Vector2 = Vector2(144, 36)
const SCARECROW: Rect2 = Rect2(128, 2912, 16, 32)
const LAMP: Color = Color(1.0, 0.78, 0.45)

## The land it is in (Lands).
@export var land: StringName = Lands.HOME

var _home: Homestead
var _parts: Node2D
var _screen: HomeScreen
var _telling: bool = false


## Whether `at` (world px) is on a plot, or right beside one.
static func covers(tree: SceneTree, at: Vector2) -> bool:
	for node: Node in tree.get_nodes_in_group(GROUP):
		var plot: HomePlot = node as HomePlot
		if plot != null and Rect2(plot.global_position, SIZE * TILE).grow(TILE).has_point(at):
			return true
	return false


func _ready() -> void:
	add_to_group(GROUP)
	y_sort_enabled = true
	_home = GameState.ensure_character().home
	_home.changed.connect(_show)
	_home.garden.changed.connect(_show)
	EventBus.quest_updated.connect(func(_quest: StringName) -> void: _tell_quests())
	_show()
	_tell_quests()


## Whether the hero's house stands here.
func has_house() -> bool:
	return _home.has_house() and _home.land == land


## What you built before a quest asked for it counts too.
func _tell_quests() -> void:
	if _telling:
		return
	_telling = true
	for place: StringName in _home.places():
		EventBus.place_reached.emit(place)
	_telling = false


func _show() -> void:
	if _parts != null:
		remove_child(_parts)
		_parts.queue_free()
	_parts = Node2D.new()
	_parts.y_sort_enabled = true
	add_child(_parts)
	var mine: bool = _home.owns(land)
	_fence(mine)
	if not mine:
		for at: Vector2 in STAKES:
			_stand(&"stake", at)
	_stand(&"sign_own" if mine else &"sign_sale", SIGN_AT)
	HomeInterior.block(_parts, SIGN_AT + Vector2(0, -3), Vector2(8, 5))
	var title: String = "Your land" if mine else HomeCatalog.open().plot(land).title
	var sign: Interactable = _spot(SIGN_AT, title, "Plans" if mine else "Read")
	sign.interacted.connect(_open_plans)
	if has_house():
		_add_house()
	_add_garden()


func _add_house() -> void:
	var look: StringName = _home.look()
	_stand(look, HOUSE_AT)
	var width: float = HomeSheet.PIECES[look].size.x - 14.0
	HomeInterior.block(_parts, HOUSE_AT + Vector2(0, -15), Vector2(width, 28))
	var lamp: FlickerLight = FlickerLight.new()
	lamp.radius = 56
	lamp.tint = LAMP
	lamp.position = DOOR_AT + Vector2(12, -14)
	_parts.add_child(lamp)
	var door: Interactable = _spot(DOOR_AT, "Home", "Enter")
	door.prompt_offset = Vector2(0, -28)
	door.interacted.connect(_enter)


func _add_garden() -> void:
	var beds: Array[GardenBed] = _home.garden.beds(land)
	for i: int in beds.size():
		var patch: GardenPatch = GardenPatch.new()
		patch.bed = beds[i]
		patch.land = land
		patch.position = BEDS[i]
		_parts.add_child(patch)
	if not beds.is_empty():
		var straw: AtlasTexture = AtlasTexture.new()
		straw.atlas = GatherNode.TEXTURE
		straw.region = SCARECROW
		_parts.add_child(HomeInterior.standing(straw, SCARECROW_AT))
		HomeInterior.block(_parts, SCARECROW_AT + Vector2(0, -2), Vector2(4, 4))


func _stand(piece: StringName, at: Vector2) -> void:
	_parts.add_child(HomeInterior.standing(HomeSheet.picture(piece), at))


func _spot(at: Vector2, title: String, prompt: String) -> Interactable:
	var spot: Interactable = Interactable.new()
	spot.title = title
	spot.prompt = prompt
	spot.position = at
	spot.prompt_offset = Vector2(0, -26)
	_parts.add_child(spot)
	return spot


## The same fence as the farm's, on the land's Props layer.
func _fence(up: bool) -> void:
	var props: TileMapLayer = get_parent().get_node_or_null(^"Map/Props") as TileMapLayer
	if props == null:
		return
	var corner: Vector2i = Vector2i((position / TILE).round())
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			var cell: Vector2i = Vector2i(x, y)
			var row: bool = y == 0 or y == SIZE.y - 1
			if not (row or x == 0 or x == SIZE.x - 1) or cell in GATE:
				continue
			if up:
				props.set_cell(corner + cell, 0, FENCE if row else POST)
			else:
				props.erase_cell(corner + cell)


func _open_plans(_player: Node2D) -> void:
	if _screen == null:
		_screen = HomeScreen.new()
		_screen.name = "HomeScreen"
		add_child(_screen)
	_screen.open_at(land, false)


func _enter(_player: Node2D) -> void:
	if SceneRouter.is_busy():
		return
	Audio.play(&"door")
	SaveManager.save_game()
	SceneRouter.change_scene(HOME_SCENE)
