extends SceneTree
## Bot for the side-view prototype: follows a scripted route through each
## level with the real input actions (run, jump, wall jump, attack, aim),
## fights what comes close, beats the Brood Matron and leaves.
##   godot --headless --path . -s tools/autoplay_side.gd -- [seconds] [class] [den]
## "den" starts in the Matron's Den with a level 4 character; otherwise it
## starts in the Sunken Caverns at level 1 and walks into the Den.
##   godot --path . -s tools/autoplay_side.gd --write-movie out.avi --fixed-fps 30 -- 40
## Saves go to user://autoplay_saves/. Prints a summary at the end.
## No game class names here (see the note in tools/autoplay.gd).

const CAVERNS: String = "res://src/sideview/levels/side_caverns.tscn"
const DEN: String = "res://src/sideview/levels/side_den.tscn"
const TILE: float = 16.0
## Steps: "to" run to a tile column. "jump" jump and steer to a column.
## "climb" wall-jump up until above that row. "boss" fight until it is dead.
## "use" press interact.
const ROUTES: Dictionary = {
	CAVERNS:
	[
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
		{"to": 93.5},
		{"jump": 96.5},
		{"use": true},
	],
	DEN:
	[
		{"to": 14.5},
		{"climb": 5.3},
		{"to": 24.0},
		{"to": 34.0},
		{"boss": true},
		{"to": 66.0},
		{"use": true},
	],
}
const FIGHT_RANGE: float = 34.0
const STEP_TIMEOUT: float = 6.0
const BOSS_TIMEOUT: float = 120.0
const RANGED_MIN: float = 60.0
const RANGED_MAX: float = 110.0
## Arena edges (tile columns) in the Den, for backing off.
const ARENA_LEFT: float = 34.0
const ARENA_RIGHT: float = 65.0
## Boss fight-state steps (side_boss_fight.gd Step enum).
const BOSS_WINDUP: int = 3
const BOSS_AIRBORNE: int = 4
const BOSS_CHARGE: int = 5
const BOSS_RECOVER: int = 8

var _duration: float = 40.0
var _time: float = 0.0
var _class_id: StringName = &"warrior"
var _scene: String = ""
var _route: Array = []
var _step: int = 0
var _step_time: float = 0.0
var _jump_held: float = 0.0
var _attack_cooldown: float = 0.0
var _climb_dir: float = 1.0
var _boss_step: int = -1
var _kills: int = 0
var _hits: int = 0
var _deaths: int = 0
var _skipped: int = 0
var _boss_dead_at: float = -1.0
var _exited_at: float = -1.0
var _best_x: float = 0.0
var _resume: bool = false
var _trace: float = 0.0
var _held: Dictionary = {}
var _ranged: bool = false
var _boss_hits: int = 0
var _boss_damage: int = 0


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() > 0:
		_duration = float(args[0])
	if args.size() > 1:
		_class_id = StringName(args[1])
	var den: bool = args.size() > 2 and args[2] == "den"
	root.get_node(^"SaveManager").set(&"save_dir", "user://autoplay_saves/")
	root.get_node(^"GameState").call(&"set_side_view", true)
	root.get_node(^"GameState").call(&"reseed", 4242)
	var character: Object = root.get_node(^"GameState").call(&"new_character", _class_id)
	_ranged = character.get(&"class_data").get(&"attack_style") == 1
	if den:
		character.call(&"add_xp", 150)
	change_scene_to_file(DEN if den else CAVERNS)
	await process_frame
	await process_frame
	var bus: Node = root.get_node(^"EventBus")
	bus.enemy_killed.connect(
		func(e: Node, _p: Vector2) -> void:
			_kills += 1
			if e.is_in_group(&"boss"):
				_boss_dead_at = _time
	)
	bus.player_damaged.connect(func(_i: Object) -> void: _hits += 1)
	bus.enemy_damaged.connect(_on_enemy_damaged)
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
	var player: Node2D = _live_player()
	if player == null:
		_release_all()
		return false
	_best_x = maxf(_best_x, player.global_position.x)
	if _resume:
		_resume = false
		_resume_route(player.global_position.x / TILE)
	_trace += delta
	if _trace >= 2.0 and OS.get_environment("SIDE_TRACE") != "":
		_trace = 0.0
		var at: Vector2 = (player.global_position / TILE).round()
		print("  t=%.0f %s step=%d at=%s" % [_time, _scene.get_file(), _step, at])
	_attack_cooldown -= delta
	if _jump_held > 0.0:
		_jump_held -= delta
		if _jump_held <= 0.0:
			_hold(&"jump", false)
	var health: Object = player.get(&"health")
	if health.current * 10 < health.max_health * 4 and _attack_cooldown <= 0.0:
		_tap(&"quick_potion")
		_attack_cooldown = 0.5
	var step: Dictionary = _route[_step] if _step < _route.size() else {}
	if step.has("boss"):
		_fight_boss(player, delta)
		return false
	var busy: bool = step.has("climb") or (step.has("jump") and _step_time < 1.0)
	if not busy and _fight(player):
		return false
	_follow_route(player, delta)
	return false


## The player if the bot should drive it this frame (tracks level changes).
func _live_player() -> Node2D:
	if _exited_at >= 0.0 or current_scene == null:
		return null
	if current_scene.scene_file_path != _scene:
		_scene = current_scene.scene_file_path
		if not ROUTES.has(_scene):
			_exited_at = _time  # left the last level (back on the title screen)
			return null
		_route = ROUTES[_scene]
		_step = 0
		_step_time = 0.0
	var player: Node2D = get_first_node_in_group(&"player") as Node2D
	if player == null or player.get(&"health").call(&"is_dead"):
		return null
	return player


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
	_strike(player, best, 14.0)
	return true


## Walks into reach of `target` and swings at it (up/down when needed).
func _strike(player: Node2D, target: Node2D, reach: float) -> void:
	var offset: Vector2 = target.global_position - player.global_position
	if absf(offset.x) > reach:
		_set_run(signf(offset.x))
	else:
		_set_run(0.0)
		_face(offset.x)
	_hold(&"move_up", offset.y < -18.0)
	_hold(&"move_down", offset.y > 14.0 and not player.call(&"is_on_floor"))
	if _attack_cooldown <= 0.0:
		_attack_cooldown = 0.3
		_tap(&"attack")


## The Matron: stay close and swing; jump her charge and the landing
## shockwaves; when above her, slash down to bounce.
func _fight_boss(player: Node2D, delta: float) -> void:
	_step_time += delta
	var boss: Node2D = get_first_node_in_group(&"boss") as Node2D
	if boss == null or boss.get(&"health").call(&"is_dead") or _step_time > BOSS_TIMEOUT:
		_hold(&"move_up", false)
		_hold(&"move_down", false)
		_next()
		return
	var fight: Node = boss.get_node(^"StateMachine/Fight")
	var boss_step: int = fight.get(&"step")
	var attack: String = fight.get(&"attack")
	var dx: float = boss.global_position.x - player.global_position.x
	var on_floor: bool = player.call(&"is_on_floor")
	var danger: bool = false
	if boss_step == BOSS_CHARGE and absf(dx) < 70.0 and signf(-dx) == signf(boss.velocity.x):
		danger = true
	if boss_step == BOSS_WINDUP and attack == "charge" and absf(dx) < 40.0:
		danger = true
	if boss_step == BOSS_RECOVER and _boss_step == BOSS_AIRBORNE and attack == "leap":
		danger = true  # just landed: shockwaves on the floor
	_boss_step = boss_step
	if boss_step == BOSS_CHARGE and absf(dx) < 46.0 and player.call(&"can_dash"):
		_set_run(signf(dx))
		_tap(&"dash")  # dash through her (i-frames)
		return
	if danger and on_floor and _jump_held <= 0.0:
		_hold(&"jump", true)
		_jump_held = 0.35
	if _ranged:
		_shoot_from_range(player, dx)
	else:
		_strike(player, boss, 22.0)


## Ranged classes keep 60..110 px away (backing off toward the open side)
## and shoot while facing her.
func _shoot_from_range(player: Node2D, dx: float) -> void:
	_hold(&"move_up", false)
	_hold(&"move_down", false)
	var x: float = player.global_position.x / TILE
	if absf(dx) < RANGED_MIN:
		var away: float = -signf(dx) if dx != 0.0 else 1.0
		if (away < 0.0 and x < ARENA_LEFT) or (away > 0.0 and x > ARENA_RIGHT):
			away = -away  # cornered: run past her (jumping)
			if player.call(&"is_on_floor") and _jump_held <= 0.0:
				_hold(&"jump", true)
				_jump_held = 0.35
		_set_run(away)
		return
	if absf(dx) > RANGED_MAX:
		_set_run(signf(dx))
	else:
		_set_run(0.0)
		_face(dx)
	if _attack_cooldown <= 0.0:
		_attack_cooldown = 0.3
		_tap(&"attack")


func _follow_route(player: Node2D, delta: float) -> void:
	if _step >= _route.size():
		_set_run(0.0)
		return
	_step_time += delta
	var step: Dictionary = _route[_step]
	if _step_time > STEP_TIMEOUT and not step.has("climb"):
		_skipped += 1
		_next()
		return
	var on_floor: bool = player.call(&"is_on_floor")
	if step.has("use"):
		# Keep pressing until the door takes us away (the scene changes).
		_set_run(0.0)
		if fmod(_step_time, 0.4) < delta:
			_tap(&"interact")
		_step_time = minf(_step_time, 1.0)
		return
	if step.has("climb"):
		_climb(player, float(step.climb))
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


## Wall-jump up a shaft: hold toward a wall, kick off it, switch sides.
## Done once above `row` while heading right (toward the way out).
func _climb(player: Node2D, row: float) -> void:
	var heading_right: bool = player.get(&"movement").velocity.x > 0.0
	if player.global_position.y < row * TILE and heading_right:
		_set_run(0.0)
		_next()
		return
	_set_run(_climb_dir)
	var on_floor: bool = player.call(&"is_on_floor")
	if _jump_held > 0.0:
		return
	if on_floor or player.call(&"is_on_wall_only"):
		_hold(&"jump", true)
		_jump_held = 0.2
		if not on_floor:
			_climb_dir = -_climb_dir


## After a respawn at a shrine: continue from the first step ahead of it.
func _resume_route(column: float) -> void:
	_step = maxi(0, _route.size() - 1)
	for i: int in _route.size():
		var step: Dictionary = _route[i]
		if step.has("boss") or step.has("climb"):
			if column >= 20.0 and step.has("climb"):
				continue
			_step = i
			break
		var target: float = float(step.get("to", step.get("jump", 999.0)))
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


## Tracks what the bot holds itself: Input lags a frame behind parsed events.
func _hold(action: StringName, pressed: bool) -> void:
	if _held.get(action, false) == pressed:
		return
	_held[action] = pressed
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func _release_all() -> void:
	for action: StringName in [
		&"move_right", &"move_left", &"move_up", &"move_down", &"attack", &"jump"
	]:
		_hold(action, false)


func _on_enemy_damaged(info: Object) -> void:
	var target: Node = get_first_node_in_group(&"boss")
	if target != null and target.get(&"awake"):
		_boss_hits += 1
		_boss_damage += int(info.get(&"amount"))


func _finish() -> void:
	_release_all()
	var player: Node2D = get_first_node_in_group(&"player") as Node2D
	var hp: String = "-"
	var level: String = "-"
	if player != null:
		hp = "%d/%d" % [player.get(&"health").current, player.get(&"health").max_health]
		level = str(player.get(&"character").get(&"level"))
	var boss: Node = get_first_node_in_group(&"boss")
	var boss_hp: String = "-"
	if boss != null:
		boss_hp = "%d/%d" % [boss.get(&"health").current, boss.get(&"health").max_health]
	print(
		(
			(
				"autoplay_side: class=%s time=%.1f level=%s exited_at=%.1f boss_dead_at=%.1f"
				% [_class_id, _time, level, _exited_at, _boss_dead_at]
			)
			+ " kills=%d hits=%d deaths=%d" % [_kills, _hits, _deaths]
			+ (
				" scene=%s step=%d/%d skipped=%d"
				% [_scene.get_file(), _step, _route.size(), _skipped]
			)
			+ " hp=%s boss_hp=%s" % [hp, boss_hp]
			+ " boss_fight_hits=%d dmg=%d" % [_boss_hits, _boss_damage]
		)
	)
	quit()
