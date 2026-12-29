class_name Comfort
extends RefCounted
## Screen shake and flashes, for players who don't want them: shake full, half or off;
## flashes full or soft (hit flashes at a third). Kept in user://settings.cfg.

const SECTION: String = "comfort"
const SHAKES: PackedStringArray = ["Full", "Half", "Off"]
const SHAKE_SCALE: PackedFloat32Array = [1.0, 0.5, 0.0]
const FLASHES: PackedStringArray = ["Full", "Soft"]
const FLASH_SCALE: PackedFloat32Array = [1.0, 0.35]

static var path: String = "user://settings.cfg"
static var shake: int = 0
static var flashes: int = 0


static func load_saved() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.load(path)
	shake = clampi(int(file.get_value(SECTION, "shake", 0)), 0, SHAKES.size() - 1)
	flashes = clampi(int(file.get_value(SECTION, "flashes", 0)), 0, FLASHES.size() - 1)


static func save() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.load(path)  # keep the volumes, window and keys
	file.set_value(SECTION, "shake", shake)
	file.set_value(SECTION, "flashes", flashes)
	file.save(path)


## How much of a shake to give (0..1).
static func shake_scale() -> float:
	return SHAKE_SCALE[shake]


## How strong a white hit flash is (0..1).
static func flash_scale() -> float:
	return FLASH_SCALE[flashes]
