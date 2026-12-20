class_name AffixRoll
extends RefCounted
## A rolled affix on one item. Serialized as-is (no lookup needed on load).

var label: String
var is_prefix: bool
var stat: StringName
var value: float
var percent: bool
## Whether this affix contributes to the item's name.
var named: bool = true


static func create(
	p_label: String, p_prefix: bool, p_stat: StringName, p_value: float, p_percent: bool
) -> AffixRoll:
	var roll: AffixRoll = AffixRoll.new()
	roll.label = p_label
	roll.is_prefix = p_prefix
	roll.stat = p_stat
	roll.value = p_value
	roll.percent = p_percent
	return roll


func to_modifier(source: StringName) -> StatModifier:
	if percent:
		return StatModifier.create(stat, 0.0, value, source)
	return StatModifier.create(stat, value, 0.0, source)


## "+3 Attack", "+6% Move Speed", "+4% Crit Chance".
func describe() -> String:
	return StatModifier.describe_value(stat, value, percent)


func to_dict() -> Dictionary:
	return {
		"label": label,
		"prefix": is_prefix,
		"stat": String(stat),
		"value": value,
		"percent": percent,
		"named": named,
	}


static func from_dict(d: Dictionary) -> AffixRoll:
	var roll: AffixRoll = create(
		d.get("label", ""),
		d.get("prefix", true),
		StringName(d.get("stat", "")),
		float(d.get("value", 0.0)),
		d.get("percent", false)
	)
	roll.named = d.get("named", true)
	return roll
