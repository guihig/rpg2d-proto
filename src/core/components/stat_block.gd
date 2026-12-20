class_name StatBlock
extends Resource
## Base stats for a class or enemy. Instances live in data/ as .tres files.
## Also used for per-level growth in ClassData (values are added per level).

## Every stat name, in display order. Keep in sync with the exports below.
const STATS: Array[StringName] = [
	&"max_hp",
	&"max_mp",
	&"attack",
	&"defense",
	&"magic",
	&"move_speed",
	&"crit_chance",
	&"crit_multiplier",
]

@export var max_hp: int = 10
@export var max_mp: int = 0
@export var attack: int = 1
@export var defense: int = 0
@export var magic: int = 0
## Pixels per second.
@export var move_speed: float = 80.0
@export_range(0.0, 1.0) var crit_chance: float = 0.05
@export var crit_multiplier: float = 1.5


## A StatBlock with every stat at zero (useful for growth tables).
static func zero() -> StatBlock:
	var block: StatBlock = StatBlock.new()
	for stat: StringName in STATS:
		block.set(stat, 0)
	return block


## Returns self + other * factor, as a new block (ints are rounded).
func plus(other: StatBlock, factor: float = 1.0) -> StatBlock:
	var result: StatBlock = StatBlock.new()
	for stat: StringName in STATS:
		var value: float = float(get(stat)) + float(other.get(stat)) * factor
		if typeof(get(stat)) == TYPE_INT:
			result.set(stat, roundi(value))
		else:
			result.set(stat, value)
	return result
