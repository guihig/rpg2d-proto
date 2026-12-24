extends GutTest
## Bows, crossbows, wands and arrows: who starts with what, which arrow is next, what
## a shot adds up to, shops and old saves; and the looks that split magic from things.

const PLAIN: AmmoData = preload("res://data/items/plain_arrow.tres")
const BARBED: AmmoData = preload("res://data/items/barbed_arrow.tres")
const EMBER: AmmoData = preload("res://data/items/ember_arrow.tres")
const SHOP: ShopData = preload("res://data/shops/haven_merchant.tres")
const RANGED: EquipmentData.Slot = EquipmentData.Slot.RANGED
const ARCHERS: Array[StringName] = [&"warrior", &"ranger", &"rogue"]


func _hero(id: StringName) -> Character:
	return Character.create(GameState.get_class_data(id))


func _patterns() -> Dictionary[String, BulletPattern]:
	var out: Dictionary[String, BulletPattern] = {}
	for file: String in DirAccess.get_files_at("res://data/patterns/"):
		out[file] = load("res://data/patterns/" + file)
	for file: String in DirAccess.get_files_at("res://data/skills/"):
		var skill: SkillData = load("res://data/skills/" + file)
		if skill.pattern != null:
			out[file] = skill.pattern
	for talent: TalentData in TalentWheel.main().talents:
		if talent.extra_pattern != null:
			out[String(talent.display_name)] = talent.extra_pattern
	return out


func test_every_class_starts_ready_to_shoot() -> void:
	for class_data: ClassData in GameState.all_classes():
		var hero: Character = _hero(class_data.id)
		var weapon: EquipmentData = Quiver.weapon(hero)
		assert_not_null(weapon, "%s has a ranged weapon" % class_data.id)
		assert_eq(weapon.uses_arrows(), class_data.id in ARCHERS, "%s" % class_data.id)
		assert_eq(Quiver.problem(hero), "", "%s can shoot" % class_data.id)
		assert_not_null(hero.equipped(EquipmentData.Slot.WEAPON), "and a main weapon")
		assert_not_null(class_data.basic_pattern)


func test_bows_are_for_archers_and_wands_for_casters() -> void:
	for class_data: ClassData in GameState.all_classes():
		var archer: bool = class_data.id in ARCHERS
		assert_eq(class_data.can_use(ItemDB.get_item(&"short_bow")), archer)
		assert_eq(class_data.can_use(ItemDB.get_item(&"light_crossbow")), archer)
		assert_eq(class_data.can_use(ItemDB.get_item(&"oak_wand")), not archer)


func test_the_strongest_arrow_goes_first_unless_one_is_picked() -> void:
	var hero: Character = _hero(&"ranger")
	hero.inventory.add(EMBER, 2)
	hero.inventory.add(BARBED, 5)
	assert_eq(Quiver.next(hero), EMBER)
	hero.nocked = BARBED.id
	assert_eq(Quiver.take(hero, 5), BARBED)
	assert_eq(Quiver.next(hero), EMBER, "back to the best when the picked kind is gone")


func test_shooting_uses_arrows_up() -> void:
	var hero: Character = _hero(&"ranger")
	var had: int = Quiver.count(hero)
	assert_gt(had, 50)
	Quiver.take(hero)
	assert_eq(Quiver.count(hero), had - 1)
	hero.inventory.remove(PLAIN.id, had)
	assert_eq(Quiver.problem(hero), "No arrows")
	assert_null(Quiver.take(hero))


func test_a_shot_adds_up_the_class_the_weapon_and_the_arrow() -> void:
	var base: BulletPattern = GameState.get_class_data(&"ranger").basic_pattern
	var before: int = base.damage
	var bow: EquipmentData = ItemDB.get_item(&"nightheron_bow")
	var shot: BulletPattern = Shots.build(base, bow, EMBER)
	assert_eq(shot.damage, before + bow.shot_damage + EMBER.shot_damage)
	assert_eq(shot.pierce, base.pierce + 1)
	assert_eq(shot.look, &"ember_arrow")
	assert_eq(base.damage, before, "the class's pattern is untouched")
	var crossbow: EquipmentData = ItemDB.get_item(&"tunnel_arbalest")
	var bolt: BulletPattern = Shots.build(base, crossbow, PLAIN)
	assert_gt(bolt.power, shot.power, "a crossbow hits harder")
	assert_gt(crossbow.shot_time, bow.shot_time, "and is slower")


func test_a_bow_does_not_sharpen_the_sword() -> void:
	for item: ItemData in ItemDB.all_items():
		var gear: EquipmentData = item as EquipmentData
		if gear == null or gear.slot != RANGED:
			continue
		assert_gt(gear.shot_damage, 0, "%s" % gear.id)
		for mod: StatModifier in gear.modifiers:
			assert_false(mod.stat in [&"attack", &"magic"], "%s" % gear.id)


func test_arrows_are_bought_and_crafted_but_never_dropped() -> void:
	for file: String in DirAccess.get_files_at("res://data/shops/"):
		var shop: ShopData = load("res://data/shops/" + file)
		assert_true(shop.stock.has(PLAIN), file)
	var forge: RecipeBook = load("res://data/crafting/haven_forge.tres")
	for ammo: AmmoData in [PLAIN, BARBED, EMBER]:
		var made: bool = forge.recipes.any(
			func(r: RecipeData) -> bool: return r.output == ammo and r.output_count >= 25
		)
		assert_true(made, "%s has a recipe" % ammo.id)
	for file: String in DirAccess.get_files_at("res://data/loot_tables/"):
		var table: LootTable = load("res://data/loot_tables/" + file)
		for entry: LootEntry in table.entries:
			assert_false(entry.item is AmmoData, file)


func test_arrows_are_traded_by_the_sheaf() -> void:
	var hero: Character = _hero(&"rogue")
	var shop: ShopData = SHOP
	hero.inventory.clear()
	hero.add_gold(100)
	assert_eq(shop.buy(hero, shop.stock.find(PLAIN)), ShopData.Result.OK)
	assert_eq(Quiver.count(hero), PLAIN.bundle)
	assert_eq(hero.gold, 100 - shop.buy_price(PLAIN))
	hero.inventory.add(PLAIN, 5)
	assert_lt(ShopData.sell(hero, 0), shop.buy_price(PLAIN))
	assert_eq(Quiver.count(hero), 5, "sold as one sheaf")


func test_a_full_bag_with_too_little_room_for_a_sheaf() -> void:
	var hero: Character = _hero(&"rogue")
	var shop: ShopData = SHOP
	hero.inventory.clear()
	hero.add_gold(100)
	hero.inventory.add(PLAIN, PLAIN.stack_size * hero.inventory.size() - 3)
	assert_eq(shop.buy(hero, shop.stock.find(PLAIN)), ShopData.Result.BAG_FULL)
	assert_eq(hero.gold, 100)


func test_a_save_from_before_gets_its_ranged_gear() -> void:
	for id: StringName in [&"mage", &"warrior"]:
		var data: Dictionary = _hero(id).to_dict()
		data.erase("nocked")
		data.equipment.erase("RANGED")
		data.inventory = []
		if id == &"mage":  # wands were main weapons
			data.equipment["WEAPON"] = {"id": "moonpetal_wand", "count": 1}
		var hero: Character = Character.from_dict(data, GameState.get_class_data)
		assert_eq(Quiver.problem(hero), "", "%s can shoot" % id)
		assert_not_null(hero.equipped(EquipmentData.Slot.WEAPON), "%s" % id)
		if id == &"mage":
			assert_eq(Quiver.weapon(hero).id, &"moonpetal_wand", "the wand moved over")


func test_a_new_save_keeps_what_was_taken_off() -> void:
	var hero: Character = _hero(&"ranger")
	hero.unequip(RANGED)
	hero.nocked = BARBED.id
	var loaded: Character = Character.from_dict(hero.to_dict(), GameState.get_class_data)
	assert_null(Quiver.weapon(loaded))
	assert_eq(loaded.nocked, BARBED.id)


func test_every_bullet_has_a_look_that_is_drawn() -> void:
	var sheet: Image = (load(ProjectileLooks.PATH) as Texture2D).get_image()
	var patterns: Dictionary[String, BulletPattern] = _patterns()
	for name: String in patterns:
		assert_true(ProjectileLooks.has(patterns[name].look), "%s has a look" % name)
	for look: StringName in ProjectileLooks.LOOKS:
		for enemy: bool in [false, true]:
			for frame: int in ProjectileLooks.FRAMES:
				var region: Rect2i = ProjectileLooks.region(look, 0.7, frame, enemy)
				assert_false(sheet.get_region(region).is_invisible(), "%s" % look)


func test_heroes_shoot_arrows_and_casters_cast() -> void:
	for class_data: ClassData in GameState.all_classes():
		var magic: bool = ProjectileLooks.is_magic(class_data.basic_pattern.look)
		assert_eq(magic, not class_data.id in ARCHERS, "%s" % class_data.id)
		assert_eq(class_data.basic_pattern.homing > 0.0, magic, "only spells bend")


func test_armor_only_half_stops_magic() -> void:
	assert_eq(DamageCalc.defense_against(DamageCalc.PHYSICAL, 20.0), 20.0)
	assert_eq(DamageCalc.defense_against(DamageCalc.MAGIC, 20.0), 10.0)
