extends GutTest
## Moving and attacking work together: attacks never root the player, and an
## attack pressed mid-swing is queued instead of lost.

const ROOM: PackedScene = preload("res://src/world/test_room.tscn")

var level: Level
var player: Player


func before_each() -> void:
	GameState.reseed(3)
	GameState.new_character(&"warrior")
	GameState.spawn_point = &"Default"
	level = ROOM.instantiate()
	add_child_autofree(level)
	await wait_physics_frames(2)
	player = level.player


func after_each() -> void:
	for action: StringName in [&"move_right", &"move_left", &"move_up", &"move_down", &"attack"]:
		Input.action_release(action)


func _press(action: StringName, pressed: bool = true) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func test_walking_continues_through_an_attack() -> void:
	Input.action_press(&"move_right")
	await wait_seconds(0.3)
	var speed: float = player.stats.get_stat(&"move_speed")
	player.facing = Vector2.LEFT
	player.state_machine.transition_to(&"Attack", {"charged": false})
	await wait_physics_frames(6)
	assert_eq(player.state_machine.current.name, &"Attack")
	assert_gt(player.velocity.x, speed * 0.75, "still walking right while slashing left")


func test_walking_while_charging() -> void:
	Input.action_press(&"move_right")
	await wait_seconds(0.3)
	var start: float = player.global_position.x
	_press(&"attack")
	await wait_seconds(0.4)
	assert_eq(player.state_machine.current.name, &"Charge")
	var speed: float = player.stats.get_stat(&"move_speed")
	assert_gt(player.global_position.x - start, speed * 0.4 * 0.6, "most of walking speed")
	_press(&"attack", false)


func test_attack_pressed_mid_swing_is_queued() -> void:
	_press(&"attack")
	await wait_physics_frames(2)
	_press(&"attack", false)
	await wait_physics_frames(3)
	assert_eq(player.state_machine.current.name, &"Attack")
	_press(&"attack")
	await wait_physics_frames(1)
	_press(&"attack", false)
	watch_signals(player.slash_hitbox)
	await wait_seconds(0.4)
	var state: StringName = player.state_machine.current.name
	assert_true(state == &"Attack" or state == &"Charge", "follow-up attack started: %s" % state)


func test_hero_looks_where_they_walk() -> void:
	var expected: Dictionary = {
		&"move_down": [HeroPieces.FRONT, false],
		&"move_up": [HeroPieces.BACK, false],
		&"move_right": [HeroPieces.SIDE, false],
		&"move_left": [HeroPieces.SIDE, true],
	}
	for action: StringName in expected:
		Input.action_press(action)
		await wait_seconds(0.2)
		var view: int = expected[action][0]
		var frame: int = player.sprite.frame - view * HeroMotion.FRAMES
		assert_between(
			frame,
			HeroMotion.WALK_FIRST,
			HeroMotion.WALK_FIRST + HeroMotion.WALK_COUNT - 1,
			"%s shows a walk frame of its own view" % action
		)
		assert_eq(player.sprite.flip_h, expected[action][1], "%s mirrored" % action)
		Input.action_release(action)
		await wait_physics_frames(3)
