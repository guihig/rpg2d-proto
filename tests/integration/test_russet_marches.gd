extends GutTest
## The Russet Marches (docs/OPEN_WORLD.md, "Lands"): autumn and an old war, 13 to 25.

const LandChecks = preload("res://tests/integration/land_checks.gd")
const MARCHES: StringName = &"russet_marches"
const TOWN: StringName = &"windfall"

var world: Overworld
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_marches/"
	GameState.new_character(&"warrior")
	GameState.character.land = MARCHES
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


func test_the_ship_brings_you_to_windfall() -> void:
	assert_false(Lands.HOMES.has(MARCHES), "nobody starts here: it begins at level 13")
	assert_true(Lands.routes(&"midwater").has(MARCHES))
	await _land()
	assert_eq(world.zone.id, TOWN)
	for id: String in ["windfall", "bannerfield", "crowgate"]:
		assert_true(ResourceLoader.exists("res://assets/audio/music/%s.ogg" % id), id)


func test_everything_can_be_walked_to_from_the_harbor() -> void:
	await _land()
	var places: Array[String] = []
	assert_eq(LandChecks.unreached(world, Vector2i(14, 11), places), [] as Array[String])
	assert_gt(places.size(), 100)
	assert_eq(LandChecks.misplaced_camps(world), [] as Array[String])


func test_windfall_has_what_a_town_needs() -> void:
	await _land()
	assert_eq(world.merchant_shop.id, &"marches_merchant")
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
		&"goldenrod": &"applemere",
		&"sentry_poppy": &"bannerfield",
		&"crowfoot": &"crowgate",
		&"crownleaf": &"broken_crown",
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
	assert_gte(found.get(&"wolfram_vein", 0), 5)
	assert_gte(found.get(&"kingsilver_vein", 0), 5)


func test_every_enemy_of_the_land_wakes_and_fights() -> void:
	await _land()
	var seen: Dictionary[StringName, bool] = {}
	for node: Node in get_tree().get_nodes_in_group(&"camps"):
		for scene: PackedScene in (node as Camp).members:
			if seen.has(StringName(scene.resource_path)):
				continue
			seen[StringName(scene.resource_path)] = true
			var enemy: Enemy = scene.instantiate()
			assert_between(enemy.data.level, 13, 24, enemy.name)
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
	assert_gte(seen.size(), 12)


func test_its_gear_is_the_first_of_the_third_tier() -> void:
	var looks: Array = GearLooksMarches.all()
	assert_eq(looks.size(), 43)
	for look: Array in looks:
		assert_eq((ItemDB.get_item(look[0]) as EquipmentData).tier, 3, look[0])
	assert_eq((ItemDB.get_item(&"kingless_blade") as EquipmentData).tier, 3)
	assert_eq(GearTiers.for_level(16), 3)


func test_the_third_tier_is_worked_with_its_own_metals_and_hides() -> void:
	var blade: ItemStack = ItemStack.new(ItemDB.get_item(&"kingless_blade"), 1)
	assert_eq((GearWork.upgrade_cost(blade)["item"] as ItemData).id, &"kingsilver_bar")
	assert_eq((GearWork.reroll_cost(blade)["item"] as ItemData).id, &"jacinth")
	var hood: EquipmentData = ItemDB.get_item(&"harthide_hood") as EquipmentData
	assert_gt(GearPatch.defense(hood), 4.0)
	var hero: Character = GameState.character
	hero.inventory.add(ItemDB.get_item(&"bramblehog_hide"), 2)
	assert_eq(GearPatch.hides(hero, hood), 2)
	assert_eq(PatchBench.LANDS.size(), GearPatch.TIERS.size())
