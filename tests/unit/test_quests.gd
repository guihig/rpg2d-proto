extends GutTest
## QuestLog progress, turn-in rewards, prerequisites and saving.

const WARRIOR: ClassData = preload("res://data/classes/warrior.tres")
const MAGE: ClassData = preload("res://data/classes/mage.tres")
const ORE: ItemData = preload("res://data/items/iron_ore.tres")

var character: Character
var rng: RandomNumberGenerator


func before_each() -> void:
	character = Character.create(WARRIOR)
	rng = RandomNumberGenerator.new()
	rng.seed = 5


func _quest(id: StringName) -> QuestData:
	var quest: QuestData = QuestDB.get_quest(id)
	assert_not_null(quest, "quest %s exists" % id)
	return quest


func test_all_quests_are_valid() -> void:
	var world_text: String = ""
	for land: StringName in Lands.ALL:
		world_text += FileAccess.get_file_as_string(Lands.scene(land))
	var quests: Array[QuestData] = QuestDB.all_quests()
	assert_gte(quests.size(), 3)
	for quest: QuestData in quests:
		assert_false(quest.objectives.is_empty(), "%s has objectives" % quest.id)
		assert_false(quest.offer_lines.is_empty(), "%s has offer lines" % quest.id)
		for required: StringName in quest.requires:
			assert_not_null(QuestDB.get_quest(required), "%s requires a real quest" % quest.id)
		for objective: QuestObjective in quest.objectives:
			if objective.kind == QuestObjective.Kind.COLLECT:
				assert_not_null(ItemDB.get_item(objective.target), "collect target exists")
			elif objective.kind == QuestObjective.Kind.EXPLORE:
				assert_true(
					(
						ResourceLoader.exists("res://data/zones/%s.tres" % objective.target)
						or world_text.contains('id = &"%s"' % objective.target)
						or ItemDB.get_item(objective.target.trim_prefix("own_")) is CampKitData
						or objective.target in _homestead_places()
						or objective.target == LampPost.PLACE
					),
					"place %s is a zone, a landmark or something to do" % objective.target
				)
			elif objective.kind == QuestObjective.Kind.CRAFT:
				assert_not_null(ItemDB.get_item(objective.target), "craft target exists")
			else:
				assert_true(
					ResourceLoader.exists("res://data/enemies/%s.tres" % objective.target),
					"kill target %s exists" % objective.target
				)


## Every place a finished house counts as.
func _homestead_places() -> Array[StringName]:
	var home: Homestead = Homestead.new()
	home.plots.append(Lands.HOME)
	for room: HomeRoomData in HomeCatalog.open().rooms:
		home.rooms.append(room.id)
	# A dug bed, and what comes out of it.
	return home.places() + ([&"own_bed", &"grown_herb"] as Array[StringName])


func test_every_quest_giver_lives_somewhere() -> void:
	var name_line: RegEx = RegEx.create_from_string('display_name = "([^"]*)"')
	var folk: Dictionary[String, bool] = {}
	for folder: String in ["res://src/world/overworld/", "res://src/world/dungeons/"]:
		for file: String in DirAccess.get_files_at(folder):
			# (the _map scenes hold only tiles, and are huge)
			if not file.ends_with(".tscn") or file.ends_with("_map.tscn"):
				continue
			for found: RegExMatch in name_line.search_all(
				FileAccess.get_file_as_string(folder + file)
			):
				folk[found.get_string(1)] = true
	for quest: QuestData in QuestDB.all_quests():
		assert_true(folk.has(quest.giver), "%s, giver of %s" % [quest.giver, quest.id])


func test_quest_gear_is_from_the_quests_land() -> void:
	var quest: QuestData = _quest(&"port_1_crabs")
	assert_eq(quest.reward_gear_tier, 2)
	character.quests.accept(quest)
	for i: int in 8:
		character.quests.record_kill(&"tide_crab")
	for stack: ItemStack in character.turn_in(quest, rng):
		if stack.item is EquipmentData:
			assert_eq((stack.item as EquipmentData).tier, 2)
			assert_true(WARRIOR.can_use(stack.item))


func test_kill_quest_flow() -> void:
	var quest: QuestData = _quest(&"elder_1_brood")
	assert_eq(character.quest_state(quest), QuestLog.Status.AVAILABLE)
	character.quests.record_kill(&"cave_spider")
	assert_true(character.quests.accept(quest))
	assert_false(character.quests.accept(quest), "no double accept")
	assert_eq(character.quest_state(quest), QuestLog.Status.ACTIVE)
	assert_eq(
		character.quests.progress(quest, 0, character.inventory), 0, "kills before don't count"
	)
	for i: int in 10:
		character.quests.record_kill(&"cave_spider")
	character.quests.record_kill(&"wisp")
	assert_eq(character.quests.progress(quest, 0, character.inventory), 6, "capped at the goal")
	assert_eq(character.quest_state(quest), QuestLog.Status.READY)

	var gold: int = character.gold
	var rewards: Array[ItemStack] = character.turn_in(quest, rng)
	assert_eq(character.quest_state(quest), QuestLog.Status.DONE)
	assert_eq(character.gold, gold + quest.reward_gold)
	assert_eq(rewards.size(), quest.reward_items.size())
	assert_true(character.turn_in(quest, rng).is_empty(), "can't turn in twice")


func test_explore_quest_is_done_on_arrival() -> void:
	var quest: QuestData = _quest(&"scout_2_eyes")
	character.quests.record_place(&"moonpool")
	character.quests.accept(quest)
	assert_eq(character.quests.progress(quest, 0, character.inventory), 0, "before doesn't count")
	character.quests.record_place(&"moonpool")
	character.quests.record_place(&"thornwatch")
	assert_eq(character.quests.progress(quest, 0, character.inventory), 1)
	assert_eq(character.quest_state(quest), QuestLog.Status.ACTIVE, "one place to go")
	character.quests.record_place(&"hollow_mouth")
	assert_eq(character.quest_state(quest), QuestLog.Status.READY)


func test_prerequisites() -> void:
	var first: QuestData = _quest(&"elder_1_brood")
	var second: QuestData = _quest(&"elder_2_lights")
	assert_eq(character.quest_state(second), QuestLog.Status.UNAVAILABLE)
	character.quests.accept(first)
	for i: int in 6:
		character.quests.record_kill(&"cave_spider")
	character.turn_in(first, rng)
	assert_eq(character.quest_state(second), QuestLog.Status.AVAILABLE)


func test_collect_quest_takes_items_and_gives_class_gear() -> void:
	var mage: Character = Character.create(MAGE)
	var quest: QuestData = _quest(&"smith_1_ore")
	mage.quests.accept(quest)
	mage.inventory.add(ORE, 3)
	assert_eq(mage.quest_state(quest), QuestLog.Status.ACTIVE)
	mage.inventory.add(ORE, 4)
	assert_eq(mage.quest_state(quest), QuestLog.Status.READY)
	var rewards: Array[ItemStack] = mage.turn_in(quest, rng)
	assert_eq(mage.inventory.count_of(&"iron_ore"), 2, "only 5 taken")
	var gear: Array[ItemStack] = rewards.filter(
		func(s: ItemStack) -> bool: return s.item is EquipmentData
	)
	assert_eq(gear.size(), 1)
	if gear.size() == 1:
		assert_true(MAGE.can_use(gear[0].item), "reward gear suits the class")
		assert_eq(gear[0].item.rarity, quest.reward_gear_rarity)


func test_quests_and_flags_are_saved() -> void:
	var first: QuestData = _quest(&"elder_1_brood")
	var ore: QuestData = _quest(&"smith_1_ore")
	character.quests.accept(first)
	character.quests.record_kill(&"cave_spider")
	character.quests.record_kill(&"cave_spider")
	character.quests.accept(ore)
	character.quests.done.append(&"some_old_quest")
	character.set_flag(&"reached_hollow")
	var copy: Character = Character.from_dict(
		JSON.parse_string(JSON.stringify(character.to_dict())),
		func(_id: StringName) -> ClassData: return WARRIOR
	)
	assert_eq(copy.quests.progress(first, 0, copy.inventory), 2)
	assert_eq(copy.quest_state(ore), QuestLog.Status.ACTIVE)
	assert_true(&"some_old_quest" in copy.quests.done)
	assert_true(copy.has_flag(&"reached_hollow"))
	assert_false(copy.has_flag(&"reached_burrows"))
