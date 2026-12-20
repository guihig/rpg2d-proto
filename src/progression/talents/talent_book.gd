class_name TalentBook
extends RefCounted
## A character's learned talents: rank per talent id, one point per level
## above 1. Nodes unlock in branch order. Character keeps `level` in sync.

signal changed

var class_data: ClassData
var level: int = 1
## Talent id -> rank.
var ranks: Dictionary[StringName, int] = {}


func _init(p_class: ClassData = null) -> void:
	class_data = p_class


func points_total() -> int:
	return level - 1


func points_spent() -> int:
	var spent: int = 0
	for value: int in ranks.values():
		spent += value
	return spent


func points_free() -> int:
	return points_total() - points_spent()


func rank(id: StringName) -> int:
	return ranks.get(id, 0)


## Why a talent can't take another point ("" = it can).
func block_reason(talent: TalentData) -> String:
	if rank(talent.id) >= talent.max_rank:
		return "Maxed"
	if points_free() <= 0:
		return "No points"
	if level < talent.level_required:
		return "Needs level %d" % talent.level_required
	var index: int = class_data.talents.find(talent)
	if index < 0:
		return "Not your class"
	if index > 0:
		var previous: TalentData = class_data.talents[index - 1]
		if rank(previous.id) < 1:
			return "Needs %s" % previous.display_name
	return ""


func learn(talent: TalentData) -> bool:
	if block_reason(talent) != "":
		return false
	ranks[talent.id] = rank(talent.id) + 1
	changed.emit()
	return true


func reset() -> void:
	ranks.clear()
	changed.emit()


## Sum of rank × special_value over learned talents with this special.
func value(special: StringName) -> float:
	var total: float = 0.0
	for talent: TalentData in class_data.talents:
		if talent.special == special:
			total += talent.special_value * rank(talent.id)
	return total


## Stat modifiers of learned talents (scaled by rank), tagged with `source`.
func modifiers(source: StringName) -> Array[StatModifier]:
	var result: Array[StatModifier] = []
	for talent: TalentData in class_data.talents:
		var r: int = rank(talent.id)
		if r <= 0:
			continue
		for mod: StatModifier in talent.modifiers:
			result.append(StatModifier.create(mod.stat, mod.flat * r, mod.percent * r, source))
	return result


func to_dict() -> Dictionary:
	var result: Dictionary = {}
	for id: StringName in ranks:
		result[String(id)] = ranks[id]
	return result


## Unknown ids are dropped; if the level can't pay for the ranks (e.g. after a
## rebalance) every point is refunded.
func load_dict(d: Dictionary) -> void:
	ranks.clear()
	for key: String in d:
		var talent: TalentData = class_data.find_talent(StringName(key))
		if talent != null:
			ranks[talent.id] = clampi(int(d[key]), 0, talent.max_rank)
	if points_free() < 0:
		ranks.clear()
