extends GutTest
## Talent points, unlock order, stat bonuses, specials and save/load.

const WARRIOR: ClassData = preload("res://data/classes/warrior.tres")
const MAGE: ClassData = preload("res://data/classes/mage.tres")


func _leveled(class_data: ClassData, level: int) -> Character:
	var character: Character = Character.create(class_data)
	character.level = level
	return character


func test_every_class_has_a_five_node_branch() -> void:
	for id: String in ["warrior", "ranger", "mage"]:
		var class_data: ClassData = load("res://data/classes/%s.tres" % id)
		assert_eq(class_data.talents.size(), 5, id)
		assert_ne(class_data.talent_branch_name, "", id)


func test_one_point_per_level() -> void:
	var character: Character = _leveled(WARRIOR, 1)
	assert_eq(character.talents.points_free(), 0)
	character.add_xp(10000)
	assert_eq(character.talents.points_total(), character.level - 1)


func test_nodes_unlock_in_order_and_by_level() -> void:
	var character: Character = _leveled(WARRIOR, 4)
	var first: TalentData = WARRIOR.talents[0]
	var second: TalentData = WARRIOR.talents[1]
	var third: TalentData = WARRIOR.talents[2]
	assert_string_starts_with(character.talents.block_reason(second), "Needs Toughness")
	assert_true(character.talents.learn(first))
	assert_true(character.talents.learn(second))
	assert_true(character.talents.learn(third), "level 4 node at level 4")
	assert_eq(character.talents.block_reason(first), "No points")
	var low: Character = _leveled(WARRIOR, 3)
	low.talents.ranks[first.id] = 1
	low.talents.ranks[second.id] = 1
	low.level = 5
	assert_eq(low.talents.points_free(), 2)
	assert_eq(low.talents.block_reason(WARRIOR.talents[3]), "Needs Whirlwind")
	assert_string_starts_with(
		_leveled(WARRIOR, 3).talents.block_reason(WARRIOR.talents[3]), "Needs level"
	)


func test_ranks_cap_and_scale_modifiers() -> void:
	var character: Character = _leveled(WARRIOR, 10)
	var toughness: TalentData = WARRIOR.talents[0]
	watch_signals(character)
	for i: int in 3:
		assert_true(character.talents.learn(toughness))
	assert_false(character.talents.learn(toughness))
	assert_eq(character.talents.block_reason(toughness), "Maxed")
	assert_signal_emit_count(character, "stats_changed", 3)
	var defense: float = 0.0
	for mod: StatModifier in character.modifiers():
		if mod.source == Character.SOURCE_TALENTS and mod.stat == &"defense":
			defense += mod.flat
	assert_eq(defense, 6.0)


func test_specials_sum_rank_values() -> void:
	var character: Character = _leveled(WARRIOR, 10)
	for i: int in 4:
		character.talents.learn(WARRIOR.talents[i])
	assert_eq(character.talents.value(&"heal_on_kill"), 0.03)
	character.talents.learn(WARRIOR.talents[3])
	assert_almost_eq(character.talents.value(&"heal_on_kill"), 0.06, 0.0001)
	assert_eq(character.talents.value(&"spin_double"), 1.0)
	assert_eq(character.talents.value(&"echo_efficiency"), 0.0)


func test_reset_refunds_everything() -> void:
	var character: Character = _leveled(MAGE, 5)
	character.talents.learn(MAGE.talents[0])
	character.talents.learn(MAGE.talents[1])
	character.talents.reset()
	assert_eq(character.talents.points_free(), 4)


func test_save_round_trip_and_overspend_guard() -> void:
	var character: Character = _leveled(MAGE, 5)
	character.talents.learn(MAGE.talents[0])
	character.talents.learn(MAGE.talents[0])
	character.talents.learn(MAGE.talents[1])
	var lookup: Callable = func(_id: StringName) -> ClassData: return MAGE
	var d: Dictionary = character.to_dict()
	var loaded: Character = Character.from_dict(d, lookup)
	assert_eq(loaded.talents.rank(MAGE.talents[0].id), 2)
	assert_eq(loaded.talents.rank(MAGE.talents[1].id), 1)
	assert_eq(loaded.talents.points_free(), 1)
	d["level"] = 2
	var squeezed: Character = Character.from_dict(d, lookup)
	assert_eq(squeezed.talents.points_spent(), 0, "refunded when the level can't pay")
	d["talents"] = {"not_a_talent": 3}
	d["level"] = 5
	assert_eq(Character.from_dict(d, lookup).talents.points_spent(), 0)


func test_echo_fits_every_class_but_never_as_quest_gear() -> void:
	var echo: EchoData = ItemDB.get_item(&"wisp_echo")
	assert_not_null(echo)
	assert_eq(echo.slot, EquipmentData.Slot.ECHO)
	for id: String in ["warrior", "ranger", "mage"]:
		assert_true(load("res://data/classes/%s.tres" % id).can_use(echo), id)
	var character: Character = Character.create(WARRIOR)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	for seed_value: int in 20:
		rng.seed = seed_value
		var stack: ItemStack = character.call(&"_reward_gear", ItemData.Rarity.LEGENDARY, rng)
		assert_false(stack != null and stack.item is EchoData)
