class_name SideLevel
extends Level
## A side-view level: starts the player at the last checkpoint (if any), adds
## a backdrop colour and shows the level title for a few seconds.

const BACKDROP: Color = Color("16121f")
const TITLE_TIME: float = 4.0

@export var title: String = ""


func _ready() -> void:
	super._ready()
	if GameState.side_checkpoint != Vector2.INF:
		player.global_position = GameState.side_checkpoint
	(player as SidePlayer).safe_position = player.global_position
	player.camera.reset_smoothing()
	RenderingServer.set_default_clear_color(BACKDROP)
	_show_title()


func _exit_tree() -> void:
	RenderingServer.set_default_clear_color(
		ProjectSettings.get_setting(
			&"rendering/environment/defaults/default_clear_color", Color(0.3, 0.3, 0.3)
		)
	)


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
