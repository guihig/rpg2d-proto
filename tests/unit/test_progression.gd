extends GutTest
## XP curve, Character levels/skills/equipment and its save round trip.

const WARRIOR: ClassData = preload("res://data/classes/warrior.tres")
const MAGE: ClassData = preload("res://data/classes/mage.tres")
const IRON_SWORD: EquipmentData = preload("res://data/items/iron_sword.tres")
const OAK_WAND: EquipmentData = preload("res://data/items/oak_wand.tres")
const SHIELD: EquipmentData = preload("res://data/items/round_shield.tres")
const POTION: ItemData = preload("res://data/items/health_potion.tres")


func _lookup(class_id: StringName) -> ClassData:
	return {&"warrior": WARRIOR, &"mage": MAGE}.get(class_id)


func test_xp_curve_grows() -> void:
	assert_eq(XpCurve.xp_to_next(1), 45)
	for level: int in range(1, XpCurve.MAX_LEVEL):
		assert_gt(XpCurve.xp_to_next(level + 1), XpCurve.xp_to_next(level))
	# And the step itself grows past the early levels: higher is slower.
	var early: float = float(XpCurve.xp_to_next(11)) / XpCurve.xp_to_next(10)
	var late: float = float(XpCurve.xp_to_next(41)) / XpCurve.xp_to_next(40)
	assert_gt(XpCurve.xp_to_next(30), XpCurve.xp_to_next(10) * 10)
	assert_gt(late, 1.06, "a late level still costs over 6% more than the one before")
	assert_gt(early, late - 0.1)


func test_skill_table_matches_classic_curve() -> void:
	assert_eq(XpCurve.skill_xp_for_level(1), 0)
	assert_eq(XpCurve.skill_xp_for_level(2), 83)
	assert_eq(XpCurve.skill_level_for_xp(82), 1)
	assert_eq(XpCurve.skill_level_for_xp(83), 2)
	assert_eq(XpCurve.skill_level_for_xp(999999999), XpCurve.MAX_SKILL_LEVEL)


func test_create_equips_starting_gear() -> void:
	var character: Character = Character.create(WARRIOR)
	assert_eq(character.level, 1)
	assert_not_null(character.equipped(EquipmentData.Slot.WEAPON))
	assert_eq(character.equipped(EquipmentData.Slot.WEAPON).item.id, &"training_sword")
	assert_eq(character.inventory.count_of(POTION.id), 1)


func test_add_xp_levels_up_and_carries_over() -> void:
	var character: Character = Character.create(WARRIOR)
	watch_signals(character)
	var needed: int = XpCurve.xp_to_next(1) + XpCurve.xp_to_next(2)
	assert_eq(character.add_xp(needed + 3), 2)
	assert_eq(character.level, 3)
	assert_eq(character.xp, 3)
	assert_signal_emit_count(character, "leveled_up", 2)
	assert_gt(character.stat_block().max_hp, WARRIOR.base_stats.max_hp)


func test_level_is_capped() -> void:
	var character: Character = Character.create(WARRIOR)
	character.add_xp(10_000_000)
	assert_eq(character.level, XpCurve.MAX_LEVEL)
	assert_eq(character.add_xp(100), 0)


func test_skill_xp_levels_and_gives_bonus() -> void:
	var character: Character = Character.create(WARRIOR)
	assert_eq(character.add_skill_xp(&"melee", 50), 0)
	assert_eq(character.add_skill_xp(&"melee", 50), 2)
	assert_eq(character.skill_level(&"melee"), 2)
	var bonus: float = 0.0
	for mod: StatModifier in character.modifiers():
		if mod.source == Character.SOURCE_SKILLS and mod.stat == &"attack":
			bonus += mod.flat
	assert_almost_eq(bonus, 0.3, 0.001)
	assert_eq(character.add_skill_xp(&"juggling", 100), 0, "unknown skills are ignored")


func test_equip_swaps_and_class_restrictions() -> void:
	var character: Character = Character.create(WARRIOR)
	character.inventory.add_stack(ItemStack.new(IRON_SWORD))
	character.inventory.add_stack(ItemStack.new(OAK_WAND))
	var sword_index: int = character.inventory.find(IRON_SWORD.id)
	assert_true(character.equip_from_inventory(sword_index))
	assert_eq(character.equipped(EquipmentData.Slot.WEAPON).item, IRON_SWORD)
	assert_eq(
		character.inventory.slots[sword_index].item.id, &"training_sword", "old one swapped in"
	)
	assert_false(
		character.equip_from_inventory(character.inventory.find(OAK_WAND.id)), "wand: mage only"
	)


func test_equipment_modifiers_apply() -> void:
	var character: Character = Character.create(WARRIOR)
	character.inventory.add_stack(ItemStack.new(SHIELD))
	character.equip_from_inventory(character.inventory.find(SHIELD.id))
	var stats: StatsComponent = autofree(StatsComponent.new())
	stats.set_base(character.stat_block())
	stats.replace_modifiers([Character.SOURCE_EQUIPMENT], character.modifiers())
	# Shield +4, starter Squire's Mail +1.
	assert_eq(stats.get_stat(&"defense"), float(WARRIOR.base_stats.defense + 4 + 1))
	assert_eq(stats.get_stat(&"attack"), float(WARRIOR.base_stats.attack + 1), "training sword")


func test_unequip_needs_bag_space() -> void:
	var character: Character = Character.create(WARRIOR)
	assert_true(character.unequip(EquipmentData.Slot.WEAPON))
	assert_null(character.equipped(EquipmentData.Slot.WEAPON))
	character.equip_from_inventory(character.inventory.find(&"training_sword"))
	for i: int in Character.INVENTORY_SIZE:
		character.inventory.add_stack(ItemStack.new(IRON_SWORD))
	assert_false(character.unequip(EquipmentData.Slot.WEAPON))


func test_round_trip_through_dict() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 42
	var character: Character = Character.create(WARRIOR)
	character.add_xp(40)
	character.add_skill_xp(&"defense", 300)
	var sword: ItemStack = ItemStack.new(IRON_SWORD)
	sword.affixes = IRON_SWORD.affix_pool.roll(2, rng)
	character.inventory.add_stack(sword)
	character.inventory.add(POTION, 3)

	var json: String = JSON.stringify(character.to_dict())
	var copy: Character = Character.from_dict(JSON.parse_string(json), _lookup)
	assert_not_null(copy)
	assert_eq(copy.class_data, WARRIOR)
	assert_eq(copy.level, character.level)
	assert_eq(copy.xp, character.xp)
	assert_eq(copy.skill_level(&"defense"), character.skill_level(&"defense"))
	assert_eq(copy.inventory.count_of(POTION.id), 4)
	var loaded: ItemStack = copy.inventory.slots[copy.inventory.find(IRON_SWORD.id)]
	assert_eq(loaded.display_name(), sword.display_name())
	assert_eq(loaded.affixes.size(), 2)
	assert_almost_eq(loaded.affixes[0].value, sword.affixes[0].value, 0.0001)
	assert_eq(copy.equipped(EquipmentData.Slot.WEAPON).item.id, &"training_sword")


func test_from_dict_rejects_unknown_class() -> void:
	assert_null(Character.from_dict({"class_id": "bard"}, _lookup))
	assert_push_error("unknown class")


func test_quests_carry_the_levels_and_kills_pay_a_share() -> void:
	var quest: QuestData = QuestData.new()
	quest.reward_xp = 100
	assert_eq(quest.xp_reward(), roundi(100 * QuestData.XP_SCALE))
	assert_lt(EnemyScaling.KILL_XP, 0.5, "grinding is the slow way")
