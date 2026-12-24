extends GutTest
## SaveManager writes to a scratch folder; checks round trip and migrations.

var _old_dir: String
var _old_character: Character


func before_each() -> void:
	_old_dir = SaveManager.save_dir
	_old_character = GameState.character
	SaveManager.save_dir = "user://test_saves_%d/" % randi()


func after_each() -> void:
	SaveManager.delete_save()
	DirAccess.remove_absolute(SaveManager.save_dir)
	SaveManager.save_dir = _old_dir
	GameState.character = _old_character


func test_no_save_initially() -> void:
	assert_false(SaveManager.has_save())
	assert_eq(SaveManager.load_game(), ERR_FILE_NOT_FOUND)


func test_save_and_load() -> void:
	var character: Character = GameState.new_character(&"ranger")
	character.add_xp(30)
	character.add_skill_xp(&"ranged", 500)
	assert_eq(SaveManager.save_game(), OK)
	assert_true(SaveManager.has_save())
	assert_false(FileAccess.file_exists(SaveManager.save_path() + ".tmp"), "temp file renamed")

	GameState.new_character(&"warrior")
	assert_eq(SaveManager.load_game(), OK)
	assert_eq(GameState.character.class_data.id, &"ranger")
	assert_eq(GameState.character.level, character.level)
	assert_eq(GameState.character.skill_level(&"ranged"), character.skill_level(&"ranged"))


func test_corrupt_save_is_rejected() -> void:
	DirAccess.make_dir_recursive_absolute(SaveManager.save_dir)
	var file: FileAccess = FileAccess.open(SaveManager.save_path(), FileAccess.WRITE)
	file.store_string("{not json")
	file.close()
	assert_eq(SaveManager.load_game(), ERR_PARSE_ERROR)
	assert_push_error("not valid JSON")


func test_migrates_v0() -> void:
	var v0: Dictionary = {"class_id": "mage", "level": 4}
	var data: Dictionary = SaveManager.migrate(v0)
	assert_eq(int(data.version), SaveManager.VERSION)
	assert_eq(data.character.class_id, "mage")


func test_v3_starts_mining_where_gathering_was() -> void:
	var v2: Dictionary = {
		"version": 2, "character": {"skills": {"gathering": 500, "smithing": 200}}
	}
	var skills: Dictionary = SaveManager.migrate(v2).character.skills
	assert_eq(skills.mining, 500)
	assert_eq(skills.gathering, 500, "Herbalism goes on too")
	assert_eq(skills.smithing, 200)


func test_newer_version_is_refused() -> void:
	assert_eq(SaveManager.migrate({"version": SaveManager.VERSION + 1}), {})
	assert_push_error("newer than the game")
