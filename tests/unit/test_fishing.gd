extends GutTest
## Fishing's rules: waters and rods, what a catch gives, and the pull with a big fish.

const WATERS: Array[StringName] = [
	&"fish_dace",
	&"fish_herring",
	&"fish_moon_eel",
	&"fish_trout",
	&"fish_mudwhisker",
	&"fish_cinderfin",
	&"fish_cod",
	&"fish_snapper",
	&"fish_perch",
	&"fish_carp",
]
const STEP: float = 1.0 / 60.0

var hero: Character
var rng: RandomNumberGenerator


func before_each() -> void:
	hero = Character.create(load("res://data/classes/warrior.tres"))
	rng = RandomNumberGenerator.new()
	rng.seed = 5


func _water(id: StringName) -> FishingData:
	return load("res://data/gathering/%s.tres" % id)


func _learn(level: int) -> void:
	hero.skill_xp[&"fishing"] = XpCurve.skill_xp_for_level(level)


## A bite of the water's main fish.
func _on(water: FishingData, big: bool = false) -> FishingData.Bite:
	var on: FishingData.Bite = FishingData.Bite.new()
	on.item = water.item
	on.xp = water.xp * (2 if big else 1)
	on.count = 3 if big else 1
	on.big = big
	return on


func _wield(id: StringName) -> void:
	hero.inventory.add(ItemDB.get_item(id), 1)
	assert_true(hero.belt.equip_from(hero.inventory.find(id)))


func test_every_water_has_a_fish_of_its_own() -> void:
	var seen: Array[ItemData] = []
	for id: StringName in WATERS:
		var water: FishingData = _water(id)
		assert_not_null(water.item, "%s" % id)
		assert_true(water.item.is_material(), "%s goes in the pouch" % id)
		assert_false(seen.has(water.item))
		seen.append(water.item)
		assert_eq([water.skill, water.tool], [&"fishing", &"rod"])
		assert_not_null(water.gem)
		assert_not_null(water.bag)


func test_everybody_starts_with_a_rod_and_old_saves_get_one() -> void:
	assert_eq(hero.belt.tool(&"rod").id, &"old_rod")
	var saved: Dictionary = hero.to_dict()
	saved.tools.erase("rod")
	saved.skills.erase("fishing")
	var back: Character = Character.from_dict(
		saved, func(_id: StringName) -> ClassData: return hero.class_data
	)
	assert_eq(back.belt.tool(&"rod").id, &"old_rod")
	assert_eq(back.skill_level(&"fishing"), 1)


func test_waters_ask_for_a_level_the_night_and_the_right_rod() -> void:
	assert_eq(_water(&"fish_dace").check(hero), GatherData.Result.OK)
	assert_eq(_water(&"fish_herring").check(hero), GatherData.Result.LOW_SKILL)
	_learn(7)
	assert_eq(_water(&"fish_moon_eel").check(hero, false), GatherData.Result.CLOSED)
	assert_eq(_water(&"fish_moon_eel").check(hero, true), GatherData.Result.OK)
	assert_eq(_water(&"fish_cinderfin").check(hero), GatherData.Result.WEAK_TOOL)
	_wield(&"obsidian_rod")
	assert_eq(_water(&"fish_cinderfin").check(hero), GatherData.Result.OK)


func test_a_better_rod_brings_bites_sooner() -> void:
	var water: FishingData = _water(&"fish_dace")
	for i: int in 50:
		var time: float = water.bite_time(hero, rng)
		assert_between(time, FishingData.FIRST_BITE, FishingData.LAST_BITE)
	_wield(&"obsidian_rod")
	for i: int in 50:
		assert_lte(water.bite_time(hero, rng), FishingData.LAST_BITE / 1.5)


func test_a_catch_is_a_fish_and_xp() -> void:
	var water: FishingData = _water(&"fish_dace").duplicate()
	water.find_chance = 0.0
	var haul: FishingData.Haul = water.land(hero, rng, _on(water))
	assert_eq([haul.item.id, haul.count, haul.find], [&"meadow_dace", 1, false])
	assert_eq(hero.inventory.count_of(water.item.id), 1)
	assert_eq(hero.skill_xp[&"fishing"], water.xp)
	haul = water.land(hero, rng, _on(water, true))
	assert_eq(haul.count, 3, "a big one")
	assert_eq(hero.skill_xp[&"fishing"], water.xp * 3)


func test_other_fish_bite_beside_the_main_one() -> void:
	var water: FishingData = _water(&"fish_dace")
	_learn(1)
	assert_eq(_caught(water, false), [&"meadow_dace", &"silver_sprat"])
	_learn(5)
	assert_eq(_caught(water, false), [&"meadow_dace", &"old_pike", &"silver_sprat"])
	assert_eq(_caught(water, true), [&"dusk_loach", &"meadow_dace", &"old_pike", &"silver_sprat"])


## Everything 400 bites bring, by name.
func _caught(water: FishingData, night: bool) -> Array:
	var seen: Dictionary[StringName, bool] = {}
	for i: int in 400:
		var on: FishingData.Bite = water.bite(hero, rng, night)
		seen[on.item.id] = true
		assert_eq(on.count, 3 if on.big and not on.always else 1)
	var names: Array = seen.keys()
	names.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	return names


func test_the_main_fish_stays_the_common_one() -> void:
	_learn(20)
	for id: StringName in WATERS:
		var water: FishingData = _water(id)
		var main: int = 0
		for i: int in 500:
			main += int(water.bite(hero, rng, water.night_only).item == water.item)
		assert_gt(main, 220, "%s" % id)


func test_other_things_hang_on_the_hook_now_and_then() -> void:
	var water: FishingData = _water(&"fish_dace").duplicate()
	var finds: int = 0
	for i: int in 2000:
		if water.land(hero, rng, _on(water)).find:
			finds += 1
	assert_between(finds, 60, 145)
	water.find_chance = 1.0
	var gold: int = hero.gold
	var haul: FishingData.Haul = null
	for i: int in 20:
		haul = water.land(hero, rng, _on(water))
		assert_true(haul.find or haul.item == water.item, "a full bag leaves the fish")
	assert_gt(hero.gold, gold)


func test_pulling_against_a_bolting_fish_snaps_the_line() -> void:
	var fight: FishFight = FishFight.new(1.9, rng)
	var result: FishFight.Result = FishFight.Result.ON
	var time: float = 0.0
	while result == FishFight.Result.ON and time < 20.0:
		result = fight.step(STEP, true)
		time += STEP
	assert_eq(result, FishFight.Result.SNAPPED)


## Pulls while it is quiet and lets go while it bolts, a little late.
func test_patience_lands_every_fish() -> void:
	var strengths: Dictionary[float, bool] = {}
	for id: StringName in WATERS:
		strengths[_water(id).strength] = true
		for kind: FishKind in _water(id).others:
			strengths[kind.strength] = true
	for strength: float in strengths:
		var landed: int = 0
		var longest: float = 0.0
		for i: int in 40:
			var fight: FishFight = FishFight.new(strength, rng)
			var result: FishFight.Result = FishFight.Result.ON
			var time: float = 0.0
			var bolted: float = 0.0
			while result == FishFight.Result.ON and time < 60.0:
				bolted = bolted + STEP if fight.bolting else 0.0
				var hold: bool = bolted < 0.25 and fight.strain < 0.6
				result = fight.step(STEP, hold)
				time += STEP
			landed += int(result == FishFight.Result.LANDED)
			longest = maxf(longest, time)
		assert_gte(landed, 38, "%s" % strength)
		assert_lt(longest, 25.0, "%s" % strength)


func test_the_forges_make_rods() -> void:
	for station: Array in [
		["haven_forge", 3],
		["amber_forge", 1],
		["skerry_forge", 3],
		["maw_forge", 3],
		["marches_forge", 2],
		["rime_forge", 2],
		["tide_forge", 2],
		["dusk_forge", 2]
	]:
		var book: RecipeBook = load("res://data/crafting/%s.tres" % station[0])
		var rods: Array[RecipeData] = book.recipes.filter(
			func(r: RecipeData) -> bool:
				return r.output is ToolData and (r.output as ToolData).kind == &"rod"
		)
		assert_eq(rods.size(), station[1], station[0])
