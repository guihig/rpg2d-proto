extends GutTest
## The Duskmere (docs/OPEN_WORLD.md, "Lands"): where the sun went down for good, 22 to 32.

const LandChecks = preload("res://tests/integration/land_checks.gd")
const DUSK: StringName = &"duskmere"
const TOWN: StringName = &"lampwick"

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


func test_the_ship_brings_you_to_lampwick() -> void:
	assert_false(Lands.HOMES.has(DUSK), "nobody starts here: it begins at level 22")
	assert_true(Lands.routes(&"midwater").has(DUSK))
	assert_true(Lands.routes(&"russet_marches").has(DUSK))
	await _land()
	assert_eq(world.zone.id, TOWN)
	for id: String in ["lampwick", "mothwood", "the_quiet"]:
		assert_true(ResourceLoader.exists("res://assets/audio/music/%s.ogg" % id), id)


func test_everything_can_be_walked_to_from_the_harbor() -> void:
	await _land()
	var places: Array[String] = []
	assert_eq(LandChecks.unreached(world, Vector2i(13, 11), places), [] as Array[String])
	assert_gt(places.size(), 100)
	assert_eq(LandChecks.misplaced_camps(world), [] as Array[String])


func test_lampwick_has_what_a_town_needs() -> void:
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
		&"lampwort": &"lanternless_shore",
		&"moth_orchid": &"mothwood",
		&"sunsplinter": &"shatterfields",
		&"mutecap": &"the_quiet",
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
	assert_gte(found.get(&"tideiron_vein", 0), 5)
	assert_gte(found.get(&"nadir_vein", 0), 5)


func test_every_enemy_of_the_land_wakes_and_fights() -> void:
	await _land()
	var seen: Dictionary[StringName, bool] = {}
	for node: Node in get_tree().get_nodes_in_group(&"camps"):
		for scene: PackedScene in (node as Camp).members:
			if seen.has(StringName(scene.resource_path)):
				continue
			seen[StringName(scene.resource_path)] = true
			var enemy: Enemy = scene.instantiate()
			assert_between(enemy.data.level, 22, 32, enemy.name)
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


func test_the_sun_stays_down_whatever_the_clock_says() -> void:
	await _land()
	GameState.ensure_character().clock.set_hour(12.0)
	await wait_physics_frames(3)
	var day_night: DayNight = world.get_node(^"DayNight")
	assert_lt(day_night.daylight(), 0.25, "noon in Lampwick is still dark")
	assert_true((world.player.get_node(^"Lantern") as Node2D).visible, "the lantern is lit")
	var last: float = 1.0
	for stone: String in ["Lampwick", "Silkhollow", "Hushby"]:
		world.player.global_position = (
			(world.get_node(NodePath("Spawns/Waystone" + stone)) as Node2D).global_position
		)
		await wait_physics_frames(3)
		assert_lte(day_night.daylight(), last, stone)
		last = day_night.daylight()
	assert_almost_eq(day_night.daylight(), 0.0, 0.05, "the Quiet has no day at all")
