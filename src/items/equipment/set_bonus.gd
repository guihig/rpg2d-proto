class_name SetBonus
extends Resource
## What a GearSetData gives while at least `pieces` of it are worn.

@export var pieces: int = 2
## Stat &"power" means the wearer's own attack stat.
@export var modifiers: Array[StatModifier] = []
## The named effects talents and legendaries use (see TalentData), and the
## sentence that explains them.
@export var specials: Dictionary[StringName, float] = {}
@export var text: String = ""


## The modifiers for a wearer of `class_data`, tagged with `source`.
func modifiers_for(class_data: ClassData, source: StringName) -> Array[StatModifier]:
	var result: Array[StatModifier] = []
	for mod: StatModifier in modifiers:
		var stat: StringName = class_data.attack_stat if mod.stat == &"power" else mod.stat
		result.append(StatModifier.create(stat, mod.flat, mod.percent, source))
	return result


func describe(class_data: ClassData) -> String:
	var parts: PackedStringArray = []
	for mod: StatModifier in modifiers_for(class_data, &"describe"):
		parts.append(mod.describe())
	var stats: String = ", ".join(parts)
	if text == "" or stats == "":
		return stats + text
	return "%s. %s" % [stats, text]
