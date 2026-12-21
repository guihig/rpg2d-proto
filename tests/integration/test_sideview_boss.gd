extends GutTest
## Side view, part 2: wall slide / wall jump (in the Den's chimney), the Brood
## Matron boss and the sealed exit, per-level checkpoints and where Continue
## starts.

const DEN: PackedScene = preload("res://src/sideview/levels/side_den.tscn")
const TILE: float = 16.0
## Inside the chimney (columns 13..15), well above its floor.
const CHIMNEY: Vector2 = Vector2(14.5 * TILE, 15.0 * TILE)

var level: SideLevel
var player: SidePlayer
var boss: Boss
var _save_dir: String


func before_each() -> void:
	_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_side_saves/"
	GameState.set_side_view(true)
	GameState.reseed(6)
	var character: Character = GameState.new_character(&"warrior")
	character.add_xp(150)


func after_each() -> void:
	for action: StringName in [&"move_right", &"move_left", &"jump", &"attack"]:
		_press(action, false)
	SaveManager.delete_save()
	GameState.set_side_view(false)
	SaveManager.save_dir = _save_dir


func _load_den() -> void:
	level = DEN.instantiate()
	add_child_autofree(level)
	await wait_physics_frames(3)
	player = level.player as SidePlayer
	boss = get_tree().get_first_node_in_group(Boss.BOSS_GROUP) as Boss


func _press(action: StringName, pressed: bool = true) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func _fight() -> Node:
	return boss.get_node(^"StateMachine/Fight")


func test_holding_into_a_wall_slides_slowly() -> void:
	await _load_den()
	player.global_position = CHIMNEY
	_press(&"move_left")
	await wait_seconds(0.5)
	assert_true(player.is_wall_sliding())
	assert_lte(player.movement.velocity.y, SidePlayer.WALL_SLIDE_SPEED + 1.0)


func test_wall_jump_kicks_away_and_up() -> void:
	await _load_den()
	player.global_position = CHIMNEY
	_press(&"move_left")
	await wait_seconds(0.3)
	var y: float = player.global_position.y
	_press(&"jump")
	await wait_physics_frames(3)
	assert_gt(player.movement.velocity.x, 50.0, "pushed right, away from the left wall")
	assert_lt(player.movement.velocity.y, -100.0)
	await wait_seconds(0.2)
	assert_lt(player.global_position.y, y - 20.0, "gained height")


func test_wall_jumps_climb_the_chimney() -> void:
	await _load_den()
	player.global_position = Vector2(14.5 * TILE, 20.0 * TILE)
	await wait_seconds(0.3)
	# Jump, drift to a wall, kick off it toward the other one, repeat.
	var toward: float = 1.0
	_press(&"jump")
	var jump_held: int = 12
	var jumps: int = 0
	for frame: int in 600:
		_press(&"move_right", toward > 0.0)
		_press(&"move_left", toward < 0.0)
		await wait_physics_frames(1)
		jump_held -= 1
		if jump_held == 0:
			_press(&"jump", false)
		if jump_held < -2 and player.is_on_wall_only():
			_press(&"jump")
			jump_held = 12
			jumps += 1
			toward = -toward
		if player.global_position.y < 7.0 * TILE:
			break
	_press(&"move_right", false)
	_press(&"move_left", false)
	assert_lt(player.global_position.y, 7.0 * TILE, "reached the top of the chimney")
	assert_gt(jumps, 3, "by wall jumping")


func test_boss_sleeps_until_the_player_comes_close() -> void:
	await _load_den()
	await wait_seconds(0.5)
	assert_false(boss.awake)
	player.global_position = boss.global_position + Vector2(-90, 0)
	await wait_seconds(0.3)
	assert_true(boss.awake)


func test_exit_is_sealed_until_the_boss_dies() -> void:
	await _load_den()
	var gate: TravelGate = level.get_node(^"World/Exit")
	assert_true(gate.locked)
	boss.wake()
	boss.health.take_damage(boss.health.max_health)
	await wait_physics_frames(2)
	assert_false(gate.locked)
	assert_true(GameState.character.has_flag(&"side_matron_defeated"))


func test_beaten_boss_stays_gone() -> void:
	GameState.character.set_flag(&"side_matron_defeated")
	await _load_den()
	await wait_physics_frames(2)
	assert_null(get_tree().get_first_node_in_group(Boss.BOSS_GROUP))
	assert_false((level.get_node(^"World/Exit") as TravelGate).locked)


func test_leap_lands_with_floor_shockwaves() -> void:
	await _load_den()
	player.global_position = boss.global_position + Vector2(-80, 0)
	await wait_seconds(1.5)  # roar
	var fight: Node = _fight()
	fight.set(&"attack", "leap")
	fight.call(&"_start_windup")
	var landed: bool = false
	var start_x: float = boss.global_position.x
	for i: int in 120:
		await wait_physics_frames(1)
		if fight.get(&"step") == 8:  # RECOVER
			landed = true
			break
	assert_true(landed)
	assert_lt(boss.global_position.x, start_x - 30.0, "jumped toward the player")
	await wait_physics_frames(3)
	var pool: ProjectilePool = ProjectilePool.find(get_tree())
	assert_lt(pool.free_count(), pool.size, "shockwave bullets on the floor")


func test_charge_into_a_wall_stuns_her() -> void:
	await _load_den()
	player.global_position = boss.global_position + Vector2(60, 0)
	await wait_seconds(1.5)
	player.global_position = Vector2(66.0 * TILE, 21.0 * TILE)
	var fight: Node = _fight()
	fight.set(&"attack", "charge")
	fight.call(&"_start_windup")
	var stunned: bool = false
	for i: int in 200:
		await wait_physics_frames(1)
		if fight.get(&"step") == 7:  # STUNNED
			stunned = true
			break
	assert_true(stunned)


func test_second_phase_at_half_health() -> void:
	await _load_den()
	player.global_position = boss.global_position + Vector2(-80, 0)
	await wait_seconds(1.5)
	boss.health.take_damage(boss.health.max_health / 2 + 5)
	await wait_seconds(0.3)
	assert_eq(boss.phase, 1)


func test_continue_starts_in_the_den_once_reached() -> void:
	assert_eq(GameState.start_scene(), GameState.SIDE_SCENE)
	await _load_den()
	assert_eq(GameState.start_scene(), GameState.SIDE_DEN_SCENE)


func test_checkpoint_from_another_level_is_ignored() -> void:
	GameState.side_checkpoint = Vector2(5000, 5000)
	GameState.side_checkpoint_level = GameState.SIDE_SCENE
	await _load_den()
	assert_lt(player.global_position.x, 10.0 * TILE, "starts at the Den's start")
	assert_eq(GameState.side_checkpoint, Vector2.INF)
