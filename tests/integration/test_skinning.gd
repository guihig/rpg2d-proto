extends GutTest
## The body a beast leaves: skinning it with `interact` held, how long it lies there,
## and the workbench's Patch page.

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")
const BOAR: PackedScene = preload("res://src/entities/enemies/thornback_boar.tscn")
const LURKER: PackedScene = preload("res://src/entities/enemies/bog_lurker.tscn")
const WISP: PackedScene = preload("res://src/entities/enemies/wisp.tscn")
const GNAWJAW: PackedScene = preload("res://src/entities/enemies/boss/gnawjaw.tscn")

var hero: Character
var player: Player
var world: Node2D
var _old_character: Character


func before_each() -> void:
	_old_character = GameState.character
	hero = GameState.new_character(&"warrior")
	hero.inventory.clear()
	world = Node2D.new()
	add_child_autofree(world)
	player = PLAYER.instantiate()
	world.add_child(player)


func after_each() -> void:
	Input.action_release(&"interact")
	get_tree().paused = false
	GameState.character = _old_character


func _seconds(time: float) -> void:
	await wait_physics_frames(ceili(time * Engine.physics_ticks_per_second))


## Kills one of `scene` beside the player; the body it leaves, or null.
func _slay(scene: PackedScene) -> Carcass:
	var enemy: Enemy = scene.instantiate()
	enemy.position = Vector2(16, 0)
	world.add_child(enemy)
	await wait_physics_frames(2)
	enemy.health.take_damage(99999)
	await wait_physics_frames(3)
	for node: Node in get_tree().get_nodes_in_group(&"gather_nodes"):
		if node is Carcass:
			return node
	return null


func test_a_beast_leaves_a_body_that_can_be_skinned() -> void:
	var body: Carcass = await _slay(BOAR)
	assert_not_null(body)
	if body == null:
		return
	assert_almost_eq(body.global_position.x, 16.0, 6.0)
	var picture: Sprite2D = body._sprite
	assert_true(picture.flip_v, "on its back")
	assert_eq(picture.texture.resource_path, EnemySheet.PATH)
	Input.action_press(&"interact")
	body._interactable.interact(player)
	assert_eq(player.state_machine.get_current_name(), &"Work")
	await _seconds(body.data.work_time * 1.2)
	assert_gt(hero.inventory.count_of(&"boar_hide"), 0)
	assert_eq(hero.skill_xp[&"skinning"], load("res://data/gathering/body_thornback_boar.tres").xp)
	assert_true(Audio.heard.has(&"skin_cut"))
	await _seconds(Carcass.SKINNED_FADE + 0.2)
	assert_false(is_instance_valid(body), "gone")


func test_a_body_lies_there_a_minute() -> void:
	var body: Carcass = await _slay(BOAR)
	assert_almost_eq(body.time_left, 60.0, 0.5)
	body.time_left = 0.05
	await _seconds(0.2)
	assert_false(body.can_pick())
	await _seconds(Carcass.FADE_TIME + 0.2)
	assert_false(is_instance_valid(body))


func test_a_low_skill_cannot_skin_a_lurker() -> void:
	var body: Carcass = await _slay(LURKER)
	Input.action_press(&"interact")
	body._interactable.interact(player)
	assert_ne(player.state_machine.get_current_name(), &"Work")
	assert_true(body.can_pick(), "still there")


func test_the_prompt_says_why_before_you_try() -> void:
	var body: Carcass = await _slay(LURKER)
	body._interactable.focused = true
	assert_eq(body._interactable.warning, "Needs Skinning 5 (you: 1)")
	body._interactable.focused = false
	assert_eq(body._interactable.warning, "")


func test_spirits_leave_nothing_and_a_boss_waits_longer() -> void:
	assert_null(await _slay(WISP))
	var body: Carcass = await _slay(GNAWJAW)
	assert_not_null(body)
	assert_eq(body.data.item.id, &"fine_hide")
	assert_gt(body.time_left, 300.0)
	assert_eq(body._sprite.texture.resource_path, BossSheet.path(&"gnawjaw"))


func test_the_workbench_patches_armor() -> void:
	hero.skill_xp[&"leatherworking"] = XpCurve.skill_xp_for_level(3)
	hero.inventory.add(ItemDB.get_item(&"boar_hide"), 2)
	var screen: CraftScreen = CraftScreen.new()
	add_child_autofree(screen)
	assert_true(screen.open_book(load("res://data/crafting/haven_workbench.tres")))
	assert_eq(screen.tab, CraftScreen.Tab.ARMOR)
	var seen: int = 0
	for tab: CraftScreen.Tab in CraftScreen.STATIONS[GearPatch.SKILL]:
		screen.turn_to(tab)
		seen += screen._recipes.size()
	assert_eq(seen, screen.book.recipes.size(), "every recipe is on one tab")
	await wait_process_frames(2)
	var first: Button = screen.get_viewport().gui_get_focus_owner() as Button
	first.pressed.emit()
	var patched: Array = hero.equipment.values().filter(
		func(s: ItemStack) -> bool: return s.patched
	)
	assert_eq(patched.size(), 1)
	assert_eq(hero.inventory.count_of(&"boar_hide"), 0)
	assert_string_contains(screen._message.text, "Patched")
	screen.close()
	assert_true(screen.open_book(load("res://data/crafting/haven_forge.tres")))
	assert_eq(screen.tab, CraftScreen.Tab.WEAPONS, "each station has a tab of its own")
	screen.close()
