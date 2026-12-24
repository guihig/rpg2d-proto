class_name SkillTuner
extends RefCounted
## Applies talents to an active skill. Pure: returns a changed copy and never
## touches the skill's own resource.

## Cooldowns never drop below this share of the skill's own cooldown.
const MIN_COOLDOWN_RATIO: float = 0.4
## A BUFF skill can't run for more than this share of the time.
const MAX_BUFF_UPTIME: float = 0.7
const PATTERN_PREFIX: String = "pattern."


## `slot` is the skill's place on keys 1–3 (from 0); `values` are the summed
## talent specials (TalentBook.value).
static func tune(
	skill: SkillData, slot: int, talents: Array[TalentData], values: Dictionary[StringName, float]
) -> SkillData:
	var changes: Dictionary[StringName, Vector2] = {}
	var haste: float = values.get(&"skill_cooldown", 0.0)
	if slot == 2:
		haste += values.get(&"skill_3_cooldown", 0.0)
	var used: Array[TalentData] = []
	for talent: TalentData in talents:
		if not talent.changes_skill(skill):
			continue
		used.append(talent)
		for field: StringName in talent.skill_changes:
			changes[field] = changes.get(field, Vector2.ZERO) + talent.skill_changes[field]
	if used.is_empty() and haste == 0.0:
		return skill
	var tuned: SkillData = skill.duplicate()
	tuned.buffs = skill.buffs.duplicate()
	if skill.pattern != null:
		tuned.pattern = skill.pattern.duplicate()
	for field: StringName in changes:
		_change(tuned, field, changes[field])
	for talent: TalentData in used:
		for stat: StringName in talent.skill_buffs:
			tuned.buffs[stat] = tuned.buffs.get(stat, Vector2.ZERO) + talent.skill_buffs[stat]
		if talent.extra_pattern != null:
			tuned.extra_pattern = talent.extra_pattern
	tuned.cooldown = maxf(
		tuned.cooldown * maxf(0.0, 1.0 + haste), skill.cooldown * MIN_COOLDOWN_RATIO
	)
	if skill.kind == SkillData.Kind.BUFF:
		tuned.cooldown = maxf(tuned.cooldown, tuned.duration / MAX_BUFF_UPTIME)
	return tuned


static func _change(skill: SkillData, field: StringName, change: Vector2) -> void:
	var target: Resource = skill
	var property: String = field
	if property.begins_with(PATTERN_PREFIX):
		target = skill.pattern
		property = property.trim_prefix(PATTERN_PREFIX)
	if target == null:
		return
	var before: Variant = target.get(property)
	var after: float = (float(before) + change.x) * (1.0 + change.y)
	if property == "spread_degrees" and before >= 360.0:
		return  # a ring stays an even ring
	target.set(property, roundi(after) if before is int else after)
