extends GutTest
## Side-view prototype: gravity, jumping, dashing, the pogo bounce, spikes,
## shrines, ground enemies and the separate save slot.

const LEVEL: PackedScene = preload("res://src/sideview/levels/side_caverns.tscn")
const TILE: float = 16.0

var level: SideLevel
var player: SidePlayer
var _save_dir: String


func before_each() -> void:
	_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_side_saves/"
	GameState.set_side_view(true)
	GameState.reseed(5)
	GameState.new_character(&"warrior")
	level = LEVEL.instantiate()
	add_child_autofree(level)
	await wait_physics_frames(3)
	player = level.player as SidePlayer


func after_each() -> void:
	for action: StringName in [&"move_right", &"move_left", &"jump", &"dash", &"attack"]:
		_press(action, false)
	SaveManager.delete_save()
	GameState.set_side_view(false)
	SaveManager.save_dir = _save_dir


func _press(action: StringName, pressed: bool = true) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


## Holds jump for `hold` seconds and returns how high the player rose.
func _jump_height(hold: float) -> float:
	await wait_seconds(0.3)
	var ground: float = player.global_position.y
	var top: float = ground
	_press(&"jump")
	var time: float = 0.0
	while time < 0.9:
		await wait_physics_frames(1)
		time += get_physics_process_delta_time()
		if time >= hold:
			_press(&"jump", false)
		top = minf(top, player.global_position.y)
	return ground - top


func test_side_mode_uses_its_own_save_slot() -> void:
	assert_eq(SaveManager.slot, "side_1")
	assert_eq(GameState.start_scene(), GameState.SIDE_SCENE)
	GameState.set_side_view(false)
	assert_eq(SaveManager.slot, "slot_1")
	assert_eq(GameState.start_scene(), GameState.HUB_SCENE)
	GameState.set_side_view(true)


func test_player_stands_on_the_ground() -> void:
	await wait_seconds(0.3)
	assert_true(player.is_on_floor())
	var y: float = player.global_position.y
	await wait_seconds(0.3)
	assert_almost_eq(player.global_position.y, y, 0.5, "gravity does not sink into the floor")


func test_full_jump_clears_three_tiles() -> void:
	var height: float = await _jump_height(1.0)
	assert_gt(height, 3.0 * TILE)
	assert_lt(height, 4.0 * TILE)


func test_short_tap_jumps_lower() -> void:
	var height: float = await _jump_height(0.06)
	assert_gt(height, 4.0)
	assert_lt(height, 2.5 * TILE, "well under a full jump")


func test_one_dash_in_the_air() -> void:
	await wait_seconds(0.3)
	_press(&"jump")
	await wait_physics_frames(8)
	assert_false(player.is_on_floor())
	assert_true(player.can_dash())
	var x: float = player.global_position.x
	_press(&"dash")
	await wait_physics_frames(3)
	_press(&"dash", false)
	assert_eq(player.state_machine.current.name, &"Dodge")
	assert_true(player.hurtbox.is_invulnerable(), "dash has i-frames")
	await wait_seconds(0.2)
	assert_gt(player.global_position.x - x, 25.0, "dash moves ahead")
	assert_false(player.can_dash(), "only one dash until landing")
	_press(&"jump", false)


func test_down_slash_hit_bounces_up() -> void:
	player.global_position += Vector2(0, -40)
	await wait_physics_frames(2)
	player.facing = Vector2.DOWN
	player.slash_hitbox.hit.emit(null, DamageInfo.create(1, &"player"))
	assert_lt(player.movement.velocity.y, -200.0)


func test_attack_aims_up_with_w() -> void:
	await wait_seconds(0.2)
	_press(&"move_up")
	await wait_physics_frames(1)
	player.state_machine.transition_to(&"Attack", {"charged": false})
	await wait_physics_frames(1)
	assert_eq(player.facing, Vector2.UP)
	_press(&"move_up", false)


func test_spikes_hurt_and_return_to_safe_ground() -> void:
	# Stand on the block left of the spike pit, then walk off its edge.
	player.global_position = Vector2(24.5 * TILE, 15.0 * TILE)
	await wait_seconds(0.5)
	var safe: Vector2 = player.safe_position
	assert_almost_eq(safe.x, 24.5 * TILE, 2.0)
	var hp: int = player.health.current
	_press(&"move_right")
	await wait_seconds(0.5)
	_press(&"move_right", false)
	await wait_seconds(0.9)
	assert_lt(player.health.current, hp)
	assert_lt(player.global_position.x, 28.0 * TILE, "back at the block")
	assert_lt(player.global_position.y, 16.0 * TILE, "on top of it, not in the pit")


func test_shrine_sets_checkpoint_and_heals() -> void:
	player.health.take_damage(10)
	var shrine: SideCheckpoint = level.get_node(^"World/Shrine1")
	player.global_position = shrine.global_position + Vector2(0, -10)
	await wait_physics_frames(4)
	assert_eq(GameState.side_checkpoint, shrine.global_position)
	assert_eq(player.health.current, player.health.max_health)


func test_ground_spider_patrols_without_falling_off() -> void:
	var spider: Enemy = level.get_node(^"World/Enemies/Spider2")
	var start_y: float = spider.global_position.y
	await wait_seconds(0.5)
	start_y = spider.global_position.y
	var xs: Array[float] = []
	for i: int in 30:
		await wait_seconds(0.1)
		xs.append(spider.global_position.x)
	assert_almost_eq(spider.global_position.y, start_y, 1.0, "stays on its floor")
	assert_gt(xs.max() - xs.min(), 16.0, "it walks")
