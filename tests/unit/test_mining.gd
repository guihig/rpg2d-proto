extends GutTest
## Mining: veins, tools and gems; the materials pouch; and what a forge does to gear
## you have (GearWork).

const WARRIOR: ClassData = preload("res://data/classes/warrior.tres")
const VEIN: GatherData = preload("res://data/gathering/iron_vein.tres")
const RICH: GatherData = preload("res://data/gathering/rich_iron_vein.tres")
const KINDS: Array[StringName] = [
	&"iron_vein", &"coal_vein", &"obsidian_vein", &"amber_vein", &"red_gold_vein"
]

var hero: Character
var bag: Inventory
var rng: RandomNumberGenerator


func before_each() -> void:
	hero = Character.create(WARRIOR)
	bag = hero.inventory
	bag.clear()
	rng = RandomNumberGenerator.new()
	rng.seed = 5


func _item(id: StringName) -> ItemData:
	return ItemDB.get_item(id)


func _reload() -> Character:
	return Character.from_dict(hero.to_dict(), func(_id: StringName) -> ClassData: return WARRIOR)


func _set_skill(skill: StringName, level: int) -> void:
	hero.skill_xp[skill] = XpCurve.skill_xp_for_level(level)


# --- Veins and tools ----------------------------------------------------


func test_each_metal_needs_more_mining_than_the_last() -> void:
	var last: int = 0
	for id: StringName in KINDS:
		var vein: GatherData = load("res://data/gathering/%s.tres" % id)
		var rich: GatherData = load("res://data/gathering/rich_%s.tres" % id)
		assert_gt(vein.skill_level, last, "%s" % id)
		last = vein.skill_level
		for node: GatherData in [vein, rich]:
			assert_eq(node.skill, &"mining")
			assert_eq(node.tool, &"pickaxe")
			assert_gt(node.work_time, 0.0, "%s takes work" % node.id)
			assert_not_null(node.gem)
			assert_ne(node.region, node.spent_region, "%s looks mined out after" % node.id)
		assert_eq(rich.item, vein.item)
		assert_eq(rich.skill_level, vein.skill_level)
		assert_eq([rich.min_yield, rich.max_yield], [3, 5])
		assert_gt(rich.xp, vein.xp)


func test_everyone_starts_with_a_pickaxe_and_better_ones_are_faster() -> void:
	assert_eq(hero.belt.tool(&"pickaxe").id, &"worn_pickaxe")
	var slow: float = VEIN.work_seconds(hero)
	assert_eq(slow, VEIN.work_time)
	for id: StringName in [
		&"iron_pickaxe", &"steel_pickaxe", &"obsidian_pickaxe", &"red_gold_pickaxe"
	]:
		bag.clear()
		bag.add(_item(id), 1)
		assert_true(hero.belt.equip_from(0), "%s" % id)
		assert_eq(hero.belt.tool(&"pickaxe").id, id)
		assert_true(bag.slots[0].item is ToolData, "the old one is in the bag")
		assert_lt(VEIN.work_seconds(hero), slow)
		slow = VEIN.work_seconds(hero)
	assert_eq(_reload().belt.tool(&"pickaxe").id, &"red_gold_pickaxe", "saved")


func test_only_tools_go_on_the_belt() -> void:
	bag.add(_item(&"health_potion"), 1)
	assert_false(hero.belt.equip_from(0))
	assert_false(hero.belt.equip_from(1), "an empty slot")


func test_a_lucky_pickaxe_finds_more_ore() -> void:
	var plain: int = 0
	for i: int in 300:
		plain += RICH.gather(hero, rng)
	bag.add(_item(&"red_gold_pickaxe"), 1)
	hero.belt.equip_from(0)
	var lucky: int = 0
	for i: int in 300:
		lucky += RICH.gather(hero, rng)
	assert_between((lucky - plain) / 300.0, 0.15, 0.45, "30% chance of one more")


func test_gems_are_rare_and_rich_veins_have_more() -> void:
	var found: Array[int] = [0, 0]
	for i: int in 1000:
		found[0] += int(VEIN.find_gem(hero, rng) != null)
		found[1] += int(RICH.find_gem(hero, rng) != null)
	assert_between(found[0], 15, 80, "about 1 in 25")
	assert_gt(found[1], found[0] * 2)
	assert_eq(bag.count_of(&"garnet"), found[0] + found[1])


# --- The pouch ----------------------------------------------------------


func test_materials_go_to_the_pouch_and_still_count() -> void:
	assert_eq(bag.add(_item(&"iron_ore"), 250), 0)
	assert_eq(bag.used_slots(), 0, "no bag space taken")
	assert_eq(bag.count_of(&"iron_ore"), 250)
	assert_eq(bag.remove(&"iron_ore", 240), 240)
	assert_eq(bag.pouch.count_of(&"iron_ore"), 10)
	bag.add(_item(&"health_potion"), 1)
	assert_eq(bag.used_slots(), 1, "potions stay in the bag")


func test_the_pouch_grows_and_is_saved() -> void:
	bag.add(_item(&"iron_ore"), 99 * 30)
	assert_gt(bag.pouch.size(), Inventory.POUCH_SIZE)
	var loaded: Character = _reload()
	assert_eq(loaded.inventory.count_of(&"iron_ore"), 99 * 30)


func test_an_old_save_moves_its_materials_to_the_pouch() -> void:
	var d: Dictionary = hero.to_dict()
	d.erase("pouch")
	d.erase("tools")
	d["inventory"] = [
		{"id": "iron_ore", "count": 7},
		{"id": "health_potion", "count": 2},
		{"id": "sunleaf", "count": 3},
	]
	var loaded: Character = Character.from_dict(
		d, func(_id: StringName) -> ClassData: return WARRIOR
	)
	assert_eq(loaded.inventory.pouch.count_of(&"iron_ore"), 7)
	assert_eq(loaded.inventory.pouch.count_of(&"sunleaf"), 3)
	assert_eq(loaded.inventory.used_slots(), 1, "only the potions")
	assert_eq(loaded.belt.tool(&"pickaxe").id, &"worn_pickaxe")


func test_materials_can_be_sold_from_the_pouch() -> void:
	bag.add(_item(&"iron_ore"), 2)
	assert_eq(ShopData.sell(hero, 0, bag.pouch), _item(&"iron_ore").value)
	assert_eq(bag.count_of(&"iron_ore"), 1)


# --- Smelting and the sets ----------------------------------------------


func test_ore_becomes_steel_at_the_forge() -> void:
	var book: RecipeBook = load("res://data/crafting/haven_forge.tres")
	var by_id: Dictionary[StringName, RecipeData] = {}
	for recipe: RecipeData in book.recipes:
		by_id[recipe.output.id] = recipe
	bag.add(_item(&"iron_ore"), 2)
	bag.add(_item(&"coal"), 2)
	assert_not_null(by_id[&"iron_bar"].craft(hero, rng))
	assert_eq(by_id[&"steel_bar"].check(hero), RecipeData.Result.LOW_SKILL)
	_set_skill(&"smithing", 3)
	assert_not_null(by_id[&"steel_bar"].craft(hero, rng))
	assert_eq(bag.count_of(&"steel_bar"), 1)
	assert_eq(bag.count_of(&"iron_ore") + bag.count_of(&"iron_bar") + bag.count_of(&"coal"), 0)


func test_each_metal_makes_a_full_set_of_armor() -> void:
	var slots: Dictionary[StringName, Dictionary] = {}
	for path: String in ["haven_forge", "amber_forge"]:
		var book: RecipeBook = load("res://data/crafting/%s.tres" % path)
		for recipe: RecipeData in book.recipes:
			var gear: EquipmentData = recipe.output as EquipmentData
			if gear == null:
				continue
			assert_lt(gear.rarity, ItemData.Rarity.LEGENDARY, "%s" % gear.id)
			assert_false(gear.is_boss_only(), "%s" % gear.id)
			for ingredient: RecipeIngredient in recipe.ingredients:
				if gear.is_armor():
					slots.get_or_add(ingredient.item.id, {})[gear.slot] = true
	for metal: StringName in [
		&"iron_bar", &"steel_bar", &"obsidian_bar", &"raw_amber", &"red_gold_bar"
	]:
		assert_eq(slots[metal].size(), EquipmentData.ARMOR_SLOTS.size(), "%s" % metal)


# --- Improving and rerolling --------------------------------------------


func _sword(id: StringName = &"iron_sword") -> ItemStack:
	var stack: ItemStack = ItemStack.new(_item(id), 1)
	stack.roll_affixes(rng)
	return stack


func test_improving_takes_bars_and_gold_and_stops_at_three() -> void:
	var sword: ItemStack = _sword()
	assert_eq(GearWork.check_upgrade(hero, sword), GearWork.Result.MISSING)
	bag.add(_item(&"iron_bar"), 6)
	assert_eq(GearWork.check_upgrade(hero, sword), GearWork.Result.NO_GOLD)
	hero.add_gold(60)
	var before: float = sword.modifiers(&"")[0].flat
	for step: int in GearWork.MAX_UPGRADE:
		assert_eq(GearWork.upgrade(hero, sword), GearWork.Result.OK, "step %d" % step)
		var now: float = sword.modifiers(&"")[0].flat
		assert_gt(now, before)
		before = now
	assert_eq(GearWork.upgrade(hero, sword), GearWork.Result.MAXED)
	assert_eq(bag.count_of(&"iron_bar"), 0, "1 + 2 + 3 bars")
	assert_eq(hero.gold, 0)
	assert_gt(hero.skill_xp[&"smithing"], 0)
	assert_string_ends_with(sword.display_name(), "+3")


func test_better_gear_needs_better_metal() -> void:
	var metals: Array[StringName] = []
	for id: StringName in [&"iron_sword", &"steel_cuirass", &"obsidian_plate", &"sunplate_helm"]:
		metals.append((GearWork.upgrade_cost(_sword(id)).item as ItemData).id)
	assert_eq(
		metals, [&"iron_bar", &"steel_bar", &"obsidian_bar", &"red_gold_bar"] as Array[StringName]
	)
	bag.add(_item(&"steel_bar"), 9)
	hero.add_gold(999)
	assert_eq(GearWork.check_upgrade(hero, _sword(&"steel_cuirass")), GearWork.Result.LOW_SKILL)


func test_an_improved_piece_is_saved_worn_and_never_stacks() -> void:
	var helm: ItemStack = ItemStack.new(_item(&"squire_helm"), 1)
	helm.upgrade = 2
	assert_true(helm.is_unique())
	hero.equipment[EquipmentData.Slot.HEAD] = helm
	assert_eq(_reload().equipped(EquipmentData.Slot.HEAD).upgrade, 2)


func test_upgrades_leave_drawbacks_alone_and_sharpen_shots() -> void:
	var axe: ItemStack = ItemStack.new(_item(&"battle_axe"), 1)
	var bow: ItemStack = ItemStack.new(_item(&"short_bow"), 1)
	var plain: int = bow.shot_damage()
	axe.upgrade = 3
	bow.upgrade = 3
	for mod: StatModifier in axe.modifiers(&""):
		if mod.stat == &"move_speed":
			assert_almost_eq(mod.percent, -0.05, 0.0001)
	assert_gt(bow.shot_damage(), plain)


func test_echoes_and_potions_cannot_be_worked_on() -> void:
	assert_false(GearWork.is_gear(ItemStack.new(_item(&"wisp_echo"), 1)))
	assert_false(GearWork.is_gear(ItemStack.new(_item(&"health_potion"), 1)))
	assert_false(GearWork.is_gear(null))


func test_a_gem_swaps_one_bonus_for_a_new_one() -> void:
	_set_skill(&"smithing", 3)
	bag.add(_item(&"garnet"), 30)
	hero.add_gold(40 * 30)
	for i: int in 30:
		var axe: ItemStack = _sword(&"battle_axe")
		var before: Array = axe.affixes.map(func(a: AffixRoll) -> String: return a.label)
		assert_eq(GearWork.reroll(hero, axe, 0, rng), GearWork.Result.OK)
		var after: Array = axe.affixes.map(func(a: AffixRoll) -> String: return a.label)
		assert_eq(after.size(), before.size())
		assert_eq(after.slice(1), before.slice(1), "the others stay")
		assert_false(after[0] in before, "%s -> %s" % [before, after])
		var prefixes: int = axe.affixes.reduce(
			func(sum: int, a: AffixRoll) -> int: return sum + int(a.named and a.is_prefix), 0
		)
		assert_lte(prefixes, 1, "one prefix in the name")
	assert_eq(bag.count_of(&"garnet"), 0)
	assert_eq(hero.gold, 0)
	assert_eq(GearWork.check_reroll(hero, _sword(&"battle_axe"), 0), GearWork.Result.MISSING)
	assert_eq(GearWork.check_reroll(hero, _sword(), 7), GearWork.Result.NOT_GEAR)


func test_a_plain_piece_has_nothing_to_improve() -> void:
	hero.add_gold(100)
	bag.add(_item(&"iron_bar"), 5)
	var plain: ItemStack = ItemStack.new(_item(&"iron_pauldrons"), 1)
	assert_false(GearWork.can_grow(plain))
	assert_eq(GearWork.upgrade(hero, plain), GearWork.Result.NOT_GEAR)
	assert_eq(bag.count_of(&"iron_bar"), 5, "the bars are kept")
	assert_true(GearWork.can_grow(_sword()))
