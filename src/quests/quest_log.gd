class_name QuestLog
extends RefCounted
## Per-character quest progress: active quests with kill counters, and the set
## of finished quests. Pure data; Character owns one and saves it.

signal changed(quest_id: StringName)

enum Status { UNAVAILABLE, AVAILABLE, ACTIVE, READY, DONE }

## quest id -> counts (kills, crafts, places), one per objective (COLLECT stays 0).
var active: Dictionary[StringName, Array] = {}
var done: Array[StringName] = []


func state_of(quest: QuestData, inventory: Inventory) -> Status:
	if quest.id in done:
		return Status.DONE
	if active.has(quest.id):
		return Status.READY if is_complete(quest, inventory) else Status.ACTIVE
	for required: StringName in quest.requires:
		if required not in done:
			return Status.UNAVAILABLE
	return Status.AVAILABLE


func accept(quest: QuestData) -> bool:
	if active.has(quest.id) or quest.id in done:
		return false
	var counts: Array = []
	counts.resize(quest.objectives.size())
	counts.fill(0)
	active[quest.id] = counts
	changed.emit(quest.id)
	return true


## Counts a kill for every active quest that wants this enemy.
func record_kill(enemy_id: StringName) -> void:
	_count(QuestObjective.Kind.KILL, enemy_id)


## Counts a craft for every active quest that wants this item crafted.
func record_craft(item_id: StringName) -> void:
	_count(QuestObjective.Kind.CRAFT, item_id)


func _count(kind: QuestObjective.Kind, target: StringName) -> void:
	for quest_id: StringName in active:
		var quest: QuestData = QuestDB.get_quest(quest_id)
		if quest == null:
			continue
		var counts: Array = active[quest_id]
		for i: int in quest.objectives.size():
			var objective: QuestObjective = quest.objectives[i]
			if (
				objective.kind == kind
				and objective.target == target
				and counts[i] < objective.count
			):
				counts[i] += 1
				changed.emit(quest_id)


## Counts a place reached (a zone, a landmark, a lamp lit) for every active quest that
## wants it.
func record_place(place_id: StringName) -> void:
	for quest_id: StringName in active:
		var quest: QuestData = QuestDB.get_quest(quest_id)
		if quest == null:
			continue
		var counts: Array = active[quest_id]
		for i: int in quest.objectives.size():
			var objective: QuestObjective = quest.objectives[i]
			if (
				objective.kind == QuestObjective.Kind.EXPLORE
				and objective.target == place_id
				and counts[i] < objective.count
			):
				counts[i] += 1
				changed.emit(quest_id)


func progress(quest: QuestData, index: int, inventory: Inventory) -> int:
	var objective: QuestObjective = quest.objectives[index]
	if objective.kind == QuestObjective.Kind.COLLECT:
		return mini(inventory.count_of(objective.target), objective.count)
	var counts: Array = active.get(quest.id, [])
	return counts[index] if index < counts.size() else 0


func is_complete(quest: QuestData, inventory: Inventory) -> bool:
	if not active.has(quest.id):
		return false
	for i: int in quest.objectives.size():
		if progress(quest, i, inventory) < quest.objectives[i].count:
			return false
	return true


## Marks the quest done and takes COLLECT items. Rewards are given by Character.
func complete(quest: QuestData, inventory: Inventory) -> bool:
	if not is_complete(quest, inventory):
		return false
	for objective: QuestObjective in quest.objectives:
		if objective.kind == QuestObjective.Kind.COLLECT:
			inventory.remove(objective.target, objective.count)
	active.erase(quest.id)
	done.append(quest.id)
	changed.emit(quest.id)
	return true


func to_dict() -> Dictionary:
	var active_data: Dictionary = {}
	for quest_id: StringName in active:
		active_data[String(quest_id)] = active[quest_id]
	var done_data: Array = []
	for quest_id: StringName in done:
		done_data.append(String(quest_id))
	return {"active": active_data, "done": done_data}


func load_dict(d: Dictionary) -> void:
	active.clear()
	done.clear()
	var active_data: Dictionary = d.get("active", {})
	for key: String in active_data:
		var quest: QuestData = QuestDB.get_quest(StringName(key))
		if quest == null:
			continue
		var counts: Array = []
		for i: int in quest.objectives.size():
			var saved: Array = active_data[key]
			counts.append(int(saved[i]) if i < saved.size() else 0)
		active[quest.id] = counts
	for key: Variant in d.get("done", []):
		done.append(StringName(str(key)))
