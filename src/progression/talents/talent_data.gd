class_name TalentData
extends Resource
## What one spot on the talent wheel gives (TalentWheel places them). Small
## talents share one TalentData each; the named ones appear once.
## `modifiers` change stats: &"power" means the class's own attack stat.
## `specials` are named effects the game reads via TalentBook.value(special):
## spin_double, heal_on_kill, dodge_cooldown, extra_shots,
## extra_charged_shots, mana_regen, echo_efficiency, dash_guard, attack_speed,
## extra_minions, minion_duration, minion_shots, minion_power, bloom_heal,
## skill_cooldown, skill_3_cooldown, skill_1_sealed, cut_radius,
## charged_power, charge_time, damage_taken, high_mana_power, still_power,
## moving_power, low_hp_defense, rest_regen, thorns, heal_power, potion_heal,
## overheal, echo_haste, mana_on_kill, kill_haste, step_guard, free_moving,
## gold_find, minion_haste, minion_reach, company_guard, loyal_shade,
## spirit_leech; about hits (HitBonuses): damage_dealt, crit_hits, other_hits,
## far_foes, close_foes, unhurt_foes, boss_foes, bullet_reach, extra_pierce.
## `skill_*` and `extra_pattern` change active skills (see SkillTuner).

enum Kind { SMALL, MAJOR, CLASS, CAPSTONE, START }

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var kind: Kind = Kind.SMALL
## Glyph name (TalentGlyphs); class talents about a skill show its icon.
@export var glyph: StringName = &"star"
## Character level needed (a talent about a skill waits for that skill).
@export var level_required: int = 1
## False: on the wheel, but not made yet, so it can't be taken.
@export var finished: bool = true
@export var modifiers: Array[StatModifier] = []
@export var specials: Dictionary[StringName, float] = {}
@export_group("Skills")
## Changes the skill with this id…
@export var skill_id: StringName = &""
## …or every skill of these SkillData.Kinds.
@export var skill_kinds: Array[SkillData.Kind] = []
## Field -> Vector2(flat, percent). "pattern.count" reaches into the pattern.
@export var skill_changes: Dictionary[StringName, Vector2] = {}
## Stat -> Vector2(flat, percent), added to what the skill buffs.
@export var skill_buffs: Dictionary[StringName, Vector2] = {}
## Also fired by the skill: where a dash or blink ends, else at once.
@export var extra_pattern: BulletPattern


func changes_skill(skill: SkillData) -> bool:
	return skill.id == skill_id or skill.kind in skill_kinds
