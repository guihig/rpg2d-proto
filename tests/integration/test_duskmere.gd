extends GutTest
## The Duskmere (docs/OPEN_WORLD.md, "Lands"): a land without a sun, 22 to 33.

const LandChecks = preload("res://tests/integration/land_checks.gd")
const DUSK: StringName = &"duskmere"
const TOWN: StringName = &"wickwater"

var world: Overworld
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_dusk/"
	GameState.new_character(&"warrior")
	GameState.character.land = DUSK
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


func test_the_ship_brings_you_to_wickwater() -> void:
	assert_false(Lands.HOMES.has(DUSK), "nobody starts here: it begins at level 22")
	assert_true(Lands.routes(&"midwater").has(DUSK))
	await _land()
	assert_eq(world.zone.id, TOWN)
	for id: String in ["wickwater", "mothwood", "shatterfields", "the_quiet"]:
		assert_true(ResourceLoader.exists("res://assets/audio/music/%s.ogg" % id), id)


func test_everything_can_be_walked_to_from_the_harbor() -> void:
	await _land()
	var places: Array[String] = []
	assert_eq(LandChecks.unreached(world, Vector2i(20, 11), places), [] as Array[String])
	assert_gt(places.size(), 100)
	assert_eq(LandChecks.misplaced_camps(world), [] as Array[String])


func test_wickwater_has_what_a_town_needs() -> void:
	await _land()
	assert_eq(world.merchant_shop.id, &"dusk_merchant")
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
		&"wicklily": &"lanternless_shore",
		&"mothmallow": &"mothwood",
		&"noonmint": &"shatterfields",
		&"stillwort": &"the_quiet",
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
	assert_gte(found.get(&"gloamiron_vein", 0), 5)
	assert_gte(found.get(&"daysilver_vein", 0), 5)


func test_every_enemy_of_the_land_wakes_and_fights() -> void:
	await _land()
	var seen: Dictionary[StringName, bool] = {}
	for node: Node in get_tree().get_nodes_in_group(&"camps"):
		for scene: PackedScene in (node as Camp).members:
			if seen.has(StringName(scene.resource_path)):
				continue
			seen[StringName(scene.resource_path)] = true
			var enemy: Enemy = scene.instantiate()
			assert_between(enemy.data.level, 22, 33, enemy.name)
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
	assert_gte(seen.size(), 13)


func test_its_gear_follows_the_level_of_its_regions() -> void:
	var tiers: Dictionary[int, int] = {}
	for look: Array in GearLooksDusk.all():
		var tier: int = (ItemDB.get_item(look[0]) as EquipmentData).tier
		tiers[tier] = tiers.get(tier, 0) + 1
	assert_eq(tiers, {4: 43} as Dictionary[int, int])
	for id: StringName in [&"wickthief", &"blindgull", &"snuffer"]:
		assert_eq(GearTiers.for_level(_level_of(id)), 3, id)
	for id: StringName in [&"motheaten", &"longshadow"]:
		assert_eq(GearTiers.for_level(_level_of(id)), 4, id)


func _level_of(id: StringName) -> int:
	return (load("res://data/enemies/%s.tres" % id) as EnemyData).level


func test_the_day_does_not_come() -> void:
	await _land()
	var sky: DayNight = world.get_node(^"DayNight")
	GameState.character.clock.set_hour(12.0)
	for stone: String in ["Lampend", "Mothering", "Hush"]:
		_go("Spawns/Waystone" + stone)
		await wait_physics_frames(3)
		assert_gt(world.region_dark, 0.8, stone)
		assert_lt(sky.daylight(), 0.25, "%s at noon" % stone)


func _go(path: String) -> void:
	world.player.global_position = (world.get_node(NodePath(path)) as Node2D).global_position


func test_a_cold_lamp_burns_until_the_day_is_over() -> void:
	await _land()
	var lamps: Array[Node] = get_tree().get_nodes_in_group(&"lamp_posts")
	assert_gte(lamps.size(), 20)
	var lamp: LampPost = lamps[0]
	assert_false(lamp.is_lit())
	lamp.kindle()
	assert_true(lamp.is_lit())
	assert_false((lamps[1] as LampPost).is_lit(), "each on its own")
	world.player.global_position = lamp.global_position + Vector2(0, 20)
	world.player.health.current = 1
	await wait_physics_frames(80)
	assert_gt(world.player.health.current, 1, "its light mends")
	GameState.character.clock.advance(WorldClock.DAY_LENGTH)
	assert_false(lamp.is_lit(), "a new round tomorrow")


func test_the_round_counts_each_lamp() -> void:
	await _land()
	var round: QuestData = QuestDB.get_quest(&"verity_2_round")
	var log: QuestLog = GameState.character.quests
	assert_true(log.accept(round))
	var lamps: Array[Node] = get_tree().get_nodes_in_group(&"lamp_posts")
	(lamps[0] as LampPost).kindle()
	(lamps[0] as LampPost).kindle()
	(lamps[1] as LampPost).kindle()
	assert_eq(log.progress(round, 0, GameState.character.inventory), 2)
