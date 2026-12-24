extends GutTest
## The talent wheel: its shape, points, paths, refunds, effects and saves.

const WARRIOR: ClassData = preload("res://data/classes/warrior.tres")
const MAGE: ClassData = preload("res://data/classes/mage.tres")

var wheel: TalentWheel


func before_all() -> void:
	wheel = TalentWheel.main()


func _leveled(class_data: ClassData, level: int) -> Character:
	var character: Character = Character.create(class_data)
	character.level = level
	return character


func _spot(id: StringName) -> int:
	var spot: int = wheel.keys.find(id)
	assert_gte(spot, 0, "%s is on the wheel" % id)
	return spot


func _count(kind: TalentData.Kind) -> int:
	return wheel.talents.filter(func(t: TalentData) -> bool: return t.kind == kind).size()


# --- The wheel ----------------------------------------------------------


func test_wheel_shape() -> void:
	assert_eq(wheel.size(), 528)
	assert_eq(_count(TalentData.Kind.MAJOR), 42)
	assert_eq(_count(TalentData.Kind.CLASS), 60)
	assert_eq(_count(TalentData.Kind.CAPSTONE), 12)
	var keys: Dictionary = {}
	for key: StringName in wheel.keys:
		keys[key] = true
	assert_eq(keys.size(), wheel.size(), "keys are unique")
	for i: int in wheel.size():
		for j: int in range(i + 1, wheel.size()):
			if wheel.positions[i].distance_to(wheel.positions[j]) < 40.0:
				fail_test("%s and %s overlap" % [wheel.keys[i], wheel.keys[j]])


func test_every_class_reaches_every_finished_talent_it_may_take() -> void:
	assert_eq(GameState.all_classes().size(), 6)
	for class_data: ClassData in GameState.all_classes():
		var book: TalentBook = TalentBook.new(class_data)
		assert_eq(book.taken.size(), 1, "%s starts on the wheel" % class_data.id)
		for spot: int in wheel.size():
			if wheel.is_open_to(spot, class_data.id) and not book.has(spot):
				if book.path_to(spot).is_empty():
					fail_test("%s can't reach %s" % [class_data.id, wheel.keys[spot]])


func test_talents_change_real_stats_and_skill_fields() -> void:
	var fields: Array[String] = []
	for property: Dictionary in SkillData.new().get_property_list():
		fields.append(property.name)
	for property: Dictionary in BulletPattern.new().get_property_list():
		fields.append("pattern." + property.name)
	for spot: int in wheel.size():
		var talent: TalentData = wheel.talents[spot]
		for mod: StatModifier in talent.modifiers:
			assert_true(mod.stat == &"power" or mod.stat in StatBlock.STATS, talent.id)
		for field: StringName in talent.skill_changes:
			assert_has(fields, String(field), talent.id)
		for stat: StringName in talent.skill_buffs:
			assert_has(StatBlock.STATS, stat, talent.id)
		if talent.skill_id != &"":
			var ids: Array = GameState.get_class_data(wheel.class_of(spot)).skills.map(
				func(s: SkillData) -> StringName: return s.id
			)
			assert_has(ids, talent.skill_id, talent.id)


func test_nothing_is_left_unmade_and_every_special_is_read() -> void:
	var code: String = _source_of("res://src")
	for talent: TalentData in wheel.talents:
		assert_true(talent.finished, talent.id)
		for special: StringName in talent.specials:
			if not code.contains('value(&"%s")' % special):
				assert_true(
					code.contains('values.get(&"%s"' % special), "%s: %s" % [talent.id, special]
				)


func _source_of(folder: String) -> String:
	var text: String = ""
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			text += FileAccess.get_file_as_string(folder.path_join(file))
	for inner: String in DirAccess.get_directories_at(folder):
		text += _source_of(folder.path_join(inner))
	return text


# --- Points and paths ---------------------------------------------------


func test_points_from_levels_and_combat_skills() -> void:
	var character: Character = _leveled(WARRIOR, 1)
	assert_eq(character.talents.points_free(), 0)
	character.level = 9
	assert_eq(character.talents.points_total(), 16)
	character.add_skill_xp(&"melee", XpCurve.skill_xp_for_level(15))
	character.add_skill_xp(&"defense", XpCurve.skill_xp_for_level(9))
	assert_eq(character.talents.points_total(), 16 + 3 + 1)
	character.add_skill_xp(&"magic", XpCurve.skill_xp_for_level(20))
	character.add_skill_xp(&"smithing", XpCurve.skill_xp_for_level(20))
	assert_eq(character.talents.points_total(), 20, "only the class's own skill and Defense")


func test_learning_takes_the_whole_path() -> void:
	var book: TalentBook = _leveled(WARRIOR, 5).talents
	var harvest: int = _spot(&"might_red_harvest")
	assert_eq(book.path_to(harvest).size(), 6)
	assert_true(book.learn(harvest))
	assert_eq(book.points_free(), 2)
	assert_eq(book.value(&"heal_on_kill"), 0.03)
	assert_eq(book.block_reason(harvest), "Taken")
	assert_eq(book.block_reason(_spot(&"might_iron_vow")), "Needs 10 points")
	assert_false(book.learn(_spot(&"might_iron_vow")))


func test_class_level_and_price_locks() -> void:
	var book: TalentBook = _leveled(WARRIOR, 2).talents
	assert_eq(book.block_reason(_spot(&"mage_kindling")), "Not your class")
	assert_eq(book.block_reason(_spot(&"warrior_stonebreaker")), "Needs level 3")
	assert_eq(
		book.block_reason(_spot(&"shadow_paper_thin")),
		"Needs %d points" % (book.path_to(_spot(&"shadow_paper_thin")).size())
	)
	assert_true(book.learn(_spot(&"warrior_momentum")))
	book.level = 30
	assert_true(book.learn(_spot(&"arcane_single_focus")), "across the wheel")


func test_refund_drops_what_is_cut_off_but_keeps_loops() -> void:
	var book: TalentBook = _leveled(WARRIOR, 20).talents
	book.learn(_spot(&"might_red_harvest"))
	assert_eq(book.refund(_spot(&"might_door")), 6, "everything hung on the door")
	assert_eq(book.points_spent(), 0)
	book.learn(_spot(&"might_red_harvest"))
	book.learn(_spot(&"might_c1_1"))
	book.learn(_spot(&"might_c1_2"))
	assert_eq(book.refund(_spot(&"might_c1_1")), 1, "the other side still holds")
	assert_true(book.has_talent(&"might_red_harvest"))
	assert_eq(book.refund(wheel.start_of(&"warrior")), 0, "the start stays")
	book.reset()
	assert_eq(book.points_free(), 38)


# --- Effects ------------------------------------------------------------


func test_power_raises_the_class_attack_stat() -> void:
	var doors: Dictionary[ClassData, StringName] = {WARRIOR: &"might_r0_0", MAGE: &"arcane_r0_0"}
	for class_data: ClassData in doors:
		var character: Character = _leveled(class_data, 10)
		character.talents.learn(_spot(doors[class_data]))
		var changed: Dictionary[StringName, float] = {}
		for mod: StatModifier in character.talents.modifiers(&"t"):
			changed[mod.stat] = mod.percent
		assert_false(changed.has(&"power"))
		assert_gt(changed.get(class_data.attack_stat, 0.0), 0.0, class_data.id)


func test_tuned_skill_is_a_copy() -> void:
	var book: TalentBook = _leveled(WARRIOR, 10).talents
	var quake: SkillData = WARRIOR.skills[1]
	assert_same(book.tuned_skill(quake), quake, "no talents: the skill itself")
	book.learn(_spot(&"warrior_second_tremor"))
	var tuned: SkillData = book.tuned_skill(quake)
	assert_eq(tuned.pattern.waves, quake.pattern.waves + 1)
	assert_eq(tuned.pattern.damage, quake.pattern.damage + 2)
	assert_eq(quake.pattern.waves, 1, "the resource is untouched")
	assert_same(book.tuned_skill(WARRIOR.skills[0]), WARRIOR.skills[0])
	book.reset()
	assert_same(book.tuned_skill(quake), quake)


func test_skill_kind_talents_reach_every_class() -> void:
	for class_data: ClassData in GameState.all_classes():
		var book: TalentBook = _leveled(class_data, 30).talents
		assert_true(book.learn(_spot(&"arcane_afterwave")), class_data.id)
		for skill: SkillData in class_data.skills:
			var expected: float = 0.5 if skill.kind == SkillData.Kind.BURST else 0.0
			assert_eq(book.tuned_skill(skill).after_power, expected, skill.id)


func test_rings_stay_even_with_more_bullets() -> void:
	var druid: ClassData = GameState.get_class_data(&"druid")
	var book: TalentBook = _leveled(druid, 30).talents
	assert_true(book.learn(_spot(&"wild_full_bloom")))
	var ring: SkillData = book.tuned_skill(druid.skills[0])
	assert_eq(ring.pattern.count, druid.skills[0].pattern.count + 2)
	assert_eq(ring.pattern.spread_degrees, 360.0)


func test_hit_bonuses() -> void:
	var blows: HitBonuses = HitBonuses.new()
	assert_eq(blows.factor(false, 0.0, true, true), 1.0)
	blows.far_foes = 0.35
	blows.close_foes = -0.35
	blows.unhurt_foes = 0.3
	blows.bosses = 0.2
	assert_almost_eq(blows.factor(false, 80.0, false, false), 1.35, 0.001)
	assert_almost_eq(blows.factor(false, 79.0, false, false), 0.65, 0.001)
	assert_almost_eq(blows.factor(false, 100.0, true, true), 1.85, 0.001)
	blows = HitBonuses.new()
	blows.crits = 0.6
	blows.other_hits = -0.25
	assert_almost_eq(blows.factor(true, 0.0, false, false), 1.6, 0.001)
	assert_almost_eq(blows.factor(false, 0.0, false, false), 0.75, 0.001)
	blows.damage = -5.0
	assert_eq(blows.factor(false, 0.0, false, false), HitBonuses.MIN_FACTOR)


func test_cooldown_and_uptime_limits() -> void:
	var haste: Dictionary[StringName, float] = {&"skill_cooldown": -0.9}
	var none: Array[TalentData] = []
	var rush: SkillData = SkillTuner.tune(WARRIOR.skills[0], 0, none, haste)
	assert_almost_eq(rush.cooldown, WARRIOR.skills[0].cooldown * 0.4, 0.001)
	var cry: SkillData = SkillTuner.tune(WARRIOR.skills[2], 2, none, haste)
	assert_almost_eq(cry.cooldown, cry.duration / 0.7, 0.001, "buffs can't run all the time")


# --- Saves --------------------------------------------------------------


func test_save_round_trip_and_repairs() -> void:
	var character: Character = _leveled(MAGE, 9)
	character.talents.learn(_spot(&"arcane_deep_well"))
	character.talents.learn(_spot(&"mage_wide_flame"))
	var lookup: Callable = func(_id: StringName) -> ClassData: return MAGE
	var d: Dictionary = JSON.parse_string(JSON.stringify(character.to_dict()))
	var loaded: Character = Character.from_dict(d, lookup)
	assert_eq(loaded.talents.taken.keys(), character.talents.taken.keys())
	assert_eq(loaded.talents.value(&"nothing"), 0.0)
	d["level"] = 2
	assert_eq(Character.from_dict(d, lookup).talents.points_spent(), 0, "can't pay: refunded")
	d["level"] = 9
	d["talents"] = ["not_a_talent", "arcane_deep_well", "warrior_momentum", "mage_kindling"]
	var repaired: TalentBook = Character.from_dict(d, lookup).talents
	assert_eq(repaired.points_spent(), 1, "only the linked, own talent stays")


func test_old_saves_get_their_points_back() -> void:
	var old: Dictionary = {"version": 1, "character": {"talents": {"mage_warding": 2.0}}}
	assert_eq(SaveManager.migrate(old).character.talents, [])


func test_echo_fits_every_class_but_never_as_quest_gear() -> void:
	var echo: EchoData = ItemDB.get_item(&"wisp_echo")
	assert_not_null(echo)
	assert_eq(echo.slot, EquipmentData.Slot.ECHO)
	for class_data: ClassData in GameState.all_classes():
		assert_true(class_data.can_use(echo), class_data.id)
	var character: Character = Character.create(WARRIOR)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	for seed_value: int in 20:
		rng.seed = seed_value
		var stack: ItemStack = character.call(&"_reward_gear", ItemData.Rarity.LEGENDARY, 1, rng)
		assert_false(stack != null and stack.item is EchoData)
