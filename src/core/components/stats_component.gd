class_name StatsComponent
extends Node
## Base StatBlock plus a stack of StatModifiers.

signal stats_changed

@export var base: StatBlock

var _modifiers: Array[StatModifier] = []


func get_stat(stat: StringName) -> float:
	var base_value: float = 0.0
	if base != null:
		if stat in base:
			base_value = float(base.get(stat))
		else:
			push_warning("StatsComponent: unknown stat '%s'" % stat)
	return compute(
		base_value, _modifiers.filter(func(m: StatModifier) -> bool: return m.stat == stat)
	)


func add_modifier(mod: StatModifier) -> void:
	_modifiers.append(mod)
	stats_changed.emit()


func remove_modifier(mod: StatModifier) -> void:
	if _modifiers.has(mod):
		_modifiers.erase(mod)
		stats_changed.emit()


## Replaces the base block (emits stats_changed).
func set_base(block: StatBlock) -> void:
	base = block
	stats_changed.emit()


## Swaps every modifier from `sources` for `mods` with a single stats_changed.
func replace_modifiers(sources: Array[StringName], mods: Array[StatModifier]) -> void:
	_modifiers = _modifiers.filter(func(m: StatModifier) -> bool: return m.source not in sources)
	_modifiers.append_array(mods)
	stats_changed.emit()


func remove_modifiers_from(source: StringName) -> void:
	var before: int = _modifiers.size()
	_modifiers = _modifiers.filter(func(m: StatModifier) -> bool: return m.source != source)
	if _modifiers.size() != before:
		stats_changed.emit()


func get_modifiers() -> Array[StatModifier]:
	return _modifiers.duplicate()


## Pure formula: (base + flat) * (1 + percent). Kept static for tests.
static func compute(base_value: float, mods: Array) -> float:
	var flat: float = 0.0
	var percent: float = 0.0
	for mod: StatModifier in mods:
		flat += mod.flat
		percent += mod.percent
	return (base_value + flat) * maxf(0.0, 1.0 + percent)
