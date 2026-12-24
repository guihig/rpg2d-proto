extends GutTest
## The second land (docs/OPEN_WORLD.md, "Lands"): the ships there and back, saves,
## its regions, people, herbs and enemies.

const LandChecks = preload("res://tests/integration/land_checks.gd")
const AMBER: StringName = &"amberlands"

var world: Overworld
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_amber/"
	GameState.new_character(&"warrior")
	GameState.spawn_point = &"Default"


func after_each() -> void:
	get_tree().paused = false
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir
	GameState.spawn_point = &"Default"


func _sail_to(land: StringName) -> void:
	world = (load(Lands.scene(land)) as PackedScene).instantiate()
	add_child_autofree(world)
	await wait_physics_frames(2)


func test_a_ship_sails_between_the_lands_and_back() -> void:
	for from: StringName in Lands.ALL:
		await _sail_to(from)
		var ships: int = 0
		for node: Node in world.get_node(^"World").get_children():
			var ship: TravelGate = node as TravelGate
			if ship == null or ship.prompt != "Sail":
				continue
			ships += 1
			var there: Node = (load(ship.target_scene) as PackedScene).instantiate()
			assert_true(there is Overworld and (there as Overworld).land != from)
			assert_not_null(there.get_node_or_null(NodePath("Spawns/" + ship.target_spawn)))
			there.free()
		assert_gt(ships, 0, "%s has a harbor" % from)


func test_dungeon_doors_lead_in_and_back_out() -> void:
	for from: StringName in Lands.ALL:
		await _sail_to(from)
		var doors: int = 0
		for node: Node in world.get_node(^"World").get_children():
			var door: TravelGate = node as TravelGate
			if door == null or not door.target_scene.begins_with("res://src/world/dungeons/"):
				continue
			doors += 1
			var inside: OpenDungeon = (load(door.target_scene) as PackedScene).instantiate()
			assert_not_null(inside.get_node_or_null(NodePath("Spawns/" + door.target_spawn)))
			var back: Node = world.get_node_or_null(NodePath("Spawns/" + inside.exit_spawn))
			assert_not_null(back, "%s: a place to come out" % door.title)
			for way: Node in inside.get_node(^"World").get_children():
				var out: TravelGate = way as TravelGate
				if out != null and out.target_spawn == inside.exit_spawn:
					assert_eq(out.target_scene, Lands.scene(from), door.title)
			if back != null:
				var gap: float = (back as Marker2D).global_position.distance_to(
					door.global_position
				)
				assert_lt(gap, 64.0, "%s comes out at its door" % door.title)
			inside.free()
		assert_gt(doors, 1, "%s has dungeons" % from)


func test_a_save_remembers_its_land() -> void:
	await _sail_to(AMBER)
	var hero: Character = GameState.character
	assert_eq(hero.land, AMBER)
	var copy: Character = Character.from_dict(hero.to_dict(), GameState.get_class_data)
	assert_eq(copy.land, AMBER)
	assert_eq(GameState.start_scene(), Lands.scene(AMBER))
	var old: Dictionary = hero.to_dict()
	old.erase("land")
	assert_eq(Character.from_dict(old, GameState.get_class_data).land, Lands.HOME)


func test_a_position_from_the_other_land_is_not_used() -> void:
	GameState.character.world_position = Vector2(2000, 200)
	GameState.character.has_world_position = true
	GameState.spawn_point = Overworld.SAVED_SPAWN
	await _sail_to(AMBER)
	assert_ne(world.player.global_position, Vector2(2000, 200))


func test_everything_can_be_walked_to_from_the_harbor() -> void:
	await _sail_to(AMBER)
	var places: Array[String] = []
	assert_eq(LandChecks.unreached(world, Vector2i(17, 13), places), [] as Array[String])
	assert_gt(places.size(), 100)
	assert_eq(LandChecks.misplaced_camps(world), [] as Array[String])


func test_the_port_has_what_a_town_needs() -> void:
	await _sail_to(AMBER)
	assert_eq(world.zone.id, &"port_amber")
	for id: String in ["Merchant", "Smith", "Forge", "Alchemist", "Cauldron", "StashChest"]:
		var npc: Npc = world.get_node(NodePath("World/" + id))
		assert_eq(world.zone_at(npc.global_position).id, &"port_amber", id)
	var screen: CraftScreen = world.get_node(^"CraftScreen")
	for book: Array in [["Forge", &"smithing"], ["Cauldron", &"alchemy"]]:
		var bench: Npc = world.get_node(NodePath("World/" + book[0]))
		bench.interacted.emit(bench)
		assert_true(screen.is_open(), book[0])
		assert_eq(screen.book.skill, book[1])
		screen.close()


func test_each_herb_grows_in_its_region() -> void:
	await _sail_to(AMBER)
	var homes: Dictionary[StringName, StringName] = {
		&"brinebell": &"saltwind_coast",
		&"palmheart": &"palmshade",
		&"sunspine": &"gildsand",
		&"rustroot": &"redstep_mesa",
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
	assert_gte(found.get(&"amber_vein", 0), 6)


func test_every_enemy_of_the_land_wakes_and_fights() -> void:
	await _sail_to(AMBER)
	var seen: Dictionary[StringName, bool] = {}
	for node: Node in get_tree().get_nodes_in_group(&"camps"):
		for scene: PackedScene in (node as Camp).members:
			if seen.has(StringName(scene.resource_path)):
				continue
			seen[StringName(scene.resource_path)] = true
			var enemy: Enemy = scene.instantiate()
			assert_between(enemy.data.level, 9, 15, enemy.name)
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
	assert_eq(seen.size(), 9)


func test_the_map_shows_this_land() -> void:
	await _sail_to(AMBER)
	var screen: WorldMapScreen = world.get_node(^"WorldMapScreen")
	assert_eq(screen.land, AMBER)
	assert_eq(screen.discovered().size(), 1, "only the port at first")
	assert_ne(Lands.picture(AMBER), Lands.picture(Lands.HOME))
