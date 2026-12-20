class_name StatModifier
extends Resource
## A change to one stat, from equipment, buffs, talents…
## Final = (base + sum(flat)) * (1 + sum(percent)).

@export var stat: StringName
@export var flat: float = 0.0
## 0.1 = +10%.
@export var percent: float = 0.0
## Who added it (e.g. &"weapon", &"buff_rage"), for bulk removal.
@export var source: StringName


static func create(
	p_stat: StringName, p_flat: float = 0.0, p_percent: float = 0.0, p_source: StringName = &""
) -> StatModifier:
	var mod: StatModifier = StatModifier.new()
	mod.stat = p_stat
	mod.flat = p_flat
	mod.percent = p_percent
	mod.source = p_source
	return mod
