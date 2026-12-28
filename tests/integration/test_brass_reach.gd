extends GutTest
## The Brass Reach (docs/OPEN_WORLD.md, "Lands"): a machine city that winds itself, 25 to 37,
## and the first gear of tier 5.

const LandChecks = preload("res://tests/integration/land_checks.gd")
const BRASS: StringName = &"brass_reach"
const TOWN: StringName = &"tinwhistle"

var world: Overworld
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_brass/"
	GameState.new_character(&"warrior")
	GameState.character.land = BRASS
	GameState.spawn_point = &"Default"


func after_each() -> void:
	get_tree().paused = false
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir
	GameState.spawn_point = &"Default"


func _land() -> void:
	world = (load(GameState.start_scene()) as PackedScene).instantiate()
	add_child_autofree(world)
	await wait_physics_frames(2)


func test_the_ship_brings_you_to_tinwhistle() -> void:
	assert_false(Lands.HOMES.has(BRASS), "nobody starts here: it begins at level 25")
	assert_true(Lands.routes(&"midwater").has(BRASS))
	assert_true(Lands.routes(&"duskmere").has(BRASS))
	await _land()
	assert_eq(world.zone.id, TOWN)
	for id: String in ["tinwhistle", "smokeflats", "boilerheart"]:
		assert_true(ResourceLoader.exists("res://assets/audio/music/%s.ogg" % id), id)


func test_everything_can_be_walked_to_from_the_harbor() -> void:
	await _land()
	var places: Array[String] = []
	assert_eq(LandChecks.unreached(world, Vector2i(13, 11), places), [] as Array[String])
	assert_gt(places.size(), 100)
	assert_eq(LandChecks.misplaced_camps(world), [] as Array[String])


func test_tinwhistle_has_what_a_town_needs() -> void:
	await _land()
	assert_eq(world.merchant_shop.id, &"brass_merchant")
	for id: String in ["Merchant", "Smith", "Forge", "Alchemist", "Cauldron", "StashChest"]:
		var npc: Npc = world.get_node(NodePath("World/" + id))
		assert_eq(world.zone_at(npc.global_position).id, TOWN, id)
	var screen: CraftScreen = world.get_node(^"CraftScreen")
	for book: Array in [
		["Forge", &"smithing"], ["Cauldron", &"alchemy"], ["Workbench", &"leatherworking"]
	]:
		var bench: Npc = world.get_node(NodePath("World/" + book[0]))
		bench.interacted.emit(bench)
		assert_true(screen.is_open(), book[0])
		assert_eq(screen.book.skill, book[1])
		screen.close()


func test_each_herb_grows_in_its_region() -> void:
	await _land()
	var homes: Dictionary[StringName, StringName] = {
		&"copperleaf": &"cogwater",
		&"smokebloom": &"smokeflats",
		&"oilthistle": &"idle_works",
		&"kettleroot": &"boilerheart",
	}
	var found: Dictionary[StringName, int] = {}
	for node: Node in get_tree().get_nodes_in_group(&"gather_nodes"):
		var patch: GatherNode = node as GatherNode
		var id: StringName = patch.data.id
		found[id] = found.get(id, 0) + 1
		if homes.has(id):
			assert_eq(world.zone_at(patch.global_position).id, homes[id], patch.name)
	for id: StringName in homes:
		assert_gte(found.get(id, 0), 6, "plenty of %s" % id)
	assert_gte(found.get(&"galvan_vein", 0), 5)
	assert_gte(found.get(&"obdurite_vein", 0), 5)


func test_every_enemy_of_the_land_wakes_and_fights() -> void:
	await _land()
	var seen: Dictionary[StringName, bool] = {}
	for node: Node in get_tree().get_nodes_in_group(&"camps"):
		for scene: PackedScene in (node as Camp).members:
			if seen.has(StringName(scene.resource_path)):
				continue
			seen[StringName(scene.resource_path)] = true
			var enemy: Enemy = scene.instantiate()
			assert_between(enemy.data.level, 25, 37, enemy.name)
			enemy.position = world.player.position + Vector2(40, 0)
			world.get_node(^"World").add_child(enemy)
			world.player.health.heal(9999)
			var acts: Array[StringName] = []
			enemy.acted.connect(func(what: StringName, _seconds: float) -> void: acts.append(what))
			for i: int in 40:
				await wait_physics_frames(6)
				if acts.has(&"strike") or acts.has(&"cast"):
					break
			assert_true(acts.has(&"strike") or acts.has(&"cast"), "%s attacks" % enemy.name)
			enemy.free()
	assert_eq(seen.size(), 13)


func test_the_reach_drops_tier_five_from_the_idle_works_on() -> void:
	var brass: LootTable = load("res://data/loot_tables/gear_brass.tres")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	for i: int in 200:
		var got: EquipmentData = brass.roll(rng)[0].item as EquipmentData
		if got.rarity < ItemData.Rarity.LEGENDARY:
			assert_eq(got.tier, 5, got.id)
	var heaver: EnemyData = load("res://data/enemies/coalheaver.tres")
	var whistler: EnemyData = load("res://data/enemies/whistler.tres")
	assert_eq(GearTiers.for_level(heaver.level), 4)
	assert_eq(GearTiers.for_level(whistler.level), 5)
	var forge: RecipeBook = load("res://data/crafting/brass_forge.tres")
	var fifth: int = 0
	for recipe: RecipeData in forge.recipes:
		var gear: EquipmentData = recipe.output as EquipmentData
		if gear != null and gear.tier == 5:
			fifth += 1
	assert_gte(fifth, 40, "Orsa forges tier 5")
