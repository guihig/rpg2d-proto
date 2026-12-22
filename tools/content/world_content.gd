extends RefCounted
## Open-world content for tools/build_content.gd (docs/OPEN_WORLD.md): the
## zone enemies (Thornback Boar, Dewling, Barkling) with their loot, the base
## level of every enemy (EnemyData.level; camps field them at other levels)
## and the zone quests (Elder Maribel -> Scout Fenna at Thornwatch, and
## Bogwarden Hale at Mirestead).
##
## Balance: Hearthmeadow is levels 1–3. A boar is a slow, hard-hitting charger
## (telegraphed 0.6 s, so it can be dodged); dewlings are weak and keep their
## distance, spitting slow rings. Both give a little less XP than cave enemies,
## since camps respawn. Whisperwood is levels 3–5: barklings are slow, tough
## (defense 2) and shoot aimed 3-seed volleys; spiders, wisps and a few shades
## come out of the Hollow into the wood. Mirefen is levels 5–7: bog lurkers
## hide in the mud (can't be hit) until you're close, then lunge hard; marsh
## shades drift and fire slow, wide spirals.

## Enemy id -> base level. Dungeon enemies sit at their dungeon's range.
const LEVELS: Dictionary[StringName, int] = {
	&"dewling": 1,
	&"thornback_boar": 2,
	&"barkling": 4,
	&"bog_lurker": 6,
	&"marsh_shade": 6,
	&"cave_spider": 2,
	&"cave_bat": 2,
	&"wisp": 4,
	&"hollow_shade": 5,
	&"hollow_warden": 6,
}

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


func build_enemies() -> void:
	var potions: LootTable = load("res://data/loot_tables/potions.tres")
	var gear: LootTable = load("res://data/loot_tables/gear.tres")

	var boar_loot: LootTable = LootTable.new()
	boar_loot.nothing_weight = 22
	boar_loot.entries = [_sub(potions, 3), _sub(gear, 1)]
	var boar: EnemyData = EnemyData.new()
	boar.id = &"thornback_boar"
	boar.display_name = "Thornback Boar"
	boar.stats = _builder.call(
		&"_stats", {&"max_hp": 14, &"attack": 2, &"move_speed": 52.0, &"crit_multiplier": 1.5}
	)
	boar.xp = 4
	boar.gold_min = 1
	boar.gold_max = 4
	boar.gold_chance = 0.3
	boar.loot_table = _save(boar_loot, "res://data/loot_tables/thornback_boar.tres")
	boar.aggro_range = 100.0
	boar.leash_range = 220.0
	boar.attack_range = 60.0
	boar.attack_cooldown = 1.8
	_save(boar, "res://data/enemies/thornback_boar.tres")

	var rings: BulletPattern = _save(
		(
			_builder
			. call(
				&"_pattern",
				{
					"count": 6,
					"spread_degrees": 360.0,
					"speed": 50.0,
					"damage": 2,
					"waves": 1,
					"windup": 0.5,
				}
			)
		),
		"res://data/patterns/dewling_ring.tres"
	)
	var dew_loot: LootTable = LootTable.new()
	dew_loot.nothing_weight = 24
	dew_loot.entries = [_sub(potions, 3), _sub(gear, 1)]
	var dewling: EnemyData = EnemyData.new()
	dewling.id = &"dewling"
	dewling.display_name = "Dewling"
	dewling.stats = _builder.call(
		&"_stats", {&"max_hp": 7, &"attack": 1, &"move_speed": 38.0, &"crit_multiplier": 1.5}
	)
	dewling.xp = 2
	dewling.gold_min = 1
	dewling.gold_max = 2
	dewling.gold_chance = 0.3
	dewling.loot_table = _save(dew_loot, "res://data/loot_tables/dewling.tres")
	dewling.aggro_range = 120.0
	dewling.leash_range = 200.0
	dewling.attack_range = 110.0
	dewling.attack_cooldown = 2.0
	dewling.preferred_distance = 70.0
	dewling.patterns = [rings]
	_save(dewling, "res://data/enemies/dewling.tres")
	_build_barkling(potions, gear)
	_build_mire(potions, gear)


func _build_mire(potions: LootTable, gear: LootTable) -> void:
	var loot: LootTable = LootTable.new()
	loot.nothing_weight = 16
	loot.entries = [_sub(potions, 3), _sub(gear, 2), _builder.call(&"_entry", &"iron_ore", 2)]
	var lurker: EnemyData = EnemyData.new()
	lurker.id = &"bog_lurker"
	lurker.display_name = "Bog Lurker"
	lurker.stats = _builder.call(
		&"_stats",
		{&"max_hp": 26, &"attack": 4, &"defense": 1, &"move_speed": 46.0, &"crit_multiplier": 1.5}
	)
	lurker.xp = 12
	lurker.gold_min = 3
	lurker.gold_max = 8
	lurker.gold_chance = 0.4
	lurker.loot_table = _save(loot, "res://data/loot_tables/bog_lurker.tres")
	lurker.aggro_range = 70.0
	lurker.leash_range = 200.0
	lurker.attack_range = 60.0
	lurker.attack_cooldown = 1.6
	_save(lurker, "res://data/enemies/bog_lurker.tres")

	var spiral: BulletPattern = _save(
		(
			_builder
			. call(
				&"_pattern",
				{
					"count": 4,
					"spread_degrees": 360.0,
					"speed": 58.0,
					"damage": 4,
					"waves": 6,
					"wave_delay": 0.16,
					"rotation_per_wave_degrees": 28.0,
					"windup": 0.55,
				}
			)
		),
		"res://data/patterns/marsh_spiral.tres"
	)
	var shade_loot: LootTable = LootTable.new()
	shade_loot.nothing_weight = 16
	shade_loot.entries = [
		_sub(potions, 3), _sub(gear, 2), _builder.call(&"_entry", &"spirit_shard", 2)
	]
	var shade: EnemyData = EnemyData.new()
	shade.id = &"marsh_shade"
	shade.display_name = "Marsh Shade"
	shade.stats = _builder.call(
		&"_stats",
		{&"max_hp": 24, &"attack": 1, &"defense": 2, &"move_speed": 32.0, &"crit_multiplier": 1.5}
	)
	shade.xp = 12
	shade.gold_min = 4
	shade.gold_max = 9
	shade.gold_chance = 0.5
	shade.loot_table = _save(shade_loot, "res://data/loot_tables/marsh_shade.tres")
	shade.aggro_range = 140.0
	shade.leash_range = 240.0
	shade.attack_range = 130.0
	shade.attack_cooldown = 2.0
	shade.preferred_distance = 95.0
	shade.patterns = [spiral]
	_save(shade, "res://data/enemies/marsh_shade.tres")


func _build_barkling(potions: LootTable, gear: LootTable) -> void:
	var seeds: BulletPattern = _save(
		(
			_builder
			. call(
				&"_pattern",
				{
					"count": 3,
					"spread_degrees": 24.0,
					"speed": 95.0,
					"damage": 3,
					"waves": 2,
					"wave_delay": 0.25,
					"windup": 0.55,
				}
			)
		),
		"res://data/patterns/barkling_seeds.tres"
	)
	var loot: LootTable = LootTable.new()
	loot.nothing_weight = 18
	loot.entries = [_sub(potions, 3), _sub(gear, 1), _builder.call(&"_entry", &"spider_silk", 2)]
	var barkling: EnemyData = EnemyData.new()
	barkling.id = &"barkling"
	barkling.display_name = "Barkling"
	barkling.stats = _builder.call(
		&"_stats",
		{&"max_hp": 20, &"attack": 1, &"defense": 2, &"move_speed": 30.0, &"crit_multiplier": 1.5}
	)
	barkling.xp = 8
	barkling.gold_min = 2
	barkling.gold_max = 6
	barkling.gold_chance = 0.4
	barkling.loot_table = _save(loot, "res://data/loot_tables/barkling.tres")
	barkling.aggro_range = 130.0
	barkling.leash_range = 230.0
	barkling.attack_range = 130.0
	barkling.attack_cooldown = 1.9
	barkling.preferred_distance = 85.0
	barkling.patterns = [seeds]
	_save(barkling, "res://data/enemies/barkling.tres")


## Sets EnemyData.level on every saved enemy (call after all are built).
func apply_levels() -> void:
	for id: StringName in LEVELS:
		var path: String = "res://data/enemies/%s.tres" % id
		var data: EnemyData = load(path)
		if data == null:
			push_error("World content: no enemy %s" % id)
			continue
		data.level = LEVELS[id]
		ResourceSaver.save(data, path)


func build_quests(items: Dictionary[StringName, ItemData]) -> void:
	var explore: QuestObjective.Kind = QuestObjective.Kind.EXPLORE
	var north: QuestData = _quest(&"elder_north", "The Road North", "Elder Maribel")
	north.requires = [&"elder_1_brood"]
	north.objectives = [_objective(explore, &"thornwatch", "Reach Thornwatch")]
	north.offer_lines = [
		"Our scouts keep a fire at Thornwatch, in Whisperwood, past the north pass.",
		"We've heard nothing from them in days. Go and see they're still breathing.",
	]
	north.reminder_lines = ["North gate, then up through the pass. Follow the smoke."]
	north.complete_lines = ["Fenna's alive? Good. Too stubborn to die, that one."]
	north.reward_gold = 20
	north.reward_xp = 40
	north.reward_items = [items[&"greater_potion"]]
	_save(north, "res://data/quests/elder_north.tres")

	var bark: QuestData = _quest(&"scout_1_bark", "Walking Wood", "Scout Fenna")
	bark.requires = [&"elder_north"]
	bark.objectives = [
		_builder.call(&"_objective", QuestObjective.Kind.KILL, &"barkling", 5, "Barklings felled")
	]
	bark.offer_lines = [
		"See those stumps? Watch them long enough and they walk.",
		"Barklings. They spit seeds hard enough to break skin. Fell five for me.",
	]
	bark.reminder_lines = ["Five barklings. They're slow; their seeds aren't."]
	bark.complete_lines = ["Five less trees with a grudge. Take this, you've earned it."]
	bark.reward_gold = 45
	bark.reward_xp = 90
	bark.reward_gear_rarity = ItemData.Rarity.UNCOMMON
	_save(bark, "res://data/quests/scout_1_bark.tres")

	var eyes: QuestData = _quest(&"scout_2_eyes", "Eyes on the Wood", "Scout Fenna")
	eyes.requires = [&"scout_1_bark"]
	eyes.objectives = [
		_objective(explore, &"moonpool", "Find the Moonpool"),
		_objective(explore, &"hollow_mouth", "Find the Hollow's mouth"),
	]
	eyes.offer_lines = [
		"Lights have been drifting out of the Hollow, east to the Moonpool and back.",
		"Look at both for me: the pool to the north-east, the cave mouth to the west.",
	]
	eyes.reminder_lines = ["The Moonpool, north-east. The Hollow's mouth, west."]
	eyes.complete_lines = [
		"Wisps at the pool, shades at the mouth. Whatever's in the Hollow is waking.",
		"Tell Maribel. And take this; it's better on you than in my pack.",
	]
	eyes.reward_gold = 60
	eyes.reward_xp = 120
	eyes.reward_gear_rarity = ItemData.Rarity.RARE
	_save(eyes, "res://data/quests/scout_2_eyes.tres")
	_build_mire_quests()


func _build_mire_quests() -> void:
	var explore: QuestObjective.Kind = QuestObjective.Kind.EXPLORE
	var kill: QuestObjective.Kind = QuestObjective.Kind.KILL
	var east: QuestData = _quest(&"elder_east", "East of the Fields", "Elder Maribel")
	east.requires = [&"elder_north"]
	east.objectives = [_objective(explore, &"mirestead", "Reach Mirestead")]
	east.offer_lines = [
		"Past the farm, the road turns to boards and the boards turn to mud. Mirefen.",
		"Hale keeps the last dry ground out there, at Mirestead. Take them my regards.",
		"And don't go wading. Not there.",
	]
	east.reminder_lines = ["Follow the farm track east, over the causeway."]
	east.complete_lines = ["Hale's still out there? Stubborn as the mud itself."]
	east.reward_gold = 30
	east.reward_xp = 70
	_save(east, "res://data/quests/elder_east.tres")

	var teeth: QuestData = _quest(&"mire_1_lurkers", "Teeth in the Mud", "Bogwarden Hale")
	teeth.objectives = [_builder.call(&"_objective", kill, &"bog_lurker", 6, "Bog lurkers slain")]
	teeth.offer_lines = [
		"The lurkers sit under the mud with their mouths open. You won't see them.",
		"You'll see the mud move, though. When it does, swing. Six of them, if you can.",
	]
	teeth.reminder_lines = ["Six lurkers. Walk slow near the pools and let them come up."]
	teeth.complete_lines = ["Six! The ferry folk might even come back. Here, for your trouble."]
	teeth.reward_gold = 70
	teeth.reward_xp = 160
	teeth.reward_gear_rarity = ItemData.Rarity.UNCOMMON
	_save(teeth, "res://data/quests/mire_1_lurkers.tres")

	var shrine: QuestData = _quest(&"mire_2_shrine", "The Drowned Shrine", "Bogwarden Hale")
	shrine.requires = [&"mire_1_lurkers"]
	shrine.objectives = [
		_objective(explore, &"sunken_shrine", "Find the Sunken Shrine"),
		_builder.call(&"_objective", kill, &"marsh_shade", 4, "Marsh shades laid to rest"),
	]
	shrine.offer_lines = [
		"North-east, there's a ring of old stones half under the water. A shrine, once.",
		"Something there glows at night, and the shades gather to it. Go and look.",
		"And if four of them go back to sleep for good, I won't complain.",
	]
	shrine.reminder_lines = ["The shrine is north-east, past the shades' pools."]
	shrine.complete_lines = [
		"Green light and old stone. Whatever the shrine was for, it still remembers.",
		"Take this. I found it in the mud, and I'd rather it went somewhere useful.",
	]
	shrine.reward_gold = 100
	shrine.reward_xp = 240
	shrine.reward_gear_rarity = ItemData.Rarity.RARE
	_save(shrine, "res://data/quests/mire_2_shrine.tres")


func _quest(id: StringName, title: String, giver: String) -> QuestData:
	var quest: QuestData = QuestData.new()
	quest.id = id
	quest.title = title
	quest.giver = giver
	return quest


func _objective(kind: QuestObjective.Kind, place: StringName, label: String) -> QuestObjective:
	return _builder.call(&"_objective", kind, place, 1, label)


func _save(resource: Resource, path: String) -> Resource:
	return _builder.call(&"_save", resource, path)


func _sub(table: LootTable, weight: int) -> LootEntry:
	return _builder.call(&"_sub", table, weight)
