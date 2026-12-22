extends GutTest
## Class skills (keys 1–3): the data each class ships with and the pure rules.

const CLASSES: Array[StringName] = [&"warrior", &"ranger", &"mage", &"rogue", &"summoner", &"druid"]


func _class(id: StringName) -> ClassData:
	return load("res://data/classes/%s.tres" % id)


func test_every_class_has_three_skills_unlocking_at_1_3_5() -> void:
	var ids: Array[StringName] = []
	for class_id: StringName in CLASSES:
		var skills: Array[SkillData] = _class(class_id).skills
		assert_eq(skills.size(), 3, "%s has three skills" % class_id)
		for i: int in skills.size():
			assert_eq(skills[i].unlock_level, [1, 3, 5][i], "%s key %d" % [class_id, i + 1])
			assert_not_null(skills[i].icon, "%s has an icon" % skills[i].id)
			assert_ne(skills[i].description, "")
			assert_false(skills[i].id in ids, "skill ids are unique")
			ids.append(skills[i].id)


func test_each_kind_has_what_it_needs() -> void:
	for class_id: StringName in CLASSES:
		for skill: SkillData in _class(class_id).skills:
			assert_gt(skill.cooldown, 0.0, "%s has a cooldown" % skill.id)
			match skill.kind:
				SkillData.Kind.BURST:
					assert_not_null(skill.pattern, "%s shoots" % skill.id)
					assert_eq(skill.pattern.windup, 0.0, "%s fires at once" % skill.id)
				SkillData.Kind.DASH, SkillData.Kind.BLINK:
					assert_ne(skill.distance, 0.0, "%s moves" % skill.id)
				SkillData.Kind.BUFF:
					assert_false(skill.buffs.is_empty(), "%s changes stats" % skill.id)
					assert_gt(skill.duration, 0.0)
				SkillData.Kind.HEAL, SkillData.Kind.SUMMON:
					assert_gt(skill.amount, 0, "%s has an amount" % skill.id)


func test_skills_cost_no_more_than_the_class_can_hold() -> void:
	for class_id: StringName in CLASSES:
		var data: ClassData = _class(class_id)
		for skill: SkillData in data.skills:
			var mana_at_unlock: int = data.stats_at_level(skill.unlock_level).max_mp
			assert_lte(skill.mana_cost, mana_at_unlock, "%s affordable" % skill.id)


func test_block_reason_order() -> void:
	var skill: SkillData = SkillData.new()
	skill.display_name = "Zap"
	skill.unlock_level = 3
	skill.mana_cost = 5
	assert_eq(SkillData.block_reason(null, 9, 99, 0), "No skill")
	assert_eq(SkillData.block_reason(skill, 2, 99, 0), "Unlocks at level 3")
	assert_eq(SkillData.block_reason(skill, 3, 99, 2.2), "Zap: 3s")
	assert_eq(SkillData.block_reason(skill, 3, 4.9, 0), "Not enough mana")
	assert_eq(SkillData.block_reason(skill, 3, 5, 0), "")


func test_buff_modifiers_and_summary() -> void:
	var skill: SkillData = SkillData.new()
	skill.display_name = "Roar"
	skill.cooldown = 22.0
	skill.mana_cost = 3
	skill.buffs = {&"attack": Vector2(0, 0.4), &"defense": Vector2(3, 0)}
	var mods: Array[StatModifier] = skill.buff_modifiers(&"buff_roar")
	assert_eq(mods.size(), 2)
	assert_eq(mods[0].stat, &"attack")
	assert_almost_eq(mods[0].percent, 0.4, 0.001)
	assert_eq(mods[1].flat, 3.0)
	assert_eq(mods[1].source, &"buff_roar")
	assert_eq(skill.summary(), "Roar · 22s · 3 MP")
	skill.cooldown = 2.5
	skill.mana_cost = 0
	assert_eq(skill.summary(), "Roar · 2.5s")
