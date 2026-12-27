extends GutTest
## Camps without the world: the kits, what putting one up takes and gives back, resting
## limits, and the save.

var hero: Character
var camp: HomeCamp


func before_each() -> void:
	hero = Character.create(GameState.get_class_data(&"warrior"))
	camp = hero.camp


func _item(id: StringName) -> CampKitData:
	return ItemDB.get_item(id) as CampKitData


func _give(kit: StringName, wood: int = 1) -> CampKitData:
	hero.inventory.add(_item(kit), 1)
	hero.inventory.add(_item(&"firewood"), wood)
	return _item(kit)


func test_firewood_is_a_material_and_kits_are_not() -> void:
	assert_true(_item(&"firewood").is_material())
	hero.inventory.add(_item(&"firewood"), 3)
	assert_eq(hero.inventory.pouch.count_of(&"firewood"), 3, "with the other materials")
	for id: StringName in [&"tent_kit", &"camp_kit"]:
		assert_false(_item(id).is_material(), "%s" % id)
		assert_true(_item(id).is_usable(), "%s" % id)
		assert_not_null(_item(id).picture, "%s" % id)


func test_a_camp_takes_its_kit_and_one_firewood() -> void:
	var tent: CampKitData = _give(&"tent_kit", 3)
	assert_true(camp.pitch(hero, tent, &"hearthlands", Vector2(40, 80)))
	assert_true(camp.is_up() and camp.has_tent())
	assert_eq(hero.inventory.count_of(&"tent_kit"), 0)
	assert_eq(hero.inventory.count_of(&"firewood"), 2)


func test_without_firewood_nothing_happens() -> void:
	hero.inventory.add(_item(&"tent_kit"), 1)
	assert_false(camp.pitch(hero, _item(&"tent_kit"), &"hearthlands", Vector2.ZERO))
	assert_false(camp.is_up())
	assert_eq(hero.inventory.count_of(&"tent_kit"), 1)


func test_a_bare_fire_is_firewood_and_has_no_tent() -> void:
	hero.inventory.add(_item(&"firewood"), 2)
	assert_true(camp.pitch(hero, _item(&"firewood"), &"hearthlands", Vector2.ZERO))
	assert_eq(hero.inventory.count_of(&"firewood"), 1)
	assert_false(camp.has_tent())
	camp.pack_up(hero)
	assert_eq(hero.inventory.count_of(&"firewood"), 1, "burnt wood stays burnt")


func test_a_new_camp_brings_the_old_kit_back() -> void:
	camp.pitch(hero, _give(&"tent_kit", 2), &"hearthlands", Vector2.ZERO)
	camp.pitch(hero, _item(&"firewood"), &"skerrows", Vector2(5, 5))
	assert_eq(hero.inventory.count_of(&"tent_kit"), 1)
	assert_eq(camp.land, &"skerrows")
	assert_false(camp.has_tent())


func test_the_chest_goes_to_the_stash_when_the_camp_is_packed() -> void:
	camp.pitch(hero, _give(&"camp_kit"), &"hearthlands", Vector2.ZERO)
	camp.chest.add(ItemDB.get_item(&"health_potion"), 3)
	var sword: ItemStack = ItemStack.new(ItemDB.get_item(&"iron_sword"), 1)
	sword.upgrade = 2
	camp.chest.add_stack(sword)
	camp.pack_up(hero)
	assert_eq(hero.stash.count_of(&"health_potion"), 3)
	assert_eq(hero.stash.count_of(&"iron_sword"), 1, "unique things too")
	assert_eq(camp.chest.used_slots(), 0)


func test_a_full_stash_loses_nothing() -> void:
	for i: int in hero.stash.size():
		var axe: ItemStack = ItemStack.new(ItemDB.get_item(&"iron_sword"), 1)
		axe.upgrade = 1
		hero.stash.add_stack(axe)
	camp.pitch(hero, _give(&"camp_kit"), &"hearthlands", Vector2.ZERO)
	camp.chest.add(ItemDB.get_item(&"health_potion"), 3)
	camp.pack_up(hero)
	assert_eq(camp.chest.count_of(&"health_potion"), 3, "it waits for the next camp")


func test_well_rested_heroes_learn_a_tenth_more_until_it_wears_off() -> void:
	assert_eq(camp.xp(50), 50)
	camp.sleep_well()
	assert_eq(camp.xp(50), 55)
	camp.tick(HomeCamp.RESTED_TIME + 1.0)
	assert_eq(camp.xp(50), 50)


func test_six_hours_awake_between_rests() -> void:
	var clock: WorldClock = hero.clock
	assert_eq(clock.hours_awake_left(), 0.0, "a new hero may rest at once")
	clock.skip_to(RestSpot.NIGHTFALL)
	clock.slept()
	assert_almost_eq(clock.hours_awake_left(), 6.0, 0.01)
	clock.advance(WorldClock.DAY_LENGTH / 8.0)
	assert_almost_eq(clock.hours_awake_left(), 3.0, 0.01)
	clock.advance(WorldClock.DAY_LENGTH / 8.0)
	assert_almost_eq(clock.hours_awake_left(), 0.0, 0.01)


func test_the_camp_and_the_last_rest_are_saved() -> void:
	camp.pitch(hero, _give(&"camp_kit"), &"skerrows", Vector2(120, -64))
	camp.chest.add(ItemDB.get_item(&"health_potion"), 2)
	camp.sleep_well()
	hero.clock.advance(100.0)
	hero.clock.slept()
	var data: Dictionary = JSON.parse_string(JSON.stringify(hero.to_dict()))
	var back: Character = Character.from_dict(data, GameState.get_class_data)
	assert_true(back.camp.is_full())
	assert_eq(back.camp.land, &"skerrows")
	assert_eq(back.camp.at, Vector2(120, -64))
	assert_eq(back.camp.chest.count_of(&"health_potion"), 2)
	assert_eq(back.camp.rested_left, HomeCamp.RESTED_TIME)
	assert_almost_eq(back.clock.hours_awake_left(), 6.0, 0.01)


func test_a_save_from_before_camps_loads() -> void:
	var data: Dictionary = hero.to_dict()
	data.erase("camp")
	(data["clock"] as Dictionary).erase("last_rest")
	var back: Character = Character.from_dict(data, GameState.get_class_data)
	assert_false(back.camp.is_up())
	assert_eq(back.clock.hours_awake_left(), 0.0)


func test_every_home_has_a_bench_for_both_kits() -> void:
	for bench: String in [
		"haven", "skerry", "amber", "maw", "marches", "rime", "tide", "dusk", "midwater"
	]:
		var book: RecipeBook = load("res://data/crafting/%s_workbench.tres" % bench)
		for id: StringName in [&"tent_kit", &"camp_kit"]:
			var made: bool = book.recipes.any(func(r: RecipeData) -> bool: return r.output.id == id)
			assert_true(made, "%s at %s" % [id, bench])
