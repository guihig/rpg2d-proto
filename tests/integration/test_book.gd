extends GutTest
## The hero's book: one page open at a time, keys and tabs that turn pages, and
## what the bag, quest and skill pages show.

const HUD: PackedScene = preload("res://src/ui/hud/hud.tscn")
const BAG: PackedScene = preload("res://src/ui/inventory/inventory_screen.tscn")

var hud: CanvasLayer
var hero: Character


func before_each() -> void:
	GameState.reseed(9)
	GameState.new_character(&"warrior")
	hero = GameState.character
	hud = HUD.instantiate()
	add_child_autofree(hud)
	add_child_autofree(BAG.instantiate())
	await wait_process_frames(2)


func after_each() -> void:
	get_tree().paused = false


func _press(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
		await wait_process_frames(2)


func _page(page: BookPage.Page) -> BookPage:
	for node: Node in get_tree().get_nodes_in_group(BookPage.GROUP):
		if (node as BookPage).page() == page:
			return node as BookPage
	return null


func _open_pages() -> Array[BookPage.Page]:
	var result: Array[BookPage.Page] = []
	for node: Node in get_tree().get_nodes_in_group(BookPage.GROUP):
		if (node as BookPage).is_open():
			result.append((node as BookPage).page())
	return result


func test_every_key_opens_turns_and_closes() -> void:
	var overlay: Control = hud.get_node(^"Overlay")
	await _press(&"quests")
	assert_eq(_open_pages(), [BookPage.Page.QUESTS] as Array[BookPage.Page])
	assert_true(get_tree().paused)
	assert_false(overlay.visible, "the HUD hides behind the book")
	await _press(&"inventory")
	assert_eq(_open_pages(), [BookPage.Page.HERO] as Array[BookPage.Page])
	await _press(&"talents")
	assert_eq(_open_pages(), [BookPage.Page.TALENTS] as Array[BookPage.Page])
	await _press(&"skill_page")
	assert_eq(_open_pages(), [BookPage.Page.SKILLS] as Array[BookPage.Page])
	assert_true(get_tree().paused, "still paused between pages")
	await _press(&"skill_page")
	assert_eq(_open_pages(), [] as Array[BookPage.Page])
	assert_false(get_tree().paused)
	assert_true(overlay.visible)


func test_turning_skips_a_missing_map() -> void:
	assert_null(_page(BookPage.Page.MAP), "only the open world has a map")
	await _press(&"quests")
	await _press(&"page_next")
	assert_eq(_open_pages(), [BookPage.Page.HERO] as Array[BookPage.Page])
	await _press(&"page_prev")
	assert_eq(_open_pages(), [BookPage.Page.QUESTS] as Array[BookPage.Page])
	assert_false(_page(BookPage.Page.QUESTS)._tabs[BookPage.Page.MAP].visible)


func test_another_menu_cannot_open_over_the_book() -> void:
	var stash: StashScreen = StashScreen.new()
	add_child_autofree(stash)
	await _press(&"quests")
	assert_false(stash.open())
	await _press(&"ui_cancel")
	assert_true(stash.open())
	await _press(&"quests")
	assert_eq(_open_pages(), [] as Array[BookPage.Page], "nor the book over the stash")
	stash.close()


func test_the_bag_scrolls_to_the_last_slot() -> void:
	hero.inventory.resize(BagSlots.MAX_SIZE)
	var bag: InventoryScreen = _page(BookPage.Page.HERO) as InventoryScreen
	await _press(&"quests")
	await _press(&"inventory")
	var last: int = hero.inventory.size() - 1
	assert_false(bag._bag_buttons[last].visible, "below the page at first")
	bag._on_bag_focus(last)
	var area: Rect2 = Rect2(
		InventoryScreen.GRID_ORIGIN,
		(
			Vector2(InventoryScreen.GRID_COLUMNS, InventoryScreen.GRID_ROWS)
			* InventoryScreen.GRID_PITCH
		)
	)
	assert_true(area.has_point(bag._bag_buttons[last].position))


func test_quests_ready_to_hand_in_come_first() -> void:
	for id: StringName in [&"elder_1_brood", &"elder_east"]:
		hero.quests.accept(QuestDB.get_quest(id))
	var brood: QuestData = QuestDB.get_quest(&"elder_1_brood")
	assert_eq(QuestScreen.active_quests(hero)[0], brood)
	var east: QuestData = QuestDB.get_quest(&"elder_east")
	hero.quests.active[&"elder_east"] = [east.objectives[0].count]
	assert_eq(QuestScreen.active_quests(hero)[0], east)
	var text: Array = QuestScreen.describe(east, hero).map(
		func(line: Array) -> String: return line[0]
	)
	assert_has(text, "Return to %s" % east.giver)
