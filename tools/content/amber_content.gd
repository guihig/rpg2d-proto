extends RefCounted
## The Amberlands (levels 9-15) for tools/build_content.gd: nine enemies with their
## shots and loot, the desert's herbs, raw amber and what is brewed and forged from
## them, Port Amber's shop, and the quests. The gear is in amber_items.gd, the land
## itself in amber_layout.gd, roles and spells in enemy_roles.gd (which also sets the
## final HP and XP).
##
## Balance: XP per kill follows the curve so a level still takes 20-25 kills. Shots
## hit for 11-15 (the ridge: 6), lunges for 16-35.
## The heavy fighters are steady: hits don't stop a lunge they have started.
##   Tide Crab 9       buried in the sand until you step close, armored, sidles
##   Wrecker 10        keeps far away and throws fast harpoons
##   Palmcat 11        the longest, fastest pounce; soft when it lands
##   Frondling 11      mends its friends and rains seeds: break it first
##   Dune Skitter 12   spits a fan of spines, then rushes in
##   Sand Wraith 12    quicksand under your feet and a slow storm of sand
##   Mesa Reaver 14    quick, tough blade fighter
##   Sun Acolyte 14    calls the noon down on you
##   Clay Colossus 14  the elite: slow, heavy, hardly moved

const AmberItems = preload("res://tools/content/amber_items.gd")

const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const COLLECT: QuestObjective.Kind = QuestObjective.Kind.COLLECT
const EXPLORE: QuestObjective.Kind = QuestObjective.Kind.EXPLORE
const CRAFT: QuestObjective.Kind = QuestObjective.Kind.CRAFT
const RARE: int = ItemData.Rarity.RARE
const EPIC: int = ItemData.Rarity.EPIC
const NO_GEAR: int = -1

## Pattern file -> its values.
const PATTERNS: Dictionary[String, Dictionary] = {
	"wrecker_harpoon": {"speed": 175.0, "damage": 11, "windup": 0.5, "lifetime": 1.3},
	"skitter_spines":
	{"count": 3, "spread_degrees": 30.0, "speed": 125.0, "damage": 8, "windup": 0.45},
	"frondling_seeds":
	{
		"count": 5,
		"spread_degrees": 60.0,
		"speed": 82.0,
		"damage": 7,
		"waves": 2,
		"wave_delay": 0.3,
	},
	"wraith_storm":
	{
		"count": 4,
		"spread_degrees": 360.0,
		"speed": 66.0,
		"damage": 7,
		"waves": 7,
		"wave_delay": 0.15,
		"rotation_per_wave_degrees": 24.0,
	},
	"wraith_gust":
	{
		"count": 3,
		"spread_degrees": 26.0,
		"speed": 105.0,
		"damage": 7,
		"waves": 2,
		"wave_delay": 0.2
	},
	"acolyte_ring":
	{
		"count": 12,
		"spread_degrees": 360.0,
		"speed": 78.0,
		"damage": 8,
		"waves": 2,
		"wave_delay": 0.35,
		"rotation_per_wave_degrees": 15.0,
	},
	"acolyte_glare":
	{
		"count": 2,
		"spread_degrees": 14.0,
		"speed": 130.0,
		"damage": 8,
		"waves": 3,
		"wave_delay": 0.16
	},
}
## Enemy id -> [name, level, XP, {stat: value}, {EnemyData field: value}, gold (low, high,
## chance), loot: weight of nothing, of gear, {item: weight}]. HP comes from TOUGHNESS.
const ENEMIES: Dictionary[StringName, Array] = {
	&"tide_crab":
	[
		"Tide Crab",
		9,
		18,
		{&"attack": 10, &"defense": 8, &"move_speed": 52.0},
		{
			"steady": true,
			"aggro_range": 75.0,
			"leash_range": 210.0,
			"attack_range": 58.0,
			"attack_cooldown": 1.3
		},
		[6, 12, 0.4],
		[16, 2, {&"iron_ore": 2}],
	],
	&"wrecker":
	[
		"Wrecker",
		10,
		20,
		{&"attack": 4, &"defense": 3, &"move_speed": 48.0},
		{
			"aggro_range": 165.0,
			"leash_range": 270.0,
			"attack_range": 150.0,
			"attack_cooldown": 1.3,
			"preferred_distance": 105.0
		},
		[8, 16, 0.55],
		[14, 2, {&"iron_ore": 2}],
	],
	&"palmcat":
	[
		"Palmcat",
		11,
		23,
		{&"attack": 12, &"defense": 3, &"move_speed": 72.0},
		{
			"steady": true,
			"aggro_range": 130.0,
			"leash_range": 260.0,
			"attack_range": 82.0,
			"attack_cooldown": 1.4
		},
		[4, 9, 0.3],
		[16, 2, {}],
	],
	&"frondling":
	[
		"Frondling",
		11,
		25,
		{&"attack": 4, &"defense": 4, &"move_speed": 34.0},
		{
			"aggro_range": 140.0,
			"leash_range": 240.0,
			"attack_range": 135.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 95.0
		},
		[5, 10, 0.4],
		[14, 2, {&"palmheart": 3}],
	],
	&"dune_skitter":
	[
		"Dune Skitter",
		12,
		26,
		{&"attack": 11, &"defense": 5, &"move_speed": 62.0},
		{
			"aggro_range": 140.0,
			"leash_range": 260.0,
			"attack_range": 62.0,
			"attack_cooldown": 1.2,
			"shoot_range": 135.0,
			"shoot_cooldown": 2.5
		},
		[6, 12, 0.35],
		[14, 2, {&"raw_amber": 1}],
	],
	&"sand_wraith":
	[
		"Sand Wraith",
		12,
		28,
		{&"attack": 5, &"defense": 4, &"move_speed": 38.0},
		{
			"aggro_range": 155.0,
			"leash_range": 260.0,
			"attack_range": 140.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 95.0
		},
		[9, 18, 0.5],
		[12, 2, {&"spirit_shard": 2, &"raw_amber": 1}],
	],
	&"mesa_reaver":
	[
		"Mesa Reaver",
		14,
		32,
		{&"attack": 17, &"defense": 8, &"move_speed": 74.0},
		{
			"steady": true,
			"aggro_range": 140.0,
			"leash_range": 260.0,
			"attack_range": 68.0,
			"attack_cooldown": 0.8
		},
		[12, 24, 0.6],
		[12, 3, {&"raw_amber": 1}],
	],
	&"sun_acolyte":
	[
		"Sun Acolyte",
		14,
		34,
		{&"attack": 6, &"defense": 5, &"move_speed": 40.0},
		{
			"aggro_range": 155.0,
			"leash_range": 260.0,
			"attack_range": 145.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 105.0
		},
		[14, 28, 0.6],
		[12, 3, {&"spirit_shard": 2}],
	],
	&"clay_colossus":
	[
		"Clay Colossus",
		14,
		62,
		{&"attack": 22, &"defense": 14, &"move_speed": 34.0},
		{
			"steady": true,
			"aggro_range": 115.0,
			"leash_range": 230.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.7
		},
		[25, 45, 0.85],
		[5, 5, {&"raw_amber": 4}],
	],
}

## [id, name, icon (atlas cell), rarity, value, description]
const MATERIALS: Array[Array] = [
	[
		&"brinebell",
		"Brinebell",
		Vector2i(10, 97),
		1,
		14,
		"A blue shore flower. It rings if you flick it."
	],
	[&"palmheart", "Palmheart", Vector2i(11, 97), 1, 16, "The tender middle of a young palm."],
	[&"sunspine", "Sunspine", Vector2i(12, 97), 1, 18, "A cactus flower that never closes."],
	[&"rustroot", "Rustroot", Vector2i(13, 97), 2, 24, "Red as the mesa, and as hard to pull out."],
	[
		&"raw_amber",
		"Raw Amber",
		Vector2i(14, 97),
		2,
		26,
		"Old sunlight. Orrin Brasshand forges it."
	],
]
## [id, name, icon, rarity, value, heal]
const POTIONS: Array[Array] = [
	[&"brine_tonic", "Brine Tonic", Vector2i(15, 97), 2, 80, 115],
	[&"palmheart_cordial", "Palmheart Cordial", Vector2i(0, 98), 3, 110, 145],
	[&"noonfire_elixir", "Noonfire Elixir", Vector2i(1, 98), 3, 160, 190],
]
const PICKED: Vector2i = Vector2i(11, 30)
const SPENT_AMBER: Vector2i = Vector2i(9, 97)
## [id, name, verb, item, gathering level, xp, node cell, respawn s]. One herb per
## region, a region's worth of Gathering apart, as in the Hearthlands.
const NODES: Array[Array] = [
	[&"brinebell", "Brinebell", "Pick", &"brinebell", 9, 70, Vector2i(4, 97), 120.0],
	[&"palmheart", "Palmheart", "Cut", &"palmheart", 11, 90, Vector2i(5, 97), 120.0],
	[&"sunspine", "Sunspine", "Pick", &"sunspine", 13, 115, Vector2i(6, 97), 120.0],
	[&"rustroot", "Rustroot", "Dig up", &"rustroot", 15, 145, Vector2i(7, 97), 120.0],
	[&"amber_vein", "Amber Vein", "Mine", &"raw_amber", 8, 80, Vector2i(8, 97), 180.0],
]
## [output, count, alchemy level, gold, xp, {herb: count}]
const BREWS: Array[Array] = [
	[&"superior_potion", 2, 5, 14, 60, {&"brinebell": 2}],
	[&"brine_tonic", 2, 9, 30, 120, {&"brinebell": 3}],
	[&"palmheart_cordial", 2, 11, 45, 160, {&"palmheart": 2, &"brinebell": 1}],
	[&"noonfire_elixir", 1, 14, 70, 220, {&"rustroot": 2, &"sunspine": 2}],
]
## id -> [title, giver, needs, goals [[kind, target, count, label], ..], offer, reminder,
## done, gold, xp, gear rarity, [items]].
const QUESTS: Dictionary[StringName, Array] = {
	&"elder_across":
	[
		"Word from Across the Water",
		"Elder Maribel",
		[&"ridge_2_watch"],
		[[EXPLORE, &"port_amber", 1, "Sail to Port Amber"]],
		[
			"There's a letter. Sand in the envelope, and salt on the stamp.",
			"Port Amber, over the water. They're asking for anyone who can hold a blade.",
			"The old ferry sails again, east past the farm. Go when you're level nine or so.",
		],
		["The ferry is at the end of the farm track, where the land runs out."],
		["So it's real, all that gold on the hills. Bring me a story next time, not sand."],
		80,
		260,
		NO_GEAR,
		[&"superior_potion"],
	],
	&"port_1_crabs":
	[
		"Toes",
		"Harbormaster Ilse",
		[],
		[[KILL, &"tide_crab", 8, "Tide crabs cracked"]],
		[
			"You came off the boat? Good. Count your toes. Now count mine.",
			"Tide crabs. They bury themselves and wait for a foot. Crack eight of them.",
		],
		["Eight crabs. If the sand has eyes, that's one."],
		["Eight! The fishers are walking barefoot again. The fools."],
		140,
		320,
		RARE,
		[],
	],
	&"port_2_wreckers":
	[
		"False Lights",
		"Harbormaster Ilse",
		[&"port_1_crabs"],
		[
			[EXPLORE, &"broken_masts", 1, "Find the Broken Masts"],
			[KILL, &"wrecker", 8, "Wreckers driven off"],
		],
		[
			"Three ships this year. They follow a harbor light, and it isn't mine.",
			"Wreckers, up the coast at the Broken Masts. They pull you in, then they pick you clean.",
			"See where they burn it, and take eight of them off my books.",
		],
		["North along the shore to the Broken Masts. Mind the harpoons: keep moving."],
		["One light on this coast from now on. Mine. Have something from the salvage."],
		200,
		420,
		RARE,
		[],
	],
	&"brass_1_amber":
	[
		"Old Sunlight",
		"Orrin Brasshand",
		[],
		[[COLLECT, &"raw_amber", 5, "Raw amber"]],
		[
			"See this? Not stone. Sunlight that sat down in a tree and never got up.",
			"It's in the rocks out there, in lumps. Bring me five and I'll show you what it does.",
		],
		["Five lumps of raw amber. Look for gold in brown rock, all over the dunes."],
		["Look at it drink the fire! Here. The first one is on the house."],
		160,
		360,
		RARE,
		[],
	],
	&"quill_1_bells":
	[
		"A Bell for the Sea",
		"Mother Quill",
		[],
		[[COLLECT, &"brinebell", 5, "Brinebells"]],
		[
			"My hands know forty herbs and none of them like to be climbed for anymore.",
			"Brinebells grow where the spray lands. Blue, and they ring. Five, please, gently.",
		],
		["Five brinebells from the shore. You'll need Gathering 9 to lift them whole."],
		["Hear that? Still ringing. That means they'll work."],
		110,
		300,
		NO_GEAR,
		[&"brine_tonic"],
	],
	&"quill_2_tonic":
	[
		"Bottled Tide",
		"Mother Quill",
		[&"quill_1_bells"],
		[[CRAFT, &"brine_tonic", 2, "Brine tonics brewed"]],
		[
			"Now the part where I sit down and you do the work.",
			"Three brinebells to the pot. Stir against the tide. Two tonics will do.",
		],
		["Brew brine tonic at my cauldron. Alchemy 9; the smaller brews will teach you."],
		["Clear as morning. You could make a living at this, if you ever stopped fighting."],
		150,
		380,
		NO_GEAR,
		[&"palmheart_cordial"],
	],
	&"well_1_cats":
	[
		"Claws in the Shade",
		"Wellkeeper Tamsin",
		[],
		[[KILL, &"palmcat", 8, "Palmcats chased off"]],
		[
			"Everything that's thirsty comes to Greenwell. The palmcats know it.",
			"They crouch, and then they're on you. Eight fewer and the herds can drink.",
		],
		["Eight palmcats. When one crouches, step aside, then hit it while it finds its feet."],
		["The goats came back this morning. They never say thank you, so I will."],
		220,
		460,
		RARE,
		[],
	],
	&"well_2_steps":
	[
		"The Old Steps",
		"Wellkeeper Tamsin",
		[&"well_1_cats"],
		[
			[EXPLORE, &"cistern_steps", 1, "Find the Cistern Steps"],
			[KILL, &"frondling", 6, "Frondlings pulled up"],
		],
		[
			"The well is dropping. A finger a day. Somebody is drinking from the bottom.",
			"East of here there are old steps going down. Look at them for me. Don't go in.",
			"And the frondlings are thicker there every week. Pull six. Break their singing first.",
		],
		["The steps are east of Greenwell. Six frondlings, and stop them when they mend."],
		["Wet footprints going down, and none coming up. I'll keep the lid on the well."],
		260,
		540,
		RARE,
		[],
	],
	&"dig_1_skitters":
	[
		"The Night Shift",
		"Digmaster Oduya",
		[],
		[[KILL, &"dune_skitter", 10, "Dune skitters squashed"]],
		[
			"We dig by day. The skitters dig by night. Guess who's faster.",
			"Ten of them, please. They spit spines first and come at you after.",
		],
		["Ten skitters, all over the dunes. Sidestep the spines, then meet the rush."],
		["Quiet trenches! I found a spoon this morning. A whole spoon!"],
		260,
		600,
		RARE,
		[],
	],
	&"dig_2_tombs":
	[
		"Turned Over",
		"Digmaster Oduya",
		[&"dig_1_skitters"],
		[
			[EXPLORE, &"hourglass_tombs", 1, "Find the Hourglass Tombs"],
			[KILL, &"sand_wraith", 6, "Sand wraiths scattered"],
		],
		[
			"North of here are the Hourglass Tombs. The kings had their time buried with them.",
			"Somebody keeps turning the glass. Each time it runs out, the wraiths get up.",
			"Go and look at the doors, and scatter six wraiths. Get off the soft sand quickly.",
		],
		["The Tombs are north of the dig. Six wraiths; when the ground swirls, walk."],
		["The doors were open? From the inside? ...I'm going to go and hold my spoon."],
		300,
		700,
		EPIC,
		[],
	],
	&"mesa_1_toll":
	[
		"The Reavers' Toll",
		"Watcher Brannic",
		[],
		[[KILL, &"mesa_reaver", 10, "Mesa reavers beaten"]],
		[
			"The Reavers used to take a toll: one coin in ten. Now they take the other nine.",
			"I've counted every one of them from up here. Take ten off my count.",
		],
		["Ten reavers. They're quick, so make them miss before you swing."],
		["I've got a new tally board. Yours. Try to fill it."],
		340,
		820,
		RARE,
		[],
	],
	&"mesa_2_kiln":
	[
		"What the Acolytes Bake",
		"Watcher Brannic",
		[&"mesa_1_toll"],
		[
			[EXPLORE, &"the_kiln", 1, "Find the Kiln"],
			[KILL, &"sun_acolyte", 6, "Sun acolytes silenced"],
			[KILL, &"clay_colossus", 3, "Clay colossi broken"],
		],
		[
			"Smoke on the high step, day and night. The acolytes built a kiln up there.",
			"They're baking soldiers. I've seen one stand up, and it still had thumbprints on it.",
			"Find the Kiln. Break three of what comes out, and six of those who feed it.",
		],
		["The Kiln is on the highest step, north-east. Interrupt the acolytes' noon."],
		["Something bigger is still in there, cooling. We'll need you when it cracks."],
		450,
		1000,
		EPIC,
		[&"noonfire_elixir"],
	],
}

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Herbs, raw amber and potions (saved to data/items/).
func build_items(items: Dictionary[StringName, ItemData]) -> void:
	for def: Array in MATERIALS + POTIONS:
		var item: ItemData = ItemData.new()
		item.id = def[0]
		item.display_name = def[1]
		item.icon = _builder.call(&"_icon", def[2].x, def[2].y)
		item.rarity = def[3]
		item.value = def[4]
		if def[5] is int:
			item.heal_amount = def[5]
			item.description = "Restores %d HP." % item.heal_amount
			item.stack_size = 10
		else:
			item.description = def[5]
			item.stack_size = 99
		items[item.id] = _save(item, "res://data/items/%s.tres" % item.id)


func build_enemies(items: Dictionary[StringName, ItemData]) -> void:
	for id: String in PATTERNS:
		_save(_builder.call(&"_pattern", PATTERNS[id]), "res://data/patterns/%s.tres" % id)
	var potions: LootTable = _brews(items)
	var gear: LootTable = load("res://data/loot_tables/gear_amber.tres")
	for id: StringName in ENEMIES:
		var def: Array = ENEMIES[id]
		var loot: LootTable = LootTable.new()
		loot.nothing_weight = def[6][0]
		loot.entries = [_builder.call(&"_sub", potions, 3), _builder.call(&"_sub", gear, def[6][1])]
		for item: StringName in def[6][2]:
			loot.entries.append(_builder.call(&"_entry", item, def[6][2][item], 1, 2))
		var data: EnemyData = EnemyData.new()
		data.id = id
		data.display_name = def[0]
		data.level = def[1]
		data.xp = def[2]
		data.stats = _builder.call(&"_stats", def[3])
		# Stands for the skill XP of a kill: EnemyRoles.TOUGHNESS sets the real HP.
		data.stats.max_hp = data.level * (8 if id == &"clay_colossus" else 4)
		data.stats.crit_multiplier = 1.5
		for field: String in def[4]:
			data.set(field, def[4][field])
		data.gold_min = def[5][0]
		data.gold_max = def[5][1]
		data.gold_chance = def[5][2]
		data.loot_table = _save(loot, "res://data/loot_tables/%s.tres" % id)
		_save(data, "res://data/enemies/%s.tres" % id)


## What a potion drop is here.
func _brews(items: Dictionary[StringName, ItemData]) -> LootTable:
	var table: LootTable = LootTable.new()
	var weights: Dictionary[StringName, int] = {
		&"superior_potion": 6, &"ember_elixir": 3, &"brine_tonic": 2
	}
	for id: StringName in weights:
		assert(items.has(id))
		table.entries.append(_builder.call(&"_entry", id, weights[id]))
	return _save(table, "res://data/loot_tables/potions_amber.tres")


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	var shop: ShopData = ShopData.new()
	shop.id = &"amber_merchant"
	shop.display_name = "Sabeth's Awning"
	shop.greeting = "Shade is free. Everything under it has a price."
	var stock: Array[StringName] = [
		&"greater_potion",
		&"superior_potion",
		&"ember_elixir",
		&"plain_arrow",
		&"barbed_arrow",
		&"iron_ore",
		&"spider_silk",
		&"delvers_pack",
	]
	for id: StringName in stock + AmberItems.SHOP:
		shop.stock.append(items[id])
	_save(shop, "res://data/shops/amber_merchant.tres")


## Gathering nodes, Orrin's forge and Mother Quill's cauldron.
func build_crafting(items: Dictionary[StringName, ItemData]) -> void:
	for def: Array in NODES:
		var node: GatherData = GatherData.new()
		node.id = def[0]
		node.display_name = def[1]
		node.verb = def[2]
		node.item = items[def[3]]
		node.skill_level = def[4]
		node.xp = def[5]
		node.region = _region(def[6])
		node.spent_region = _region(SPENT_AMBER if node.id == &"amber_vein" else PICKED)
		node.respawn_time = def[7]
		_save(node, "res://data/gathering/%s.tres" % node.id)

	var pot: RecipeBook = RecipeBook.new()
	pot.id = &"amber_cauldron"
	pot.display_name = "Mother Quill's Cauldron"
	pot.skill = &"alchemy"
	pot.greeting = "Stir slowly. It has been waiting longer than you have."
	for def: Array in BREWS:
		pot.recipes.append(_recipe(items, "amber_brew_", &"alchemy", def[0], def.slice(2), def[1]))
	_save(pot, "res://data/crafting/amber_cauldron.tres")

	var forge: RecipeBook = RecipeBook.new()
	forge.id = &"amber_forge"
	forge.display_name = "Orrin's Forge"
	forge.greeting = "Amber wants a low fire and a kind word. I supply the fire."
	for def: Array in AmberItems.RECIPES:
		var count: int = def[5] if def.size() > 5 else 1
		forge.recipes.append(_recipe(items, "amber_", &"smithing", def[0], def.slice(1), count))
	_save(forge, "res://data/crafting/amber_forge.tres")


## `values`: [skill level, gold, xp, {material: count}].
func _recipe(
	items: Dictionary[StringName, ItemData],
	prefix: String,
	skill: StringName,
	output: StringName,
	values: Array,
	count: int
) -> RecipeData:
	var recipe: RecipeData = RecipeData.new()
	recipe.id = StringName(prefix + output)
	recipe.output = items[output]
	recipe.output_count = count
	recipe.skill = skill
	recipe.skill_level = values[0]
	recipe.gold_cost = values[1]
	recipe.xp = values[2]
	for material: StringName in values[3]:
		recipe.ingredients.append(RecipeIngredient.create(items[material], values[3][material]))
	return _save(recipe, "res://data/crafting/recipes/%s.tres" % recipe.id)


func build_quests(items: Dictionary[StringName, ItemData]) -> void:
	for id: StringName in QUESTS:
		var def: Array = QUESTS[id]
		var quest: QuestData = QuestData.new()
		quest.id = id
		quest.title = def[0]
		quest.giver = def[1]
		quest.requires.assign(def[2])
		for goal: Array in def[3]:
			quest.objectives.append(
				_builder.call(&"_objective", goal[0], goal[1], goal[2], goal[3])
			)
		quest.offer_lines = PackedStringArray(def[4])
		quest.reminder_lines = PackedStringArray(def[5])
		quest.complete_lines = PackedStringArray(def[6])
		quest.reward_gold = def[7]
		quest.reward_xp = def[8]
		quest.reward_gear_rarity = def[9]
		quest.reward_gear_tier = AmberItems.TIER
		for item: StringName in def[10]:
			quest.reward_items.append(items[item])
		_save(quest, "res://data/quests/%s.tres" % id)


func _region(cell: Vector2i) -> Rect2:
	return Rect2(cell * 16, Vector2(16, 16))


func _save(resource: Resource, path: String) -> Resource:
	return _builder.call(&"_save", resource, path)
