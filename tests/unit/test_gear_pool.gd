extends GutTest
## The gear pool in data/items: what each rarity and class has to find, the
## legendary powers, and which gear drops.

const LEGENDARY: ItemData.Rarity = ItemData.Rarity.LEGENDARY


func _gear() -> Array[EquipmentData]:
	var out: Array[EquipmentData] = []
	for item: ItemData in ItemDB.all_items():
		if item is EquipmentData and not item is EchoData:
			out.append(item)
	return out


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _wear(hero: Character, id: StringName) -> void:
	hero.inventory.add_stack(ItemStack.new(ItemDB.get_item(id)))
	assert_true(hero.equip_from_inventory(hero.inventory.find(id)), "%s equips" % id)


func test_every_class_finds_both_weapons_of_every_rarity() -> void:
	for slot: EquipmentData.Slot in [EquipmentData.Slot.WEAPON, EquipmentData.Slot.RANGED]:
		for class_data: ClassData in GameState.all_classes():
			for rarity: int in ItemData.Rarity.values():
				var found: bool = _gear().any(
					func(g: EquipmentData) -> bool:
						return g.slot == slot and g.rarity == rarity and class_data.can_use(g)
				)
				assert_true(found, "%s slot %d rarity %d" % [class_data.id, slot, rarity])


func test_every_armor_slot_has_common_to_epic() -> void:
	for slot: EquipmentData.Slot in EquipmentData.ARMOR_SLOTS:
		for rarity: int in ItemData.Rarity.LEGENDARY:
			var found: bool = _gear().any(
				func(g: EquipmentData) -> bool: return g.slot == slot and g.rarity == rarity
			)
			assert_true(found, "slot %d has rarity %d" % [slot, rarity])


func test_every_class_has_legendaries_of_each_tier() -> void:
	for class_data: ClassData in GameState.all_classes():
		var weapons: Dictionary[int, int] = {}
		var ranged: Dictionary[int, int] = {}
		var armor: Dictionary[int, int] = {}
		for gear: EquipmentData in _gear():
			if gear.rarity != LEGENDARY or gear.made_for != class_data.id:
				continue
			assert_true(class_data.can_use(gear), "%s for %s" % [gear.id, class_data.id])
			var counts: Dictionary[int, int] = weapons
			if gear.is_armor():
				counts = armor
			elif gear.slot == EquipmentData.Slot.RANGED:
				counts = ranged
			counts[gear.tier] = counts.get(gear.tier, 0) + 1
		for tier: int in [1, 2, 3]:
			var whose: String = "of tier %d for the %s" % [tier, class_data.id]
			assert_between(weapons.get(tier, 0), 1, 2, "weapons " + whose)
			assert_eq(ranged.get(tier, 0), 1, "a bow, crossbow or wand " + whose)
			assert_between(armor.get(tier, 0), 1, 2, "armor " + whose)


func test_only_legendaries_have_a_power_and_all_do() -> void:
	for gear: EquipmentData in _gear():
		var legendary: bool = gear.rarity == LEGENDARY
		assert_eq(not gear.specials.is_empty(), legendary, "%s specials" % gear.id)
		assert_eq(gear.power_text != "", legendary, "%s power text" % gear.id)


func test_gear_names_and_icons_are_unique() -> void:
	var names: Dictionary[String, bool] = {}
	var icons: Dictionary[Rect2, bool] = {}
	var atlas: Image = (load("res://assets/tilesets/world_atlas.png") as Texture2D).get_image()
	for gear: EquipmentData in _gear():
		var region: Rect2 = (gear.icon as AtlasTexture).region
		assert_false(names.has(gear.display_name), "%s name" % gear.id)
		assert_false(icons.has(region), "%s icon" % gear.id)
		assert_false(atlas.get_region(Rect2i(region)).is_invisible(), "%s is drawn" % gear.id)
		names[gear.display_name] = true
		icons[region] = true


func test_legendary_powers_count_only_while_worn() -> void:
	var hero: Character = Character.create(GameState.get_class_data(&"warrior"))
	assert_eq(hero.talents.value(&"spin_double"), 0.0)
	_wear(hero, &"mountainfall")
	assert_eq(hero.talents.value(&"spin_double"), 1.0)
	var loaded: Character = Character.from_dict(hero.to_dict(), GameState.get_class_data)
	assert_eq(loaded.talents.value(&"spin_double"), 1.0, "after loading a save")
	hero.unequip(EquipmentData.Slot.WEAPON)
	assert_eq(hero.talents.value(&"spin_double"), 0.0)


func test_legendary_powers_of_two_pieces_add_up() -> void:
	var hero: Character = Character.create(GameState.get_class_data(&"warrior"))
	_wear(hero, &"dawnkeeper")
	_wear(hero, &"sunforged_helm")
	assert_almost_eq(hero.talents.value(&"charged_power"), 0.4, 0.001)


func test_skyglass_staff_shortens_skill_cooldowns() -> void:
	var hero: Character = Character.create(GameState.get_class_data(&"mage"))
	var skill: SkillData = hero.class_data.skills[0]
	var before: float = hero.talents.tuned_skill(skill).cooldown
	_wear(hero, &"skyglass_staff")
	assert_almost_eq(hero.talents.tuned_skill(skill).cooldown, before * 0.85, 0.01)


func test_tooltip_tells_the_power_and_what_a_swap_loses() -> void:
	var hero: Character = Character.create(GameState.get_class_data(&"warrior"))
	var power: String = (ItemDB.get_item(&"mountainfall") as EquipmentData).power_text
	_wear(hero, &"mountainfall")
	assert_string_contains(ItemTooltip.bbcode(hero.equipped(EquipmentData.Slot.WEAPON)), power)
	var other: ItemStack = ItemStack.new(ItemDB.get_item(&"iron_sword"))
	assert_string_contains(ItemTooltip.bbcode(other, hero), "Loses its power")


func test_drops_lean_toward_the_class_and_keep_kind_and_rarity() -> void:
	var rogue: ClassData = GameState.get_class_data(&"rogue")
	var rng: RandomNumberGenerator = _rng(5)
	for id: StringName in [&"skysplinter", &"heartgrove_robe", &"cinderbrand"]:
		var dropped: EquipmentData = ItemDB.get_item(id)
		var swapped: int = 0
		for i: int in 400:
			var got: EquipmentData = (
				LootDropComponent.bias_to_class(ItemStack.new(dropped), rogue, rng).item
			)
			if got == dropped:
				continue
			swapped += 1
			assert_eq(got.rarity, dropped.rarity)
			assert_eq(got.is_armor(), dropped.is_armor())
			assert_true(rogue.can_use(got) and got.made_for in [&"", &"rogue"], got.id)
		assert_between(swapped / 400.0, 0.6, 0.8, "%s" % id)


func test_gear_that_suits_the_class_is_not_swapped() -> void:
	var mage: ClassData = GameState.get_class_data(&"mage")
	for id: StringName in [&"skyglass_staff", &"obsidian_plate", &"starbrim_hat"]:
		var stack: ItemStack = ItemStack.new(ItemDB.get_item(id))
		for i: int in 20:
			assert_same(LootDropComponent.bias_to_class(stack, mage, _rng(i)), stack)


func test_rarer_gear_drops_less_and_later_zones_drop_better() -> void:
	var shares: Array[Dictionary] = []
	for table: String in ["gear", "gear_fine"]:
		var counts: Dictionary[int, int] = {}
		var rng: RandomNumberGenerator = _rng(3)
		var loot: LootTable = load("res://data/loot_tables/%s.tres" % table)
		for i: int in 6000:
			var rarity: int = loot.roll(rng)[0].item.rarity
			counts[rarity] = counts.get(rarity, 0) + 1
		for rarity: int in LEGENDARY:
			assert_gt(counts[rarity], counts.get(rarity + 1, 0), "%s %d" % [table, rarity])
		assert_gt(counts.get(LEGENDARY, 0), 0, "%s has legendaries" % table)
		shares.append(counts)
	assert_gt(shares[1][ItemData.Rarity.EPIC], shares[0][ItemData.Rarity.EPIC])


func test_legendaries_are_never_sold_or_forged() -> void:
	var shop: ShopData = load("res://data/shops/haven_merchant.tres")
	for item: ItemData in shop.stock:
		assert_lt(item.rarity, LEGENDARY, item.id)
	var forge: RecipeBook = load("res://data/crafting/haven_forge.tres")
	for recipe: RecipeData in forge.recipes:
		assert_lt(recipe.output.rarity, LEGENDARY, recipe.id)


func test_every_tier_has_stronger_weapons_than_the_last() -> void:
	for class_data: ClassData in GameState.all_classes():
		for slot: EquipmentData.Slot in [EquipmentData.Slot.WEAPON, EquipmentData.Slot.RANGED]:
			for rarity: int in [1, 2, 3]:
				var best: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
				for gear: EquipmentData in _gear():
					if gear.slot != slot or gear.rarity != rarity or not class_data.can_use(gear):
						continue
					var power: float = gear.shot_damage
					for mod: StatModifier in gear.modifiers:
						if mod.stat == class_data.attack_stat:
							power += mod.flat
					best[gear.tier] = maxf(best[gear.tier], power)
				var what: String = "%s slot %d rarity %d" % [class_data.id, slot, rarity]
				assert_gt(best[2], best[1], what)
				assert_gt(best[3], best[2], what)
				assert_gt(best[4], best[3], what)
				assert_gt(best[5], best[4], what)
				assert_gt(best[6], best[5], what)


func test_gear_stays_in_its_land() -> void:
	var rogue: ClassData = GameState.get_class_data(&"rogue")
	var tiers: Dictionary[String, int] = {
		"gear": 1,
		"gear_fine": 1,
		"gear_amber": 2,
		"gear_marches": 3,
		"gear_tide": 4,
		"gear_brass": 5
	}
	for table: String in tiers:
		var loot: LootTable = load("res://data/loot_tables/%s.tres" % table)
		var rng: RandomNumberGenerator = _rng(9)
		for i: int in 600:
			var stack: ItemStack = loot.roll(rng)[0]
			var got: EquipmentData = LootDropComponent.bias_to_class(stack, rogue, rng).item
			var tier: int = tiers[table] if got.rarity < LEGENDARY else 1
			assert_eq(got.tier, tier, "%s from %s" % [got.id, table])
