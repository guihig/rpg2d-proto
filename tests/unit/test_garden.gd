extends GutTest
## Farming: what grows how fast (GardenBed), digging, planting and harvesting (Garden), and
## the seeds (tools/content/farm_content.gd).

const LAND: StringName = &"hearthlands"
const HOUR: float = GardenBed.HOUR

var hero: Character
var garden: Garden
var rng: RandomNumberGenerator


func before_each() -> void:
	GameState.new_character(&"warrior")
	hero = GameState.character
	garden = hero.home.garden
	hero.home.plots.append(LAND)
	rng = RandomNumberGenerator.new()
	rng.seed = 7


func after_each() -> void:
	GameState.character = null


func _seed(id: StringName) -> SeedData:
	return ItemDB.get_item(id) as SeedData


## A dug bed, paid for.
func _dig(land: StringName = LAND) -> GardenBed:
	hero.add_gold(1000)
	hero.inventory.add(ItemDB.get_item(&"timber"), 20)
	hero.inventory.add(ItemDB.get_item(&"stone"), 20)
	assert_true(garden.dig(hero, land))
	return garden.beds(land)[-1]


func _all_seeds() -> Array[SeedData]:
	var out: Array[SeedData] = []
	for item: ItemData in ItemDB.all_items():
		if item is SeedData:
			out.append(item)
	return out


func test_beds_cost_more_each_and_end_at_six() -> void:
	assert_eq(garden.check_dig(hero, &"skerrows"), Garden.Result.NO_PLOT)
	assert_eq(garden.check_dig(hero, LAND), Garden.Result.MISSING)
	var last: int = 0
	for i: int in Garden.MAX_BEDS:
		assert_gt(garden.next_gold(LAND), last)
		last = garden.next_gold(LAND)
		var had: int = hero.gold + 1000
		_dig()
		assert_eq(hero.gold, had - last)
	assert_eq(garden.check_dig(hero, LAND), Garden.Result.FULL)
	assert_true(&"own_bed" in hero.home.places())


func test_it_grows_on_the_clock_and_twice_as_fast_when_wet() -> void:
	var bed: GardenBed = GardenBed.new()
	var potato: SeedData = _seed(&"seed_potato")
	bed.plant(potato, false, 100.0)
	assert_eq(bed.stage(100.0), GardenBed.Stage.SPROUT)
	assert_almost_eq(bed.hours_left(100.0), potato.hours, 0.01)
	assert_eq(bed.stage(100.0 + 6.0 * HOUR), GardenBed.Stage.YOUNG)
	assert_eq(bed.stage(100.0 + 11.9 * HOUR), GardenBed.Stage.YOUNG)
	assert_eq(bed.stage(100.0 + 12.1 * HOUR), GardenBed.Stage.RIPE)
	bed.water(100.0)
	assert_almost_eq(bed.hours_left(100.0), potato.hours / 2.0, 0.01)
	assert_eq(bed.stage(100.0 + 6.1 * HOUR), GardenBed.Stage.RIPE)


func test_the_soil_dries_after_half_a_day() -> void:
	var bed: GardenBed = GardenBed.new()
	bed.plant(_seed(&"seed_pumpkin"), false, 0.0)
	bed.water(0.0)
	assert_true(bed.is_wet(11.9 * HOUR))
	assert_false(bed.is_wet(12.1 * HOUR))
	# 24 hours' growth in the wet half day, the other 6 in dry soil.
	assert_almost_eq(bed.hours_left(0.0), 18.0, 0.01)
	assert_almost_eq(bed.hours_left(15.0 * HOUR), 3.0, 0.01)
	bed.water(15.0 * HOUR)
	assert_almost_eq(bed.hours_left(15.0 * HOUR), 1.5, 0.01)
	assert_eq(bed.stage(16.6 * HOUR), GardenBed.Stage.RIPE)


func test_planting_takes_the_seeds_and_a_harvest_pays() -> void:
	var bed: GardenBed = _dig()
	var potato: SeedData = _seed(&"seed_potato")
	assert_eq(garden.check_plant(hero, LAND, bed, potato), Garden.Result.MISSING)
	hero.inventory.add(potato, 2)
	hero.inventory.add(ItemDB.get_item(&"compost"), 1)
	assert_true(garden.plant(hero, LAND, bed, potato, true))
	assert_eq(hero.inventory.count_of(&"seed_potato"), 1)
	assert_eq(hero.inventory.count_of(&"compost"), 0)
	assert_eq(garden.check_plant(hero, LAND, bed, potato), Garden.Result.TAKEN)
	assert_null(garden.harvest(hero, LAND, bed, rng), "not ripe")
	hero.clock.advance(12.0 * HOUR)
	var got: Garden.Harvest = garden.harvest(hero, LAND, bed, rng)
	var least: int = potato.min_yield + 1 + GardenBed.COMPOST_YIELD
	assert_gte(got.count, least, "the land likes it, and there was compost")
	assert_eq(hero.inventory.count_of(&"potato"), got.count)
	assert_eq(hero.skill_xp[Garden.SKILL], got.xp)
	assert_null(bed.seeds, "the bed is free again")
	assert_false(bed.composted)


func test_a_prize_harvest_is_twice_as_much() -> void:
	var bed: GardenBed = _dig()
	var potato: SeedData = _seed(&"seed_potato")
	var prizes: int = 0
	for i: int in 400:
		bed.plant(potato, false, hero.clock.time)
		hero.clock.advance(potato.hours * HOUR + 1.0)
		var got: Garden.Harvest = garden.harvest(hero, LAND, bed, rng)
		var times: int = 2 if got.prize else 1
		assert_between(got.count, 4 * times, 6 * times)
		assert_eq(got.xp, potato.xp * times)
		prizes += int(got.prize)
	assert_between(prizes, 8, 45)


func test_harder_seeds_need_farming() -> void:
	var bed: GardenBed = _dig()
	var melon: SeedData = _seed(&"seed_melon")
	hero.inventory.add(melon, 1)
	assert_eq(garden.check_plant(hero, LAND, bed, melon), Garden.Result.LOW_SKILL)
	hero.add_skill_xp(Garden.SKILL, XpCurve.skill_xp_for_level(melon.level))
	assert_eq(garden.check_plant(hero, LAND, bed, melon), Garden.Result.OK)


func test_herbs_grow_at_home_and_in_midwater() -> void:
	var bed: GardenBed = _dig()
	hero.add_skill_xp(Garden.SKILL, 5000)
	for seeds: SeedData in _all_seeds():
		hero.inventory.add(seeds, 1)
		assert_true(seeds.grows_in(Garden.ANY_SOIL))
		assert_false(seeds.lands.is_empty(), "%s" % seeds.id)
		var expected: bool = not seeds.only_there or LAND in seeds.lands
		var result: Garden.Result = garden.check_plant(hero, LAND, bed, seeds)
		assert_eq(result == Garden.Result.OK, expected, "%s" % seeds.id)
		assert_eq(result == Garden.Result.WRONG_LAND, not expected, "%s" % seeds.id)


func test_every_seed_can_be_found_and_drawn() -> void:
	var found: Dictionary[StringName, bool] = {}
	for file: String in DirAccess.get_files_at("res://data/shops/"):
		for item: ItemData in (load("res://data/shops/" + file) as ShopData).stock:
			found[item.id] = true
	for file: String in DirAccess.get_files_at("res://data/gathering/"):
		var node: GatherData = load("res://data/gathering/" + file)
		if node.gem is SeedData:
			found[node.gem.id] = true
			assert_eq((node.gem as SeedData).crop, node.item)
		if node.skill == &"gathering":
			assert_true(node.gem is SeedData, "%s has seeds" % node.id)
	assert_true(found.has(Garden.COMPOST))
	assert_gt(_all_seeds().size(), 20)
	for seeds: SeedData in _all_seeds():
		assert_true(found.has(seeds.id), "%s" % seeds.id)
		assert_gt(seeds.young.size.x, 0.0)
		assert_gt(seeds.ripe.size.x, 0.0)
		assert_true(seeds.is_material(), "it goes in the pouch")
		var worth: float = seeds.crop.value * (seeds.min_yield + seeds.max_yield) / 2.0
		assert_gt(worth, seeds.value * 1.0, "%s is worth growing" % seeds.id)


func test_the_garden_is_saved() -> void:
	var bed: GardenBed = _dig()
	_dig()
	hero.inventory.add(_seed(&"seed_potato"), 1)
	garden.plant(hero, LAND, bed, _seed(&"seed_potato"))
	bed.water(hero.clock.time)
	hero.clock.advance(3.0 * HOUR)
	var back: Character = Character.from_dict(
		JSON.parse_string(JSON.stringify(hero.to_dict())), GameState.get_class_data
	)
	var beds: Array[GardenBed] = back.home.garden.beds(LAND)
	assert_eq(beds.size(), 2)
	assert_eq(beds[0].seeds.id, &"seed_potato")
	assert_almost_eq(beds[0].hours_left(back.clock.time), 3.0, 0.05)
	assert_null(beds[1].seeds)
