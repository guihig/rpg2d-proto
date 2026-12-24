extends SceneTree
## Bot that plays the test room through the real input actions, for smoke tests
## and recordings (it presses the same actions a player would).
##   godot --path . -s tools/autoplay.gd -- [secs] [class] [mode] [noecho] [noskills] [notalents]
##     [build=<talent key>,...] [lv<N>] [gear=<0-4>]
## Modes: hub, boss, burrows, meadow, wood, mire, ridge.
## With "boss" it starts in the Warden's raid arena (the Warden is level 9) with a
## level 8 character (or the level given as "lv<N>") with a rare weapon and
## 4 extra potions,
## wearing the Wisp Echo (add "noecho" to fight without it). The bot spends
## talent points as it levels and uses the Echo when enemies are close.
## With "hub" it starts in Haven: talks to the elder, buys at the merchant, uses
## the stash, brews twice at Wren's cauldron, crafts twice at the forge, rests at
## the campfire (to nightfall, or to dawn at night), then
## walks out of the south gate along the road through Hearthmeadow to the
## Burrows cave and fights inside.
## With "burrows" it starts at that dungeon's entrance (the Hollow is an open
## dungeon and has its own bot: tools/autoplay_dungeon.gd).
## With "wood" it starts at Thornwatch in Whisperwood with a level 4
## character and hunts the camps around (walking to the next camp when none
## are awake near it). "mire" does the same in Mirefen from Mirestead with a
## level 6 character, "ridge" on Ashen Ridge from Emberwatch at level 8, and
## "meadow" in Hearthmeadow from the Burrows waystone at level 2 ("lv<N>" sets
## the level). Hunters get a weapon a player would have found by then, path
## around walls, water and lava (A*) and dodge at most once per 0.8 s.
## Add "gather" to a hunt to pick every herb patch and vein it can on the way
## (it fights what comes within 90 px); it prints harvests and Gathering XP.
## Add "night" to start at 22:00 (night: camps a level higher, night-only
## camps out, moonpetals open), "dusk" to start at 19:00 (night falls in ~50 s).
##   godot --path . -s tools/autoplay.gd --write-movie out.avi --fixed-fps 30 -- 15 mage
## Saves go to user://autoplay_saves/ so a real save is never touched.
## Prints a summary at the end.
## Talents: the class's own first, then its wedge. "build=might_iron_vow,..."
## (keys from data/talents/wheel.tres) goes for those first; "notalents" spends
## nothing, to compare against. "lv<N>" also gives matching combat skill levels.
## "gear=3" wears a full set of that rarity (0 common to 4 legendary, the closest
## there is per slot, no affixes) in the boss and hunt modes, for balance checks.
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
	# Wren's cauldron (west garden): brew health potions twice.
	{"to": Vector2(64, 170)},
	{"tap": &"interact", "wait": 1.2},
	{"tap": &"ui_accept", "wait": 1.5},
	{"tap": &"ui_accept", "wait": 1.5},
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
	# Rest at Haven's fire by the south benches (skips to nightfall or dawn).
	{"to": Vector2(240, 150)},
	{"to": Vector2(200, 282)},
	{"to": Vector2(156, 282)},
	{"tap": &"interact", "wait": 2.4},
	# Out of the south gate and along the road to the Burrows (cells ×16 + 8).
	{"to": Vector2(240, 150)},
	{"to": Vector2(240, 472)},
	{"to": Vector2(488, 520)},
	{"to": Vector2(648, 648)},
	{"to": Vector2(792, 648)},
	{"to": Vector2(792, 616)},
	{"tap": &"interact", "wait": 1.5},
]
## Open-world hunts: mode -> [character level, region id, start marker,
## best weapon rarity the bot gets for its class (what a player would have found)].
const HUNTS: Dictionary = {
	"meadow": [2, &"hearthmeadow", &"WaystoneBurrows", 0],
	"wood": [4, &"whisperwood", &"WaystoneThornwatch", 1],
	"mire": [6, &"mirefen", &"WaystoneMirestead", 2],
	"ridge": [8, &"ashen_ridge", &"WaystoneEmberwatch", 2],
}
## "gather": Gathering XP for the level a player would have by each zone
## (levels 1, 3, 5, 7; XpCurve.skill_xp_for_level).
const GATHER_XP: Dictionary = {"meadow": 0, "wood": 174, "mire": 388, "ridge": 650}
## Hunt pathfinding grid: cells covering every outdoor zone.
const NAV_REGION: Rect2i = Rect2i(-81, -132, 288, 216)
const NAV_CELL: float = 16.0
## A person can't dodge every bullet: at most one dodge this often (seconds).
const DODGE_EVERY: float = 0.8
const SPIN_EVERY: float = 3.5
const CHARGE_TIME: float = 0.55
## A guess at how combat skills keep up with the level (9 -> 15).
const SKILL_LEVELS_PER_LEVEL: float = 1.7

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
var _next_dodge: float = 0.0
var _potions: int = 0
var _echoes: int = 0
var _skills_used: int = 0
## "build=<key>,<key>": talents to take first (TalentWheel.keys).
var _build: PackedStringArray = []
var _build_spots: Array[int] = []
var _talent_goals: Array[int] = []
## Points left over after the last look: nothing was cheap enough.
var _points_kept: int = 0
## "notalents": leave every point unspent (to compare against).
var _no_talents: bool = false
## "noskills": never press keys 1–3 (to compare against).
var _no_skills: bool = false
## Short gap between skill presses (a press can land during an attack and be
## ignored; the bot just tries again).
var _skill_wait: float = 0.0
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
## The region whose camps are hunted.
var _hunt_region: StringName = &""
var _visited: Array[Node] = []
var _last_spot: Vector2 = Vector2.ZERO
var _stuck_timer: float = 0.0
var _sidestep: float = 0.0
var _stuck_count: int = 0
## Hunts: enemies the bot couldn't reach -> time it stops ignoring them.
var _ignored: Dictionary = {}
var _chase_target: Node2D = null
var _chase_timer: float = 0.0
var _chase_hp: float = -1.0
## Hunts: a grid of the map's solid tiles, and the path being walked.
var _nav: AStarGrid2D = null
var _path: PackedVector2Array = []
var _path_goal: Vector2i = Vector2i.ZERO
## When the path was planned (run time).
var _path_age: float = 0.0
## Total XP when the run started (to report XP per minute).
var _xp_start: int = 0
## "gather": herb patches and veins harvested.
var _gather: bool = false
var _harvests: int = 0
var _gather_target: Node2D = null
var _gather_timer: float = 0.0
var _interact_wait: float = 0.0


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
	_no_skills = "noskills" in args
	_no_talents = "notalents" in args
	for arg: String in args:
		if arg.begins_with("build="):
			_build = arg.trim_prefix("build=").split(",")
	if "night" in args:
		character.get(&"clock").call(&"set_hour", 22.0)
	elif "dusk" in args:
		character.get(&"clock").call(&"set_hour", 19.0)
	if args.size() > 2 and args[2] == "boss":
		_level_up(character, _level_arg(args, 8))
		_gear_up(character, 2, args)
		# A raid kit: what a player would buy at the shop first.
		character.get(&"inventory").call(&"add", load("res://data/items/health_potion.tres"), 4)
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
		bag.call(&"add", load("res://data/items/sunleaf.tres"), 6)
		change_scene_to_file(HUB_SCENE)
	elif args.size() > 2 and HUNTS.has(args[2]):
		_hunt = true
		_gather = "gather" in args
		if _gather:
			character.call(&"add_skill_xp", &"gathering", GATHER_XP[args[2]])
		var hunt: Array = HUNTS[args[2]]
		_level_up(character, _level_arg(args, hunt[0]))
		_gear_up(character, hunt[3], args)
		_hunt_region = hunt[1]
		root.get_node(^"GameState").set(&"spawn_point", hunt[2])
		change_scene_to_file(HUB_SCENE)
	elif args.size() > 2 and args[2] == "burrows":
		change_scene_to_file("res://src/world/dungeons/%s.tscn" % args[2])
	else:
		change_scene_to_file(SCENE)
	_xp_start = _total_xp(character)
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
	root.get_node(^"EventBus").skill_used.connect(func(_s: Resource) -> void: _skills_used += 1)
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

	if _avoid_telegraph(player) or _dodge_bullet(player):
		return

	var area: Rect2 = Rect2()
	var rooms: Array[Node] = _rooms()
	if not rooms.is_empty():
		var target: Node = _navigate_dungeon(player, rooms)
		if target == null:
			return
		area = (target.get(&"room_rect") as Rect2).grow(48.0)
	var enemy: Node2D = _closest_enemy(player, area)
	if _hunt and _hunt_elsewhere(player, enemy, delta):
		return
	if enemy == null:
		_set_move(Vector2.ZERO)
		return
	var to_enemy: Vector2 = enemy.global_position - player.global_position
	var distance: float = to_enemy.length()
	if distance < 70.0 and _ready_echo(player):
		_tap(&"echo")
	_skill_wait -= delta
	if _charging < 0.0 and _skill_wait <= 0.0 and not _no_skills:
		_use_skills(player, to_enemy)

	if _charging >= 0.0:
		_charging += delta
		_set_move(to_enemy if distance > 10.0 else Vector2.ZERO)
		if _charging >= CHARGE_TIME + 0.1:
			_hold(&"attack", false)
			_charging = -1.0
			_spin_timer = SPIN_EVERY
		return

	if _ranged:
		_drive_ranged(player, enemy, distance)
		return
	if distance > 18.0:
		_set_move(_steer(player, enemy.global_position))
	else:
		_set_move(to_enemy * 0.05)  # face it without walking through
		if _spin_timer <= 0.0:
			_hold(&"attack", true)
			_charging = 0.0
		elif _attack_timer <= 0.0:
			_tap(&"attack")
			_attack_timer = 0.32


## Casts the first ready skill (keys 1–3) that suits the moment.
func _use_skills(player: Node2D, to_enemy: Vector2) -> void:
	var skills: Object = player.get(&"skills")
	for slot: int in 3:
		if skills.call(&"block_reason", slot) != "":
			continue
		if _skill_fits(player, skills.call(&"skill", slot), to_enemy):
			_tap(StringName("skill_%d" % (slot + 1)))
			_skill_wait = 0.5
			return


## SkillData.Kind: 0 burst, 1 dash, 2 blink, 3 buff, 4 heal, 5 summon.
func _skill_fits(player: Node2D, skill: Resource, to_enemy: Vector2) -> bool:
	var distance: float = to_enemy.length()
	var facing_enemy: bool = (player.get(&"facing") as Vector2).dot(to_enemy) > 0.0
	var reach: float = float(skill.get(&"distance"))
	var fits: bool = false
	match int(skill.get(&"kind")):
		0:
			var pattern: Resource = skill.get(&"pattern")
			var range_px: float = float(pattern.get(&"speed")) * float(pattern.get(&"lifetime"))
			var ring: bool = float(pattern.get(&"spread_degrees")) >= 360.0
			fits = distance < range_px * (0.7 if ring else 0.9) and (ring or facing_enemy)
		1:
			if reach > 0.0:
				fits = facing_enemy and distance > 24.0 and distance < reach + 10.0
			else:
				fits = facing_enemy and distance < 40.0
		2:
			fits = not facing_enemy and distance < 45.0
		3, 5:
			fits = distance < 90.0
		4:
			var health: Object = player.get(&"health")
			fits = health.get(&"current") < health.get(&"max_health") * 0.6
	return fits


## Keeps 50-100 px away, facing the enemy, shooting (charged every few seconds).
func _drive_ranged(player: Node2D, enemy: Node2D, distance: float) -> void:
	var to_enemy: Vector2 = enemy.global_position - player.global_position
	if distance < 45.0:
		_set_move(-to_enemy + to_enemy.orthogonal())
		return
	if distance > 110.0:
		_set_move(_steer(player, enemy.global_position))
		return
	_set_move(to_enemy)  # ranged attacks go where the hero faces
	if _spin_timer <= 0.0:
		_hold(&"attack", true)
		_charging = 0.0
	elif _attack_timer <= 0.0:
		_tap(&"attack")
		_attack_timer = 0.3


## Spends points on the talents named by "build=" first, then the class's own,
## then its wedge's major talents and capstones (each with the path to it).
func _spend_talents(character: Object) -> void:
	var book: Object = character.get(&"talents")
	var free: int = book.call(&"points_free")
	if _no_talents or free <= 0 or free == _points_kept:
		return  # looking for a path every frame is slow
	_points_kept = free
	if _talent_goals.is_empty():
		_talent_goals = _plan_talents(book.get(&"wheel"))
	for spot: int in _talent_goals:
		if book.call(&"has", spot):
			continue
		if book.call(&"learn", spot):
			_points_kept = 0
			return
		if spot in _build_spots:
			return  # save up for it


func _plan_talents(wheel: Resource) -> Array[int]:
	var keys: Array = wheel.get(&"keys")
	for key: String in _build:
		if keys.has(StringName(key)):
			_build_spots.append(keys.find(StringName(key)))
		else:
			push_warning("build: no talent '%s'" % key)
	var goals: Array[int] = _build_spots.duplicate()
	for kind: int in [2, 1, 3]:  # class, major, capstone (TalentData.Kind)
		for spot: int in keys.size():
			var talent: Resource = wheel.get(&"talents")[spot]
			if talent.get(&"kind") == kind and wheel.call(&"class_of", spot) == _class_id:
				goals.append(spot)
	return goals


## Dodges sideways from the closest enemy bullet about to hit (at most once
## per DODGE_EVERY). True when it dodged.
func _dodge_bullet(player: Node2D) -> bool:
	# Dodge away from the closest enemy bullet if one is about to hit.
	var bullet: Node2D = _closest_bullet(player)
	if bullet != null and player.call(&"can_dodge") and _charging < 0.0 and _time > _next_dodge:
		_next_dodge = _time + DODGE_EVERY
		var away: Vector2 = (player.global_position - bullet.global_position).orthogonal()
		_set_move(away)
		_tap(&"dodge")
		_dodges += 1
		return true
	return false


## Walks out of a boss's telegraphed slam circle or charge line, as a player
## reading the warning would. True while doing so.
func _avoid_telegraph(player: Node2D) -> bool:
	var boss: Node2D = get_first_node_in_group(&"boss") as Node2D
	return boss != null and _avoid_boss(player, boss)


func _avoid_boss(player: Node2D, boss: Node2D) -> bool:
	var away: Vector2 = player.global_position - boss.global_position
	if boss.get(&"slam_telegraph") >= 0.0:
		var radius: float = boss.call(&"boss_data").get(&"slam_radius")
		if away.length() < radius + 14.0:
			_release_charge()
			_set_move(away)
			return true
	if boss.get(&"charge_telegraph") >= 0.0:
		var line: Vector2 = boss.get(&"charge_direction")
		if away.dot(line) > 0.0 and absf(away.cross(line)) < 24.0:
			_release_charge()
			_set_move(line.orthogonal() * signf(away.cross(line) + 0.01))
			return true
	return false


func _release_charge() -> void:
	if _charging >= 0.0:
		_hold(&"attack", false)
		_charging = -1.0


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
## the waystone out.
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
		if node.name.begins_with("WaystoneDeep"):
			_exiting = true
			_tour = [
				{"to": node.global_position + Vector2(0, 12), "wait": 0.3},
				{"tap": &"interact", "wait": 1.5},
			]
			return
	_set_move(Vector2.ZERO)


## The level given as "lv<N>" among the arguments, else `fallback`.
func _level_arg(args: PackedStringArray, fallback: int) -> int:
	for arg: String in args:
		if arg.begins_with("lv"):
			return int(arg.substr(2))
	return fallback


## All XP earned so far (levels included).
func _total_xp(character: Object) -> int:
	var total: int = character.get(&"xp")
	for level: int in range(1, int(character.get(&"level"))):
		total += roundi(15.0 * pow(level, 1.6))  # XpCurve.xp_to_next
	return total


## Equips the rarest weapon (up to `max_rarity`) the class can use; on a tie,
## one of the kind it starts with.
func _gear_up(character: Object, max_rarity: int, args: PackedStringArray) -> void:
	for arg: String in args:
		if arg.begins_with("gear="):
			_wear_set(character, int(arg.trim_prefix("gear=")))
			return
	var class_data: Object = character.get(&"class_data")
	var allowed: Array = class_data.get(&"allowed_weapon_types")
	var start_kinds: Array = class_data.get(&"starting_items").map(
		func(item: Resource) -> Variant: return item.get(&"weapon_type")
	)
	var best: Resource = null
	var best_score: int = -1
	for file: String in DirAccess.get_files_at("res://data/items/"):
		var item: Resource = load("res://data/items/" + file.trim_suffix(".remap"))
		var kind: Variant = item.get(&"weapon_type")
		if kind == null or not kind in allowed or int(item.get(&"rarity")) > max_rarity:
			continue
		var score: int = int(item.get(&"rarity")) * 2 + (1 if kind in start_kinds else 0)
		if score > best_score:
			best = item
			best_score = score
	if best != null:
		character.get(&"equipment")[best.get(&"slot")] = ItemStack.new(best, 1)


## Equips, slot by slot, the usable item closest to `rarity` from below (its
## class's own legendary first, then the most of the class's attack stat).
func _wear_set(character: Object, rarity: int) -> void:
	var class_data: Object = character.get(&"class_data")
	var best: Dictionary[int, Resource] = {}
	var scores: Dictionary[int, float] = {}
	for file: String in DirAccess.get_files_at("res://data/items/"):
		var item: Resource = load("res://data/items/" + file.trim_suffix(".remap"))
		if item.get(&"weapon_type") == null or item.get(&"power_name") != null:
			continue  # not gear, or an Echo
		var own: bool = item.get(&"made_for") in [&"", class_data.get(&"id")]
		if int(item.get(&"rarity")) > rarity or not own or not class_data.call(&"can_use", item):
			continue
		var score: float = int(item.get(&"rarity")) * 100.0
		for mod: Resource in item.get(&"modifiers"):
			if mod.get(&"stat") == class_data.get(&"attack_stat"):
				score += float(mod.get(&"flat"))
		var slot: int = item.get(&"slot")
		if score > scores.get(slot, -1.0):
			best[slot] = item
			scores[slot] = score
	var bag: Object = character.get(&"inventory")
	for item: Resource in best.values():
		bag.call(&"add", item, 1)
		character.call(&"equip_from_inventory", bag.call(&"find", item.get(&"id")))


func _level_up(character: Object, target: int) -> void:
	while int(character.get(&"level")) < target:
		character.call(&"add_xp", character.call(&"xp_to_next"))
	# Combat skills a hero this far would have (they give talent points too).
	for skill: StringName in [character.get(&"class_data").get(&"main_skill"), &"defense"]:
		var skill_target: int = roundi(target * SKILL_LEVELS_PER_LEVEL)
		while int(character.call(&"skill_level", skill)) < skill_target:
			character.call(&"add_skill_xp", skill, 50)


## Open world: walk to the closest camp in the hunt area not visited yet,
## sidestepping (alternating sides) when something blocks the way, and giving
## the camp up after a few tries (water or lava in between).
func _walk_to_camp(player: Node2D, delta: float) -> void:
	var best: Node2D = null
	var best_at: Vector2 = Vector2.ZERO
	for node: Node in current_scene.get_node(^"World").get_children():
		var camp: Node2D = node as Node2D
		if camp == null or not camp.name.begins_with("Camp") or camp in _visited:
			continue
		var at: Vector2 = camp.call(&"center")
		if not _in_hunt_region(at):
			continue
		var d: float = at.distance_to(player.global_position)
		if best == null or d < best_at.distance_to(player.global_position):
			best = camp
			best_at = at
	if best == null:
		_visited.clear()
		return
	var to_camp: Vector2 = best_at - player.global_position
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
	_set_move(_steer(player, best_at))


## "gather": walks to the closest herb patch or vein it can harvest and picks
## it, unless an enemy is within 90 px. True while doing that.
func _go_gather(player: Node2D, enemy: Node2D, delta: float) -> bool:
	_interact_wait -= delta
	if is_instance_valid(_gather_target) and not _gather_target.call(&"is_ready"):
		_harvests += 1
		_gather_target = null
	if enemy != null and enemy.global_position.distance_to(player.global_position) < 90.0:
		return false
	var node: Node2D = _closest_gather_node(player)
	if node == null:
		return false
	if node != _gather_target:
		_gather_target = node
		_gather_timer = 0.0
	_gather_timer += delta
	if _gather_timer > 25.0:
		_ignored[node] = _time + 60.0
		return false
	if node.global_position.distance_to(player.global_position) > 12.0:
		_set_move(_steer(player, node.global_position + Vector2(0, 6)))
	else:
		_set_move(Vector2.ZERO)
		if _interact_wait <= 0.0:
			_tap(&"interact")
			_interact_wait = 0.4
	return true


func _closest_gather_node(player: Node2D) -> Node2D:
	var character: Object = player.get(&"character")
	var best: Node2D = null
	for node: Node in get_nodes_in_group(&"gather_nodes"):
		var spot: Node2D = node as Node2D
		if (
			not spot.call(&"can_pick")
			or _ignored.get(spot, 0.0) > _time
			or not _in_hunt_region(spot.global_position)
			or spot.get(&"data").call(&"check", character, true) != 0
		):
			continue
		var d: float = spot.global_position.distance_to(player.global_position)
		if best == null or d < best.global_position.distance_to(player.global_position):
			best = spot
	return best


## Hunts: true when the bot walks to a camp instead of fighting `enemy`.
func _hunt_elsewhere(player: Node2D, enemy: Node2D, delta: float) -> bool:
	if _gather and _go_gather(player, enemy, delta):
		return true
	if enemy == null or enemy.global_position.distance_to(player.global_position) > 220:
		_walk_to_camp(player, delta)
		return true
	return _chase_stuck(enemy, delta)


## Hunts: true (and the enemy ignored for 15 s) when the bot hasn't hurt
## its target for 4 s, e.g. with water, a cliff or a wall between.
func _chase_stuck(enemy: Node2D, delta: float) -> bool:
	_chase_timer += delta
	var hp: float = enemy.get(&"health").get(&"current")
	if enemy != _chase_target or hp != _chase_hp:
		_chase_target = enemy
		_chase_hp = hp
		_chase_timer = 0.0
		return false
	if _chase_timer < 4.0:
		return false
	_ignored[enemy] = _time + 15.0
	_chase_timer = 0.0
	return true


## Direction to walk toward `goal`: along an A* path around solid tiles in
## the open world, straight elsewhere (or when no path is found).
func _steer(player: Node2D, goal: Vector2) -> Vector2:
	var direct: Vector2 = goal - player.global_position
	if not _hunt:
		return direct
	if _nav == null:
		_build_nav()
	var from: Vector2i = Vector2i((player.global_position / NAV_CELL).floor())
	var to: Vector2i = Vector2i((goal / NAV_CELL).floor())
	if not _nav.is_in_boundsv(from) or not _nav.is_in_boundsv(to) or _nav.is_point_solid(from):
		return direct
	if to != _path_goal or _time - _path_age > 0.5 or _path.is_empty():
		_path = _nav.get_point_path(from, to, true)
		_path_goal = to
		_path_age = _time
	while _path.size() > 1 and player.global_position.distance_to(_path[0]) < 6.0:
		_path.remove_at(0)
	if _path.size() <= 1:
		return direct
	return _path[0] - player.global_position


func _nav_region() -> Rect2i:
	return NAV_REGION


## Marks every cell holding a tile with collision (any layer of the map).
func _build_nav() -> void:
	_nav = AStarGrid2D.new()
	_nav.region = _nav_region()
	_nav.cell_size = Vector2(NAV_CELL, NAV_CELL)
	_nav.offset = Vector2(NAV_CELL, NAV_CELL) * 0.5
	_nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_nav.update()
	for node: Node in current_scene.find_children("*", "TileMapLayer", true, false):
		var layer: TileMapLayer = node as TileMapLayer
		if layer.tile_set == null or layer.tile_set.get_physics_layers_count() == 0:
			continue
		for cell: Vector2i in layer.get_used_cells():
			var data: TileData = layer.get_cell_tile_data(cell)
			if data == null or data.get_collision_polygons_count(0) == 0:
				continue
			var at: Vector2 = layer.to_global(layer.map_to_local(cell))
			var grid: Vector2i = Vector2i((at / NAV_CELL).floor())
			if _nav.is_in_boundsv(grid):
				_nav.set_point_solid(grid)


func _in_hunt_region(at: Vector2) -> bool:
	return (current_scene.call(&"zone_at", at) as Resource).get(&"id") == _hunt_region


func _closest_enemy(player: Node2D, area: Rect2 = Rect2()) -> Node2D:
	var best: Node2D = null
	var best_distance: float = INF
	for node: Node in get_nodes_in_group(&"enemies"):
		var enemy: Node2D = node as Node2D
		if _ignored.get(enemy, 0.0) > _time:
			continue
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
				+ " skills=%d"
				+ " minions=%d items=%d crafted=%s hp=%s at=%s %s"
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
				_skills_used,
				_max_minions_seen,
				root.get_node(^"GameState").inventory.used_slots(),
				",".join(_crafted) if not _crafted.is_empty() else "-",
				"%d/%d" % [health.get(&"current"), health.get(&"max_health")] if health else "-",
				player.global_position.round() if player else Vector2.ZERO,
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
	var weapon: Object = character.call(&"equipped", 0)
	boss += " clock=%s" % character.get(&"clock").call(&"hour_text")
	if _gather:
		boss += " harvests=%d harvests_min=%.1f" % [_harvests, _harvests * 60.0 / maxf(_time, 1.0)]
	return (
		"level=%d xp=%d xp_min=%d weapon=%s talents=%d skills=%s%s"
		% [
			character.get(&"level"),
			character.get(&"xp"),
			roundi((_total_xp(character) - _xp_start) * 60.0 / maxf(_time, 1.0)),
			weapon.get(&"item").get(&"id") if weapon else "-",
			character.get(&"talents").call(&"points_spent"),
			skills,
			boss
		]
	)
