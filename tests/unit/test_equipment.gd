extends GutTest
## Affix rolls, unique stacks, ItemDB and class data sanity.

const POOL: AffixPool = preload("res://data/affixes/basic_pool.tres")
const IRON_SWORD: EquipmentData = preload("res://data/items/iron_sword.tres")
const WAR_HAMMER: EquipmentData = preload("res://data/items/war_hammer.tres")
const POTION: ItemData = preload("res://data/items/health_potion.tres")


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_affix_values_in_range_and_distinct() -> void:
	for seed_value: int in 50:
		var rolls: Array[AffixRoll] = POOL.roll(3, _rng(seed_value))
		assert_eq(rolls.size(), 3)
		var labels: Array[String] = []
		for roll: AffixRoll in rolls:
			assert_false(roll.label in labels, "no duplicate affixes")
			labels.append(roll.label)
		var named_prefixes: int = (
			rolls.filter(func(r: AffixRoll) -> bool: return r.named and r.is_prefix).size()
		)
		assert_true(named_prefixes <= 1, "at most one prefix in the name")


func test_no_affix_rolls_to_nothing() -> void:
	var pools: Array[AffixPool] = [POOL, load("res://data/affixes/armor_pool.tres")]
	for pool: AffixPool in pools:
		for affix: AffixData in pool.affixes:
			for seed_value: int in 20:
				var value: float = affix.roll(_rng(seed_value)).value
				assert_between(value, affix.min_value - 0.01, affix.max_value + 0.01, affix.label)


func test_affix_count_follows_rarity() -> void:
	var common: ItemStack = ItemStack.new(preload("res://data/items/training_sword.tres"))
	common.roll_affixes(_rng(1))
	assert_eq(common.affixes.size(), 0)
	var epic: ItemStack = ItemStack.new(WAR_HAMMER)
	epic.roll_affixes(_rng(1))
	assert_eq(epic.affixes.size(), EquipmentData.AFFIXES_PER_RARITY[ItemData.Rarity.EPIC])


func test_same_seed_same_affixes() -> void:
	var a: ItemStack = ItemStack.new(WAR_HAMMER)
	var b: ItemStack = ItemStack.new(WAR_HAMMER)
	a.roll_affixes(_rng(9))
	b.roll_affixes(_rng(9))
	assert_eq(a.display_name(), b.display_name())


func test_affixes_become_modifiers() -> void:
	var stack: ItemStack = ItemStack.new(IRON_SWORD)
	stack.roll_affixes(_rng(3))
	var mods: Array[StatModifier] = stack.modifiers(&"equipment")
	assert_eq(mods.size(), IRON_SWORD.modifiers.size() + stack.affixes.size())
	for mod: StatModifier in mods:
		assert_eq(mod.source, &"equipment")


func test_changes_compare_two_items() -> void:
	var better: ItemStack = ItemStack.new(IRON_SWORD)
	var plain: ItemStack = ItemStack.new(IRON_SWORD)
	assert_eq(ItemTooltip.changes(better, plain), [] as Array[Array], "equal items")
	better.roll_affixes(_rng(3))
	assert_gt(better.affixes.size(), 0)
	var gains: Array[Array] = ItemTooltip.changes(better, plain)
	var losses: Array[Array] = ItemTooltip.changes(plain, better)
	assert_eq(gains.size(), losses.size())
	for i: int in gains.size():
		assert_gt(gains[i][1], 0.0)
		assert_lt(losses[i][1], 0.0)


func test_compare_only_with_other_worn_gear() -> void:
	var hero: Character = Character.create(GameState.get_class_data(&"warrior"))
	var worn: ItemStack = hero.equipped(IRON_SWORD.slot)
	assert_not_null(worn)
	assert_eq(ItemTooltip.compare(worn, hero).size(), 0, "not with itself")
	assert_gt(ItemTooltip.compare(ItemStack.new(IRON_SWORD), hero).size(), 1)


func test_equipment_does_not_stack() -> void:
	var inventory: Inventory = Inventory.new(4)
	inventory.add_stack(ItemStack.new(IRON_SWORD))
	inventory.add_stack(ItemStack.new(IRON_SWORD))
	assert_eq(inventory.used_slots(), 2)
	inventory.add(POTION, 2)
	inventory.add(POTION, 2)
	assert_eq(inventory.used_slots(), 3)


func test_item_db_finds_every_item() -> void:
	assert_eq(ItemDB.get_item(&"iron_sword"), IRON_SWORD)
	assert_null(ItemDB.get_item(&"no_such_item"))
	assert_gt(ItemDB.all_items().size(), 10)


func test_every_class_is_complete() -> void:
	for class_data: ClassData in GameState.all_classes():
		assert_not_null(class_data, "class resource loads")
		assert_not_null(class_data.sprite, "%s sprite" % class_data.id)
		assert_false(class_data.starting_items.is_empty())
		var weapon: EquipmentData = class_data.starting_items[0] as EquipmentData
		assert_true(class_data.can_use(weapon), "%s can use its starting weapon" % class_data.id)
		if class_data.attack_style == ClassData.AttackStyle.RANGED:
			assert_not_null(class_data.basic_pattern, "%s basic pattern" % class_data.id)
			if class_data.charged_action != &"summon":
				assert_not_null(class_data.charged_pattern, "%s charged pattern" % class_data.id)
		match class_data.charged_action:
			&"summon":
				assert_not_null(class_data.minion_pattern, "%s minion pattern" % class_data.id)
				assert_not_null(class_data.minion_texture)
				assert_gt(class_data.max_minions, 0)
			&"bloom":
				assert_gt(class_data.bloom_heal, 0)
			&"", &"shadowstep":
				pass
			_:
				fail_test("unknown charged_action %s" % class_data.charged_action)


func test_every_class_has_usable_drops() -> void:
	for class_data: ClassData in GameState.all_classes():
		var usable: int = 0
		for item: ItemData in ItemDB.all_items():
			if item is EquipmentData and class_data.can_use(item):
				usable += 1
		assert_gt(usable, 1, "%s has gear to find" % class_data.id)
