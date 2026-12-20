class_name QuestDB
extends RefCounted
## Lookup of QuestData by id (scans data/quests/ once).

const QUESTS_DIR: String = "res://data/quests/"

static var _quests: Dictionary[StringName, QuestData] = {}


static func get_quest(id: StringName) -> QuestData:
	_ensure()
	return _quests.get(id)


static func all_quests() -> Array[QuestData]:
	_ensure()
	return _quests.values()


## Quests offered by an NPC (by display name), in a stable order.
static func quests_for(giver: String) -> Array[QuestData]:
	var result: Array[QuestData] = []
	for quest: QuestData in all_quests():
		if quest.giver == giver:
			result.append(quest)
	result.sort_custom(func(a: QuestData, b: QuestData) -> bool: return a.id < b.id)
	return result


static func _ensure() -> void:
	if not _quests.is_empty():
		return
	for file: String in DirAccess.get_files_at(QUESTS_DIR):
		file = file.trim_suffix(".remap")
		if not file.ends_with(".tres"):
			continue
		var quest: QuestData = load(QUESTS_DIR + file) as QuestData
		if quest != null:
			_quests[quest.id] = quest
