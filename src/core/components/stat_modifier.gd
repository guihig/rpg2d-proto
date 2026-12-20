class_name StatModifier
extends Resource
## A change to one stat, from equipment, buffs, talents…
## Final = (base + sum(flat)) * (1 + sum(percent)).

const STAT_LABELS: Dictionary[StringName, String] = {
	&"max_hp": "Max HP",
	&"max_mp": "Max MP",
	&"attack": "Attack",
	&"defense": "Defense",
	&"magic": "Magic",
	&"move_speed": "Move Speed",
	&"crit_chance": "Crit Chance",
	&"crit_multiplier": "Crit Damage",
}

@export var stat: StringName
@export var flat: float = 0.0
## 0.1 = +10%.
@export var percent: float = 0.0
## Who added it (e.g. &"equipment", &"buff_rage"), for bulk removal.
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


func describe() -> String:
	var parts: PackedStringArray = []
	if flat != 0.0:
		parts.append(describe_value(stat, flat, false))
	if percent != 0.0:
		parts.append(describe_value(stat, percent, true))
	return ", ".join(parts)


## "+3 Attack", "-5% Move Speed", "+4% Crit Chance" (crit chance is stored 0..1).
static func describe_value(p_stat: StringName, value: float, is_percent: bool) -> String:
	var label: String = STAT_LABELS.get(p_stat, String(p_stat).capitalize())
	var plus_minus: String = "+" if value >= 0.0 else "-"
	if is_percent or p_stat == &"crit_chance" or p_stat == &"crit_multiplier":
		return "%s%d%% %s" % [plus_minus, roundi(absf(value) * 100.0), label]
	return "%s%s %s" % [plus_minus, str(snappedf(absf(value), 0.1)).trim_suffix(".0"), label]
