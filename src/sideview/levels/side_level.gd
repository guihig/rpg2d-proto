class_name SideLevel
extends Level
## A side-view level: starts the player at the last checkpoint in this level
## (if any), adds a backdrop colour and shows the level title. With a boss
## (group "boss") and `boss_flag`, the World/Exit gate opens when it dies; once
## the flag is set the boss stays gone.

const BACKDROP: Color = Color("16121f")
const TITLE_TIME: float = 4.0

@export var title: String = ""
## Set on the character when the level is entered (e.g. where Continue starts).
@export var enter_flag: StringName = &""
## Set when this level's boss dies; also what the exit gate waits for.
@export var boss_flag: StringName = &""


func _ready() -> void:
	super._ready()
	var character: Character = GameState.ensure_character()
	if enter_flag != &"":
		character.set_flag(enter_flag)
	if GameState.side_checkpoint_level != scene_file_path:
		GameState.side_checkpoint = Vector2.INF
	if GameState.side_checkpoint != Vector2.INF:
		player.global_position = GameState.side_checkpoint
	(player as SidePlayer).safe_position = player.global_position
	player.camera.reset_smoothing()
	RenderingServer.set_default_clear_color(BACKDROP)
	_setup_boss(character)
	_show_title()


func _exit_tree() -> void:
	RenderingServer.set_default_clear_color(
		ProjectSettings.get_setting(
			&"rendering/environment/defaults/default_clear_color", Color(0.3, 0.3, 0.3)
		)
	)


func _setup_boss(character: Character) -> void:
	var boss: Boss = get_tree().get_first_node_in_group(Boss.BOSS_GROUP) as Boss
	if boss == null or boss_flag == &"":
		return
	if character.has_flag(boss_flag):
		boss.queue_free()
		return
	boss.health.died.connect(_on_boss_died)


func _on_boss_died() -> void:
	GameState.ensure_character().set_flag(boss_flag)
	var gate: TravelGate = get_node_or_null(^"World/Exit") as TravelGate
	if gate != null:
		gate.unlock()
	SaveManager.save_game()


func _show_title() -> void:
	if title == "":
		return
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var label: Label = Label.new()
	label.theme = UiTheme.get_theme()
	label.text = title
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(label)
	label.position = Vector2(0, 60)
	label.size = Vector2(480, 16)
	var tween: Tween = label.create_tween()
	tween.tween_interval(TITLE_TIME)
	tween.tween_property(label, "modulate:a", 0.0, 1.0)
	tween.tween_callback(layer.queue_free)
