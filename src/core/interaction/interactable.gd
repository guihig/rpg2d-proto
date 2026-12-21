class_name Interactable
extends Node2D
## Something the player can use with the `interact` action (talk, open, travel).
## Put it under an NPC/object; connect `interacted` to what should happen.
## The Player picks the closest one in range each frame and calls interact().
## No physics: a distance check over a group is cheap for a few dozen objects.

signal interacted(player: Node2D)

const GROUP: StringName = &"interactables"
const PROMPT_COLOR: Color = Color("ffcd75")

## Verb shown in the prompt, e.g. "Talk", "Open", "Enter".
@export var prompt: String = "Talk"
## Name shown above the prompt (optional).
@export var title: String = ""
@export var radius: float = 22.0
@export var enabled: bool = true
## Prompt position relative to this node.
@export var prompt_offset: Vector2 = Vector2(0, -18)

var focused: bool = false:
	set(value):
		if focused != value:
			focused = value
			queue_redraw()


func _ready() -> void:
	add_to_group(GROUP)
	z_index = 5
	CaveLighting.unshaded(self)


func interact(player: Node2D) -> void:
	if enabled:
		interacted.emit(player)


func can_interact(from: Vector2) -> bool:
	return enabled and global_position.distance_to(from) <= radius


## Closest enabled Interactable within its radius of `from`, or null.
static func closest(tree: SceneTree, from: Vector2) -> Interactable:
	var best: Interactable = null
	var best_distance: float = INF
	for node: Node in tree.get_nodes_in_group(GROUP):
		var candidate: Interactable = node as Interactable
		if candidate == null or not candidate.can_interact(from):
			continue
		var distance: float = candidate.global_position.distance_to(from)
		if distance < best_distance:
			best = candidate
			best_distance = distance
	return best


func _draw() -> void:
	if not focused:
		return
	var font: Font = ThemeDB.fallback_font
	var text: String = "E: %s" % prompt
	var y: float = prompt_offset.y
	if title != "":
		draw_string(
			font, Vector2(-60, y - 9), title, HORIZONTAL_ALIGNMENT_CENTER, 120, 8, Color.WHITE
		)
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var box: Rect2 = Rect2(prompt_offset.x - width / 2.0 - 3, y - 8, width + 6, 11)
	draw_rect(box, Color(0.05, 0.03, 0.08, 0.8))
	draw_rect(box, PROMPT_COLOR, false, 1.0)
	draw_string(font, Vector2(-60, y), text, HORIZONTAL_ALIGNMENT_CENTER, 120, 8, PROMPT_COLOR)
