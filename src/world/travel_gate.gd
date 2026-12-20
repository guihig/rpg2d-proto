class_name TravelGate
extends Node2D
## Door/portal to another level. Interact → fade to `target_scene`, placing the
## player at the Marker2D named `target_spawn` under the new level's Spawns.

@export_file("*.tscn") var target_scene: String
@export var target_spawn: StringName = &"Default"
@export var prompt: String = "Enter"
@export var title: String = ""
@export var texture: Texture2D

@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	var sprite: Sprite2D = get_node_or_null(^"Sprite")
	if sprite != null and texture != null:
		sprite.texture = texture
	interactable.prompt = prompt
	interactable.title = title
	interactable.interacted.connect(_on_interacted)


func _on_interacted(_player: Node2D) -> void:
	travel()


func travel() -> void:
	if SceneRouter.is_busy() or target_scene == "":
		return
	GameState.spawn_point = target_spawn
	SaveManager.save_game()
	SceneRouter.change_scene(target_scene)
