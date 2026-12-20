class_name Npc
extends Node2D
## A townsperson: sprite + Interactable. What happens on interact is wired by
## the level (open a shop, start dialogue…) through the `interacted` signal.
## With `lines` set and nothing connected, it just talks.

signal interacted(npc: Npc)

@export var display_name: String = "Villager"
@export var texture: Texture2D
@export var prompt: String = "Talk"
@export var flip: bool = false
## Dialogue shown when nothing else handles the interaction.
@export var lines: PackedStringArray = []
## Idle bob (off for objects like chests).
@export var bob: bool = true

var _time: float = 0.0

@onready var sprite: Sprite2D = $Sprite
@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	sprite.texture = texture
	sprite.flip_h = flip
	interactable.prompt = prompt
	interactable.title = display_name
	interactable.interacted.connect(_on_interacted)
	_time = randf() * TAU


func _process(delta: float) -> void:
	# Idle breathing: 1 px bob.
	if not bob:
		return
	_time += delta
	sprite.position.y = -8.0 + roundf(sin(_time * 2.0) * 0.6)


func _on_interacted(player: Node2D) -> void:
	if player != null:
		sprite.flip_h = player.global_position.x < global_position.x
	if interacted.get_connections().is_empty() and not lines.is_empty():
		DialogueBox.show_lines(get_tree(), display_name, lines)
	interacted.emit(self)
