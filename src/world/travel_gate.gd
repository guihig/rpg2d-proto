class_name TravelGate
extends Node2D
## Door/portal to another level. Interact → fade to `target_scene`, placing the
## player at the Marker2D named `target_spawn` under the new level's Spawns.

@export_file("*.tscn") var target_scene: String
@export var target_spawn: StringName = &"Default"
@export var prompt: String = "Enter"
@export var title: String = ""
@export var texture: Texture2D
## Locked until this EncounterRoom is cleared (optional).
@export var unlock_room: NodePath
## Locked until the character has this flag (optional).
@export var required_flag: StringName = &""
## Shown when a locked gate is used.
@export var locked_message: String = "Sealed."

var locked: bool = false

@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	var sprite: Sprite2D = get_node_or_null(^"Sprite")
	if sprite != null and texture != null:
		sprite.texture = texture
	interactable.prompt = prompt
	interactable.title = title
	interactable.interacted.connect(_on_interacted)
	if required_flag != &"" and not GameState.ensure_character().has_flag(required_flag):
		_set_locked(true)
	var room: EncounterRoom = get_node_or_null(unlock_room) as EncounterRoom
	if room != null and not room.is_cleared:
		_set_locked(true)
		room.cleared.connect(_set_locked.bind(false))


func unlock() -> void:
	_set_locked(false)


func _set_locked(value: bool) -> void:
	locked = value
	modulate = Color(0.55, 0.55, 0.65) if value else Color.WHITE
	interactable.prompt = "Sealed" if value else prompt
	interactable.queue_redraw()


func _on_interacted(_player: Node2D) -> void:
	if locked:
		Fx.float_text(
			get_parent(), global_position + Vector2(0, -26), locked_message, Color(0.8, 0.8, 0.8)
		)
		return
	travel()


func travel() -> void:
	if SceneRouter.is_busy() or target_scene == "":
		return
	GameState.spawn_point = target_spawn
	SaveManager.save_game()
	SceneRouter.change_scene(target_scene)
