extends GutTest
## Talents on a real Player, the two skill fixes that came with them, and the
## wheel screen by mouse, keyboard and gamepad.

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")
const POOL_SCRIPT: GDScript = preload("res://src/combat/projectiles/projectile_pool.gd")

var level: Node2D
var player: Player
var pool: ProjectilePool
var screen: TalentScreen
var _old_save_dir: String


func before_each() -> void:
	GameState.reseed(77)
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_wheel/"


func after_each() -> void:
	get_tree().paused = false
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir


func _make(class_id: StringName, talents: Array[StringName] = []) -> void:
	GameState.new_character(class_id)
	GameState.character.level = 30
	level = Node2D.new()
	add_child_autofree(level)
	pool = POOL_SCRIPT.new()
	pool.size = 150
	level.add_child(pool)
	player = PLAYER.instantiate()
	player.position = Vector2(100, 100)
	level.add_child(player)
	for id: StringName in talents:
		assert_true(player.character.talents.learn(_spot(id)), id)
	await wait_physics_frames(2)
	player.mana = player.max_mana()
	player.update_facing(Vector2.RIGHT)


func _spot(id: StringName) -> int:
	return TalentWheel.main().keys.find(id)


func _in_flight() -> int:
	return pool.size - pool.free_count()


# --- Skill fixes --------------------------------------------------------


func test_a_second_burst_does_not_cut_off_the_first() -> void:
	await _make(&"mage")
	player.mana = 100.0
	watch_signals(player.get_node(^"SkillEmitter3"))
	assert_true(player.skills.use(2), "Arcane Storm")
	await wait_physics_frames(2)
	assert_true(player.skills.use(0), "Ember Bolt")
	await wait_seconds(0.6)
	assert_gt(_in_flight(), 36, "all four rings and the bolt")


func test_dodging_keeps_a_running_guard() -> void:
	await _make(&"rogue")
	assert_true(player.skills.use(1), "Smoke Veil")
	player.state_machine.transition_to(&"Dodge")
	await wait_seconds(0.35)
	assert_ne(player.state_machine.get_current_name(), &"Dodge")
	assert_true(player.hurtbox.invulnerable, "still inside the veil's second")
	await wait_seconds(0.9)
	assert_false(player.hurtbox.invulnerable)


func test_a_guard_ending_mid_dodge_keeps_the_dodge_safe() -> void:
	await _make(&"warrior")
	player.guard(0.05, Color.WHITE)
	player.state_machine.transition_to(&"Dodge")
	await wait_physics_frames(6)
	assert_eq(player.state_machine.get_current_name(), &"Dodge")
	assert_true(player.hurtbox.invulnerable)


# --- Talents in play ----------------------------------------------------


func test_breakthrough_goes_farther_and_bursts_at_the_end() -> void:
	await _make(&"warrior", [&"warrior_breakthrough"])
	var start: float = player.global_position.x
	assert_true(player.skills.use(0))
	await wait_physics_frames(4)
	assert_eq(_in_flight(), 0, "not yet")
	await wait_seconds(0.25)
	assert_eq(_in_flight(), 8, "a ring where the rush ends")
	assert_gt(player.global_position.x - start, 85.0)


func test_rift_burst_fires_where_blink_lands() -> void:
	await _make(&"mage", [&"mage_rift_burst"])
	assert_true(player.skills.use(1))
	await wait_physics_frames(3)
	assert_eq(_in_flight(), 10)


func test_rallying_roar_heals_and_speeds_up() -> void:
	await _make(&"warrior", [&"warrior_rallying_roar"])
	player.health.current = 10
	var speed: float = player.stats.get_stat(&"move_speed")
	assert_true(player.skills.use(2))
	assert_eq(player.health.current, 10 + roundi(player.health.max_health * 0.15))
	assert_almost_eq(player.stats.get_stat(&"move_speed"), speed * 1.15, 0.01)
	assert_eq(player.skills.buff_left(&"battle_cry"), 12.0)


func test_sheltering_leaves_buffs_a_heal() -> void:
	await _make(&"druid", [&"druid_sheltering_leaves"])
	var defense: float = player.stats.get_stat(&"defense")
	assert_true(player.skills.use(1))
	assert_eq(player.stats.get_stat(&"defense"), defense + 3.0)


func test_afterwave_adds_a_weaker_wave() -> void:
	await _make(&"warrior", [&"arcane_afterwave"])
	assert_true(player.skills.use(1), "Quake")
	await wait_physics_frames(3)
	assert_eq(_in_flight(), 12)
	await wait_seconds(0.2)
	assert_gt(_in_flight(), 12, "the after-wave")


func test_capstones_cost_something() -> void:
	await _make(&"mage", [&"might_iron_vow", &"might_unmoved"])
	assert_eq(player.stats.get_stat(&"crit_chance"), 0.0)
	assert_almost_eq(player.hurtbox.damage_taken, 0.7, 0.001)
	player.start_dodge_cooldown()
	assert_almost_eq(player._dodge_cooldown_left, Player.DODGE_COOLDOWN * 2.0, 0.001)


func test_single_focus_seals_skill_one() -> void:
	await _make(&"mage", [&"arcane_single_focus"])
	assert_false(player.skills.is_unlocked(0))
	assert_eq(player.skills.block_reason(0), "Sealed by a talent")
	assert_lt(player.skills.skill(2).cooldown, 7.1)


func test_borrowed_hours_makes_skills_cost_mana() -> void:
	await _make(&"warrior", [&"arcane_borrowed_hours"])
	assert_eq(player.skills.skill(0).mana_cost, 4)
	assert_lt(player.skills.skill(1).cooldown, 5.3)


func test_bright_edge_follows_mana() -> void:
	await _make(&"mage", [&"arcane_bright_edge"])
	await wait_physics_frames(2)
	var high: float = player.stats.get_stat(&"magic")
	player.mana = 0.0
	await wait_physics_frames(2)
	assert_lt(player.stats.get_stat(&"magic"), high)


func test_heavier_hand_only_boosts_charged_attacks() -> void:
	await _make(&"warrior", [&"might_heavier_hand"])
	var before: float = player.spin_hitbox.power
	player.state_machine.transition_to(&"Attack", {"charged": true})
	assert_almost_eq(player.spin_hitbox.power, before * 1.25, 0.001)
	await wait_seconds(0.6)
	assert_eq(player.spin_hitbox.power, before)
	var volley: BulletPattern = GameState.get_class_data(&"ranger").charged_pattern
	assert_almost_eq(player.boosted_pattern(volley, true).power, 1.25, 0.001)
	assert_eq(player.boosted_pattern(volley, false).power, 1.0)


# --- The screen ---------------------------------------------------------


func _open_screen(class_id: StringName) -> void:
	GameState.new_character(class_id)
	GameState.character.level = 9
	screen = TalentScreen.new()
	add_child_autofree(screen)
	screen.open()
	await wait_process_frames(2)


func _press(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
	await wait_process_frames(3)


func test_keyboard_walks_to_a_talent_and_takes_it() -> void:
	await _open_screen(&"warrior")
	var talents: TalentBook = GameState.character.talents
	assert_eq(screen.view.spot, talents.wheel.start_of(&"warrior"))
	await _press(&"move_up")
	assert_ne(screen.view.spot, talents.wheel.start_of(&"warrior"))
	var spot: int = screen.view.spot
	await _press(&"ui_accept")
	assert_true(talents.has(spot))
	await _press(&"ui_accept")
	assert_false(talents.has(spot), "a second pick refunds")


func test_every_spot_can_be_reached_by_steps() -> void:
	await _open_screen(&"warrior")
	var seen: Dictionary[int, bool] = {screen.view.spot: true}
	var queue: Array[int] = [screen.view.spot]
	while not queue.is_empty():
		var from: int = queue.pop_back()
		for direction: Vector2 in TalentScreen.DIRECTIONS.values():
			screen.view.spot = from
			screen.view.step(direction)
			if not seen.has(screen.view.spot):
				seen[screen.view.spot] = true
				queue.append(screen.view.spot)
	for spot: int in screen.view.book.wheel.size():
		assert_true(seen.has(spot), screen.view.book.wheel.keys[spot])


func test_mouse_selects_then_takes() -> void:
	await _open_screen(&"mage")
	var talents: TalentBook = GameState.character.talents
	var door: int = _spot(&"arcane_door")
	var view: WheelView = screen.view
	var at: Vector2 = (
		view.size / 2.0
		+ (talents.wheel.positions[door] - talents.wheel.positions[view.spot]) * view._zoom
	)
	assert_eq(view.spot_at(at), door)
	view._click(at)
	assert_eq(view.spot, door)
	assert_false(talents.has(door), "the first click only looks")
	view._click(at)
	assert_true(talents.has(door))


func test_find_and_skill_page() -> void:
	await _open_screen(&"warrior")
	screen._on_find_changed("iron vow")
	assert_eq(screen.view.matches.size(), 1)
	screen._on_find_submitted("")
	assert_eq(screen.view.spot, _spot(&"might_iron_vow"))
	var skills: SkillScreen = SkillScreen.new()
	add_child_autofree(skills)
	screen.view.grab_focus()
	await _press(&"skill_1")
	assert_true(skills.is_open(), "key 1 turns to the skills")
	assert_false(screen.is_open())
	await _press(&"skill_1")
	assert_true(screen.is_open(), "and back")
	await _press(&"talents")
	assert_false(screen.is_open())


# --- Gamepad ------------------------------------------------------------


func test_a_trigger_pull_casts_once() -> void:
	await _make(&"warrior")
	watch_signals(player.skills)
	for value: float in [0.3, 0.6, 0.8, 1.0]:
		_pull(JOY_AXIS_TRIGGER_RIGHT, value)
		await wait_physics_frames(3)
	assert_gt(player.skills.buff_left(&"battle_cry"), 0.0, "right trigger: skill 3")
	_pull(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	await _open_screen(&"warrior")
	var zoom: float = screen.view._zoom
	for value: float in [0.6, 1.0]:
		_pull(JOY_AXIS_TRIGGER_LEFT, value)
		await wait_process_frames(3)
	assert_almost_eq(screen.view._zoom, zoom / WheelView.ZOOM_STEP, 0.001, "one zoom per pull")
	_pull(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await wait_process_frames(2)


func _pull(axis: JoyAxis, value: float) -> void:
	var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)
