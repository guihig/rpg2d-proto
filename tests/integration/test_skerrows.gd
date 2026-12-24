extends GutTest
## The Skerrows (docs/OPEN_WORLD.md, "Lands"): the second land a new hero can start in.

const LandChecks = preload("res://tests/integration/land_checks.gd")
const SKERRY: StringName = &"skerrows"
const TOWN: StringName = &"driftholm_town"

var world: Overworld
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_skerrows/"
	GameState.new_character(&"warrior")
	GameState.character.land = SKERRY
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


func test_a_new_hero_can_start_here() -> void:
	for id: StringName in Lands.HOMES:
		assert_eq(Lands.ALL[id]["levels"].x, 1, "%s starts at level 1" % id)
	assert_eq(GameState.start_scene(), Lands.scene(SKERRY))
	await _land()
	assert_eq(world.zone.id, TOWN)
	var start: Marker2D = world.get_node(^"Spawns/Default")
	assert_lt(world.player.global_position.distance_to(start.global_position), 2.0)
	# Somebody close by has work for a level 1 hero.
	var offers: int = 0
	for file: String in DirAccess.get_files_at("res://data/quests"):
		var quest: QuestData = load("res://data/quests/" + file.trim_suffix(".remap"))
		if quest.giver == (world.get_node(^"World/Reeve") as Npc).display_name:
			var hero: Character = GameState.character
			if hero.quests.state_of(quest, hero.inventory) == QuestLog.Status.AVAILABLE:
				offers += 1
	assert_gt(offers, 0)


func test_everything_can_be_walked_to_from_the_harbor() -> void:
	await _land()
	var places: Array[String] = []
	assert_eq(LandChecks.unreached(world, Vector2i(16, 11), places), [] as Array[String])
	assert_gt(places.size(), 100)
	assert_eq(LandChecks.misplaced_camps(world), [] as Array[String])


func test_driftholm_has_what_a_town_needs() -> void:
	await _land()
	assert_eq(world.merchant_shop.id, &"skerry_merchant")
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
		&"seathrift": &"driftholm",
		&"moorcotton": &"kelpmoor",
		&"bellheather": &"bellcliff",
		&"stormkelp": &"stormshoal",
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
	assert_gte(found.get(&"iron_vein", 0), 6)


func test_every_enemy_of_the_land_wakes_and_fights() -> void:
	await _land()
	var seen: Dictionary[StringName, bool] = {}
	for node: Node in get_tree().get_nodes_in_group(&"camps"):
		for scene: PackedScene in (node as Camp).members:
			if seen.has(StringName(scene.resource_path)):
				continue
			seen[StringName(scene.resource_path)] = true
			var enemy: Enemy = scene.instantiate()
			assert_between(enemy.data.level, 1, 12, enemy.name)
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
	assert_gte(seen.size(), 10)
