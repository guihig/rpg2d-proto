extends GutTest
## Every enemy's type (melee, ranged, caster or a mix), its spells, the classes'
## interrupts, and the plate that shows it all.


func _all_enemies() -> Array[EnemyData]:
	var out: Array[EnemyData] = []
	for file: String in ResourceLoader.list_directory("res://data/enemies/"):
		out.append(load("res://data/enemies/" + file))
	return out


## Every spell an enemy or boss can cast.
func _spells(data: EnemyData) -> Array[SpellData]:
	var out: Array[SpellData] = data.spells.duplicate()
	if data is BossData:
		out.append_array((data as BossData).casts.values())
	return out


func test_every_enemy_has_a_role() -> void:
	assert_gte(_all_enemies().size(), 30)
	for data: EnemyData in _all_enemies():
		assert_true(data.roles > 0 and data.roles < 8, "%s" % data.id)
		assert_ne(data.role_text(), "", "%s" % data.id)


func test_every_role_and_some_mixes_are_used() -> void:
	var used: Dictionary[int, bool] = {}
	for data: EnemyData in _all_enemies():
		used[data.roles] = true
	for roles: int in [
		EnemyData.MELEE,
		EnemyData.RANGED,
		EnemyData.CASTER,
		EnemyData.MELEE | EnemyData.CASTER,
		EnemyData.MELEE | EnemyData.RANGED,
		EnemyData.CASTER | EnemyData.RANGED
	]:
		assert_true(used.has(roles), "roles %d" % roles)


func test_the_caster_color_means_there_is_a_cast_to_break() -> void:
	for data: EnemyData in _all_enemies():
		var breakable: bool = _spells(data).any(func(s: SpellData) -> bool: return s.interruptible)
		assert_eq(breakable, data.has_role(EnemyData.CASTER), "%s" % data.id)
		var purple: bool = Nameplate.role_color(data.roles) == Nameplate.CASTER
		assert_eq(purple, breakable, "%s" % data.id)


func test_ranged_enemies_have_shots_and_spells_are_complete() -> void:
	for data: EnemyData in _all_enemies():
		if not data is BossData:
			var shoots: bool = data.has_role(EnemyData.RANGED)
			assert_eq(shoots, not data.patterns.is_empty(), "%s shots" % data.id)
		for spell: SpellData in _spells(data):
			assert_ne(spell.display_name, "", "%s" % spell.id)
			var is_bolts: bool = spell.kind == SpellData.Kind.BOLTS
			assert_eq(spell.pattern != null, is_bolts, "%s" % spell.id)
			if spell.interruptible:
				assert_gte(spell.cast_time, 1.0, "%s: time to react" % spell.id)


func test_boss_casts_name_attacks_the_boss_uses() -> void:
	for data: EnemyData in _all_enemies():
		if not data is BossData:
			continue
		var boss: BossData = data
		var used: PackedStringArray = []
		for attacks: PackedStringArray in boss.phase_attacks:
			used.append_array(attacks)
		assert_false(boss.casts.is_empty(), "%s" % boss.id)
		for attack: StringName in boss.casts:
			assert_has(used, String(attack), "%s" % boss.id)


func test_every_class_has_its_own_interrupt() -> void:
	var seen: Dictionary[StringName, bool] = {}
	for id: StringName in [&"warrior", &"ranger", &"mage", &"rogue", &"summoner", &"druid"]:
		var skill: SkillData = GameState.get_class_data(id).interrupt
		assert_not_null(skill, "%s" % id)
		assert_eq(skill.kind, SkillData.Kind.INTERRUPT)
		assert_eq(skill.unlock_level, 1)
		assert_eq(skill.mana_cost, 0)
		assert_gt(skill.reach, 0.0)
		assert_gt(skill.lock_time, 0.0)
		assert_gt(skill.cooldown, skill.lock_time, "no caster can be locked for good")
		assert_not_null(skill.icon)
		seen[skill.id] = true
	assert_eq(seen.size(), 6)


func test_classes_break_casts_in_their_own_way() -> void:
	var means: Dictionary[StringName, SkillData.Means] = {
		&"warrior": SkillData.Means.STUN,
		&"ranger": SkillData.Means.HOUND,
		&"mage": SkillData.Means.HERO,
		&"rogue": SkillData.Means.HERO,
		&"summoner": SkillData.Means.SPIRIT,
		&"druid": SkillData.Means.TREANT,
	}
	for id: StringName in means:
		var skill: SkillData = GameState.get_class_data(id).interrupt
		assert_eq(skill.means, means[id], "%s" % id)
		assert_eq(skill.stun_time > 0.0, means[id] == SkillData.Means.STUN)
		assert_gt(skill.cooldown, skill.stun_time * 2.0, "no stunning for good")


func test_no_enemy_of_your_level_falls_in_two_hits() -> void:
	for id: StringName in [&"warrior", &"ranger", &"mage", &"rogue", &"summoner", &"druid"]:
		var data: ClassData = GameState.get_class_data(id)
		var ranged: bool = data.attack_style == ClassData.AttackStyle.RANGED
		var base: float = data.basic_pattern.damage if ranged else 2.0
		for enemy: EnemyData in _all_enemies():
			var hero: Character = Character.new(data)
			while hero.level < enemy.level:
				hero.add_xp(hero.xp_to_next())
			# Twice its bare attack: more than a good weapon of that level gives.
			var attack: float = hero.stat_block().get(data.attack_stat) * 2.0
			var hit: int = DamageCalc.mitigate(roundi(base + attack), enemy.stats.defense)
			assert_gt(enemy.stats.max_hp, hit * 2, "%s against a %s" % [enemy.id, id])


func test_a_cast_hits_harder_than_a_shot() -> void:
	var spell: SpellData = load("res://data/spells/dirge.tres")
	var cast: BulletPattern = spell.empowered(spell.pattern)
	assert_gt(cast.power, spell.pattern.power * 2.0)
	assert_gt(cast.count, spell.pattern.count)


func test_caster_picks_the_first_spell_that_fits() -> void:
	var caster: EnemyCaster = autofree(EnemyCaster.new())
	var spells: Array[SpellData] = (load("res://data/enemies/wisp.tres") as EnemyData).spells
	assert_eq(caster.choose(spells, 60.0, true).id, &"kindle")
	assert_eq(caster.choose(spells, 60.0, false).id, &"pale_ring")
	assert_null(caster.choose(spells, 400.0, false), "too far")
	caster.begin(spells[1])
	assert_false(caster.advance(0.5))
	assert_true(caster.interrupt(3.0))
	assert_false(caster.interrupt(3.0), "nothing left to break")
	caster._cooldowns.clear()
	assert_null(caster.choose(spells, 60.0, true), "locked")
	caster._physics_process(3.1)
	assert_eq(caster.choose(spells, 60.0, true).id, &"kindle")


func test_a_shielded_cast_cannot_be_broken() -> void:
	var caster: EnemyCaster = autofree(EnemyCaster.new())
	var slam: SpellData = (load("res://data/enemies/gnawjaw.tres") as BossData).casts[&"slam"]
	caster.begin(slam)
	assert_false(caster.interrupt(4.0))
	assert_true(caster.is_casting())
	assert_eq(Nameplate.cast_color(slam, 0.0), Nameplate.CAST_SHIELDED)


func test_plates_that_overlap_move_up() -> void:
	var anchors: PackedVector2Array = [Vector2(0, 0), Vector2(10, -2), Vector2(200, 0)]
	var size: Vector2 = Vector2(50, 12)
	var lifts: PackedFloat32Array = NameplateStack.lifts_for(anchors, [size, size, size])
	assert_eq(lifts[0], 0.0, "the lowest stays")
	assert_almost_eq(lifts[1], 11.0, 0.01, "clear of the first by a pixel")
	assert_eq(lifts[2], 0.0, "far away")
