extends GutTest
## The hero's land and house in the world: buying at the sign, the house on its plot, and
## what the rooms are good for inside.

const HOME: String = "res://src/home/home.tscn"

var hero: Character
var home: Homestead


func before_each() -> void:
	GameState.new_character(&"warrior")
	hero = GameState.character
	hero.clock.set_hour(11.0)
	home = hero.home
	hero.add_gold(20000)
	for id: StringName in [&"timber", &"stone", &"iron_bar", &"steel_bar", &"garnet"]:
		hero.inventory.add(ItemDB.get_item(id), 99)


func after_each() -> void:
	get_tree().paused = false
	GameState.character = null


func _load(path: String) -> Level:
	var level: Level = (load(path) as PackedScene).instantiate()
	add_child_autofree(level)
	await wait_physics_frames(3)
	return level


## The hero's house in `land` with these rooms.
func _own(land: StringName, rooms: Array[StringName]) -> void:
	home.plots.append(land)
	for id: StringName in rooms:
		assert_true(home.build(hero, HomeCatalog.open().room(id), land), "%s" % id)


func _spots(level: Node, title: String) -> Array[Interactable]:
	var out: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		if level.is_ancestor_of(node) and (node as Interactable).title == title:
			out.append(node)
	return out


func test_every_land_has_a_plot_on_open_ground() -> void:
	for land: StringName in Lands.ALL:
		var world: Overworld = await _load(Lands.scene(land))
		var plot: HomePlot = world.get_node(^"World/HomePlot")
		assert_eq(plot.land, land)
		for y: int in HomePlot.SIZE.y:
			for x: int in HomePlot.SIZE.x:
				var at: Vector2 = plot.position + Vector2(x, y) * 16.0 + Vector2(8, 8)
				assert_true(world.is_open(at), "%s: cell %d, %d" % [land, x, y])
		for camp: Camp in get_tree().get_nodes_in_group(&"camps"):
			if world.is_ancestor_of(camp):
				var far: float = camp.global_position.distance_to(plot.position + Vector2(96, 72))
				assert_gt(far, 180.0, "%s: %s is no neighbor" % [land, camp.name])
		assert_gt(get_tree().get_nodes_in_group(&"gather_nodes").filter(_is_trunk).size(), 1)
		remove_child(world)
		world.free()


func _is_trunk(node: Node) -> bool:
	return node is FallenTree


func test_buying_and_building_at_the_sign() -> void:
	var world: Overworld = await _load(Lands.scene(Lands.HOME))
	var plot: HomePlot = world.get_node(^"World/HomePlot")
	var quest: QuestData = QuestDB.get_quest(&"home_1_plot")
	hero.quests.accept(quest)
	assert_false(plot.has_house())
	var sign: Interactable = _spots(plot, HomeCatalog.open().plot(Lands.HOME).title)[0]
	sign.interact(world.player)
	var screen: HomeScreen = plot.get_node(^"HomeScreen")
	assert_true(screen.is_open())
	screen.call(&"_use", 0)
	assert_true(home.owns(Lands.HOME))
	screen.call(&"_use", 0)
	assert_true(plot.has_house())
	assert_eq(_spots(plot, "Home").size(), 1, "a door to go in")
	screen.close()
	assert_eq(hero.quests.progress(quest, 1, hero.inventory), 1)
	assert_eq(hero.quests.progress(quest, 2, hero.inventory), 1)
	assert_true(Audio.heard.has(&"home_build"))
	# The fence keeps a gap to walk through.
	var props: TileMapLayer = world.map.get_node(^"Props")
	var corner: Vector2i = Vector2i(plot.position / 16.0)
	assert_eq(props.get_cell_atlas_coords(corner), HomePlot.FENCE)
	for cell: Vector2i in HomePlot.GATE:
		assert_eq(props.get_cell_source_id(corner + cell), -1)


func test_no_camps_on_the_plot_and_waking_at_home() -> void:
	_own(Lands.HOME, [Homestead.CABIN])
	var world: Overworld = await _load(Lands.scene(Lands.HOME))
	var plot: HomePlot = world.get_node(^"World/HomePlot")
	var garden: Vector2 = plot.position + Vector2(150, 70)
	var tent: Rect2 = (ItemDB.get_item(&"tent_kit") as CampKitData).ground
	assert_ne(CampGround.new(world).problem(tent, garden), "")
	assert_eq(world.respawn_point(garden), HomePlot.MARKER)
	assert_true(world.is_open(plot.position + HomePlot.WAKE_AT), "nothing stands there")


func test_a_quest_taken_later_sees_the_house() -> void:
	_own(Lands.HOME, [Homestead.CABIN, Homestead.KITCHEN])
	await _load(Lands.scene(Lands.HOME))
	var quest: QuestData = QuestDB.get_quest(&"home_2_room")
	hero.quests.accept(quest)
	EventBus.quest_updated.emit(quest.id)  # the Npc says so
	assert_true(hero.quests.is_complete(quest, hero.inventory))


func test_the_cabin_inside() -> void:
	_own(&"skerrows", [Homestead.CABIN])
	var inside: HomeInterior = await _load(HOME)
	assert_eq(_spots(inside, "Hearth").size(), 0)
	assert_eq(_spots(inside, "Forge").size(), 0)
	inside.bed.pass_time()
	assert_gt(hero.camp.rested_left, 0.0, "well rested after a night in bed")
	_spots(inside, "Stash")[0].interact(inside.player)
	assert_true((inside.get_node(^"StashScreen") as StashScreen).is_open())


func test_rooms_bring_their_things() -> void:
	_own(
		&"amberlands",
		[
			Homestead.CABIN,
			Homestead.KITCHEN,
			Homestead.STOREROOM,
			Homestead.WORKSHOP,
			Homestead.HALL
		]
	)
	home.trophies.beat(&"gnawjaw")
	var inside: HomeInterior = await _load(HOME)
	var craft: CraftScreen = inside.get_node(^"CraftScreen")
	for station: String in ["Hearth", "Forge", "Workbench", "Cauldron"]:
		_spots(inside, station)[0].interact(inside.player)
		assert_true(craft.is_open(), station)
		assert_not_null(craft.book, station)
		craft.close()
	assert_eq(_spots(inside, "Gnawjaw").size(), 1)
	assert_eq(_spots(inside, "Empty frame").size(), TrophyWall.FRAMES - 1)
	var dish: MealData = ItemDB.get_item(&"hunters_stew") as MealData
	hero.inventory.add(dish, 1)
	assert_true(inside.player.meals.eat(hero.inventory.find(dish.id)))
	assert_almost_eq(hero.meal.left, dish.duration * Homestead.TABLE_STRETCH, 1.0)


func test_putting_furniture_down_and_moving_it() -> void:
	_own(&"midwater", [Homestead.CABIN])
	var inside: HomeInterior = await _load(HOME)
	var table: FurnitureData = HomeCatalog.open().piece(&"table")
	home.store(table.id)
	inside.player.global_position = Vector2(88, 40)
	inside.player.update_facing(Vector2.DOWN)
	inside.place(table.id)
	await wait_physics_frames(12)
	var placer: SitePlacer = inside.get_node(^"World/SitePlacer")
	assert_eq(placer.why(), "")
	placer.placed.emit(placer.global_position)
	placer.queue_free()
	assert_eq(home.placed.size(), 1)
	assert_ne(inside.problem(table, home.placed[0][1]), "", "taken now")
	assert_ne(inside.problem(table, Vector2(22, 36)), "", "the bed is there")
	await wait_physics_frames(2)
	_spots(inside, "Table")[0].interact(inside.player)
	assert_true(home.placed.is_empty(), "in their hands again")
	assert_eq(home.stored[&"table"], 1)
	assert_true(inside.player.camping.is_placing())


func test_a_new_door_clears_what_stood_there() -> void:
	_own(Lands.HOME, [Homestead.CABIN, Homestead.KITCHEN])
	home.store(&"chair")
	home.store(&"chair")
	home.put_down(&"chair", Vector2(8, 64))
	home.put_down(&"chair", Vector2(100, 64))
	await _load(HOME)
	assert_eq(home.placed.size(), 1, "the one before the kitchen's door is put away")
	assert_eq(home.stored[&"chair"], 1)


func test_digging_planting_watering_and_harvesting() -> void:
	home.plots.append(Lands.HOME)
	var world: Overworld = await _load(Lands.scene(Lands.HOME))
	var plot: HomePlot = world.get_node(^"World/HomePlot")
	plot._open_plans(null)
	var plans: HomeScreen = plot.get_node(^"HomeScreen")
	plans._turn(true)
	plans._use(0)
	assert_eq(home.garden.beds(Lands.HOME).size(), 1)
	plans.close()
	await wait_physics_frames(2)
	var patches: Array[Node] = plot._parts.get_children().filter(
		func(node: Node) -> bool: return node is GardenPatch
	)
	assert_eq(patches.size(), 1)
	var patch: GardenPatch = patches[0]
	hero.inventory.add(ItemDB.get_item(&"seed_potato"), 1)
	patch._on_interacted(world.player)
	var seeds: GardenScreen = patch.get_node(^"GardenScreen")
	assert_true(seeds.visible)
	seeds._plant(0)
	assert_false(seeds.visible)
	assert_eq(patch.stage(), GardenBed.Stage.SPROUT)
	# Watering is work: the key is held for a moment.
	world.player.global_position = patch.global_position + Vector2(0, 12)
	await wait_physics_frames(2)
	var press: InputEventAction = InputEventAction.new()
	press.action = &"interact"
	press.pressed = true
	Input.parse_input_event(press)
	await wait_seconds(1.4)
	press = press.duplicate()
	press.pressed = false
	Input.parse_input_event(press)
	assert_true(patch.bed.is_wet(hero.clock.time))
	assert_almost_eq(patch.bed.hours_left(hero.clock.time), 6.0, 0.1)
	hero.clock.advance(7.0 * GardenBed.HOUR)
	watch_signals(EventBus)
	patch._on_interacted(world.player)
	assert_gt(hero.inventory.count_of(&"potato"), 3)
	assert_signal_emitted_with_parameters(EventBus, "place_reached", [&"grown_potato"])
	assert_eq(patch.stage(), GardenBed.Stage.EMPTY)


func test_every_bed_lies_on_open_ground_inside_the_fence() -> void:
	assert_eq(HomePlot.BEDS.size(), Garden.MAX_BEDS)
	var inside: Rect2 = Rect2(16, 16, 160, 112)
	var house: Rect2 = Rect2(16, 66, 96, 30)
	for i: int in HomePlot.BEDS.size():
		var bed: Rect2 = Rect2(HomePlot.BEDS[i] - Vector2(16, 8), Vector2(32, 16))
		assert_true(inside.encloses(bed), "%d" % i)
		assert_false(house.intersects(bed), "%d" % i)
		for other: int in i:
			assert_gte(HomePlot.BEDS[i].distance_to(HomePlot.BEDS[other]), 28.0)
