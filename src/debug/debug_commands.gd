class_name DebugCommands
extends RefCounted
## What the debug console (DebugConsole) can do while playing: give items and gold, set
## levels and skills, spawn enemies and townsfolk, start, finish and drop quests, and move
## the hero (to a place in this scene, another land or a dungeon). `run(line)` does one
## command and returns what to print; `complete(line)` lists what the last word could be.

const ENEMY_DIRS: Array[String] = [
	"res://src/entities/enemies/",
	"res://src/entities/enemies/boss/",
	"res://src/entities/enemies/nest/",
]
const DUNGEON_DIR: String = "res://src/world/dungeons/"
const NPC_SCENE: String = "res://src/entities/npcs/npc.tscn"
## How far from the hero spawned things stand.
const SPAWN_REACH: float = 40.0
const MAX_LIST: int = 40
## command -> [usage, what it does]
const HELP: Dictionary[String, Array] = {
	"help": ["help [command]", "list the commands, or explain one"],
	"give": ["give <item> [count]", "put an item in the bag (id or part of its name)"],
	"items": ["items <part of a name>", "find item ids"],
	"gold": ["gold <amount>", "add gold"],
	"level": ["level <1-50>", "set the hero's level"],
	"xp": ["xp <amount>", "add experience"],
	"skill": ["skill <skill> <level>", "set a skill's level (melee, mining, cooking...)"],
	"heal": ["heal", "fill life and mana"],
	"god": ["god", "take no damage (again to stop)"],
	"spawn": ["spawn <enemy> [count] [level]", "spawn enemies or a boss beside you"],
	"npc": ["npc <name>", "spawn a townsperson; quests whose giver has that name are offered"],
	"kill": ["kill", "kill every enemy near you"],
	"quest": ["quest <start|finish|drop|reset> <id>", "change a quest, ignoring what it needs"],
	"quests": ["quests [part of an id]", "list quests and their state"],
	"tp": ["tp <place> | tp <x> <y>", "go to a waystone, door, landmark or person here, or a cell"],
	"places": ["places [part of a name]", "list the places in this scene for tp"],
	"land": ["land <land>", "travel to another land"],
	"dungeon": ["dungeon <id>", "go to a dungeon's entrance"],
	"time": ["time <hour>", "set the clock (0-24)"],
	"flag": ["flag <name> [off]", "set or clear a story switch"],
}
const STATES: Array[String] = ["locked", "available", "active", "ready", "done"]

var tree: SceneTree

var _handlers: Dictionary[String, Callable] = {}


func _init(p_tree: SceneTree) -> void:
	tree = p_tree
	_handlers = {
		"help": _help,
		"give": _give,
		"items": _items,
		"gold": _gold,
		"level": _level,
		"xp": _xp,
		"skill": _skill,
		"heal": _heal,
		"god": _god,
		"spawn": _spawn,
		"npc": _npc,
		"kill": _kill,
		"quest": _quest,
		"quests": _quests,
		"tp": _tp,
		"places": _places,
		"land": _land,
		"dungeon": _dungeon,
		"time": _time,
		"flag": _flag,
	}


## Does one command line; returns what to print (errors start with "!").
func run(line: String) -> String:
	var words: PackedStringArray = line.strip_edges().split(" ", false)
	if words.is_empty():
		return ""
	var command: String = words[0].to_lower()
	if not _handlers.has(command):
		return "! No command '%s'. Type help." % command
	var args: PackedStringArray = words.slice(1)
	return _handlers[command].call(args)


## What the last word of `line` could be (command names, ids, places), sorted.
func complete(line: String) -> PackedStringArray:
	var words: PackedStringArray = line.split(" ")
	var last: String = words[words.size() - 1].to_lower()
	var pool: PackedStringArray = []
	if words.size() == 1:
		pool = PackedStringArray(HELP.keys())
	else:
		pool = _choices(words[0].to_lower(), words.size() - 1)
	var found: PackedStringArray = []
	for choice: String in pool:
		if choice.begins_with(last):
			found.append(choice)
	found.sort()
	return found


func _choices(command: String, index: int) -> PackedStringArray:
	var pool: PackedStringArray = []
	match command:
		"give":
			pool = _item_ids() if index == 1 else pool
		"spawn":
			pool = _enemy_ids() if index == 1 else pool
		"quest":
			pool = (
				PackedStringArray(["start", "finish", "drop", "reset"])
				if index == 1
				else _quest_ids()
			)
		"tp":
			pool = PackedStringArray(_place_map().keys())
		"land":
			pool = PackedStringArray(
				Lands.ALL.keys().map(func(id: StringName) -> String: return id)
			)
		"dungeon":
			pool = _dungeon_ids()
		"skill":
			pool = PackedStringArray(Character.SKILLS) if index == 1 else pool
		"help":
			pool = PackedStringArray(HELP.keys())
	return pool


# --- The hero ------------------------------------------------------------------


func _character() -> Character:
	return GameState.ensure_character()


func _player() -> Player:
	return tree.get_first_node_in_group(Player.GROUP) as Player


func _help(args: PackedStringArray) -> String:
	if not args.is_empty() and HELP.has(args[0]):
		return "%s: %s" % [HELP[args[0]][0], HELP[args[0]][1]]
	var lines: PackedStringArray = []
	for command: String in HELP:
		lines.append("%s  %s" % [HELP[command][0], HELP[command][1]])
	return "\n".join(lines) + "\nTab completes, Up/Down goes through what you typed, Esc closes."


func _give(args: PackedStringArray) -> String:
	if args.is_empty():
		return "! " + HELP["give"][0]
	var item: ItemData = _find_item(args[0])
	if item == null:
		return "! No item like '%s' (try: items %s)." % [args[0], args[0]]
	var count: int = maxi(1, args[1].to_int()) if args.size() > 1 else 1
	var stack: ItemStack = ItemStack.new(item, count)
	var left: int = GameState.inventory.add_stack(stack)
	if count - left > 0:
		EventBus.loot_gained.emit(ItemStack.new(item, count - left))
	if left > 0:
		return "Gave %d %s; %d did not fit." % [count - left, item.id, left]
	return "Gave %d %s." % [count, item.id]


## An item by exact id, else the only one whose id or name contains `text`.
func _find_item(text: String) -> ItemData:
	var exact: ItemData = ItemDB.get_item(StringName(text))
	if exact != null:
		return exact
	var matches: Array[ItemData] = _items_like(text)
	return matches[0] if matches.size() == 1 else null


func _items_like(text: String) -> Array[ItemData]:
	var needle: String = text.to_lower().replace("_", " ")
	var found: Array[ItemData] = []
	for item: ItemData in ItemDB.all_items():
		var id: String = String(item.id).replace("_", " ")
		if needle in id or needle in item.display_name.to_lower():
			found.append(item)
	return found


func _items(args: PackedStringArray) -> String:
	if args.is_empty():
		return "! " + HELP["items"][0]
	var found: Array[ItemData] = _items_like(" ".join(args))
	var lines: PackedStringArray = []
	for item: ItemData in found.slice(0, MAX_LIST):
		lines.append("%s  (%s)" % [item.id, item.display_name])
	if found.size() > MAX_LIST:
		lines.append("... and %d more" % (found.size() - MAX_LIST))
	return "\n".join(lines) if not lines.is_empty() else "! Nothing like that."


func _item_ids() -> PackedStringArray:
	var ids: PackedStringArray = []
	for item: ItemData in ItemDB.all_items():
		ids.append(String(item.id))
	return ids


func _gold(args: PackedStringArray) -> String:
	var amount: int = args[0].to_int() if not args.is_empty() else 0
	if amount <= 0:
		return "! " + HELP["gold"][0]
	_character().add_gold(amount)
	EventBus.gold_gained.emit(amount)
	return "Now %d gold." % _character().gold


func _level(args: PackedStringArray) -> String:
	var to: int = clampi(args[0].to_int() if not args.is_empty() else 0, 0, XpCurve.MAX_LEVEL)
	if to <= 0:
		return "! " + HELP["level"][0]
	var character: Character = _character()
	character.level = to
	character.xp = 0
	character.stats_changed.emit()
	character.leveled_up.emit(to)
	return "Level %d." % to


func _xp(args: PackedStringArray) -> String:
	var amount: int = args[0].to_int() if not args.is_empty() else 0
	if amount <= 0:
		return "! " + HELP["xp"][0]
	var gained: int = _character().add_xp(amount)
	return "+%d XP (%d levels), now level %d." % [amount, gained, _character().level]


func _skill(args: PackedStringArray) -> String:
	if args.size() < 2 or StringName(args[0]) not in Character.SKILLS:
		return "! %s; skills: %s" % [HELP["skill"][0], ", ".join(Character.SKILLS)]
	var skill: StringName = StringName(args[0])
	var want: int = clampi(args[1].to_int(), 1, XpCurve.MAX_SKILL_LEVEL)
	var character: Character = _character()
	var need: int = XpCurve.skill_xp_for_level(want) - character.skill_xp.get(skill, 0)
	if need > 0:
		character.add_skill_xp(skill, need)
	else:
		character.skill_xp[skill] = XpCurve.skill_xp_for_level(want)
		character.stats_changed.emit()
	return "%s is level %d." % [skill, character.skill_level(skill)]


func _heal(_args: PackedStringArray) -> String:
	var player: Player = _player()
	if player == null:
		return "! No hero here."
	player.health.heal(player.health.max_health)
	player.mana = player.max_mana()
	return "Healed."


func _god(_args: PackedStringArray) -> String:
	var player: Player = _player()
	if player == null:
		return "! No hero here."
	player.health.invulnerable = not player.health.invulnerable
	return "God mode " + ("on." if player.health.invulnerable else "off.")


func _time(args: PackedStringArray) -> String:
	if args.is_empty() or not args[0].is_valid_float():
		return "! " + HELP["time"][0]
	_character().clock.set_hour(fposmod(args[0].to_float(), 24.0))
	return "It is %s." % _character().clock.text()


func _flag(args: PackedStringArray) -> String:
	if args.is_empty():
		return "! " + HELP["flag"][0]
	var flag: StringName = StringName(args[0])
	if args.size() > 1 and args[1] == "off":
		_character().flags.erase(flag)
		return "Cleared %s." % flag
	_character().set_flag(flag)
	return "Set %s." % flag


# --- Spawning ------------------------------------------------------------------


func _spawn(args: PackedStringArray) -> String:
	var player: Player = _player()
	if args.is_empty() or player == null:
		return "! " + HELP["spawn"][0] if player != null else "! No hero here."
	var path: String = _enemy_path(args[0])
	if path == "":
		return "! No enemy '%s'." % args[0]
	var count: int = clampi(args[1].to_int(), 1, 30) if args.size() > 1 else 1
	var at_level: int = args[2].to_int() if args.size() > 2 else _character().level
	var scene: PackedScene = load(path)
	for i: int in count:
		var enemy: Enemy = scene.instantiate() as Enemy
		if at_level > 0:
			enemy.level = at_level
		enemy.position = player.global_position + _around(i, count)
		player.get_parent().add_child(enemy)
	return "Spawned %d %s (level %d)." % [count, args[0], at_level]


func _enemy_path(id: String) -> String:
	for dir: String in ENEMY_DIRS:
		if ResourceLoader.exists(dir + id + ".tscn"):
			return dir + id + ".tscn"
	return ""


func _enemy_ids() -> PackedStringArray:
	var ids: PackedStringArray = []
	for dir: String in ENEMY_DIRS:
		for file: String in ResourceLoader.list_directory(dir):
			if file.ends_with(".tscn"):
				ids.append(file.get_basename())
	return ids


## A spot on a ring round the hero for the i-th of `count` things.
func _around(i: int, count: int) -> Vector2:
	return Vector2.RIGHT.rotated(TAU * i / maxf(count, 1) - PI * 0.5) * SPAWN_REACH


func _npc(args: PackedStringArray) -> String:
	var player: Player = _player()
	if args.is_empty() or player == null:
		return "! " + HELP["npc"][0] if player != null else "! No hero here."
	var title: String = " ".join(args)
	var npc: Npc = (load(NPC_SCENE) as PackedScene).instantiate() as Npc
	npc.display_name = title
	npc.sheet_row = _row_of(title)
	npc.lines = PackedStringArray(["I was put here by the console. Odd feeling."])
	npc.position = player.global_position + Vector2(0, -SPAWN_REACH)
	player.get_parent().add_child(npc)
	var offers: int = QuestDB.quests_for(title).size()
	return "Spawned %s (%d quests of theirs)." % [title, offers]


## The sheet row of a townsperson of that name here, else one picked from the name.
func _row_of(title: String) -> int:
	var scene: Node = tree.current_scene
	var folk: Array[Node] = []
	if scene != null:
		folk = scene.find_children("*", "Npc", true, false)
	for node: Node in folk:
		var other: Npc = node as Npc
		if other.display_name == title and other.sheet_row >= 0:
			return other.sheet_row
	var sheet: Texture2D = load(FrameAnimator.HEROES_PATH)
	var rows: int = maxi(1, sheet.get_height() / FrameAnimator.HERO_SIZE.y)
	return absi(hash(title)) % rows


func _kill(_args: PackedStringArray) -> String:
	var player: Player = _player()
	if player == null:
		return "! No hero here."
	var killed: int = 0
	for node: Node in tree.get_nodes_in_group(Enemy.GROUP):
		var enemy: Enemy = node as Enemy
		if enemy == null or enemy.health.is_dead():
			continue
		if enemy.global_position.distance_to(player.global_position) < 400.0:
			enemy.health.take_damage(enemy.health.current + enemy.health.shield)
			killed += 1
	return "Killed %d." % killed


# --- Quests --------------------------------------------------------------------


func _quest(args: PackedStringArray) -> String:
	if args.size() < 2:
		return "! " + HELP["quest"][0]
	var quest: QuestData = QuestDB.get_quest(StringName(args[1]))
	if quest == null:
		return "! No quest '%s' (try: quests %s)." % [args[1], args[1]]
	var log: QuestLog = _character().quests
	var said: String = "! " + HELP["quest"][0]
	match args[0]:
		"start":
			log.done.erase(quest.id)
			said = ("Started %s." if log.accept(quest) else "%s is already on.") % quest.id
		"finish":
			said = _finish(quest)
		"drop":
			log.active.erase(quest.id)
			log.changed.emit(quest.id)
			said = "Dropped %s." % quest.id
		"reset":
			log.active.erase(quest.id)
			log.done.erase(quest.id)
			log.changed.emit(quest.id)
			said = "Reset %s: it can be taken again." % quest.id
	return said


## Starts the quest if needed, fills every goal (bringing COLLECT items) and turns it in.
func _finish(quest: QuestData) -> String:
	var character: Character = _character()
	character.quests.accept(quest)
	var counts: Array = character.quests.active.get(quest.id, [])
	for i: int in quest.objectives.size():
		var goal: QuestObjective = quest.objectives[i]
		if goal.kind == QuestObjective.Kind.COLLECT:
			var short: int = goal.count - character.inventory.count_of(goal.target)
			var item: ItemData = ItemDB.get_item(goal.target)
			if short > 0 and item != null:
				character.inventory.add_stack(ItemStack.new(item, short))
		elif i < counts.size():
			counts[i] = goal.count
	var given: Array[ItemStack] = character.turn_in(quest, GameState.rng)
	if quest.id not in character.quests.done:
		return "! Could not finish %s (bag full?)." % quest.id
	return "Finished %s (+%d items)." % [quest.id, given.size()]


func _quests(args: PackedStringArray) -> String:
	var needle: String = args[0] if not args.is_empty() else ""
	var lines: PackedStringArray = []
	for quest: QuestData in QuestDB.all_quests():
		if needle != "" and needle not in String(quest.id):
			continue
		var state: int = _character().quest_state(quest)
		if needle == "" and state < QuestLog.Status.ACTIVE:
			continue  # with no filter: only what is on or done
		lines.append("%s  %s  (%s)" % [quest.id, STATES[state], quest.giver])
	lines.sort()
	if lines.size() > MAX_LIST:
		var more: int = lines.size() - MAX_LIST
		lines = lines.slice(0, MAX_LIST)
		lines.append("... and %d more" % more)
	return "\n".join(lines) if not lines.is_empty() else "No quests like that on (try a filter)."


func _quest_ids() -> PackedStringArray:
	var ids: PackedStringArray = []
	for quest: QuestData in QuestDB.all_quests():
		ids.append(String(quest.id))
	return ids


# --- Moving --------------------------------------------------------------------


func _tp(args: PackedStringArray) -> String:
	var player: Player = _player()
	if args.is_empty() or player == null:
		return "! " + HELP["tp"][0] if player != null else "! No hero here."
	var to: Vector2
	if args.size() >= 2 and args[0].is_valid_float() and args[1].is_valid_float():
		to = Vector2(args[0].to_float(), args[1].to_float()) * 16.0 + Vector2(8, 8)
	else:
		var places: Dictionary[String, Vector2] = _place_map()
		var key: String = _key(" ".join(args))
		if not places.has(key):
			return "! No place '%s' here (try: places)." % key
		to = places[key] + Vector2(0, 20)
	player.global_position = to
	player.velocity = Vector2.ZERO
	var camera: Camera2D = player.get_viewport().get_camera_2d()
	if camera != null:
		camera.reset_smoothing()
	return "Moved to cell (%d, %d)." % [floori(to.x / 16.0), floori(to.y / 16.0)]


## Every place in this scene by key: waystones, doors and ships, landmarks, townsfolk.
func _place_map() -> Dictionary[String, Vector2]:
	var map: Dictionary[String, Vector2] = {}
	var scene: Node = tree.current_scene
	if scene == null:
		return map
	for node: Node in scene.find_children("*", "Node2D", true, false):
		var key: String = ""
		if node is Waystone:
			key = String((node as Waystone).id)
		elif node is TravelGate:
			key = node.name
		elif node is Landmark:
			key = String((node as Landmark).id)
		elif node is Npc:
			key = (node as Npc).display_name
		if key != "":
			map[_key(key)] = (node as Node2D).global_position
	return map


func _key(text: String) -> String:
	return text.strip_edges().to_lower().replace(" ", "_")


func _places(args: PackedStringArray) -> String:
	var needle: String = _key(" ".join(args))
	var keys: Array = _place_map().keys().filter(func(k: String) -> bool: return needle in k)
	keys.sort()
	if keys.is_empty():
		return "! No places like that in this scene."
	return ", ".join(PackedStringArray(keys))


func _land(args: PackedStringArray) -> String:
	if args.is_empty() or not Lands.ALL.has(StringName(args[0])):
		return "! %s; lands: %s" % [HELP["land"][0], ", ".join(PackedStringArray(Lands.ALL.keys()))]
	var character: Character = _character()
	character.land = StringName(args[0])
	character.has_world_position = false
	GameState.spawn_point = &"Default"
	SceneRouter.change_scene(Lands.scene(character.land))
	return "Off to %s." % Lands.title(character.land)


func _dungeon(args: PackedStringArray) -> String:
	if args.is_empty() or not ResourceLoader.exists(DUNGEON_DIR + args[0] + ".tscn"):
		return "! %s; dungeons: %s" % [HELP["dungeon"][0], ", ".join(_dungeon_ids())]
	GameState.spawn_point = &"FromHub"
	SceneRouter.change_scene(DUNGEON_DIR + args[0] + ".tscn")
	return "Into %s." % args[0]


func _dungeon_ids() -> PackedStringArray:
	var ids: PackedStringArray = []
	for file: String in ResourceLoader.list_directory(DUNGEON_DIR):
		if file.ends_with(".tscn") and not file.ends_with("_map.tscn") and file != "barrier.tscn":
			ids.append(file.get_basename())
	return ids
