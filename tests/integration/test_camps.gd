extends GutTest
## Camping in the open world: finding a place, putting a camp up and down, resting in it,
## and what it does for the hero.

const SCENE: String = "res://src/world/overworld/overworld.tscn"

var world: Overworld
var hero: Character


func before_each() -> void:
	GameState.new_character(&"warrior")
	hero = GameState.character
	hero.clock.set_hour(11.0)
	hero.inventory.add(ItemDB.get_item(&"tent_kit"), 1)
	hero.inventory.add(ItemDB.get_item(&"camp_kit"), 1)
	hero.inventory.add(ItemDB.get_item(&"firewood"), 5)


func after_each() -> void:
	get_tree().paused = false
	GameState.character = null


func _load_world() -> void:
	world = (load(SCENE) as PackedScene).instantiate()
	add_child_autofree(world)
	await wait_physics_frames(3)


func _kit(id: StringName) -> CampKitData:
	return ItemDB.get_item(id) as CampKitData


## The nearest place for `kit`, looking around Haven's south road.
func _place(kit: CampKitData) -> Vector2:
	var ground: CampGround = CampGround.new(world)
	var from: Vector2 = Vector2(20, 45) * 16.0
	for ring: int in range(0, 40):
		for step: int in maxi(1, ring * 4):
			var spoke: Vector2 = (
				Vector2.from_angle(TAU * step / maxf(1.0, ring * 4.0)) * ring * 16.0
			)
			var at: Vector2 = ((from + spoke) / 8.0).round() * 8.0
			if ground.problem(kit.ground, at) == "":
				return at
	return Vector2.INF


func _pitch(id: StringName) -> CampSite:
	var at: Vector2 = _place(_kit(id))
	assert_ne(at, Vector2.INF, "there is room near Haven")
	world.player.global_position = at + Vector2(0, 26)
	assert_true(world.player.camping.pitch(_kit(id), at))
	await wait_physics_frames(2)
	return get_tree().get_first_node_in_group(CampSite.GROUP) as CampSite


func test_where_a_camp_may_not_stand() -> void:
	await _load_world()
	var ground: CampGround = CampGround.new(world)
	var tent: Rect2 = _kit(&"tent_kit").ground
	assert_ne(ground.problem(tent, Vector2(200, 150)), "", "in town")
	var camp: Camp = world.get_node(^"World/Camp1")
	assert_ne(ground.problem(tent, camp.global_position), "", "among enemies")
	var pond: Vector2 = Vector2.INF
	var water: TileMapLayer = world.map.get_node(^"Water")
	for cell: Vector2i in water.get_used_cells():
		if water.get_cell_atlas_coords(cell).x == CampGround.FULL_MASK:
			pond = Vector2(cell) * 16.0
			break
	assert_ne(ground.room(Rect2(tent.position + pond, tent.size)), "", "in the water")


func test_every_land_has_room_for_camps_and_branches_to_burn() -> void:
	for id: StringName in Lands.ALL:
		world = (load(Lands.scene(id)) as PackedScene).instantiate()
		add_child_autofree(world)
		await wait_physics_frames(2)
		var wood: int = 0
		for node: Node in get_tree().get_nodes_in_group(&"gather_nodes"):
			if node is Deadwood:
				wood += 1
				assert_true(world.is_open((node as Node2D).global_position), "%s" % id)
		assert_gt(wood, 0, "%s has firewood" % id)
		var ground: CampGround = CampGround.new(world)
		var cells: Rect2i = (world.map.get_node(^"Ground") as TileMapLayer).get_used_rect()
		var room: int = 0
		for y: int in range(cells.position.y, cells.end.y, 4):
			for x: int in range(cells.position.x, cells.end.x, 4):
				if ground.problem(_kit(&"tent_kit").ground, Vector2(x, y) * 16.0) == "":
					room += 1
		assert_gt(room, 3, "%s has room for a tent" % id)
		world.queue_free()
		await wait_physics_frames(2)


func test_the_outline_puts_the_tent_down_with_interact() -> void:
	await _load_world()
	var at: Vector2 = _place(_kit(&"tent_kit"))
	world.player.global_position = at + Vector2(0, 30)
	world.player.update_facing(Vector2.UP)
	assert_true(world.player.use_item(hero.inventory.find(&"tent_kit")))
	await wait_physics_frames(4)
	assert_true(world.player.camping.is_placing())
	assert_null(world.player.focused_interactable, "no prompts meanwhile")
	var placer: SitePlacer = world.get_node(^"World/SitePlacer")
	assert_true(placer.fits(), placer.why())
	var press: InputEventAction = InputEventAction.new()
	press.action = &"interact"
	press.pressed = true
	Input.parse_input_event(press)
	await wait_physics_frames(3)
	assert_false(world.player.camping.is_placing())
	assert_true(hero.camp.has_tent())
	assert_not_null(get_tree().get_first_node_in_group(CampSite.GROUP))
	Input.action_release(&"interact")


func test_dodge_gives_up_and_the_kit_stays() -> void:
	await _load_world()
	assert_true(world.player.camping.begin(_kit(&"tent_kit")))
	await wait_physics_frames(2)
	var press: InputEventAction = InputEventAction.new()
	press.action = &"dodge"
	press.pressed = true
	Input.parse_input_event(press)
	await wait_physics_frames(3)
	assert_false(world.player.camping.is_placing())
	assert_eq(hero.inventory.count_of(&"tent_kit"), 1)
	Input.action_release(&"dodge")


func test_a_rest_in_the_tent_burns_wood_and_leaves_you_well_rested() -> void:
	await _load_world()
	var site: CampSite = await _pitch(&"tent_kit")
	var wood: int = hero.inventory.count_of(&"firewood")
	assert_eq(site.fire.problem(), "")
	site.fire.pass_time()
	assert_eq(hero.inventory.count_of(&"firewood"), wood - 1)
	assert_gt(hero.camp.rested_left, 0.0)
	assert_string_contains(site.fire.problem(), "Not tired")
	assert_string_contains(
		(world.get_node(^"World/Rest1") as RestSpot).problem(), "Not tired", "nor at any other fire"
	)
	hero.clock.advance(WorldClock.DAY_LENGTH / 3.0)
	hero.inventory.remove(&"firewood", 99)
	assert_string_contains(site.fire.problem(), "firewood")


func test_you_wake_in_your_tent_when_it_is_nearer() -> void:
	await _load_world()
	var site: CampSite = await _pitch(&"tent_kit")
	assert_eq(world.respawn_point(site.global_position), CampSite.MARKER)
	assert_ne(world.respawn_point(Vector2(1800, -900)), CampSite.MARKER, "a waystone is nearer")
	var at: Vector2 = site.global_position
	world.queue_free()
	await wait_physics_frames(2)
	GameState.spawn_point = CampSite.MARKER
	await _load_world()
	assert_almost_eq(world.player.global_position.distance_to(at), CampSite.WAKE_AT.y, 2.0)
	assert_not_null(get_tree().get_first_node_in_group(CampSite.GROUP), "it still stands")


func test_enemies_leave_a_hero_in_camp_alone_until_they_fight() -> void:
	await _load_world()
	var site: CampSite = await _pitch(&"tent_kit")
	var boar: Enemy = (
		(load("res://src/entities/enemies/thornback_boar.tscn") as PackedScene).instantiate()
	)
	boar.position = site.position + Vector2(70, 30)
	world.get_node(^"World").add_child(boar)
	await wait_physics_frames(2)
	world.player.global_position = site.global_position + Vector2(0, 26)
	assert_true(world.player.camping.is_sheltered())
	assert_null(boar.find_target())
	var hit: DamageInfo = DamageInfo.new()
	hit.source = world.player
	EventBus.enemy_damaged.emit(hit)
	assert_false(world.player.camping.is_sheltered())
	assert_eq(boar.find_target(), world.player)


func test_meals_last_longer_by_the_drying_rack() -> void:
	await _load_world()
	hero.inventory.add(ItemDB.get_item(&"hunters_stew"), 2)
	await _pitch(&"camp_kit")
	assert_true(world.player.use_item(hero.inventory.find(&"hunters_stew")))
	assert_almost_eq(hero.meal.left, 900.0, 1.0)
	world.player.global_position += Vector2(0, 200)
	world.player.use_item(hero.inventory.find(&"hunters_stew"))
	assert_almost_eq(hero.meal.left, 600.0, 1.0)


func test_packing_up_brings_back_the_kit_and_the_bushes() -> void:
	await _load_world()
	var props: TileMapLayer = world.map.get_node(^"Props")
	var before: int = props.get_used_cells().size()
	var site: CampSite = await _pitch(&"camp_kit")
	site._pack_up(world.player)
	await wait_physics_frames(2)
	assert_false(hero.camp.is_up())
	assert_eq(hero.inventory.count_of(&"camp_kit"), 1)
	assert_eq(props.get_used_cells().size(), before)
	assert_null(get_tree().get_first_node_in_group(CampSite.GROUP))


func test_no_camps_in_dungeons() -> void:
	var cave: Node = (load("res://src/world/dungeons/burrows.tscn") as PackedScene).instantiate()
	add_child_autofree(cave)
	await wait_physics_frames(2)
	var player: Player = cave.get_node(^"World/Player")
	assert_string_contains(player.camping.problem(_kit(&"tent_kit")), "outdoors")
	assert_false(player.camping.begin(_kit(&"tent_kit")))
