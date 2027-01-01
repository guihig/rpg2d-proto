extends "res://tools/autoplay.gd"
## The bot of tools/autoplay.gd in an open dungeon (OpenDungeon): it walks from
## boss to boss around the walls, fighting what it meets, and wakes at a waystone
## when it dies.
##   godot --headless --path . --fixed-fps 60 -s tools/autoplay_dungeon.gd -- <secs> <class>
##     [burrows|hollow|heart|cistern|tombs|belfry|gullet|hive|vault|kiln|barrow|hall|breath|winter
##     |liner|drain|chrysalis|noonfall|lantern|assembly|firebox|well|eye|dark|loft
##     |nights|gyre]
##     [route=<boss>,<boss>..] [at=<boss>] [lv<N>] [gear=<0-4>] [seed=<N>] [arrows=<N>]
##     [noshoot] [noskills] [nointerrupt] [notalents]
## The dungeon is the Hollow unless you say otherwise. "route" is the order of the
## bosses (default: every lieutenant, then the last boss). "at" starts at the
## door of one boss, to test that fight. Level and weapon fit the dungeon unless
## given (DUNGEONS).
## Prints each fight's length, the deaths and what the bosses dropped.

const SCENES: String = "res://src/world/dungeons/%s.tscn"
## Dungeon -> [boss order, hero level (the last boss's: heroes level through quests, not
## camps, since history 70), rarest weapon found by then, extra potions,
## rarity of a full set of armor (-1 = only the starting clothes)].
const DUNGEONS: Dictionary[String, Array] = {
	"burrows": ["gnawjaw,rootknot,overburden", 4, 0, 3, -1],
	"hollow": ["threadmother,drowned_bellringer,lantern_eater,pale_regent", 6, 1, 4, -1],
	"heart": ["cinder_maw,ashen_vow,marrow_choir,hollow_warden", 9, 2, 6, 2],
	"cistern": ["brassback,lotus_matron,cupbearer", 12, 2, 6, 2],
	"tombs": ["sunroller,wrapped_captain,glasswright,king_of_hours", 14, 2, 7, 2],
	"belfry": ["clapperclaw,drowned_organist,thirteenth_bell", 9, 2, 6, 2],
	"gullet": ["long_moray,maiden_prow,ninth_mate,old_hunger", 12, 2, 7, 2],
	"hive": ["waxwright,sugarpaw,humming_queen", 10, 2, 6, 2],
	"kiln": ["old_bellows,sister_vitrine,twelfth_attempt,caught_noon", 16, 3, 7, 2],
	"barrow": ["sergeant_tally,both_sides,unburied_war", 19, 3, 7, 2],
	"hall": ["master_sippet,herald_of_nobody,family_portrait,nobody_first", 25, 3, 8, 3],
	"breath": ["skipper_below,got_away,slow_breather", 21, 3, 7, 2],
	"winter": ["white_hound,kind_host,quarter_to_spring,winter_guest", 26, 3, 8, 3],
	"liner": ["old_clinker,madame_encore,captain_who_stayed", 26, 3, 8, 3],
	"drain": ["the_stopper,mother_limescale,the_tangle,long_thirst", 29, 3, 8, 3],
	"chrysalis": ["dame_dustwing,candle_thief,the_unhatched", 27, 3, 8, 3],
	"noonfall": ["the_gaffer,lady_facet,the_last_spark,high_noon", 30, 3, 8, 3],
	"lantern": ["the_shutter,night_watch,the_unlit,last_flame", 33, 3, 8, 3],
	"assembly": ["mother_press,the_timekeeper,the_prototype", 34, 3, 8, 3],
	"firebox": ["the_bellows,sister_valve,flue_wyrm,the_mainspring", 37, 3, 8, 3],
	"well": ["marrow_mother,old_nightmare,the_long_fall", 36, 3, 8, 3],
	"eye": ["the_forgotten,the_iris,old_grudge,the_last_thought", 39, 3, 8, 3],
	"dark": ["the_valve,the_murmur,clot_king,the_stowaway", 40, 3, 8, 3],
	"loft": ["jarred_gale,thunder_ram,the_bolt", 43, 3, 8, 3],
	"nights": ["unrisen_moon,star_heron,late_comet,hundredth_night", 47, 3, 8, 3],
	"gyre": ["number_nine,the_thunderhead,runaway_kite,the_long_wind", 50, 3, 8, 3],
	"vault": ["lockkeeper,twice_struck,mother_static,taproot", 16, 3, 7, 2],
}
## Enemies farther than this are left alone on the way.
const FIGHT_RANGE: float = 120.0

var _bosses: PackedStringArray = []
var _at_door: bool = false
var _fight_from: float = -1.0
## Damage and hits the hero took in this boss fight.
var _fight_taken: int = 0
var _fight_hits: int = 0
var _fight_name: String = ""
## Damage the hero's blows (and spirits') did in this fight, by skill.
var _dealt: Dictionary[String, int] = {}
var _log: PackedStringArray = []
var _seed: int = 4242


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	_duration = float(args[0]) if args.size() > 0 else 300.0
	_class_id = StringName(args[1]) if args.size() > 1 else &"warrior"
	_no_skills = "noskills" in args
	_no_interrupt = "nointerrupt" in args
	_no_talents = "notalents" in args
	_no_shooting = "noshoot" in args
	var dungeon: String = "hollow"
	for arg: String in args:
		if DUNGEONS.has(arg):
			dungeon = arg
	var plan: Array = DUNGEONS[dungeon]
	_tier = 2 if dungeon in ["cistern", "tombs", "gullet", "vault", "kiln"] else 1
	if dungeon in ["barrow", "hall", "breath", "winter"]:
		_tier = 3
	elif dungeon in ["liner", "drain", "chrysalis", "noonfall", "lantern"]:
		_tier = 4
	elif dungeon in ["assembly", "firebox", "well", "eye", "dark"]:
		_tier = 5
	elif dungeon in ["loft", "nights", "gyre"]:
		_tier = 6
	_bosses = plan[0].split(",")
	_barred = _later_bosses(plan[1])
	for arg: String in args:
		if arg.begins_with("route="):
			_bosses = arg.trim_prefix("route=").split(",")
		elif arg.begins_with("at="):
			_bosses = [arg.trim_prefix("at=")]
			_at_door = true
		elif arg.begins_with("seed="):
			_seed = int(arg.trim_prefix("seed="))
	root.get_node(^"SaveManager").set(&"save_dir", "user://autoplay_saves/")
	root.get_node(^"GameState").call(&"reseed", _seed)
	seed(_seed)
	var character: Object = root.get_node(^"GameState").call(&"new_character", _class_id)
	_ranged = character.get(&"class_data").get(&"attack_style") == 1
	_level_up(character, _level_arg(args, plan[1]))
	_carry_bags(character, plan[1])
	_gear_up(character, plan[2], args)
	if plan[4] >= 0 and not "gear=" in " ".join(args):
		_wear_set(character, plan[4])
	character.get(&"inventory").call(&"add", _shop_potion(dungeon), plan[3])
	_give_arrows(character, plan[2], args)
	_arrows_start = _arrows(character)
	_hunt = true
	_xp_start = _total_xp(character)
	var bus: Node = root.get_node(^"EventBus")
	bus.enemy_killed.connect(_on_killed)
	bus.player_damaged.connect(_on_hurt)
	bus.player_died.connect(_on_died)
	bus.skill_used.connect(func(_s: Resource) -> void: _skills_used += 1)
	bus.cast_interrupted.connect(func(_e: Node, _s: Resource) -> void: _interrupts += 1)
	change_scene_to_file(SCENES % dungeon)


## Bags a hero has by then (delver's packs, 8 slots: crafted or bought from the Hollow
## on): two from level 9, four from 20. Without them the bag was full by the second boss.
func _carry_bags(character: Object, level: int) -> void:
	var count: int = 4 if level >= 20 else (2 if level >= 9 else 0)
	for i: int in count:
		_put_on(character, "delvers_pack", &"bags")
	# A hero who shoots wears a quiver: arrows go to the pouch, not the bag.
	if &"bow" in character.get(&"class_data").get(&"allowed_weapon_types"):
		_put_on(character, "hide_quiver", &"belt")


## Adds item `id` and equips it from the bag into `holder` (the bags or the tool belt).
func _put_on(character: Object, id: String, holder: StringName) -> void:
	var inventory: Object = character.get(&"inventory")
	inventory.call(&"add", load("res://data/items/%s.tres" % id), 1)
	var slots: Array = inventory.get(&"slots")
	for at: int in slots.size():
		if slots[at] != null and slots[at].item.id == StringName(id):
			character.get(holder).call(&"equip_from", at)
			return


## The strongest potion the dungeon's own trader sells: what a hero there would carry.
func _shop_potion(dungeon: String) -> Resource:
	var path: String = "res://data/shops/%s_trader.tres" % dungeon
	if not ResourceLoader.exists(path):
		path = "res://data/shops/heart_quartermaster.tres"
	var best: Resource = load("res://data/items/health_potion.tres")
	for item: Resource in load(path).get(&"stock"):
		if int(item.get(&"heal_amount")) > int(best.get(&"heal_amount")):
			best = item
	return best


func _physics_process(delta: float) -> bool:
	if _bosses.is_empty() and _time < _duration - 4.0:
		_duration = _time + 4.0  # pick up the loot, then stop
	if _at_door and current_scene != null and current_scene.is_node_ready():
		_at_door = false
		_go_to_door()
	return super._physics_process(delta)


## The bosses nobody has beaten yet when a hero of `level` walks in: this dungeon's own
## and those of the ones after it.
func _later_bosses(level: int) -> PackedStringArray:
	var names: PackedStringArray = []
	for plan: Array in DUNGEONS.values():
		if plan[1] >= level:
			for id: String in plan[0].split(","):
				names.append(load("res://data/enemies/%s.tres" % id).get(&"display_name"))
	return names


## Stands the hero just outside the first boss's room.
func _go_to_door() -> void:
	var lair: Node = _lair()
	var bars: Node2D = lair.get_node(^"Barriers").get_child(0)
	var player: Node2D = get_first_node_in_group(&"player") as Node2D
	var door: Vector2 = bars.global_position + Vector2(bars.get(&"cells")) * 8.0
	var center: Vector2 = (lair.get(&"room_rect") as Rect2).get_center()
	var out: Vector2 = door - center
	out = Vector2(signf(out.x), 0) if absf(out.x) > absf(out.y) * 1.4 else Vector2(0, 1)
	player.global_position = door + out * 24.0
	player.get(&"camera").call(&"reset_smoothing")


func _lair() -> Node:
	if _bosses.is_empty() or current_scene == null:
		return null
	for node: Node in current_scene.get_node(^"World").get_children():
		if node.has_meta(&"boss_data") and node.get_meta(&"boss_data").get(&"id") == _bosses[0]:
			return node
	return null


func _on_hurt(info: Object) -> void:
	_hits_taken += 1
	if _fight_from >= 0.0:
		_fight_hits += 1
		_fight_taken += int(info.get(&"amount"))


## Hooks the hero's blows once, to add up what they deal.
func _watch_blows() -> void:
	var player: Node = current_scene.get(&"player") if current_scene != null else null
	if player == null:
		return
	for blows: Object in [player.get(&"blows"), player.get(&"spirit_blows")]:
		if not blows.is_connected(&"landed", _on_blow):
			blows.connect(&"landed", _on_blow)


func _on_blow(info: Object) -> void:
	var skill: String = String(info.get(&"skill"))
	_dealt[skill] = _dealt.get(skill, 0) + int(info.get(&"amount"))
	_dealt[skill + " hits"] = _dealt.get(skill + " hits", 0) + 1


## Where the fight's time went and what dealt the damage.
func _fight_text() -> String:
	var parts: PackedStringArray = []
	for what: String in _doing:
		parts.append("%s %.0fs" % [what, _doing[what]])
	for skill: String in _dealt:
		parts.append("%s dmg %d" % [skill, _dealt[skill]])
	return ", ".join(parts)


## "took N hits, X% of life": how much a fight hurt, in shares of the hero's life.
func _hurt_text() -> String:
	var player: Node = current_scene.get(&"player") if current_scene != null else null
	var life: int = 1
	if player != null:
		life = maxi(1, int(player.get(&"health").get(&"max_health")))
	return "took %d hits, %d%% of life" % [_fight_hits, roundi(100.0 * _fight_taken / life)]


func _on_killed(enemy: Node, _at: Vector2) -> void:
	_kills += 1
	if not enemy.is_in_group(&"boss"):
		return
	var id: String = String(enemy.get(&"data").get(&"id"))
	_log.append("%s won in %.0fs, %s [%s]" % [id, _time - _fight_from, _hurt_text(), _fight_text()])
	_fight_from = -1.0
	if id in _bosses:
		_bosses.remove_at(_bosses.find(id))


func _on_died() -> void:
	_deaths += 1
	if _fight_from >= 0.0:
		_log.append(
			(
				"%s LOST after %.0fs, %s, %s"
				% [_fight_name, _time - _fight_from, _boss_hp(), _hurt_text()]
			)
		)
	else:
		_log.append("died to monsters at %.0fs" % _time)
	_fight_from = -1.0


func _boss_hp() -> String:
	var boss: Node = _awake_boss()
	if boss == null:
		return "?"
	return "%d%% left" % roundi(100.0 * float(boss.call(&"health_ratio")))


func _awake_boss() -> Node2D:
	for node: Node in get_nodes_in_group(&"boss"):
		if node.get(&"awake") and not _is_dead(node):
			return node as Node2D
	return null


# --- Overrides ------------------------------------------------------------------


func _nav_region() -> Rect2i:
	var ground: Node = current_scene.find_children("Ground", "TileMapLayer", true, false)[0]
	return ground.call(&"get_used_rect")


## Houses, tents and other standing props block the way too.
func _build_nav() -> void:
	super._build_nav()
	for node: Node in current_scene.get_node(^"World").get_children():
		var solid: Variant = node.get(&"solid")
		if solid == null or solid == Vector2.ZERO:
			continue
		var foot: Vector2 = (node as Node2D).global_position
		var from: Vector2i = Vector2i(((foot - Vector2(solid.x / 2.0, solid.y)) / 16.0).floor())
		var to: Vector2i = Vector2i(((foot + Vector2(solid.x / 2.0, 0)) / 16.0).floor())
		for y: int in range(from.y, to.y + 1):
			for x: int in range(from.x, to.x + 1):
				_nav.set_point_solid(Vector2i(x, y))


## Beside a prop the hero can stand in a cell that counts as blocked: step out
## to the closest free one first.
func _steer(player: Node2D, goal: Vector2) -> Vector2:
	if _nav == null:
		_build_nav()
	var from: Vector2i = Vector2i((player.global_position / 16.0).floor())
	if not _nav.is_in_boundsv(from) or not _nav.is_point_solid(from):
		return super._steer(player, goal)
	var best: Vector2 = goal - player.global_position
	var best_distance: float = INF
	for y: int in range(-1, 2):
		for x: int in range(-1, 2):
			var cell: Vector2i = from + Vector2i(x, y)
			if not _nav.is_in_boundsv(cell) or _nav.is_point_solid(cell):
				continue
			var way: Vector2 = _nav.get_point_position(cell) - player.global_position
			if way.length() < best_distance:
				best = way
				best_distance = way.length()
	return best


func _hunt_elsewhere(player: Node2D, enemy: Node2D, delta: float) -> bool:
	var boss: Node2D = _awake_boss()
	if boss != null:
		if _fight_from < 0.0:
			_fight_from = _time
			_fight_taken = 0
			_fight_hits = 0
			_doing = {}
			_dealt = {}
			_watch_blows()
			_fight_name = String(boss.get(&"data").get(&"id"))
		return false
	if enemy != null and enemy.global_position.distance_to(player.global_position) < FIGHT_RANGE:
		return _chase_stuck(enemy, delta)
	var lair: Node = _lair()
	if lair == null:
		_set_move(Vector2.ZERO)
		return true
	_set_move(_steer(player, (lair.get(&"room_rect") as Rect2).get_center()))
	return true


## Bosses asleep in their halls are not targets yet; an awake one comes first
## unless something is closer.
func _closest_enemy(player: Node2D, area: Rect2 = Rect2()) -> Node2D:
	for node: Node in get_nodes_in_group(&"boss"):
		if not node.get(&"awake"):
			_ignored[node] = _time + 0.05
	return super._closest_enemy(player, area)


func _avoid_telegraph(player: Node2D) -> bool:
	for node: Node in get_nodes_in_group(&"ground_hazards"):
		var hazard: Node2D = node as Node2D
		var away: Vector2 = player.global_position - hazard.global_position
		if hazard.call(&"is_dangerous") and away.length() < float(hazard.get(&"radius")) + 8.0:
			_release_charge()
			_set_move(away if away.length() > 2.0 else Vector2.RIGHT)
			return true
	var boss: Node2D = _awake_boss()
	return boss != null and _avoid_boss(player, boss)


func _finish() -> void:
	# Drops leave no trace once worn or left on the floor, so look everywhere.
	var stacks: Array = []
	var character: Object = root.get_node(^"GameState").get(&"character")
	stacks.append_array(character.get(&"inventory").get(&"slots"))
	for slot: int in 8:
		stacks.append(character.call(&"equipped", slot))
	for node: Node in current_scene.find_children("*", "Area2D", true, false):
		if node.get(&"stack") != null:
			stacks.append(node.get(&"stack"))
	var found: PackedStringArray = []
	for stack: Object in stacks:
		if stack != null and stack.get(&"item").get(&"dropped_by"):
			found.append(String(stack.get(&"item").get(&"id")))
	print("RUN %s: %s | loot: %s" % [_class_id, "; ".join(_log), ", ".join(found)])
	super._finish()
