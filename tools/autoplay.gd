extends SceneTree
## Bot that plays the test room through the real input actions, for smoke tests
## and recordings (it presses the same actions a player would).
##   godot --path . -s tools/autoplay.gd -- [secs] [class] [hub|boss|burrows|hollow|wood|mire|ridge]
## With "boss" it starts in the Warden's raid arena (the Warden is level 9) with a
## level 8 character (or the level given as "lv<N>")
## wearing the Wisp Echo (add "noecho" to fight without it). The bot spends
## talent points as it levels and uses the Echo when enemies are close.
## With "hub" it starts in Haven: talks to the elder, buys at the merchant, uses
## the stash, crafts twice at the forge, then walks out of the south gate along
## the road through Hearthmeadow to the Burrows cave and fights inside.
## With "burrows" or "hollow" it starts at that dungeon's entrance.
## With "wood" it starts at Thornwatch in Whisperwood with a level 4
## character and hunts the camps around (walking to the next camp when none
## are awake near it). "mire" does the same in Mirefen from Mirestead with a
## level 6 character, "ridge" on Ashen Ridge from Emberwatch at level 8.
##   godot --path . -s tools/autoplay.gd --write-movie out.avi --fixed-fps 30 -- 15 mage
## Saves go to user://autoplay_saves/ so a real save is never touched.
## Prints a summary at the end.
## NOTE: no game class names (Player, Enemy…) in this file. In -s mode this script
## compiles before the autoloads exist, and referencing classes that use them
## (EventBus, GameState…) would fail to compile. Use groups + duck typing.

const SCENE: String = "res://src/world/test_room.tscn"
const HUB_SCENE: String = "res://src/world/overworld/overworld.tscn"
## Scripted town visit: walk to a point, tap an action, or wait.
const HUB_TOUR: Array[Dictionary] = [
	{"to": Vector2(216, 186)},
	{"tap": &"interact", "wait": 1.6},
	{"tap": &"interact", "wait": 1.6},
	{"tap": &"interact", "wait": 1.0},
	{"to": Vector2(88, 118)},
	{"tap": &"interact", "wait": 1.0},
	{"tap": &"ui_down", "wait": 0.6},
	{"tap": &"ui_accept", "wait": 1.2},
	{"tap": &"ui_cancel", "wait": 0.4},
	{"to": Vector2(200, 150)},
	{"to": Vector2(440, 150)},
	{"to": Vector2(450, 134)},
	{"tap": &"interact", "wait": 1.0},
	{"tap": &"ui_accept", "wait": 1.2},
	{"tap": &"ui_cancel", "wait": 0.4},
	# The forge (left of Tovin): craft the first recipe twice.
	{"to": Vector2(382, 112)},
	{"tap": &"interact", "wait": 1.2},
	{"tap": &"ui_accept", "wait": 1.5},
	{"tap": &"ui_accept", "wait": 1.5},
	{"tap": &"ui_cancel", "wait": 0.4},
	# Out of the south gate and along the road to the Burrows (cells ×16 + 8).
	{"to": Vector2(240, 150)},
	{"to": Vector2(240, 472)},
	{"to": Vector2(488, 520)},
	{"to": Vector2(648, 648)},
	{"to": Vector2(792, 648)},
	{"to": Vector2(792, 616)},
	{"tap": &"interact", "wait": 1.5},
]
## Open-world hunts: mode -> [character level, zone rect (cells), start marker].
const HUNTS: Dictionary = {
	"wood": [4, Rect2(-33, -96, 96, 72), &"WaystoneThornwatch"],
	"mire": [6, Rect2(63, -24, 96, 72), &"WaystoneMirestead"],
	"ridge": [8, Rect2(63, -96, 96, 72), &"WaystoneEmberwatch"],
}
const SPIN_EVERY: float = 3.5
const CHARGE_TIME: float = 0.55

var _duration: float = 15.0
var _time: float = 0.0
var _attack_timer: float = 0.0
var _spin_timer: float = 2.0
var _charging: float = -1.0
var _kills: int = 0
var _boss_awake_at: float = -1.0
var _boss_dead_at: float = -1.0
var _hits_taken: int = 0
var _dodges: int = 0
var _potions: int = 0
var _echoes: int = 0
var _crafted: Array[String] = []
var _deaths: int = 0
var _max_minions_seen: int = 0
var _class_id: StringName = &"warrior"
var _ranged: bool = false
var _bag_shown: bool = false
var _tour: Array[Dictionary] = []
var _tour_wait: float = 0.0
## Dungeon navigation: waypoints along the L-shaped corridors.
var _route: Array[Vector2] = []
var _room_index: int = 0
var _level: Node
var _exiting: bool = false
## Open-world hunting ("wood"): camps already visited, and a stuck check.
var _hunt: bool = false
## Where the hunted camps are (map pixels).
var _hunt_area: Rect2 = Rect2()
var _visited: Array[Node] = []
var _last_spot: Vector2 = Vector2.ZERO
var _stuck_timer: float = 0.0
var _sidestep: float = 0.0
var _stuck_count: int = 0


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() > 0:
		_duration = float(args[0])
	if args.size() > 1:
		_class_id = StringName(args[1])
	root.get_node(^"SaveManager").set(&"save_dir", "user://autoplay_saves/")
	root.get_node(^"GameState").call(&"reseed", 4242)
	var character: Object = root.get_node(^"GameState").call(&"new_character", _class_id)
	_ranged = character.get(&"class_data").get(&"attack_style") == 1
	if args.size() > 2 and args[2] == "boss":
		var target_level: int = 8
		for arg: String in args:
			if arg.begins_with("lv"):
				target_level = int(arg.substr(2))
		_level_up(character, target_level)
		if not "noecho" in args:
			var echo: Resource = load("res://data/items/wisp_echo.tres")
			character.get(&"equipment")[echo.get(&"slot")] = ItemStack.new(echo, 1)
		change_scene_to_file("res://src/world/dungeons/heart.tscn")
	elif args.size() > 2 and args[2] == "hub":
		_tour = HUB_TOUR.duplicate()
		character.call(&"add_gold", 100)
		var bag: Object = character.get(&"inventory")
		bag.call(&"add", load("res://data/items/iron_ore.tres"), 10)
		bag.call(&"add", load("res://data/items/spider_silk.tres"), 6)
		change_scene_to_file(HUB_SCENE)
	elif args.size() > 2 and HUNTS.has(args[2]):
		_hunt = true
		var hunt: Array = HUNTS[args[2]]
		_level_up(character, hunt[0])
		_hunt_area = Rect2((hunt[1] as Rect2).position * 16.0, (hunt[1] as Rect2).size * 16.0)
		root.get_node(^"GameState").set(&"spawn_point", hunt[2])
		change_scene_to_file(HUB_SCENE)
	elif args.size() > 2 and args[2] in ["burrows", "hollow"]:
		change_scene_to_file("res://src/world/dungeons/%s.tscn" % args[2])
	else:
		change_scene_to_file(SCENE)
	await process_frame
	await process_frame
	root.get_node(^"EventBus").enemy_killed.connect(
		func(e: Node, _p: Vector2) -> void:
			_kills += 1
			if e.is_in_group(&"boss"):
				_boss_dead_at = _time
	)
	root.get_node(^"EventBus").player_damaged.connect(func(_i: Object) -> void: _hits_taken += 1)
	root.get_node(^"EventBus").player_died.connect(func() -> void: _deaths += 1)
	root.get_node(^"EventBus").echo_used.connect(func(_e: Resource) -> void: _echoes += 1)
	root.get_node(^"EventBus").item_crafted.connect(
		func(id: StringName) -> void: _crafted.append(String(id))
	)


func _physics_process(delta: float) -> bool:
	_time += delta
	if _time >= _duration:
		_finish()
		return true
	var player: Node2D = get_first_node_in_group(&"player") as Node2D
	if player == null or _is_dead(player):
		_release_all()
		return false
	_max_minions_seen = maxi(_max_minions_seen, get_nodes_in_group(&"minions").size())
	if _boss_awake_at < 0.0:
		var boss: Node = get_first_node_in_group(&"boss")
		if boss != null and boss.get(&"awake"):
			_boss_awake_at = _time
	if not _tour.is_empty() and _route.is_empty():
		_run_tour(player, delta)
		return false
	if _show_bag():
		return false
	_drive(player, delta)
	return false


func _run_tour(player: Node2D, delta: float) -> void:
	if root.get_node(^"SceneRouter").call(&"is_busy"):
		_set_move(Vector2.ZERO)
		return
	if _tour_wait > 0.0:
		_tour_wait -= delta
		return
	var step: Dictionary = _tour[0]
	if step.has("to"):
		var to_target: Vector2 = step.to - player.global_position
		if to_target.length() > 3.0:
			_set_move(to_target)
			return
		_set_move(Vector2.ZERO)
	if step.has("tap"):
		_tap(step.tap)
	_tour_wait = step.get("wait", 0.0)
	_tour.pop_front()


## Opens the inventory for the last 3 seconds (so recordings show it).
func _show_bag() -> bool:
	if _time < _duration - 3.0:
		return false
	if not _bag_shown:
		_bag_shown = true
		_release_all()
		_tap(&"inventory")
	return true


func _drive(player: Node2D, delta: float) -> void:
	_attack_timer -= delta
	_spin_timer -= delta

	var health: Object = player.get(&"health")
	if health.get(&"current") < health.get(&"max_health") * 0.4 and _attack_timer <= 0.0:
		if player.call(&"drink_potion"):
			_potions += 1

	_spend_talents(player.get(&"character"))

	# Dodge away from the closest enemy bullet if one is about to hit.
	var bullet: Node2D = _closest_bullet(player)
	if bullet != null and player.call(&"can_dodge") and _charging < 0.0:
		var away: Vector2 = (player.global_position - bullet.global_position).orthogonal()
		_set_move(away)
		_tap(&"dodge")
		_dodges += 1
		return

	var area: Rect2 = Rect2()
	var rooms: Array[Node] = _rooms()
	if not rooms.is_empty():
		var target: Node = _navigate_dungeon(player, rooms)
		if target == null:
			return
		area = (target.get(&"room_rect") as Rect2).grow(48.0)
	var enemy: Node2D = _closest_enemy(player, area)
	if _hunt and (enemy == null or enemy.global_position.distance_to(player.global_position) > 220):
		_walk_to_camp(player, delta)
		return
	if enemy == null:
		_set_move(Vector2.ZERO)
		return
	var to_enemy: Vector2 = enemy.global_position - player.global_position
	var distance: float = to_enemy.length()
	if distance < 70.0 and _ready_echo(player):
		_tap(&"echo")

	if _charging >= 0.0:
		_charging += delta
		_set_move(to_enemy if distance > 10.0 else Vector2.ZERO)
		if _charging >= CHARGE_TIME + 0.1:
			_hold(&"attack", false)
			_charging = -1.0
			_spin_timer = SPIN_EVERY
		return

	if _ranged:
		_drive_ranged(to_enemy, distance)
		return
	if distance > 18.0:
		_set_move(to_enemy)
	else:
		_set_move(to_enemy * 0.05)  # face it without walking through
		if _spin_timer <= 0.0:
			_hold(&"attack", true)
			_charging = 0.0
		elif _attack_timer <= 0.0:
			_tap(&"attack")
			_attack_timer = 0.32


## Keeps 50-100 px away, facing the enemy, shooting (charged every few seconds).
func _drive_ranged(to_enemy: Vector2, distance: float) -> void:
	if distance < 45.0:
		_set_move(-to_enemy + to_enemy.orthogonal())
		return
	_set_move(to_enemy)
	if distance > 110.0:
		return
	if _spin_timer <= 0.0:
		_hold(&"attack", true)
		_charging = 0.0
	elif _attack_timer <= 0.0:
		_tap(&"attack")
		_attack_timer = 0.3


## Greedy: first node in branch order that takes a point, repeatedly.
func _spend_talents(character: Object) -> void:
	var book: Object = character.get(&"talents")
	if book.call(&"points_free") <= 0:
		return
	for talent: Resource in character.get(&"class_data").get(&"talents"):
		if book.call(&"learn", talent):
			return


func _ready_echo(player: Node2D) -> bool:
	var echo: Resource = player.get(&"character").call(&"equipped_echo")
	return (
		echo != null
		and player.call(&"echo_cooldown_left") <= 0.0
		and player.get(&"mana") >= player.call(&"echo_cost", echo)
	)


func _is_dead(actor: Node) -> bool:
	return actor.get(&"health").call(&"is_dead")


func _set_move(direction: Vector2) -> void:
	var d: Vector2 = direction.normalized()
	for pair: Array in [
		[&"move_right", d.x], [&"move_left", -d.x], [&"move_down", d.y], [&"move_up", -d.y]
	]:
		if pair[1] > 0.2:
			Input.action_press(pair[0], minf(1.0, pair[1]))
		else:
			Input.action_release(pair[0])


func _tap(action: StringName) -> void:
	var press: InputEventAction = InputEventAction.new()
	press.action = action
	press.pressed = true
	Input.parse_input_event(press)
	var release: InputEventAction = InputEventAction.new()
	release.action = action
	release.pressed = false
	Input.parse_input_event.call_deferred(release)


## Press or release through a real input event (Input.action_press alone
## sends no event, so states that react to presses never see it).
func _hold(action: StringName, pressed: bool) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func _release_all() -> void:
	for action: StringName in [&"move_right", &"move_left", &"move_down", &"move_up", &"attack"]:
		Input.action_release(action)
	_charging = -1.0


## Rooms of a generated dungeon (nodes with `room_rect`), in layout order.
func _rooms() -> Array[Node]:
	var world: Node = current_scene.get_node_or_null(^"World") if current_scene else null
	if world == null:
		return []
	if current_scene != _level:
		_level = current_scene
		_route.clear()
		_room_index = 0
		_exiting = false
	return world.get_children().filter(func(n: Node) -> bool: return n.get(&"room_rect") != null)


## Walks to the first uncleared room; returns it once the player is inside
## (so the caller fights), or null while walking. When all are cleared, takes
## the first unlocked gate that leads deeper (or back to town).
func _navigate_dungeon(player: Node2D, rooms: Array[Node]) -> Node:
	if not _route.is_empty():
		var to_point: Vector2 = _route[0] - player.global_position
		if to_point.length() < 6.0:
			_route.pop_front()
			_set_move(Vector2.ZERO)
		else:
			_set_move(to_point)
		return null
	var target_index: int = -1
	for i: int in rooms.size():
		if not rooms[i].get(&"is_cleared"):
			target_index = i
			break
	if target_index < 0:
		_leave_dungeon()
		return null
	var target: Node = rooms[target_index]
	if (target.get(&"room_rect") as Rect2).grow(-12.0).has_point(player.global_position):
		_room_index = target_index
		return target
	# Corridors run from center to center: horizontal first, then vertical.
	for j: int in range(_room_index, target_index):
		var a: Vector2 = (rooms[j].get(&"room_rect") as Rect2).get_center()
		var b: Vector2 = (rooms[j + 1].get(&"room_rect") as Rect2).get_center()
		if j == _room_index:
			_route.append(a)
		_route.append(Vector2(b.x, a.y))
		_route.append(b)
	if _route.is_empty():
		_route.append((target.get(&"room_rect") as Rect2).get_center())
	_room_index = target_index
	return null


func _leave_dungeon() -> void:
	if _exiting:
		return
	for node: Node in current_scene.get_node(^"World").get_children():
		if (
			node.get(&"target_scene") == null
			or node.get(&"locked")
			or node.get(&"target_scene") == ""
		):
			continue
		var target: String = node.get(&"target_scene")
		if target.ends_with("hollow.tscn") or node.name.begins_with("WaystoneSanctum"):
			_exiting = true
			_tour = [
				{"to": node.global_position + Vector2(0, 12), "wait": 0.3},
				{"tap": &"interact", "wait": 1.5},
			]
			return
	_set_move(Vector2.ZERO)


func _level_up(character: Object, target: int) -> void:
	while int(character.get(&"level")) < target:
		character.call(&"add_xp", character.call(&"xp_to_next"))


## Open world: walk to the closest camp in the hunt area not visited yet,
## sidestepping (alternating sides) when something blocks the way, and giving
## the camp up after a few tries (water or lava in between).
func _walk_to_camp(player: Node2D, delta: float) -> void:
	var best: Node2D = null
	for node: Node in current_scene.get_node(^"World").get_children():
		var camp: Node2D = node as Node2D
		if camp == null or not camp.name.begins_with("Camp") or camp in _visited:
			continue
		if not _hunt_area.has_point(camp.global_position):
			continue
		var d: float = camp.global_position.distance_to(player.global_position)
		if best == null or d < best.global_position.distance_to(player.global_position):
			best = camp
	if best == null:
		_visited.clear()
		return
	var to_camp: Vector2 = best.global_position - player.global_position
	if to_camp.length() < 48.0 or _stuck_count > 6:
		_visited.append(best)
		_stuck_count = 0
	_stuck_timer += delta
	if _stuck_timer > 1.0:
		if player.global_position.distance_to(_last_spot) < 6.0:
			_sidestep = 0.9
			_stuck_count += 1
		_last_spot = player.global_position
		_stuck_timer = 0.0
	if _sidestep > 0.0:
		_sidestep -= delta
		_set_move(to_camp.orthogonal() * (1.0 if _stuck_count % 2 == 1 else -1.0))
		return
	_set_move(to_camp)


func _closest_enemy(player: Node2D, area: Rect2 = Rect2()) -> Node2D:
	var best: Node2D = null
	var best_distance: float = INF
	for node: Node in get_nodes_in_group(&"enemies"):
		var enemy: Node2D = node as Node2D
		if area.has_area() and not area.has_point(enemy.global_position):
			continue
		var d: float = enemy.global_position.distance_to(player.global_position)
		if d < best_distance:
			best = enemy
			best_distance = d
	return best


func _closest_bullet(player: Node2D) -> Node2D:
	var pool: Node = get_first_node_in_group(&"projectile_pool")
	if pool == null:
		return null
	for child: Node in pool.get_children():
		var bullet: Node2D = child as Node2D
		if bullet == null or not bullet.get(&"active") or bullet.get(&"team") != &"enemy":
			continue
		var to_player: Vector2 = player.global_position - bullet.global_position
		var velocity: Vector2 = bullet.get(&"velocity")
		if to_player.length() < 26.0 and to_player.dot(velocity) > 0.0:
			return bullet
	return null


func _finish() -> void:
	_release_all()
	var player: Node2D = get_first_node_in_group(&"player") as Node2D
	var health: Object = player.get(&"health") if player else null
	print(
		(
			(
				"AUTOPLAY %s %.1fs deaths=%d kills=%d hits=%d dodges=%d potions=%d echoes=%d"
				+ " minions=%d items=%d crafted=%s hp=%s %s"
			)
			% [
				_class_id,
				_time,
				_deaths,
				_kills,
				_hits_taken,
				_dodges,
				_potions,
				_echoes,
				_max_minions_seen,
				root.get_node(^"GameState").inventory.used_slots(),
				",".join(_crafted) if not _crafted.is_empty() else "-",
				"%d/%d" % [health.get(&"current"), health.get(&"max_health")] if health else "-",
				_progress(),
			]
		)
	)
	quit(0)


func _progress() -> String:
	var character: Object = root.get_node(^"GameState").get(&"character")
	var skills: Dictionary = character.get(&"skill_xp")
	var boss: String = ""
	if _boss_awake_at >= 0.0:
		var end: float = _boss_dead_at if _boss_dead_at >= 0.0 else _time
		boss = (
			" boss_fight=%.1fs%s" % [end - _boss_awake_at, " (won)" if _boss_dead_at >= 0.0 else ""]
		)
		var warden: Node2D = get_first_node_in_group(&"boss") as Node2D
		var player: Node2D = get_first_node_in_group(&"player") as Node2D
		if warden != null and player != null and _boss_dead_at < 0.0:
			boss += (
				" boss_hp=%d boss_at=%s player_at=%s state=%s"
				% [
					warden.get(&"health").get(&"current"),
					warden.global_position.round(),
					player.global_position.round(),
					player.get(&"state_machine").get(&"current").name,
				]
			)
	return (
		"level=%d xp=%d talents=%d skills=%s%s"
		% [
			character.get(&"level"),
			character.get(&"xp"),
			character.get(&"talents").call(&"points_spent"),
			skills,
			boss
		]
	)
