extends CanvasLayer
## Scene transitions with a fade. Use SceneRouter.change_scene(path) instead of
## get_tree().change_scene_to_file() so every transition looks and behaves the same.

signal scene_changed(path: String)

const FADE_TIME: float = 0.25

var _fade: ColorRect
var _busy: bool = false


func _ready() -> void:
	# The player's window size and keys, before the first screen.
	DisplayMode.apply_saved()
	KeyBindings.load_saved()
	Comfort.load_saved()
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fade)


## Which device was used last, for the names in prompts (InputNames).
func _input(event: InputEvent) -> void:
	InputNames.note(event)


func is_busy() -> bool:
	return _busy


func change_scene(path: String) -> void:
	if _busy:
		push_warning("SceneRouter: transition already in progress, ignoring %s" % path)
		return
	_busy = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	await _fade_to(1.0)
	var err: Error = get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("SceneRouter: failed to load %s (error %d)" % [path, err])
	else:
		# The new scene is swapped in at the end of the frame.
		await get_tree().process_frame
		await get_tree().process_frame
	await _fade_to(0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false
	if err == OK:
		scene_changed.emit(path)


func _fade_to(alpha: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_fade, "color:a", alpha, FADE_TIME)
	await tween.finished
