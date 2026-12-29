class_name DisplayMode
extends RefCounted
## How big the game's window is: the 480x270 picture at 2, 3 or 4 times, or the whole
## screen (always whole pixels: stretch scale mode "integer"). Kept in user://settings.cfg.

const SECTION: String = "display"
const NAMES: PackedStringArray = ["Window x2", "Window x3", "Window x4", "Full screen"]
const FULL: int = 3
## Window x3 (1440x810), as project.godot opens it.
const DEFAULT: int = 1
const BASE: Vector2i = Vector2i(480, 270)

static var path: String = "user://settings.cfg"


static func saved() -> int:
	var file: ConfigFile = ConfigFile.new()
	file.load(path)
	return clampi(int(file.get_value(SECTION, "mode", DEFAULT)), 0, NAMES.size() - 1)


static func save(mode: int) -> void:
	var file: ConfigFile = ConfigFile.new()
	file.load(path)  # keep the volumes and keys
	file.set_value(SECTION, "mode", mode)
	file.save(path)


## Sets the window to `mode`. Nothing happens without a real window (headless runs).
static func apply(mode: int) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if mode == FULL:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	var wanted: Vector2i = BASE * (mode + 2)
	var screen: Rect2i = DisplayServer.screen_get_usable_rect()
	DisplayServer.window_set_size(wanted)
	DisplayServer.window_set_position(screen.position + (screen.size - wanted) / 2)


static func apply_saved() -> void:
	var mode: int = saved()
	if mode != DEFAULT:
		apply(mode)
