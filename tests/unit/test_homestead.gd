extends GutTest
## Plots, houses and furniture: the rules (Homestead), the data (HomeCatalog) and the
## floor plan (HomePlan).

var hero: Character
var home: Homestead
var catalog: HomeCatalog


func before_each() -> void:
	GameState.new_character(&"warrior")
	hero = GameState.character
	home = hero.home
	catalog = HomeCatalog.open()


func after_each() -> void:
	GameState.character = null


func _give_everything() -> void:
	hero.add_gold(20000)
	for id: StringName in [&"timber", &"stone", &"iron_bar", &"steel_bar", &"garnet"]:
		hero.inventory.add(ItemDB.get_item(id), 99)


## A plot in `land` and every room.
func _build_all(land: StringName) -> void:
	_give_everything()
	assert_true(home.buy_plot(hero, catalog.plot(land)))
	for room: HomeRoomData in catalog.rooms:
		assert_true(home.build(hero, room, land), "%s" % room.id)


func test_every_land_has_a_plot_with_a_workshop() -> void:
	for land: StringName in Lands.ALL:
		var plot: HomePlotData = catalog.plot(land)
		assert_not_null(plot, "%s" % land)
		assert_gt(plot.price, 0)
		for book: RecipeBook in [plot.forge, plot.workbench, plot.cauldron]:
			assert_not_null(book, "%s has its books" % land)


func test_a_plot_costs_its_price_once() -> void:
	var plot: HomePlotData = catalog.plot(&"hearthlands")
	hero.gold = plot.price - 1
	assert_eq(home.check_plot(hero, plot), Homestead.Result.NO_GOLD)
	assert_false(home.buy_plot(hero, plot))
	hero.gold = plot.price + 5
	assert_true(home.buy_plot(hero, plot))
	assert_eq(hero.gold, 5)
	assert_eq(home.check_plot(hero, plot), Homestead.Result.OWNED)


func test_rooms_need_land_order_and_materials() -> void:
	var cabin: HomeRoomData = catalog.room(Homestead.CABIN)
	var kitchen: HomeRoomData = catalog.room(Homestead.KITCHEN)
	var land: StringName = &"hearthlands"
	assert_eq(home.check_room(hero, cabin, land), Homestead.Result.NO_PLOT)
	home.plots.append(land)
	assert_eq(home.check_room(hero, cabin, land), Homestead.Result.MISSING)
	_give_everything()
	assert_eq(home.check_room(hero, kitchen, land), Homestead.Result.NEEDS_ROOM)
	var gold: int = hero.gold
	assert_true(home.build(hero, cabin, land))
	assert_eq(hero.gold, gold - cabin.gold)
	assert_eq(hero.inventory.count_of(&"timber"), 99 - 12)
	assert_eq(home.land, land)
	assert_false(home.build(hero, cabin, land), "only once")
	assert_true(home.build(hero, kitchen, land))


func test_the_house_grows_and_so_does_the_stash() -> void:
	assert_eq(home.look(), &"cabin")
	assert_eq(hero.stash.size(), Character.STASH_SIZE)
	_build_all(&"skerrows")
	assert_eq(home.look(), &"manor")
	assert_eq(hero.stash.size(), Character.STASH_SIZE + Homestead.STORE_SIZE)


func test_moving_takes_the_whole_house_along() -> void:
	_build_all(&"hearthlands")
	home.store(&"table")
	home.put_down(&"table", Vector2(60, 60))
	assert_eq(home.check_move(hero, &"midwater", 100), Homestead.Result.NO_PLOT)
	home.buy_plot(hero, catalog.plot(&"midwater"))
	hero.gold = catalog.moving_gold
	assert_true(home.move(hero, &"midwater", catalog.moving_gold))
	assert_eq(home.land, &"midwater")
	assert_eq(home.placed.size(), 1)
	assert_true(home.owns(&"hearthlands"), "the old land stays theirs")


func test_furniture_is_bought_once_and_moved_for_free() -> void:
	var chair: FurnitureData = catalog.piece(&"chair")
	assert_false(home.buy_piece(hero, chair))
	_give_everything()
	assert_true(home.buy_piece(hero, chair))
	var gold: int = hero.gold
	assert_false(home.put_down(&"table", Vector2.ZERO), "they have none")
	assert_true(home.put_down(&"chair", Vector2(40, 40)))
	assert_eq(home.stored[&"chair"], 0)
	home.pick_up(0)
	assert_eq(home.stored[&"chair"], 1)
	assert_true(home.placed.is_empty())
	assert_eq(hero.gold, gold)


func test_trophies_go_up_once_and_can_be_changed() -> void:
	assert_true(home.trophies.beat(&"gnawjaw"))
	assert_false(home.trophies.beat(&"gnawjaw"))
	assert_true(home.trophies.beat(&"rootknot"))
	assert_eq(home.trophies.frames[0], &"gnawjaw")
	assert_eq(home.trophies.frames[1], &"rootknot")
	assert_eq(home.trophies.turn(0), &"", "rootknot hangs already")
	assert_eq(home.trophies.turn(2), &"gnawjaw")
	assert_eq(home.trophies.turn(2), &"")


func test_every_boss_has_a_picture_for_the_wall() -> void:
	for boss: StringName in BossSheet.BOSSES:
		var picture: AtlasTexture = HomeInterior.trophy(boss) as AtlasTexture
		assert_not_null(picture, "%s" % boss)
	assert_null(HomeInterior.trophy(&""))


func test_a_home_survives_saving() -> void:
	_build_all(&"amberlands")
	home.store(&"table")
	home.store(&"chair")
	home.put_down(&"table", Vector2(60, 64))
	home.trophies.beat(&"gnawjaw")
	hero.stash.slots[Character.STASH_SIZE + 3] = ItemStack.new(ItemDB.get_item(&"stone"), 7)
	var text: String = JSON.stringify(hero.to_dict())
	var back: Character = Character.from_dict(JSON.parse_string(text), GameState.get_class_data)
	assert_eq(back.home.land, &"amberlands")
	assert_eq(back.home.plots, home.plots)
	assert_eq(back.home.rooms, home.rooms)
	assert_eq(back.home.placed, home.placed)
	assert_eq(back.home.stored, {&"chair": 1} as Dictionary[StringName, int])
	assert_eq(back.home.trophies.frames, home.trophies.frames)
	assert_eq(back.home.trophies.beaten, home.trophies.beaten)
	assert_eq(back.stash.slots[Character.STASH_SIZE + 3].count, 7, "the storeroom's shelves")


func test_old_saves_keep_the_bosses_of_their_open_runs() -> void:
	hero.dungeon_runs.mark(&"burrows", DungeonRuns.boss_key(&"rootknot"))
	var d: Dictionary = hero.to_dict()
	d.erase("home")
	var back: Character = Character.from_dict(d, GameState.get_class_data)
	assert_eq(back.home.trophies.beaten, [&"rootknot"] as Array[StringName])


# --- The floor plan -----------------------------------------------------------------


func _plan(ids: Array[StringName]) -> HomePlan:
	var rooms: Array[HomeRoomData] = []
	for id: StringName in ids:
		rooms.append(catalog.room(id))
	return HomePlan.new(rooms)


func test_rooms_fit_together() -> void:
	var seen: Dictionary[Vector2i, StringName] = {}
	for room: HomeRoomData in catalog.rooms:
		for cell: Vector2i in HomePlan.cells_of(room.floor_area):
			assert_false(seen.has(cell), "%s lies in %s" % [room.id, seen.get(cell, &"")])
			seen[cell] = room.id
			assert_true(HomeInterior.GROUNDS.grow(-3).has_point(cell), "%s is on the map" % room.id)
	# However you build: every room can be walked to from the cabin.
	for last: HomeRoomData in catalog.rooms:
		var built: Array[StringName] = [last.id]
		while catalog.room(built[-1]).needs != &"":
			built.append(catalog.room(built[-1]).needs)
		var plan: HomePlan = _plan(built)
		var found: Dictionary[Vector2i, bool] = {Vector2i(5, 5): true}
		var edge: Array[Vector2i] = [Vector2i(5, 5)]
		while not edge.is_empty():
			var from: Vector2i = edge.pop_back()
			for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				if plan.floors.has(from + step) and not found.has(from + step):
					found[from + step] = true
					edge.append(from + step)
		assert_eq(found.size(), plan.floors.size(), "to the %s" % last.id)


func test_where_furniture_may_stand() -> void:
	var plan: HomePlan = _plan([Homestead.CABIN, Homestead.KITCHEN])
	var none: Array[Rect2] = []
	assert_eq(plan.problem(Rect2(64, 64, 30, 14), none), "")
	assert_ne(plan.problem(Rect2(64, 200, 30, 14), none), "", "outside")
	assert_ne(plan.problem(Rect2(64, -10, 30, 14), none), "", "in the wall")
	assert_ne(plan.problem(Rect2(2, 52, 12, 10), none), "", "before the kitchen's door")
	var taken: Array[Rect2] = [Rect2(80, 60, 20, 20)]
	assert_ne(plan.problem(Rect2(64, 64, 30, 14), taken), "", "on something else")


func test_every_piece_has_a_picture_and_a_price() -> void:
	for piece: FurnitureData in catalog.furniture:
		assert_not_null(piece.picture, "%s" % piece.id)
		assert_gt(piece.gold, 0, "%s" % piece.id)
		assert_true(piece.ground.end.y <= 0.5, "%s stands on its feet" % piece.id)


# --- Timber and stone ------------------------------------------------------------------


func test_trunks_give_timber_and_veins_give_stone() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var trunk: GatherData = load(FallenTree.DATA)
	var got: int = trunk.gather(hero, rng)
	assert_between(got, 2, 3)
	assert_eq(hero.inventory.count_of(&"timber"), got)
	assert_not_null(trunk.hand, "an axe to swing")
	var vein: GatherData = load("res://data/gathering/iron_vein.tres")
	var stones: int = vein.find_extra(hero, rng)
	assert_between(stones, 1, 2)
	assert_eq(hero.inventory.count_of(&"stone"), stones)
