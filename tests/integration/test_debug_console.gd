extends GutTest
## The debug console's commands: items, gold, levels, skills, quests, spawning, moving,
## god mode and Tab completion.

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")

var hero: Character
var player: Player
var world: Node2D
var commands: DebugCommands
var _old_character: Character


func before_each() -> void:
	_old_character = GameState.character
	hero = GameState.new_character(&"warrior")
	hero.inventory.clear()
	world = Node2D.new()
	add_child_autofree(world)
	player = PLAYER.instantiate()
	world.add_child(player)
	commands = DebugCommands.new(get_tree())


func after_each() -> void:
	get_tree().paused = false
	GameState.character = _old_character


func test_give_puts_items_in_the_bag_by_id_or_name() -> void:
	assert_eq(commands.run("give iron_ore 5"), "Gave 5 iron_ore.")
	assert_eq(hero.inventory.count_of(&"iron_ore"), 5)
	assert_true(commands.run("give nothing_like_this").begins_with("!"))


func test_gold_level_and_xp() -> void:
	commands.run("gold 250")
	assert_eq(hero.gold, 250)
	commands.run("level 20")
	assert_eq(hero.level, 20)
	assert_eq(hero.talents.level, 20, "talent points follow the level")
	commands.run("xp %d" % hero.xp_to_next())
	assert_eq(hero.level, 21)


func test_skill_sets_a_level() -> void:
	commands.run("skill mining 30")
	assert_eq(hero.skill_level(&"mining"), 30)
	assert_true(commands.run("skill juggling 3").begins_with("!"))


func test_quests_start_finish_drop_and_reset() -> void:
	var quest: QuestData = QuestDB.all_quests()[0]
	var id: String = String(quest.id)
	commands.run("quest start " + id)
	assert_true(hero.quests.active.has(quest.id))
	commands.run("quest drop " + id)
	assert_false(hero.quests.active.has(quest.id))
	var gold: int = hero.gold
	assert_string_starts_with(commands.run("quest finish " + id), "Finished")
	assert_has(hero.quests.done, quest.id)
	assert_gt(hero.gold, gold - 1, "rewards paid")
	commands.run("quest reset " + id)
	assert_does_not_have(hero.quests.done, quest.id)


func test_spawn_puts_enemies_round_the_hero_at_a_level() -> void:
	var said: String = commands.run("spawn ash_raker 3 12")
	assert_string_starts_with(said, "Spawned 3")
	var found: Array[Enemy] = []
	for node: Node in world.get_children():
		if node is Enemy:
			found.append(node)
	assert_eq(found.size(), 3)
	assert_eq(found[0].level, 12)
	assert_true(commands.run("spawn no_such_beast").begins_with("!"))


func test_npc_offers_the_quests_of_that_name() -> void:
	var giver: String = QuestDB.all_quests()[0].giver
	assert_string_contains(commands.run("npc " + giver), giver)
	var npcs: Array[Node] = world.find_children("*", "Npc", true, false)
	assert_eq(npcs.size(), 1)
	assert_eq((npcs[0] as Npc).display_name, giver)


func test_tp_to_a_cell_and_kill() -> void:
	commands.run("tp 10 20")
	assert_eq(player.global_position, Vector2(168, 328))
	commands.run("spawn ash_raker 2")
	assert_eq(commands.run("kill"), "Killed 2.")


func test_god_mode_takes_no_damage() -> void:
	commands.run("god")
	var before: int = player.health.current
	player.health.take_damage(50)
	assert_eq(player.health.current, before)
	commands.run("god")
	player.health.take_damage(5)
	assert_lt(player.health.current, before)


func test_unknown_commands_and_completion() -> void:
	assert_string_starts_with(commands.run("dance"), "!")
	assert_eq(commands.complete("gi"), PackedStringArray(["give"]))
	assert_has(commands.complete("give iron_o"), "iron_ore")
	assert_has(commands.complete("quest st"), "start")
	assert_has(commands.complete("spawn ash_r"), "ash_raker")
	assert_has(commands.complete("dungeon ey"), "eye")
	assert_does_not_have(commands.complete("dungeon b"), "barrier")


func test_every_command_has_help_and_a_handler() -> void:
	for command: String in DebugCommands.HELP:
		assert_false(commands.run(command + " ").contains("No command"), command)


func test_the_console_opens_pauses_and_closes() -> void:
	var console: Node = get_tree().root.get_node(^"DebugConsole")
	console.call(&"open")
	assert_true(get_tree().paused)
	assert_eq(console.call(&"submit", "gold 7"), "Now 7 gold.")
	console.call(&"close")
	assert_false(get_tree().paused)
