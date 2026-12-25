class_name ToolData
extends ItemData
## Something worn on the hero's ToolBelt, one of each kind, where it takes no bag
## space: a pickaxe, knife or rod for gathering, or a quiver for the arrows.

## &"pickaxe", &"knife", &"rod" or &"quiver"; the GatherData that needs a tool names its kind.
@export var kind: StringName = &"pickaxe"
## Work goes this many times as fast.
@export_range(1.0, 5.0) var speed: float = 1.0
## Chance (0..1) of one more item from each harvest.
@export_range(0.0, 1.0) var bonus_yield: float = 0.0
## Rare finds (GatherData.gem) come this many times as often.
@export_range(1.0, 10.0) var luck: float = 1.0
## Can fish in lava.
@export var heatproof: bool = false


func is_material() -> bool:
	return false


func get_type_label() -> String:
	return "Tool · %s" % String(kind).capitalize()


## "35% faster, 10% chance of one more".
func describe() -> String:
	if kind == ToolBelt.QUIVER:
		return "Arrows go in with your materials"
	var parts: PackedStringArray = []
	if speed > 1.0:
		parts.append("%d%% faster" % roundi((speed - 1.0) * 100.0))
	if bonus_yield > 0.0:
		parts.append("%d%% chance of one more" % roundi(bonus_yield * 100.0))
	if luck > 1.0:
		var finds: String = "other finds" if kind == &"rod" else "fine hides"
		parts.append("%s times the %s" % [str(snappedf(luck, 0.1)).trim_suffix(".0"), finds])
	if heatproof:
		parts.append("stands lava")
	return ", ".join(parts) if not parts.is_empty() else "Slow, but it does the job"
