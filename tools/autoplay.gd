extends SceneTree
## Bot that plays the test room through the real input actions, for smoke tests
## and recordings (it presses the same actions a player would).
##   godot --path . -s tools/autoplay.gd -- [secs] [class] [mode] [noecho] [noskills] [notalents]
##     [build=<talent key>,...] [lv<N>] [gear=<0-4>] [arrows=<N>] [noshoot]
## Modes: hub, meadow, wood, mire, ridge, and over the water coast, palms, dunes, mesa
## (the Amberlands) or drift, kelp, bell, storm (the Skerrows).
## (The dungeons and their bosses have a bot of their own: tools/autoplay_dungeon.gd.)
## With "hub" it starts in Haven: talks to the elder, buys at the merchant, uses
## the stash, brews twice at Wren's cauldron, crafts twice at the forge, rests at
## the campfire (to nightfall, or to dawn at night), then
## walks out of the south gate along the road through Hearthmeadow to the
## Burrows cave and fights what comes close inside.
## With "wood" it starts at Thornwatch in Whisperwood with a level 4
## character and hunts the camps around (walking to the next camp when none
## are awake near it). "mire" does the same in Mirefen from Mirestead with a
## level 6 character, "ridge" on Ashen Ridge from Emberwatch at level 8, and
## "meadow" in Hearthmeadow from the Burrows waystone at level 2 ("lv<N>" sets
## the level). Hunters get a weapon a player would have found by then, path
## around walls, water and lava (A*) and dodge at most once per 0.8 s.
## Add "gather" to a hunt to pick every herb patch and vein it can on the way
## (it fights what comes within 90 px) and skins what it kills; it prints
## harvests, veins, skins, fish and skill XP. "fish" instead: only casts at the ripples.
## Add "night" to start at 22:00 (night: camps a level higher, night-only
## camps out, moonpetals open), "dusk" to start at 19:00 (night falls in ~50 s).
##   godot --path . -s tools/autoplay.gd --write-movie out.avi --fixed-fps 30 -- 15 mage
## Saves go to user://autoplay_saves/, never a real save. A summary comes at the end.
## Talents: the class's own first, then its wedge. "build=might_iron_vow,..."
## (keys from data/talents/wheel.tres) goes for those first; "notalents" spends
## nothing, to compare against. "lv<N>" also gives matching combat skill levels.
## "gear=3" wears a full set of that rarity (0 common to 4 legendary, the closest
## there is per slot, no affixes) in the hunt modes, for balance checks.
## Hunters carry 500 arrows (the best kind their weapon rarity allows; "arrows=0" shows
## what running out is like). Melee classes shoot too ("noshoot": never). "meal=<dish>" eats first.
## NOTE: no game class names (Player, Enemy…) in this file. In -s mode this script
## compiles before the autoloads exist, and referencing classes that use them
## (EventBus, GameState…) would fail to compile. Use groups + duck typing.

const BotFisher = preload("res://tools/autoplay_fisher.gd")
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
	{"to": Vector2(130, 264)},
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
	"coast": [9, &"saltwind_coast", &"WaystoneBrokenMasts", 1],
	"palms": [11, &"palmshade", &"WaystoneGreenwell", 1],
	"dunes": [12, &"gildsand", &"WaystoneHalfmoonDig", 2],
	"mesa": [14, &"redstep_mesa", &"WaystoneHighstep", 2],
	"drift": [2, &"driftholm", &"WaystoneSaltcroft", 0],
	"kelp": [5, &"kelpmoor", &"WaystonePeatholm", 1],
	"bell": [7, &"bellcliff", &"WaystoneBellwatch", 2],
	"storm": [10, &"stormshoal", &"WaystoneLastlight", 2],
}
const AMBER_SCENE: String = "res://src/world/overworld/amberlands.tscn"
## Hunts in the Amberlands: the hero wears that land's gear (EquipmentData.tier 2).
const AMBER_HUNTS: Array[String] = ["coast", "palms", "dunes", "mesa"]
const SKERRY_SCENE: String = "res://src/world/overworld/skerrows.tscn"
const SKERRY_HUNTS: Array[String] = ["drift", "kelp", "bell", "storm"]
## "gather": Herbalism and Mining XP for the level a player would have by each zone
## (levels 1, 3, 5, 7, 9, 11, 13, 15, then the Skerrows; XpCurve.skill_xp_for_level).
const GATHER_XP: Dictionary = {
	"meadow": 0,
	"wood": 174,
	"mire": 388,
	"ridge": 650,
	"coast": 969,
	"palms": 1358,
	"dunes": 1833,
	"mesa": 2411,
	"drift": 0,
	"kelp": 174,
	"bell": 388,
	"storm": 650,
}
## Hunt pathfinding grid: cells covering every outdoor zone of every land.
const NAV_REGION: Rect2i = Rect2i(-81, -140, 330, 248)
const NAV_CELL: float = 16.0
## A person can't dodge every bullet: at most one dodge this often (seconds).
const DODGE_EVERY: float = 0.8
## Weapon rarity a hunter has -> its arrows.
const ARROWS: Array[String] = [
	"plain_arrow", "barbed_arrow", "barbed_arrow", "ember_arrow", "ember_arrow"
]
const ARROWS_CARRIED: int = 500
## EquipmentData.Slot.OFFHAND: the weapon runs measure weapons only.
const SHIELD_SLOT: int = 1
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
## "nointerrupt" (an argument like noskills): never press F (to compare against).
var _no_interrupt: bool = false
var _interrupts: int = 0
## "noshoot": melee classes leave the bow alone.
var _no_shooting: bool = false
var _arrows_start: int = 0
## A press arrives a frame later: don't send it twice.
var _interrupt_wait: float = 0.0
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
## Open-world hunting ("wood"): camps already visited, and a stuck check.
var _hunt: bool = false
## The region whose camps are hunted.
var _hunt_region: StringName = &""
## The land whose gear the hero may have (EquipmentData.tier).
var _tier: int = 1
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
## "gather": everything harvested (and how many were veins or skinned bodies).
var _gather: bool = false
var _harvests: int = 0
var _veins: int = 0
var _skins: int = 0
## "fish": casts, hooks and pulls; `fish` counts the catches.
var _fisher: BotFisher
## Holding interact at a vein.
var _working: bool = false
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
	_no_interrupt = "nointerrupt" in args
	_no_talents = "notalents" in args
	_no_shooting = "noshoot" in args
	for arg: String in args:
		if arg.begins_with("build="):
			_build = arg.trim_prefix("build=").split(",")
	if "night" in args:
		character.get(&"clock").call(&"set_hour", 22.0)
	elif "dusk" in args:
		character.get(&"clock").call(&"set_hour", 19.0)
	if args.size() > 2 and args[2] == "hub":
		_tour = HUB_TOUR.duplicate()
		character.call(&"add_gold", 100)
		var bag: Object = character.get(&"inventory")
		bag.call(&"add", load("res://data/items/iron_bar.tres"), 8)
		bag.call(&"add", load("res://data/items/spider_silk.tres"), 6)
		bag.call(&"add", load("res://data/items/sunleaf.tres"), 6)
		change_scene_to_file(HUB_SCENE)
	elif args.size() > 2 and HUNTS.has(args[2]):
		_hunt = true
		_gather = "gather" in args or "fish" in args
		if "fish" in args:
			_fisher = BotFisher.new(self)
		if _gather:
			for skill: StringName in [&"gathering", &"mining", &"skinning", &"fishing"]:
				character.call(&"add_skill_xp", skill, GATHER_XP[args[2]])
		var hunt: Array = HUNTS[args[2]]
		_tier = 2 if args[2] in AMBER_HUNTS else 1
		_level_up(character, _level_arg(args, hunt[0]))
		_gear_up(character, hunt[3], args)
		_give_arrows(character, hunt[3], args)
		if _fisher != null:
			_fisher.outfit(character, hunt[0])
		_hunt_region = hunt[1]
		root.get_node(^"GameState").set(&"spawn_point", hunt[2])
		var home: String = SKERRY_SCENE if args[2] in SKERRY_HUNTS else HUB_SCENE
		change_scene_to_file(AMBER_SCENE if _tier == 2 else home)
	else:
		change_scene_to_file(SCENE)
	_xp_start = _total_xp(character)
	_arrows_start = _arrows(character)
	await process_frame
	await process_frame
	root.get_node(^"EventBus").enemy_killed.connect(
		func(_e: Node, _p: Vector2) -> void: _kills += 1
	)
	root.get_node(^"EventBus").player_damaged.connect(func(_i: Object) -> void: _hits_taken += 1)
	root.get_node(^"EventBus").player_died.connect(func() -> void: _deaths += 1)
	root.get_node(^"EventBus").echo_used.connect(func(_e: Resource) -> void: _echoes += 1)
	root.get_node(^"EventBus").skill_used.connect(func(_s: Resource) -> void: _skills_used += 1)
	root.get_node(^"EventBus").cast_interrupted.connect(
		func(_e: Node, _s: Resource) -> void: _interrupts += 1
	)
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
	if not _tour.is_empty():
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

	var enemy: Node2D = _closest_enemy(player)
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
	_interrupt_wait -= delta
	_use_interrupt(player)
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

	if _ranged and player.get(&"abilities").call(&"can_shoot"):
		_drive_ranged(player, enemy, distance)
		return
	if distance > 18.0:
		_set_move(_steer(player, enemy.global_position))
		if not _no_shooting and distance > 45.0 and distance < 120.0 and _attack_timer <= 0.0:
			_tap(&"shoot")
			_attack_timer = 0.5
	else:
		_set_move(to_enemy * 0.05)  # face it without walking through
		if _spin_timer <= 0.0:
			_hold(&"attack", true)
			_charging = 0.0
		elif _attack_timer <= 0.0:
			_tap(&"attack")
			_attack_timer = 0.32


## Breaks a cast that is well under way (a person needs a moment to see it too).
func _use_interrupt(player: Node2D) -> void:
	var interrupt: Object = player.get(&"interrupt")
	if _no_interrupt or _interrupt_wait > 0.0:
		return
	if interrupt.call(&"can_raise") and _closest_enemy(player) != null:
		_tap(&"interrupt")  # the druid's treant
		_interrupt_wait = 0.3
		return
	if float(interrupt.call(&"cooldown_left")) > 0.0:
		return
	var enemy: Object = interrupt.call(&"target")
	if enemy != null and float(enemy.get(&"caster").get(&"elapsed")) > 0.5:
		_tap(&"interrupt")
		_interrupt_wait = 0.3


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
	if _tier > 1:
		_wear_set(character, max_rarity)
		return
	var class_data: Object = character.get(&"class_data")
	var allowed: Array = class_data.get(&"allowed_weapon_types")
	var start_kinds: Array = class_data.get(&"starting_items").map(
		func(item: Resource) -> Variant: return item.get(&"weapon_type")
	)
	# The best main weapon and the best ranged one.
	var best: Dictionary[int, Resource] = {}
	var scores: Dictionary[int, int] = {}
	for file: String in DirAccess.get_files_at("res://data/items/"):
		var item: Resource = load("res://data/items/" + file.trim_suffix(".remap"))
		var kind: Variant = item.get(&"weapon_type")
		if kind == null or not kind in allowed or int(item.get(&"rarity")) > max_rarity:
			continue
		if int(item.get(&"tier")) > _tier:
			continue
		var slot: int = item.get(&"slot")
		if slot == SHIELD_SLOT:
			continue
		var score: int = int(item.get(&"rarity")) * 2 + (1 if kind in start_kinds else 0)
		if score > scores.get(slot, -1):
			best[slot] = item
			scores[slot] = score
	for slot: int in best:
		character.get(&"equipment")[slot] = ItemStack.new(best[slot], 1)


## Fills the quiver with arrows that go with weapons of `rarity`.
func _give_arrows(character: Object, rarity: int, args: PackedStringArray) -> void:
	var amount: int = ARROWS_CARRIED
	for arg: String in args:
		if arg.begins_with("arrows="):
			amount = int(arg.trim_prefix("arrows="))
		elif arg.begins_with("meal="):
			character.get(&"meal").call(&"eat", load("res://data/items/%s.tres" % arg.substr(5)))
	var bag: Object = character.get(&"inventory")
	for kind: String in ARROWS:
		bag.call(&"remove", StringName(kind), 9999)
	if amount > 0 and &"bow" in character.get(&"class_data").get(&"allowed_weapon_types"):
		bag.call(&"add", load("res://data/items/%s.tres" % ARROWS[rarity]), amount)


func _arrows(character: Object) -> int:
	var total: int = 0
	for kind: String in ["plain_arrow", "barbed_arrow", "ember_arrow"]:
		total += int(character.get(&"inventory").call(&"count_of", StringName(kind)))
	return total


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
		if int(item.get(&"tier")) > _tier:
			continue
		if _tier > 1 and rarity < 3 and item.get(&"dropped_by"):
			continue  # dungeon loot comes from the run itself
		var score: float = int(item.get(&"tier")) * 1000.0 + int(item.get(&"rarity")) * 100.0
		score += float(item.get(&"shot_damage"))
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


## "gather": walks to the closest herb patch, vein or body it can harvest and picks
## it, unless an enemy is within 90 px. True while doing that.
func _go_gather(player: Node2D, enemy: Node2D, delta: float) -> bool:
	_interact_wait -= delta
	if is_instance_valid(_gather_target) and not _gather_target.call(&"is_ready"):
		_harvests += 1
		match _gather_target.get(&"data").get(&"skill"):
			&"mining":
				_veins += 1
			&"skinning":
				_skins += 1
		_gather_target = null
		_work(false)
	if enemy != null and enemy.global_position.distance_to(player.global_position) < 90.0:
		_work(false)
		if _fisher != null:
			_fisher.hold_line(false)
		return false
	var node: Node2D = _closest_gather_node(player)
	if node == null:
		return false
	if node != _gather_target:
		_gather_target = node
		_gather_timer = 0.0
		if _fisher != null:
			_fisher.watch(node)
		_work(false)
	_gather_timer += delta
	if _gather_timer > 25.0:
		_ignored[node] = _time + 60.0
		_work(false)
		return false
	if _fisher != null:
		_fisher.go(player, node)
	elif node.global_position.distance_to(player.global_position) > 12.0:
		_set_move(_steer(player, node.global_position + Vector2(0, 6)))
	else:
		_set_move(Vector2.ZERO)
		if _interact_wait <= 0.0:
			_interact_wait = 0.4
			if node.get(&"data").get(&"work_time") <= 0.0:
				_tap(&"interact")
			elif player.get(&"state_machine").get(&"current").name != &"Work":
				# Press again after a hit made the hero drop the work.
				_work(false)
				_work(true)
	return true


func _work(on: bool) -> void:
	if on != _working:
		_working = on
		_hold(&"interact", on)


func _closest_gather_node(player: Node2D) -> Node2D:
	var character: Object = player.get(&"character")
	var best: Node2D = null
	for node: Node in get_nodes_in_group(&"gather_nodes"):
		var spot: Node2D = node as Node2D
		if (
			not spot.call(&"can_pick")
			or _ignored.get(spot, 0.0) > _time
			or (spot.get(&"data").get(&"skill") == &"fishing") != (_fisher != null)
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
		# The first point is this cell's middle; going back to it on every new
		# path makes the bot shake in place.
		if _path.size() > 1:
			var stride: float = _path[0].distance_to(_path[1])
			if player.global_position.distance_to(_path[1]) < stride:
				_path.remove_at(0)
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
				+ " skills=%d interrupts=%d"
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
				_interrupts,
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
	var weapon: Object = character.call(&"equipped", 0)
	var extra: String = " clock=%s" % character.get(&"clock").call(&"hour_text")
	if _gather:
		extra += " harvests=%d veins=%d skins=%d" % [_harvests, _veins, _skins]
		if _fisher != null:
			extra += " fish=%d" % _fisher.caught
		extra += " harvests_min=%.1f" % (_harvests * 60.0 / maxf(_time, 1.0))
	return (
		"level=%d xp=%d xp_min=%d weapon=%s arrows=%d talents=%d skills=%s%s"
		% [
			character.get(&"level"),
			character.get(&"xp"),
			roundi((_total_xp(character) - _xp_start) * 60.0 / maxf(_time, 1.0)),
			weapon.get(&"item").get(&"id") if weapon else "-",
			_arrows_start - _arrows(character),
			character.get(&"talents").call(&"points_spent"),
			skills,
			extra
		]
	)
