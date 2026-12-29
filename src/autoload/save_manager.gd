extends Node
## Saves/loads GameState.character as versioned JSON in user://saves/.
## Never stores node paths or resources: only ids and plain values.
## Bump VERSION when the format changes and add a step to _migrate().

const VERSION: int = 4
## The heroes kept side by side (the title's slot list). slot_1 is the old single save.
const SLOTS: PackedStringArray = ["slot_1", "slot_2", "slot_3"]

## Overridable (tests point it at a scratch folder).
var save_dir: String = "user://saves/"
var slot: String = "slot_1"


func save_path() -> String:
	return save_dir.path_join(slot + ".json")


func has_save() -> bool:
	return FileAccess.file_exists(save_path())


func save_game() -> Error:
	var character: Character = GameState.character
	if character == null:
		return ERR_UNCONFIGURED
	DirAccess.make_dir_recursive_absolute(save_dir)
	var data: Dictionary = {
		"version": VERSION,
		"saved_at": Time.get_datetime_string_from_system(true),
		"hardcore": GameState.hardcore,
		"character": character.to_dict(),
	}
	# Write to a temp file first so a crash mid-write can't corrupt the save.
	var tmp_path: String = save_path() + ".tmp"
	var file: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		var open_error: Error = FileAccess.get_open_error()
		push_error("SaveManager: can't write %s (%s)" % [tmp_path, error_string(open_error)])
		return open_error
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return DirAccess.rename_absolute(tmp_path, save_path())


## Loads the save into GameState. Returns OK, or an error if missing/corrupt.
func load_game() -> Error:
	if not has_save():
		return ERR_FILE_NOT_FOUND
	var text: String = FileAccess.get_file_as_string(save_path())
	# JSON.new().parse() reports errors to us instead of printing engine errors.
	var json: JSON = JSON.new()
	var parsed: Variant = json.data if json.parse(text) == OK else null
	if not parsed is Dictionary:
		push_error("SaveManager: %s is not valid JSON" % save_path())
		return ERR_PARSE_ERROR
	var data: Dictionary = migrate(parsed)
	if data.is_empty():
		return ERR_FILE_UNRECOGNIZED
	var character: Character = Character.from_dict(
		data.get("character", {}), GameState.get_class_data
	)
	if character == null:
		return ERR_INVALID_DATA
	GameState.character = character
	GameState.hardcore = data.get("hardcore", false)
	return OK


## What the title shows of `slot_id` without loading it: class_id, level, land, saved_at
## (empty if there is no readable save there).
func peek(slot_id: String) -> Dictionary:
	var path: String = save_dir.path_join(slot_id + ".json")
	if not FileAccess.file_exists(path):
		return {}
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return {}
	var hero: Dictionary = json.data.get("character", {})
	return {
		"class_id": String(hero.get("class_id", "")),
		"level": int(hero.get("level", 1)),
		"land": String(hero.get("land", "")),
		"saved_at": String(json.data.get("saved_at", "")),
	}


## The slot saved last, or "" when there is none (Continue picks it).
func latest_slot() -> String:
	var best: String = ""
	var best_at: String = ""
	for slot_id: String in SLOTS:
		var info: Dictionary = peek(slot_id)
		if not info.is_empty() and String(info.saved_at) >= best_at:
			best = slot_id
			best_at = info.saved_at
	return best


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(save_path())


## Brings older save data up to VERSION, one step at a time.
## Returns {} if the data is from a newer game version (can't be read safely).
func migrate(data: Dictionary) -> Dictionary:
	var version: int = int(data.get("version", 0))
	if version > VERSION:
		push_error("SaveManager: save version %d is newer than the game (%d)" % [version, VERSION])
		return {}
	while version < VERSION:
		match version:
			0:
				# v0 (pre-release prototype) had no "character" wrapper.
				data = {"version": 1, "character": data}
			1:
				# v2 replaced talent branches with the wheel: refund every point.
				(data.get("character", {}) as Dictionary)["talents"] = []
			2:
				# v3 split Mining from Gathering (now Herbalism): both go on from
				# what was learned together.
				var hero: Dictionary = data.get("character", {})
				var skills: Dictionary = hero.get("skills", {})
				if skills.has("gathering"):
					skills["mining"] = skills["gathering"]
			3:
				# v4 moved leather, robes and bags from the forge to a craft of
				# their own: it goes on from what was learned at the forge.
				var smith: Dictionary = data.get("character", {})
				var known: Dictionary = smith.get("skills", {})
				if known.has("smithing"):
					known["leatherworking"] = known["smithing"]
		version += 1
		data["version"] = version
	return data


func _notification(what: int) -> void:
	# Autosave when the window is closed mid-run.
	if what == NOTIFICATION_WM_CLOSE_REQUEST and GameState.character != null:
		save_game()
