extends SceneTree
## Bot for the side-view prototype: follows a scripted route through the
## Sunken Caverns with the real input actions (run, jump, attack, aim), fights
## what comes close and leaves through the exit door.
##   godot --headless --path . -s tools/autoplay_side.gd -- [seconds] [class id]
##   godot --path . -s tools/autoplay_side.gd --write-movie out.avi --fixed-fps 30 -- 40
## Saves go to user://autoplay_saves/. Prints a summary at the end.
## No game class names here (see the note in tools/autoplay.gd).

const SCENE: String = "res://src/sideview/levels/side_caverns.tscn"
const TILE: float = 16.0
## "to": run to that tile column. "jump": jump and steer to that column.
## "use": press interact.
const ROUTE: Array[Dictionary] = [
	{"to": 20.0},
	{"jump": 24.0},
	{"to": 26.3},
	{"jump": 30.5},
	{"jump": 36.5},
	{"jump": 42.5},
	{"jump": 47.0},
	{"to": 59.5},
	{"jump": 59.5},
	{"jump": 59.5},
	{"jump": 59.5},
	{"jump": 59.5},
	{"to": 64.4},
	{"jump": 68.5},
	{"to": 74.5},
	{"to": 96.5},
	{"use": true},
]
const FIGHT_RANGE: float = 34.0
const STEP_TIMEOUT: float = 6.0

var _duration: float = 40.0
var _time: float = 0.0
var _class_id: StringName = &"warrior"
var _step: int = 0
var _step_time: float = 0.0
var _jump_held: float = 0.0
var _attack_cooldown: float = 0.0
var _kills: int = 0
var _hits: int = 0
var _deaths: int = 0
var _skipped: int = 0
var _exited_at: float = -1.0
var _best_x: float = 0.0
var _resume: bool = false
var _trace: float = 0.0


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() > 0:
		_duration = float(args[0])
	if args.size() > 1:
		_class_id = StringName(args[1])
	root.get_node(^"SaveManager").set(&"save_dir", "user://autoplay_saves/")
	root.get_node(^"GameState").call(&"set_side_view", true)
	root.get_node(^"GameState").call(&"reseed", 4242)
	root.get_node(^"GameState").call(&"new_character", _class_id)
	change_scene_to_file(SCENE)
	await process_frame
	await process_frame
	var bus: Node = root.get_node(^"EventBus")
	bus.enemy_killed.connect(func(_e: Node, _p: Vector2) -> void: _kills += 1)
	bus.player_damaged.connect(func(_i: Object) -> void: _hits += 1)
	bus.player_died.connect(
		func() -> void:
			_deaths += 1
			_resume = true
	)


func _physics_process(delta: float) -> bool:
	_time += delta
	if _time >= _duration:
		_finish()
		return true
	if _exited_at >= 0.0:
		_release_all()
		return false
	var player: Node2D = get_first_node_in_group(&"player") as Node2D
	if player == null or player.get(&"health").call(&"is_dead"):
		_release_all()
		return false
	_best_x = maxf(_best_x, player.global_position.x)
	if _resume:
		_resume = false
		_resume_route(player.global_position.x / TILE)
	_trace += delta
	if _trace >= 2.0 and OS.get_environment("SIDE_TRACE") != "":
		_trace = 0.0
		print("  t=%.0f step=%d at=%s" % [_time, _step, (player.global_position / TILE).round()])
	_attack_cooldown -= delta
	if _jump_held > 0.0:
		_jump_held -= delta
		if _jump_held <= 0.0:
			_hold(&"jump", false)
	var health: Object = player.get(&"health")
	if health.current * 10 < health.max_health * 4 and _attack_cooldown <= 0.0:
		_tap(&"quick_potion")
		_attack_cooldown = 0.5
	var mid_jump: bool = _step < ROUTE.size() and ROUTE[_step].has("jump")
	if not (mid_jump and _step_time > 0.0 and _step_time < 1.0) and _fight(player):
		return false
	_follow_route(player, delta)
	return false


## Attacks an enemy in reach (aiming up/down when it is above/below).
func _fight(player: Node2D) -> bool:
	var best: Node2D = null
	for enemy: Node in get_nodes_in_group(&"enemies"):
		var e: Node2D = enemy as Node2D
		var offset: Vector2 = e.global_position - player.global_position
		if absf(offset.x) < FIGHT_RANGE and absf(offset.y) < FIGHT_RANGE:
			if (
				best == null
				or offset.length() < (best.global_position - player.global_position).length()
			):
				best = e
	if best == null:
		_hold(&"move_up", false)
		_hold(&"move_down", false)
		return false
	var offset: Vector2 = best.global_position - player.global_position
	if absf(offset.x) > 14.0:
		_set_run(signf(offset.x))
	else:
		_set_run(0.0)
		_face(offset.x)
	_hold(&"move_up", offset.y < -14.0)
	_hold(&"move_down", offset.y > 14.0 and not player.call(&"is_on_floor"))
	if _attack_cooldown <= 0.0:
		_attack_cooldown = 0.3
		_tap(&"attack")
	return true


func _follow_route(player: Node2D, delta: float) -> void:
	if _step >= ROUTE.size():
		_set_run(0.0)
		return
	_step_time += delta
	if _step_time > STEP_TIMEOUT:
		_skipped += 1
		_next()
		return
	var step: Dictionary = ROUTE[_step]
	var on_floor: bool = player.call(&"is_on_floor")
	if step.has("use"):
		_set_run(0.0)
		_tap(&"interact")
		_exited_at = _time
		return
	var target_x: float = float(step.get("to", step.get("jump", 0.0))) * TILE
	var dx: float = target_x - player.global_position.x
	if step.has("jump"):
		if _step_time < 0.05:
			_set_run(0.0)
			if on_floor:
				_hold(&"jump", true)
				_jump_held = 0.35
			return
		_set_run(signf(dx) if absf(dx) > 3.0 else 0.0)
		if on_floor and _step_time > 0.25 and absf(dx) < 10.0:
			_next()
		elif on_floor and _step_time > 0.6:
			_step_time = 0.0  # landed short: jump again
		return
	if absf(dx) > 3.0:
		_set_run(signf(dx))
	elif on_floor:
		_set_run(0.0)
		_next()


## After a respawn at a shrine: continue from the first step ahead of it.
func _resume_route(column: float) -> void:
	_step = ROUTE.size() - 1
	for i: int in ROUTE.size():
		var target: float = float(ROUTE[i].get("to", ROUTE[i].get("jump", 999.0)))
		if target >= column - 1.0:
			_step = i
			break
	_step_time = 0.0


func _next() -> void:
	_step += 1
	_step_time = 0.0


func _face(dx: float) -> void:
	_hold(&"move_right", dx > 0.0)
	_hold(&"move_left", dx < 0.0)
	_hold.call_deferred(&"move_right", false)
	_hold.call_deferred(&"move_left", false)


func _set_run(direction: float) -> void:
	_hold(&"move_right", direction > 0.5)
	_hold(&"move_left", direction < -0.5)


func _tap(action: StringName) -> void:
	_hold(action, true)
	_hold.call_deferred(action, false)


func _hold(action: StringName, pressed: bool) -> void:
	if Input.is_action_pressed(action) == pressed:
		return
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func _release_all() -> void:
	for action: StringName in [&"move_right", &"move_left", &"move_up", &"move_down", &"attack"]:
		_hold(action, false)


func _finish() -> void:
	_release_all()
	var player: Node2D = get_first_node_in_group(&"player") as Node2D
	var hp: String = "-"
	if player != null:
		hp = "%d/%d" % [player.get(&"health").current, player.get(&"health").max_health]
	print(
		(
			(
				"autoplay_side: class=%s time=%.1f exited_at=%.1f kills=%d hits=%d deaths=%d"
				% [_class_id, _time, _exited_at, _kills, _hits, _deaths]
			)
			+ (
				" step=%d/%d skipped=%d best_x=%.0f hp=%s"
				% [_step, ROUTE.size(), _skipped, _best_x / TILE, hp]
			)
		)
	)
	quit()
