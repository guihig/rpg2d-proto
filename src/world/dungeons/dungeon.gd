class_name Dungeon
extends Level
## A generated dungeon (tools/build_dungeons.gd): EncounterRooms under World,
## gates that may wait for a room. Shows the dungeon's name on entry and sets
## `enter_flag` on the character (e.g. unlocks a shortcut gate in town).

@export var title: String = ""
@export var enter_flag: StringName = &""


func _ready() -> void:
	super._ready()
	var character: Character = GameState.ensure_character()
	if enter_flag != &"" and not character.has_flag(enter_flag):
		character.set_flag(enter_flag)
		SaveManager.save_game()
	if title != "":
		Fx.float_text($World, player.global_position + Vector2(0, -24), title, Color("ffcd75"))


func rooms() -> Array[EncounterRoom]:
	var result: Array[EncounterRoom] = []
	for node: Node in $World.get_children():
		if node is EncounterRoom:
			result.append(node)
	return result
