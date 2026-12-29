extends GutTest
## The living world (open world phase 8) in the real overworld: patrols,
## level tags, resting at a campfire and the minimap.

const WORLD: PackedScene = preload("res://src/world/overworld/overworld.tscn")

var world: Overworld
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_living/"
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


func _patrols() -> Array[Camp]:
	var out: Array[Camp] = []
	for node: Node in get_tree().get_nodes_in_group(&"camps"):
		if (node as Camp).is_patrol():
			out.append(node)
	return out


func test_patrols_walk_their_route_and_stop_to_fight() -> void:
	GameState.character.clock.set_hour(12.0)
	await _load_world()
	var patrols: Array[Camp] = _patrols()
	assert_gte(patrols.size(), 6, "patrols in every zone")
	var patrol: Camp = patrols[0]
	world.player.global_position = patrol.center() + Vector2(0, 300)
	await wait_physics_frames(20)
	assert_eq(patrol.alive().size(), patrol.members.size(), "the patrol woke")
	var start: Vector2 = patrol.center()
	var enemy: Enemy = patrol.alive()[0]
	var enemy_start: Vector2 = enemy.global_position
	await wait_physics_frames(150)
	assert_gt(patrol.center().distance_to(start), 20.0, "the leader moved along the road")
	assert_gt(enemy.global_position.distance_to(enemy_start), 15.0, "the members follow")
	assert_eq(enemy.state_machine.get_current_name(), &"Idle", "walking, not chasing")
	assert_not_null(enemy.get_node_or_null(^"Nameplate"), "enemies show their level")
	world.player.global_position = enemy.global_position + Vector2(0, 40)
	await wait_physics_frames(10)
	var held: Vector2 = patrol.center()
	await wait_physics_frames(30)
	assert_eq(patrol.center(), held, "the patrol stops while they fight")


func test_resting_at_havens_fire_brings_dawn_heals_and_regrows() -> void:
	GameState.character.clock.set_hour(23.0)
	await _load_world()
	var fire: RestSpot = world.get_node(^"World/Rest1")
	assert_eq(world.zone_at(fire.global_position).id, &"haven", "Haven has a fire")
	var sunleaf: GatherNode = world.get_node(^"World/Gather1")
	sunleaf.harvest(GameState.character)
	assert_false(sunleaf.is_ready())
	world.player.health.take_damage(10)
	var day: int = GameState.character.clock.day()
	fire.rest()
	assert_true(get_tree().paused, "the game pauses while you rest")
	await wait_seconds(RestSpot.FADE * 3.0 + 0.3)
	assert_false(get_tree().paused)
	assert_false(fire.is_resting())
	assert_eq(GameState.character.clock.hour_text().substr(0, 2), "06")
	assert_eq(GameState.character.clock.day(), day + 1)
	assert_eq(world.player.health.current, world.player.health.max_health, "rested")
	assert_true(sunleaf.is_ready(), "herbs grew back meanwhile")


func test_minimap_centers_on_the_player() -> void:
	await _load_world()
	var minimap: Minimap = world.get_node(^"Minimap")
	var at: Vector2 = world.player.global_position
	assert_eq(minimap.to_screen(at, at), Minimap.CENTER)
	var east: Vector2 = minimap.to_screen(at + Vector2(160, 0), at)
	assert_eq(east.x - Minimap.CENTER.x, 10.0 * Minimap.MAP_SCALE)
	assert_eq(minimap.map_origin, (world.get_node(^"WorldMapScreen") as WorldMapScreen).map_origin)


func test_a_pack_shows_one_name_per_kind() -> void:
	GameState.character.clock.set_hour(12.0)
	await _load_world()
	var patrol: Camp = _patrols()[0]
	world.player.global_position = patrol.center() + Vector2(0, 300)
	await wait_physics_frames(20)
	var members: Array = patrol.alive()
	world.player.global_position = (members[0] as Enemy).global_position + Vector2(0, 60)
	await wait_frames(6)
	var named: Dictionary[String, int] = {}
	for node: Node in get_tree().get_nodes_in_group(Nameplate.GROUP):
		var plate: Nameplate = node
		if plate.visible and plate.show_name:
			var kind: String = plate.enemy().data.display_name
			named[kind] = named.get(kind, 0) + 1
	assert_false(named.is_empty(), "the enemies near you are named")
	for kind: String in named:
		assert_eq(named[kind], 1, "one %s name, however many there are" % kind)
