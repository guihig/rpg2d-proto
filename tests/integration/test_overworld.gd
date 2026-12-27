extends GutTest
## The open world (docs/OPEN_WORLD.md): zones, camps, waystones, instances,
## saved position.

const WORLD: PackedScene = preload("res://src/world/overworld/overworld.tscn")
const BURROWS: PackedScene = preload("res://src/world/dungeons/burrows.tscn")

var world: Overworld
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_world/"
	GameState.new_character(&"warrior")
	GameState.spawn_point = &"Default"


func after_each() -> void:
	get_tree().paused = false
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir
	GameState.spawn_point = &"Default"


func _load_world() -> void:
	world = WORLD.instantiate()
	add_child_autofree(world)
	await wait_physics_frames(2)


func _cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell * 16) + Vector2(8, 8)


func test_zones_and_banner() -> void:
	await _load_world()
	assert_eq(world.zone.id, &"haven", "the start is in town")
	world.player.global_position = Vector2(240, 520)
	await wait_physics_frames(2)
	assert_eq(world.zone.id, &"hearthmeadow")
	assert_string_contains(world.zone.banner_text(), "Lv 1–3")


func test_whisperwood_is_north_and_dimmer() -> void:
	await _load_world()
	world.player.global_position = _cell_center(Vector2i(14, -44))
	await wait_physics_frames(2)
	assert_eq(world.zone.id, &"whisperwood")
	assert_string_contains(world.zone.banner_text(), "Lv 3–5")
	assert_lt(world.zone.tint.v, 0.9, "the wood is darker than the meadow")
	await wait_physics_frames(60)
	var tint: CanvasModulate = world.get_node(^"ZoneTint")
	assert_lt(tint.color.v, 0.95, "the light blends toward the wood's")


func test_mirefen_is_east_and_foggy() -> void:
	await _load_world()
	var fog: ZoneFog = world.get_node(^"ZoneFog")
	assert_eq(fog.amount, 0.0, "no fog in town")
	world.player.global_position = _cell_center(Vector2i(80, 21))
	await wait_physics_frames(2)
	assert_eq(world.zone.id, &"mirefen")
	assert_string_contains(world.zone.banner_text(), "Lv 5–7")
	await wait_physics_frames(30)
	assert_gt(fog.amount, 0.0, "the fog rolls in")
	assert_lte(fog.amount, world.region_fog + 0.001)


func test_ashen_ridge_is_north_of_the_marsh() -> void:
	await _load_world()
	world.player.global_position = _cell_center(Vector2i(110, -42))
	await wait_physics_frames(2)
	assert_eq(world.zone.id, &"ashen_ridge")
	assert_string_contains(world.zone.banner_text(), "Lv 7–9")
	var gate: TravelGate = world.get_node(^"World/HeartEntrance")
	assert_true(world.zone_at(gate.global_position).id == &"ashen_ridge")
	assert_false(gate.behind, "outdoor gates y-sort, not under the ground")


func test_bog_lurker_hides_until_you_come_close() -> void:
	await _load_world()
	var camp: Camp = world.get_node(^"World/Camp20")
	assert_eq(camp.members[0].resource_path.get_file(), "bog_lurker.tscn")
	world.player.global_position = camp.global_position + Vector2(0, 200)
	await wait_physics_frames(20)
	assert_eq(camp.alive().size(), camp.members.size(), "the camp woke")
	var lurker: Enemy = camp.alive()[0]
	assert_eq(lurker.state_machine.get_current_name(), &"Idle")
	assert_false(lurker.hurtbox.monitorable, "can't be hit while sunk")
	world.player.global_position = lurker.global_position + Vector2(30, 0)
	await wait_physics_frames(40)
	assert_true(lurker.hurtbox.monitorable, "surfaced")
	assert_ne(lurker.state_machine.get_current_name(), &"Idle")


func test_world_map_travels_between_found_waystones() -> void:
	await _load_world()
	var screen: WorldMapScreen = world.get_node(^"WorldMapScreen")
	GameState.character.set_flag(Waystone.flag_for(&"mirestead"))
	var stones: Array[Waystone] = screen.discovered()
	assert_eq(stones.size(), 2, "Haven's and Mirestead")
	world.player.global_position = Vector2(400, 300)
	assert_eq(screen.travel_target(1), &"", "only from a waystone")
	var haven: Waystone = world.get_node(^"World/WaystoneHaven")
	world.player.global_position = haven.global_position + Vector2(0, 12)
	assert_eq(screen.standing_at(), haven)
	var mirestead: int = stones.find(world.get_node(^"World/WaystoneMirestead"))
	assert_eq(screen.travel_target(mirestead), &"WaystoneMirestead")
	assert_eq(screen.travel_target(stones.find(haven)), &"", "not to where you stand")
	assert_true(screen.open())
	assert_true(get_tree().paused)
	screen.close()


func test_world_map_zooms_out_to_every_land() -> void:
	await _load_world()
	var screen: WorldMapScreen = world.get_node(^"WorldMapScreen")
	assert_true(screen.open())
	assert_false(screen.is_world(), "opens on this land")
	var zoom: InputEventAction = InputEventAction.new()
	zoom.action = &"map_zoom"
	zoom.pressed = true
	screen._unhandled_input(zoom)
	assert_true(screen.is_world(), "map_zoom zooms out")
	var wheel: InputEventMouseButton = InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	screen._unhandled_input(wheel)
	assert_false(screen.is_world(), "the wheel zooms back in")
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	screen._unhandled_input(wheel)
	assert_true(screen.is_world())
	var chart: ChartArt = ChartArt.new()
	var map: Rect2 = WorldMapScreen.MAP_RECT
	for id: StringName in Lands.ALL:
		var box: Rect2 = Rect2(
			ChartArt.at(map, id) - chart.picture_size(id) / 2.0, chart.picture_size(id)
		)
		assert_true(map.encloses(box), "%s fits on the chart" % id)
	screen.close()
	screen.open()
	assert_false(screen.is_world(), "opens zoomed in again")
	screen.close()


func test_landmark_is_discovered_and_counts_for_quests() -> void:
	await _load_world()
	var quest: QuestData = QuestDB.get_quest(&"elder_north")
	GameState.character.quests.accept(quest)
	var place: Landmark = world.get_node(^"World/Thornwatch")
	world.player.global_position = place.global_position + Vector2(0, 200)
	await wait_physics_frames(3)
	assert_false(GameState.character.has_flag(Landmark.flag_for(&"thornwatch")))
	world.player.global_position = place.global_position + Vector2(10, 10)
	await wait_physics_frames(3)
	assert_true(GameState.character.has_flag(Landmark.flag_for(&"thornwatch")))
	assert_eq(GameState.character.quest_state(quest), QuestLog.Status.READY)


func test_camp_wakes_near_sleeps_far_and_respawns() -> void:
	await _load_world()
	var camp: Camp = world.get_node(^"World/Camp6")
	assert_gt(world.player.global_position.distance_to(camp.global_position), camp.wake_distance)
	assert_eq(camp.phase, Camp.Phase.ASLEEP, "far camps have no enemies")
	assert_eq(camp.alive().size(), 0)
	world.player.global_position = camp.global_position + Vector2(0, 200)
	await wait_physics_frames(20)
	assert_eq(camp.phase, Camp.Phase.AWAKE)
	assert_eq(camp.alive().size(), camp.members.size())
	assert_eq(camp.alive()[0].level, camp.level)
	world.player.global_position = camp.global_position + Vector2(-camp.sleep_distance - 40, 0)
	await wait_physics_frames(20)
	assert_eq(camp.phase, Camp.Phase.ASLEEP, "left alone, the camp sleeps again")
	camp.spawn()
	for enemy: Enemy in camp.alive():
		enemy.health.take_damage(9999)
	await wait_physics_frames(20)
	assert_eq(camp.phase, Camp.Phase.RESPAWNING)
	camp._timer = 0.0
	await wait_physics_frames(20)
	assert_eq(camp.phase, Camp.Phase.ASLEEP, "back after the timer")


func test_waystone_is_found_by_walking_up_and_used_on_death() -> void:
	await _load_world()
	var stone: Waystone = world.get_node(^"World/WaystoneBurrows")
	assert_false(stone.is_discovered())
	var far_corner: Vector2 = stone.global_position + Vector2(40, 40)
	assert_eq(world.respawn_point(far_corner), &"WaystoneHaven", "only Haven's is known")
	world.player.global_position = stone.global_position + Vector2(0, 10)
	await wait_process_frames(3)  # waystones look for the player in _process
	assert_true(stone.is_discovered())
	assert_true(GameState.character.has_flag(Waystone.flag_for(&"burrows")))
	assert_eq(world.respawn_point(far_corner), &"WaystoneBurrows")
	assert_not_null(world.get_node(^"Spawns/WaystoneBurrows"))


func test_dying_in_an_instance_wakes_you_inside_it() -> void:
	var dungeon: Dungeon = BURROWS.instantiate()
	add_child_autofree(dungeon)
	await wait_physics_frames(2)
	assert_eq(dungeon.respawn_scene(), BURROWS.resource_path)
	assert_eq(dungeon.respawn_point(Vector2.ZERO), &"WaystoneBurrowsMouth")


func test_every_entrance_and_exit_links_up() -> void:
	await _load_world()
	for gate_name: String in ["BurrowsEntrance", "HollowEntrance", "HeartEntrance"]:
		var gate: TravelGate = world.get_node(NodePath("World/" + gate_name))
		var inside: Level = (load(gate.target_scene) as PackedScene).instantiate()
		assert_not_null(inside.get_node_or_null(NodePath("Spawns/" + gate.target_spawn)))
		for node: Node in inside.get_node(^"World").get_children():
			var exit: TravelGate = node as TravelGate
			if exit != null and exit.target_scene == world.scene_file_path:
				assert_not_null(
					world.get_node_or_null(NodePath("Spawns/" + exit.target_spawn)),
					"%s leads to a spawn that exists" % exit.name
				)
		inside.free()


func test_continue_puts_you_where_you_stood() -> void:
	var character: Character = GameState.character
	character.world_position = Vector2(-300, 400)
	character.has_world_position = true
	var copy: Character = Character.from_dict(character.to_dict(), GameState.get_class_data)
	assert_eq(copy.world_position, Vector2(-300, 400))
	GameState.spawn_point = Overworld.SAVED_SPAWN
	await _load_world()
	assert_eq(world.player.global_position, Vector2(-300, 400))


func test_water_and_trees_block_the_way() -> void:
	await _load_world()
	var player: Player = world.player
	var pond: Vector2 = _cell_center(Vector2i(-17, 18))
	player.global_position = pond + Vector2(0, -12 * 16)
	for i: int in 120:
		player.velocity = Vector2(0, 120)
		player.move_and_slide()
	assert_lt(player.global_position.y, pond.y - 3 * 16, "the pond stops the player")


func test_herbs_grow_in_their_zones_and_regrow_after_picking() -> void:
	await _load_world()
	var homes: Dictionary[StringName, StringName] = {
		&"sunleaf": &"hearthmeadow",
		&"glowcap": &"whisperwood",
		&"bogbloom": &"mirefen",
		&"emberroot": &"ashen_ridge",
	}
	var found: Dictionary[StringName, int] = {}
	for node: Node in get_tree().get_nodes_in_group(&"gather_nodes"):
		var patch: GatherNode = node as GatherNode
		found[patch.data.id] = found.get(patch.data.id, 0) + 1
		if homes.has(patch.data.id):
			assert_eq(
				world.zone_at(patch.global_position).id,
				homes[patch.data.id],
				"%s grows in %s" % [patch.data.id, homes[patch.data.id]]
			)
	for id: StringName in homes:
		assert_gte(found.get(id, 0), 6, "plenty of %s" % id)
	assert_gte(found.get(&"iron_vein", 0), 3, "iron veins")

	var sunleaf: GatherNode = world.get_node(^"World/Gather1")
	world.player.global_position = sunleaf.global_position + Vector2(0, 8)
	await wait_physics_frames(2)
	assert_eq(world.player.focused_interactable.get_parent(), sunleaf, "walk up to it")
	var got: int = sunleaf.harvest(GameState.character)
	assert_gt(got, 0)
	assert_eq(GameState.character.inventory.count_of(&"sunleaf"), got)
	assert_false(sunleaf.is_ready(), "picked")
	assert_eq(sunleaf.harvest(GameState.character), 0, "nothing left to pick")
	sunleaf.regrow_left = 0.01
	await wait_process_frames(2)
	assert_true(sunleaf.is_ready(), "grows back")


func test_wren_and_her_cauldron_are_in_haven() -> void:
	await _load_world()
	var wren: Npc = world.get_node(^"World/Herbalist")
	assert_eq(world.zone_at(wren.global_position).id, &"haven")
	assert_eq(QuestDB.quests_for(wren.display_name).size(), 5, "Wren has five quests")
	var cauldron: Npc = world.get_node(^"World/Cauldron")
	cauldron.interacted.emit(cauldron)
	var screen: CraftScreen = world.get_node(^"CraftScreen")
	assert_true(screen.is_open())
	assert_eq(screen.book.skill, &"alchemy")
	screen.close()


func test_night_darkens_the_world_and_lights_the_lantern() -> void:
	GameState.character.clock.set_hour(12.0)
	await _load_world()
	var day: Color = world.light_color()
	var lantern: PointLight2D = world.player.get_node(^"Lantern")
	assert_false(lantern.visible, "no lantern at noon")
	GameState.character.clock.set_hour(23.0)
	await wait_physics_frames(3)
	assert_true(world.is_night())
	assert_lt(world.light_color().get_luminance(), day.get_luminance() * 0.6, "darker")
	assert_true(lantern.visible, "the lantern is lit")
	var torches: int = 0
	for node: Node in get_tree().get_nodes_in_group(FlickerLight.GROUP):
		if world.zone_at((node as Node2D).global_position).id == &"haven":
			torches += 1
			assert_eq((node as FlickerLight).dim, 1.0, "torches burn bright at night")
	assert_gte(torches, 6, "Haven's wall torches give light")


func test_moonpetals_bloom_at_night_and_night_camps_wake() -> void:
	GameState.character.clock.set_hour(12.0)
	GameState.character.add_skill_xp(&"gathering", XpCurve.skill_xp_for_level(2))
	await _load_world()
	var petal: GatherNode = null
	var night_camps: Array[Camp] = []
	for node: Node in world.get_node(^"World").get_children():
		if node is GatherNode and (node as GatherNode).data.id == &"moonpetal" and petal == null:
			petal = node
		if node is Camp and (node as Camp).night_only:
			night_camps.append(node)
	assert_gte(night_camps.size(), 8, "two night camps per zone")
	assert_not_null(petal)
	assert_false(petal.can_pick(), "closed by day")
	assert_eq(petal.harvest(GameState.character), 0)
	GameState.character.clock.set_hour(22.0)
	await wait_process_frames(2)
	assert_true(petal.can_pick(), "open at night")
	assert_gt(petal.harvest(GameState.character), 0)
	assert_gt(GameState.character.inventory.count_of(&"moonpetal"), 0)
	var camp: Camp = night_camps[0]
	world.player.global_position = camp.global_position + Vector2(0, 150)
	await wait_physics_frames(20)
	assert_eq(camp.alive().size(), camp.members.size(), "the wisps are out")
