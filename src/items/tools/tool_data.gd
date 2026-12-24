class_name ToolData
extends ItemData
## A tool for gathering (a pickaxe). It hangs on the hero's ToolBelt, one of
## each kind, and takes no bag space there.

## &"pickaxe"; the GatherData that needs a tool names its kind.
@export var kind: StringName = &"pickaxe"
## Work goes this many times as fast.
@export_range(1.0, 5.0) var speed: float = 1.0
## Chance (0..1) of one more item from each harvest.
@export_range(0.0, 1.0) var bonus_yield: float = 0.0


func is_material() -> bool:
	return false


func get_type_label() -> String:
	return "Tool · %s" % String(kind).capitalize()


## "35% faster, 10% chance of one more".
func describe() -> String:
	var parts: PackedStringArray = []
	if speed > 1.0:
		parts.append("%d%% faster" % roundi((speed - 1.0) * 100.0))
	if bonus_yield > 0.0:
		parts.append("%d%% chance of one more" % roundi(bonus_yield * 100.0))
	return ", ".join(parts) if not parts.is_empty() else "Slow, but it does the job"
