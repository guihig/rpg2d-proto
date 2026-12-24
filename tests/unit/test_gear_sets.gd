extends GutTest
## Gear sets: the bonuses worn pieces add up to, and the sets in data/sets.

const WEAPON: EquipmentData.Slot = EquipmentData.Slot.WEAPON


func _all_sets() -> Array[GearSetData]:
	var out: Array[GearSetData] = []
	for file: String in DirAccess.get_files_at(GearSetData.SETS_DIR):
		out.append(GearSetData.get_set(StringName(file.get_basename())))
	return out


func _hero(class_id: StringName, gear: Array[StringName]) -> Character:
	var hero: Character = Character.create(GameState.get_class_data(class_id))
	for slot: EquipmentData.Slot in hero.equipment.keys():
		hero.unequip(slot)
	for id: StringName in gear:
		_wear(hero, id)
	return hero


func _wear(hero: Character, id: StringName) -> void:
	hero.inventory.add_stack(ItemStack.new(ItemDB.get_item(id)))
	assert_true(hero.equip_from_inventory(hero.inventory.find(id)), "%s equips" % id)


func _flat(hero: Character, stat: StringName) -> float:
	var total: float = 0.0
	for mod: StatModifier in hero.modifiers():
		if mod.stat == stat:
			total += mod.flat
	return total


func test_every_class_has_a_set_of_all_its_legendaries() -> void:
	for class_data: ClassData in GameState.all_classes():
		var ids: Dictionary[StringName, bool] = {}
		for item: ItemData in ItemDB.all_items():
			var gear: EquipmentData = item as EquipmentData
			if gear != null and gear.rarity == ItemData.Rarity.LEGENDARY and not gear is EchoData:
				if gear.made_for == class_data.id:
					ids[gear.set_id] = true
		assert_eq(ids.size(), 1, "%s has one set" % class_data.id)
		assert_false(ids.has(&""), "%s has no loose legendary" % class_data.id)


func test_sets_and_their_pieces_agree() -> void:
	for gear_set: GearSetData in _all_sets():
		assert_ne(gear_set.display_name, "", gear_set.id)
		for piece: StringName in gear_set.pieces:
			var item: EquipmentData = ItemDB.get_item(piece) as EquipmentData
			assert_not_null(item, "%s exists" % piece)
			assert_eq(item.set_id, gear_set.id, "%s names its set" % piece)
		var before: int = 1
		for bonus: SetBonus in gear_set.bonuses:
			assert_between(bonus.pieces, before + 1, gear_set.size(), "%s can be had" % gear_set.id)
			assert_eq(bonus.specials.is_empty(), bonus.text == "", "%s text" % gear_set.id)
			assert_ne(bonus.describe(GameState.get_class_data(&"mage")), "", gear_set.id)
			before = bonus.pieces


func test_two_pieces_give_the_first_bonus_and_three_both() -> void:
	var hero: Character = _hero(&"warrior", [&"sunforged_helm"])
	assert_eq(GearSets.active(hero.equipment).size(), 0)
	var before: float = _flat(hero, &"max_hp")
	_wear(hero, &"sunforged_plate")
	assert_eq(GearSets.active(hero.equipment).size(), 1)
	var plate: EquipmentData = ItemDB.get_item(&"sunforged_plate")
	var from_plate: float = 0.0
	for mod: StatModifier in plate.modifiers:
		from_plate += mod.flat if mod.stat == &"max_hp" else 0.0
	assert_eq(_flat(hero, &"max_hp"), before + from_plate + 5.0)
	assert_eq(hero.talents.value(&"charge_time"), 0.0)
	_wear(hero, &"mountainfall")
	assert_eq(GearSets.active(hero.equipment).size(), 2)
	assert_almost_eq(hero.talents.value(&"charge_time"), -0.2, 0.001)


func test_either_weapon_of_a_class_completes_its_set() -> void:
	for weapon: StringName in [&"dawnkeeper", &"mountainfall"]:
		var hero: Character = _hero(&"warrior", [weapon, &"sunforged_helm", &"sunforged_plate"])
		assert_eq(GearSets.count(hero.equipment, &"oath_of_the_sun"), 3, weapon)
	assert_eq(GearSetData.get_set(&"oath_of_the_sun").size(), 4, "with the crossbow")


func test_taking_a_piece_off_ends_the_bonus() -> void:
	var hero: Character = _hero(&"mage", [&"skyglass_staff", &"starbrim_hat", &"quiet_stars_robe"])
	assert_almost_eq(hero.talents.value(&"skill_cooldown"), -0.3, 0.001)
	hero.unequip(EquipmentData.Slot.HEAD)
	assert_almost_eq(hero.talents.value(&"skill_cooldown"), -0.15, 0.001)
	assert_eq(GearSets.active(hero.equipment).size(), 1)


func test_set_bonuses_come_back_with_a_save() -> void:
	var hero: Character = _hero(&"mage", [&"skyglass_staff", &"starbrim_hat", &"quiet_stars_robe"])
	var loaded: Character = Character.from_dict(hero.to_dict(), GameState.get_class_data)
	assert_almost_eq(loaded.talents.value(&"skill_cooldown"), -0.3, 0.001)
	assert_eq(_flat(loaded, &"max_hp"), _flat(hero, &"max_hp"))


func test_power_is_the_wearers_attack_stat() -> void:
	var bonus: SetBonus = GearSetData.get_set(&"the_eldertide").bonuses[1]
	for class_id: StringName in [&"druid", &"rogue"]:
		var class_data: ClassData = GameState.get_class_data(class_id)
		assert_eq(bonus.modifiers_for(class_data, &"x")[0].stat, class_data.attack_stat)


func test_tooltip_shows_the_set_and_what_a_swap_does_to_it() -> void:
	var hero: Character = _hero(&"warrior", [&"sunforged_helm", &"sunforged_plate", &"iron_sword"])
	var hammer: ItemStack = ItemStack.new(ItemDB.get_item(&"mountainfall"))
	var text: String = ItemTooltip.bbcode(hammer, hero)
	assert_string_contains(text, "Oath of the Sun (2/4)")
	assert_string_contains(text, "Gains a set bonus")
	_wear(hero, &"mountainfall")
	var sword: ItemStack = ItemStack.new(ItemDB.get_item(&"iron_sword"))
	assert_string_contains(ItemTooltip.bbcode(sword, hero), "Loses a set bonus")
	var other: ItemStack = ItemStack.new(ItemDB.get_item(&"dawnkeeper"))
	assert_eq(ItemTooltip.bbcode(other, hero).find("set bonus"), -1, "one set weapon for another")
