extends GutTest
## The harbors and the ships between all lands (Lands.routes, Ferry, SeaChartScreen), and
## Midwater, the city where they meet.

const LandChecks = preload("res://tests/integration/land_checks.gd")
const MID: StringName = &"midwater"
const AMBER: StringName = &"amberlands"

var world: Overworld
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_midwater/"
	GameState.new_character(&"warrior")
	GameState.spawn_point = Lands.HARBOR


func after_each() -> void:
	get_tree().paused = false
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir
	GameState.spawn_point = &"Default"


func _sail_to(land: StringName) -> void:
	world = (load(Lands.scene(land)) as PackedScene).instantiate()
	add_child_autofree(world)
	await wait_physics_frames(2)


func test_every_land_can_be_reached_and_left_by_ship() -> void:
	for id: StringName in Lands.ALL:
		assert_true(id == Lands.HUB or Lands.routes(Lands.HUB).has(id), "%s from the hub" % id)
		var ways: Array[StringName] = Lands.routes(id)
		assert_false(ways.has(id), "%s doesn't sail to itself" % id)
		assert_true(id == Lands.HUB or ways.has(Lands.HUB), "%s to the hub" % id)
		for to: StringName in ways:
			assert_true(Lands.ALL.has(to), "%s -> %s" % [id, to])
			assert_true(Lands.routes(to).has(id), "a ship back from %s to %s" % [to, id])
		var picture: String = Lands.CHART_PICTURE % id
		assert_true(ResourceLoader.exists(picture), picture)


func test_every_harbor_puts_you_ashore_next_to_a_ship() -> void:
	for id: StringName in Lands.ALL:
		GameState.spawn_point = Lands.HARBOR
		await _sail_to(id)
		var ashore: Marker2D = world.get_node(^"Spawns/Harbor")
		assert_lt(world.player.global_position.distance_to(ashore.global_position), 2.0, "%s" % id)
		assert_true(world.is_open(ashore.global_position), "%s: room to stand" % id)
		var nearest: float = INF
		for node: Node in world.get_node(^"World").get_children():
			if node is Ferry:
				assert_false((node as Ferry).locked, node.name)
				nearest = minf(
					nearest, (node as Ferry).global_position.distance_to(ashore.global_position)
				)
		assert_lt(nearest, 64.0, "%s has a ship at its harbor" % id)
		world.free()


func test_a_ship_opens_the_chart_of_this_harbor() -> void:
	await _sail_to(AMBER)
	var chart: SeaChartScreen = world.get_node(^"SeaChartScreen")
	(world.get_node(^"World/Ferry") as Ferry).travel()
	assert_true(chart.is_open())
	assert_eq(
		chart.ports(), [MID, Lands.HOME, &"russet_marches", &"undertide"] as Array[StringName]
	)
	assert_false(chart.sail(AMBER), "you are already there")
	chart.close()
	assert_false(get_tree().paused)


func test_the_captain_warns_once_and_then_sails_anyway() -> void:
	var chart: SeaChartScreen = SeaChartScreen.new()
	GameState.character.land = MID
	add_child_autofree(chart)
	assert_true(chart.open())
	assert_true(SeaChartScreen.is_dangerous(AMBER, 1))
	assert_false(SeaChartScreen.is_dangerous(AMBER, 7))
	assert_false(chart.sail(AMBER), "level 1: a warning first")
	assert_eq(chart.warned, AMBER)
	assert_true(chart.is_open(), "still time to think")
	# Looking at another land takes the warning back.
	var down: InputEventAction = InputEventAction.new()
	down.action = &"ui_down"
	down.pressed = true
	chart._unhandled_input(down)
	assert_eq(chart.warned, &"")


func test_the_colors_say_whether_a_land_fits() -> void:
	assert_eq(SeaChartScreen.level_color(AMBER, 3), Paper.BAD)
	assert_eq(SeaChartScreen.level_color(AMBER, 7), Paper.GOLD)
	assert_eq(SeaChartScreen.level_color(AMBER, 12), Paper.GOOD)
	assert_eq(SeaChartScreen.level_color(AMBER, 20), Paper.DIM)
	assert_eq(SeaChartScreen.level_color(MID, 20), Paper.DIM)


func test_midwater_is_safe_and_everything_can_be_walked_to() -> void:
	await _sail_to(MID)
	assert_eq(world.zone.id, MID, "you land in the city")
	assert_eq(get_tree().get_nodes_in_group(&"camps").size(), 0)
	var places: Array[String] = []
	assert_eq(LandChecks.unreached(world, Vector2i(22, 38), places), [] as Array[String])
	assert_gt(places.size(), 20)


func test_midwater_has_what_a_city_needs() -> void:
	await _sail_to(MID)
	assert_eq(world.merchant_shop.id, &"midwater_chandlery")
	var screen: CraftScreen = world.get_node(^"CraftScreen")
	for bench_name: String in ["Forge", "Cauldron", "Workbench"]:
		var bench: Npc = world.get_node(NodePath("World/" + bench_name))
		bench.interacted.emit(bench)
		assert_true(screen.is_open(), bench_name)
		var made: Dictionary[StringName, bool] = {}
		for recipe: RecipeData in screen.book.recipes:
			assert_false(made.has(recipe.output.id), "%s is listed once" % recipe.output.id)
			made[recipe.output.id] = true
		for town: String in ["haven", "amber", "skerry", "maw", "marches", "rime", "tide", "dusk"]:
			var book: RecipeBook = load(
				"res://data/crafting/%s_%s.tres" % [town, bench_name.to_lower()]
			)
			for recipe: RecipeData in book.recipes:
				assert_true(made.has(recipe.output.id), "%s: %s" % [town, recipe.output.id])
		screen.close()


func test_quest_places_exist_in_the_lands_they_name() -> void:
	var found: Array[StringName] = []
	for id: StringName in Lands.ALL:
		await _sail_to(id)
		for node: Node in get_tree().get_nodes_in_group(&"landmarks"):
			found.append((node as Landmark).id)
		for region: ZoneData in world.zones:
			found.append(region.id)
		world.free()
	found.append_array(
		[
			&"lit_lamp",
			&"own_tent_kit",
			&"own_camp_kit",
			&"own_plot",
			&"own_cabin",
			&"own_room",
			&"own_bed",
			&"grown_herb"
		]
	)
	for file: String in DirAccess.get_files_at("res://data/quests"):
		var quest: QuestData = load("res://data/quests/" + file.trim_suffix(".remap"))
		for goal: QuestObjective in quest.objectives:
			if goal.kind == QuestObjective.Kind.EXPLORE:
				assert_true(found.has(goal.target), "%s: %s" % [quest.id, goal.target])
