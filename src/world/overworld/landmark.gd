class_name Landmark
extends Node2D
## A named place in the open world (a ruin, a pool, a cave mouth). Coming
## within `radius` reaches it: EventBus.place_reached (for EXPLORE quest
## objectives) every time you arrive, and the first time a "Discovered" note
## (saved as the flag "place_<id>").

@export var id: StringName
@export var title: String = ""
@export var radius: float = 56.0

var _inside: bool = false


static func flag_for(place_id: StringName) -> StringName:
	return StringName("place_%s" % place_id)


func _ready() -> void:
	add_to_group(&"landmarks")


func _physics_process(_delta: float) -> void:
	var player: Node2D = get_tree().get_first_node_in_group(Player.GROUP) as Node2D
	var near: bool = player != null and player.global_position.distance_to(global_position) < radius
	if near and not _inside:
		reach()
	_inside = near


func reach() -> void:
	var character: Character = GameState.ensure_character()
	if not character.has_flag(flag_for(id)):
		character.set_flag(flag_for(id))
		if title != "":
			Audio.play(&"discover")
			Fx.float_text(
				get_parent(),
				global_position + Vector2(0, -28),
				"Discovered: %s" % title,
				Color("ffcd75")
			)
	EventBus.place_reached.emit(id)
