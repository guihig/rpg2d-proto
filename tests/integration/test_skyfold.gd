extends GutTest
## The Skyfold (docs/OPEN_WORLD.md, "Lands"): islands held up in the sky, 32 to 50, and the
## first gear of tier 6.

const LandChecks = preload("res://tests/integration/land_checks.gd")
const SKY: StringName = &"skyfold"
const TOWN: StringName = &"kitewharf"

var world: Overworld
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_sky/"
	GameState.new_character(&"warrior")
	GameState.character.land = SKY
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


func test_the_ship_brings_you_to_kitewharf() -> void:
	assert_false(Lands.HOMES.has(SKY), "nobody starts here: it begins at level 32")
	assert_true(Lands.routes(&"midwater").has(SKY))
	assert_true(Lands.routes(&"giantsfall").has(SKY))
	await _land()
	assert_eq(world.zone.id, TOWN)
	for id: String in ["kitewharf", "cloud_gardens", "open_blue"]:
		assert_true(ResourceLoader.exists("res://assets/audio/music/%s.ogg" % id), id)


func test_everything_can_be_walked_to_from_the_harbor() -> void:
	await _land()
	var places: Array[String] = []
	assert_eq(LandChecks.unreached(world, Vector2i(13, 11), places), [] as Array[String])
	assert_gt(places.size(), 100)
	assert_eq(LandChecks.misplaced_camps(world), [] as Array[String])


func test_kitewharf_has_what_a_town_needs() -> void:
	await _land()
	assert_eq(world.merchant_shop.id, &"sky_merchant")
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
		&"windthistle": &"kite_isles",
		&"cloudbloom": &"cloud_gardens",
		&"stormcap": &"tempest_stair",
		&"gildpetal": &"zenith",
		&"skybell": &"open_blue",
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
	assert_gte(found.get(&"zephyrite_vein", 0), 8)
	assert_gte(found.get(&"skyiron_vein", 0), 5)


func test_every_enemy_of_the_land_wakes_and_fights() -> void:
	await _land()
	# Level 45 and up would kill a new hero before the last ones got their turn.
	world.player.health.invulnerable = true
	var seen: Dictionary[StringName, bool] = {}
	for node: Node in get_tree().get_nodes_in_group(&"camps"):
		for scene: PackedScene in (node as Camp).members:
			if seen.has(StringName(scene.resource_path)):
				continue
			seen[StringName(scene.resource_path)] = true
			var enemy: Enemy = scene.instantiate()
			assert_between(enemy.data.level, 32, 50, enemy.name)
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
	assert_eq(seen.size(), 16)


func test_the_skyfold_drops_tier_six_from_zenith_on() -> void:
	var table: LootTable = load("res://data/loot_tables/gear_sky.tres")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 6
	for i: int in 200:
		var got: EquipmentData = table.roll(rng)[0].item as EquipmentData
		if got.rarity < ItemData.Rarity.LEGENDARY:
			assert_eq(got.tier, 6, got.id)
	var reaver: EnemyData = load("res://data/enemies/kite_reaver.tres")
	var keeper: EnemyData = load("res://data/enemies/rodkeeper.tres")
	var mite: EnemyData = load("res://data/enemies/sunmite.tres")
	assert_eq(GearTiers.for_level(reaver.level), 4)
	assert_eq(GearTiers.for_level(keeper.level), 5)
	assert_eq(GearTiers.for_level(mite.level), 6)
	var forge: RecipeBook = load("res://data/crafting/sky_forge.tres")
	var sixth: int = 0
	for recipe: RecipeData in forge.recipes:
		var gear: EquipmentData = recipe.output as EquipmentData
		if gear != null and gear.tier == 6:
			sixth += 1
	assert_gte(sixth, 45, "Hal forges tier 6")


func test_the_sky_is_open_air_and_not_sea() -> void:
	await _land()
	var water: TileMapLayer = world.get_node(^"World/Map/Water") as TileMapLayer
	assert_not_null(water)
	var used: Array[Vector2i] = water.get_used_cells()
	assert_gt(used.size(), 1000)
	var sky_tiles: int = 0
	for cell: Vector2i in used.slice(0, 200):
		if water.get_cell_atlas_coords(cell).y == 277:
			sky_tiles += 1
	assert_gt(sky_tiles, 150, "the sky row, not the sea's")
