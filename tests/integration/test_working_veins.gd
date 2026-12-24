extends GutTest
## Holding `interact` at a vein (the player's Work state), what stops it, the veins
## of the dungeons, the materials page and the forge's bench.

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")
const VEIN: GatherData = preload("res://data/gathering/iron_vein.tres")
const BURROWS: PackedScene = preload("res://src/world/dungeons/burrows.tscn")

var hero: Character
var player: Player
var vein: GatherNode
var _old_character: Character
var _old_dir: String


func before_each() -> void:
	_old_character = GameState.character
	_old_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_%d/" % randi()
	hero = GameState.new_character(&"warrior")
	hero.inventory.clear()


func after_each() -> void:
	Input.action_release(&"interact")
	Input.action_release(&"move_left")
	get_tree().paused = false
	SaveManager.delete_save()
	DirAccess.remove_absolute(SaveManager.save_dir)
	SaveManager.save_dir = _old_dir
	GameState.character = _old_character


func _stand_at_a_vein() -> void:
	var world: Node2D = Node2D.new()
	add_child_autofree(world)
	player = PLAYER.instantiate()
	world.add_child(player)
	vein = GatherNode.new()
	vein.data = VEIN
	vein.position = Vector2(16, 0)
	world.add_child(vein)
	await wait_physics_frames(3)


func _hold() -> void:
	Input.action_press(&"interact")
	vein.get_node(^".").get("_interactable").interact(player)


func _seconds(time: float) -> void:
	await wait_physics_frames(ceili(time * Engine.physics_ticks_per_second))


func test_holding_works_the_vein_down() -> void:
	await _stand_at_a_vein()
	_hold()
	assert_eq(player.state_machine.get_current_name(), &"Work")
	assert_gt(player.facing.x, 0.9, "faces it")
	await _seconds(VEIN.work_time * 0.6)
	assert_true(vein.is_ready(), "not yet")
	assert_eq(hero.inventory.count_of(&"iron_ore"), 0)
	await _seconds(VEIN.work_time * 0.6)
	assert_false(vein.is_ready())
	assert_gt(hero.inventory.count_of(&"iron_ore"), 0)
	assert_eq(hero.skill_xp[&"mining"], VEIN.xp)
	assert_ne(player.state_machine.get_current_name(), &"Work")
	assert_true(Audio.heard.has(&"mine_strike"), "the pickaxe rings")


func test_letting_go_walking_or_a_hit_stops_it() -> void:
	await _stand_at_a_vein()
	for how: String in ["release", "walk", "hit"]:
		_hold()
		await _seconds(0.4)
		assert_eq(player.state_machine.get_current_name(), &"Work", how)
		match how:
			"release":
				Input.action_release(&"interact")
			"walk":
				Input.action_press(&"move_left")
			"hit":
				player.state_machine.transition_to(&"Hurt")
		await wait_physics_frames(3)
		assert_ne(player.state_machine.get_current_name(), &"Work", how)
		Input.action_release(&"move_left")
		await _seconds(VEIN.work_time)
		assert_true(vein.is_ready(), "%s: nothing taken" % how)
		player.global_position = Vector2.ZERO


func test_a_vein_too_hard_is_refused_at_once() -> void:
	await _stand_at_a_vein()
	vein.data = load("res://data/gathering/obsidian_vein.tres")
	_hold()
	assert_ne(player.state_machine.get_current_name(), &"Work")


func test_dungeon_veins_are_there_once_a_run() -> void:
	GameState.spawn_point = &"Default"
	var burrows: OpenDungeon = BURROWS.instantiate()
	add_child(burrows)
	await wait_physics_frames(2)
	var rich: GatherNode = burrows.get_node(^"World/Vein1")
	assert_between(rich.harvest(hero), 3, 5)
	rich.regrow_now()
	assert_false(rich.is_ready(), "it doesn't grow back")
	burrows.free()
	burrows = BURROWS.instantiate()
	add_child(burrows)
	await wait_physics_frames(2)
	assert_false((burrows.get_node(^"World/Vein1") as GatherNode).is_ready(), "same run")
	assert_true((burrows.get_node(^"World/Vein2") as GatherNode).is_ready())
	burrows.free()
	hero.dungeon_runs.start_new(&"burrows")
	burrows = BURROWS.instantiate()
	add_child_autofree(burrows)
	await wait_physics_frames(2)
	assert_true((burrows.get_node(^"World/Vein1") as GatherNode).is_ready(), "a new run")


func test_the_bag_page_flips_to_the_materials() -> void:
	await _stand_at_a_vein()
	var page: InventoryScreen = load("res://src/ui/inventory/inventory_screen.tscn").instantiate()
	add_child_autofree(page)
	hero.inventory.add(VEIN.item, 99 * 60)
	assert_true(page.open())
	var event: InputEventAction = InputEventAction.new()
	event.action = &"pouch"
	event.pressed = true
	page._unhandled_input(event)
	await wait_process_frames(2)
	assert_eq(page._shown(), hero.inventory.pouch)
	assert_eq(page._focused_stack(hero).item, VEIN.item)
	page.close()


func test_the_forge_improves_gear() -> void:
	var screen: CraftScreen = CraftScreen.new()
	add_child_autofree(screen)
	hero.inventory.add(ItemDB.get_item(&"iron_bar"), 1)
	hero.add_gold(10)
	assert_true(screen.open_book(load("res://data/crafting/haven_forge.tres")))
	var seen: int = 0
	for tab: CraftScreen.Tab in CraftScreen.STATIONS[GearWork.SKILL]:
		screen.turn_to(tab)
		seen += screen._recipes.size()
	assert_eq(seen, screen.book.recipes.size(), "every recipe is on one tab")
	assert_eq(screen.tab, CraftScreen.Tab.IMPROVE)
	await wait_process_frames(2)
	var first: Button = screen.get_viewport().gui_get_focus_owner() as Button
	first.pressed.emit()
	var steps: Array = hero.equipment.values().map(func(s: ItemStack) -> int: return s.upgrade)
	assert_eq(steps.count(1), 1, "one piece worn got better")
	assert_string_contains(first.text, "+1")
	screen.close()
