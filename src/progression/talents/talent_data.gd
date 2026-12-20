class_name TalentData
extends Resource
## One talent node. Each rank adds `modifiers` (scaled by rank) and/or adds
## `special_value` to a named special effect the game code reads through
## Character.talent_value(special).
## Specials in use: spin_double, heal_on_kill, dodge_cooldown, extra_shots,
## extra_charged_shots, mana_regen, echo_efficiency, dash_guard, attack_speed,
## extra_minions, minion_duration, minion_shots, bloom_heal.

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export_range(1, 5) var max_rank: int = 1
## Character level needed for the first rank.
@export var level_required: int = 2
## Per-rank stat modifiers.
@export var modifiers: Array[StatModifier] = []
@export var special: StringName = &""
@export var special_value: float = 0.0
