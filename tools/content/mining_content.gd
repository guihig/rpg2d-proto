extends RefCounted
## Mining and the metal side of Blacksmithing for tools/build_content.gd: ore,
## bars and gems, pickaxes, the veins (data/gathering/), smelting, the metal armor
## sets and the smiths' quests.
##
## Balance: one metal per stretch of the game, each found where gear of its level
## is worn: iron (Mining 1), coal for steel (3), obsidian (6), raw amber (8, sold
## and dropped as ever) and red gold (12). A bar is two ore. Rich veins, one time a
## run in the dungeons, hold what two or three outdoor ones do. A steel piece is
## about 4 bars: 8 ore and 8 coal, ten veins. Crafted armor stops at epic.

## Those with a QUESTS table of the form below.
const TRADES: Array[String] = ["leather", "fishing", "cooking", "camp", "home", "farm"]
const LeatherContent = preload("res://tools/content/leather_content.gd")
const FishingContent = preload("res://tools/content/fishing_content.gd")

const COAL: StringName = &"coal"
## [id, name, icon cell, rarity, value, text]
const MATERIALS: Array[Array] = [
	[COAL, "Coal", Vector2i(0, 121), 0, 4, "Burns hot enough to turn iron into steel."],
	[&"obsidian", "Obsidian", Vector2i(1, 121), 1, 10, "Glass from the Ridge. It cuts back."],
	[&"red_gold_ore", "Red Gold Ore", Vector2i(2, 121), 2, 24, "Warm, even at midnight."],
	[&"iron_bar", "Iron Bar", Vector2i(3, 121), 0, 8, "Two chunks of ore and a hot forge."],
	[&"steel_bar", "Steel Bar", Vector2i(4, 121), 1, 20, "Iron that learned something."],
	[&"obsidian_bar", "Obsidian Bar", Vector2i(5, 121), 2, 34, "Black glass, folded into metal."],
	[&"red_gold_bar", "Red Gold Bar", Vector2i(6, 121), 3, 80, "Amber keeps it from cracking."],
	[&"garnet", "Garnet", Vector2i(7, 121), 1, 30, "A smith can trade it for a new bonus."],
	[&"opal", "Opal", Vector2i(8, 121), 2, 90, "Changes its mind, and your gear's."],
]
## [id, name, icon cell, rarity, value, speed, chance of one more, text]
const PICKAXES: Array[Array] = [
	[&"worn_pickaxe", "Worn Pickaxe", Vector2i(9, 121), 0, 1, 1.0, 0.0, "It was here before you."],
	[&"iron_pickaxe", "Iron Pickaxe", Vector2i(10, 121), 1, 25, 1.2, 0.0, "Keeps its point."],
	[&"steel_pickaxe", "Steel Pickaxe", Vector2i(11, 121), 2, 70, 1.35, 0.1, "Rings, not thuds."],
	[
		&"obsidian_pickaxe",
		"Obsidian Pickaxe",
		Vector2i(12, 121),
		3,
		160,
		1.5,
		0.2,
		"The rock seems to move aside."
	],
	[
		&"red_gold_pickaxe",
		"Red Gold Pickaxe",
		Vector2i(13, 121),
		3,
		420,
		1.65,
		0.3,
		"Miners of the Mesa are buried with theirs."
	],
	[
		&"kingsilver_pickaxe",
		"Kingsilver Pickaxe",
		Vector2i(11, 272),
		3,
		820,
		1.8,
		0.4,
		"Stone gets out of its way, and says sorry."
	],
	[
		&"nadir_pickaxe",
		"Nadir Pickaxe",
		Vector2i(11, 353),
		3,
		1700,
		1.95,
		0.5,
		"You lift it. It does the rest. It has been wanting to."
	],
	[
		&"obdurite_pickaxe",
		"Obdurite Pickaxe",
		Vector2i(11, 471),
		3,
		3400,
		2.1,
		0.6,
		"The stone gives up before you swing. It has heard about this pickaxe."
	],
]
## Seconds of work on a vein and on a rich one, with the worn pickaxe.
const WORK_TIME: float = 1.5
const RICH_WORK_TIME: float = 2.4
const RESPAWN: float = 180.0
const RICH_YIELD: Vector2i = Vector2i(3, 5)
const RICH_XP: float = 2.5
const RICH_GEMS: float = 3.0
## [id, name, item, mining level, xp, cell, spent cell, gem, gem chance]
const VEINS: Array[Array] = [
	[
		&"iron_vein",
		"Iron Vein",
		&"iron_ore",
		1,
		15,
		Vector2i(8, 30),
		Vector2i(9, 30),
		&"garnet",
		0.04
	],
	[&"coal_vein", "Coal Seam", COAL, 3, 24, Vector2i(0, 120), Vector2i(1, 120), &"garnet", 0.05],
	[
		&"obsidian_vein",
		"Obsidian Shards",
		&"obsidian",
		6,
		45,
		Vector2i(2, 120),
		Vector2i(3, 120),
		&"garnet",
		0.08
	],
	[
		&"amber_vein",
		"Amber Vein",
		&"raw_amber",
		8,
		80,
		Vector2i(8, 97),
		Vector2i(9, 97),
		&"opal",
		0.05
	],
	[
		&"red_gold_vein",
		"Red Gold Vein",
		&"red_gold_ore",
		12,
		110,
		Vector2i(4, 120),
		Vector2i(5, 120),
		&"opal",
		0.07
	],
	[
		&"wolfram_vein",
		"Wolfram Vein",
		&"wolfram_ore",
		15,
		160,
		Vector2i(0, 272),
		Vector2i(1, 272),
		&"jacinth",
		0.05
	],
	[
		&"kingsilver_vein",
		"Kingsilver Vein",
		&"kingsilver_ore",
		19,
		230,
		Vector2i(2, 272),
		Vector2i(3, 272),
		&"jacinth",
		0.07
	],
	[
		&"tideiron_vein",
		"Tideiron Vein",
		&"tideiron_ore",
		23,
		320,
		Vector2i(0, 353),
		Vector2i(1, 353),
		&"aquamarine",
		0.05
	],
	[
		&"nadir_vein",
		"Nadir Vein",
		&"nadir_ore",
		26,
		410,
		Vector2i(2, 353),
		Vector2i(3, 353),
		&"aquamarine",
		0.07
	],
	[
		&"galvan_vein",
		"Galvan Vein",
		&"galvan_ore",
		29,
		500,
		Vector2i(0, 471),
		Vector2i(1, 471),
		&"spinel",
		0.05
	],
	[
		&"obdurite_vein",
		"Obdurite Vein",
		&"obdurite_ore",
		33,
		620,
		Vector2i(2, 471),
		Vector2i(3, 471),
		&"spinel",
		0.07
	],
	[
		&"skyiron_vein",
		"Skyiron Vein",
		&"skyiron_ore",
		37,
		760,
		Vector2i(0, 187),
		Vector2i(1, 187),
		&"spinel",
		0.08
	],
	[
		&"zephyrite_vein",
		"Zephyrite Vein",
		&"zephyrite_ore",
		43,
		900,
		Vector2i(16, 187),
		Vector2i(17, 187),
		&"windglass",
		0.06
	],
]
## Vein -> [name, cell, spent cell, light] of its rich kind (dungeons).
const RICH: Dictionary[StringName, Array] = {
	&"iron_vein":
	["Rich Iron Vein", Vector2i(6, 120), Vector2i(7, 120), Color(0.55, 0.8, 1.0, 0.45)],
	&"coal_vein":
	["Rich Coal Seam", Vector2i(8, 120), Vector2i(7, 120), Color(0.75, 0.8, 0.95, 0.45)],
	&"obsidian_vein":
	["Rich Obsidian Shards", Vector2i(9, 120), Vector2i(7, 120), Color(0.8, 0.5, 1.0, 0.55)],
	&"amber_vein":
	["Rich Amber Vein", Vector2i(10, 120), Vector2i(12, 120), Color(1.0, 0.75, 0.35, 0.5)],
	&"red_gold_vein":
	["Rich Red Gold Vein", Vector2i(11, 120), Vector2i(12, 120), Color(1.0, 0.6, 0.35, 0.5)],
	&"wolfram_vein":
	["Rich Wolfram Vein", Vector2i(4, 272), Vector2i(7, 120), Color(0.6, 0.75, 0.8, 0.5)],
	&"kingsilver_vein":
	["Rich Kingsilver Vein", Vector2i(5, 272), Vector2i(7, 120), Color(0.85, 0.9, 1.0, 0.55)],
	&"tideiron_vein":
	["Rich Tideiron Vein", Vector2i(4, 353), Vector2i(7, 120), Color(0.4, 0.85, 0.8, 0.5)],
	&"nadir_vein":
	["Rich Nadir Vein", Vector2i(5, 353), Vector2i(7, 120), Color(0.5, 0.55, 1.0, 0.55)],
	&"galvan_vein":
	["Rich Galvan Vein", Vector2i(4, 471), Vector2i(7, 120), Color(0.85, 0.9, 0.95, 0.5)],
	&"obdurite_vein":
	["Rich Obdurite Vein", Vector2i(5, 471), Vector2i(7, 120), Color(0.7, 0.45, 0.95, 0.55)],
	&"skyiron_vein":
	["Rich Skyiron Vein", Vector2i(2, 187), Vector2i(7, 120), Color(0.55, 0.75, 1.0, 0.55)],
	&"zephyrite_vein":
	["Rich Zephyrite Vein", Vector2i(18, 187), Vector2i(7, 120), Color(0.7, 1.0, 0.85, 0.55)],
}
## [output, blacksmithing level, gold, xp, {material: count}], also at Orrin's.
const SMELTING: Dictionary[StringName, Array] = {
	&"iron_bar": [&"iron_bar", 1, 0, 10, {&"iron_ore": 2}],
	&"steel_bar": [&"steel_bar", 3, 0, 20, {&"iron_bar": 1, COAL: 2}],
	&"obsidian_bar": [&"obsidian_bar", 6, 2, 45, {&"obsidian": 2, COAL: 1}],
	&"red_gold_bar": [&"red_gold_bar", 10, 10, 120, {&"red_gold_ore": 2, &"raw_amber": 1}],
}
## Tovin's forge, in the same form.
const HAVEN: Array[Array] = [
	[&"iron_pickaxe", 2, 15, 50, {&"iron_bar": 3, &"spider_silk": 2}],
	[&"steel_pickaxe", 4, 50, 110, {&"steel_bar": 3, &"spider_silk": 3}],
	[&"obsidian_pickaxe", 6, 150, 220, {&"obsidian_bar": 3, &"steel_bar": 1, &"garnet": 1}],
	# Iron: the uncommon six (with the spaulders, hauberk, greaves and sabatons in
	# armor_loot.gd). The Iron Pauldrons are plain: only there to learn on.
	[&"kettle_helm", 1, 12, 45, {&"iron_bar": 3}],
	[&"ironlink_cape", 2, 15, 50, {&"iron_bar": 2, &"spider_silk": 3}],
	# Steel: the rare six (cuirass in armor_loot.gd).
	[&"knights_greathelm", 3, 50, 100, {&"steel_bar": 3, &"shade_essence": 1}],
	[&"steel_pauldrons", 4, 50, 100, {&"steel_bar": 3, &"shade_essence": 1}],
	[&"steelguard_cape", 4, 50, 100, {&"steel_bar": 2, &"spider_silk": 6}],
	[&"steel_greaves", 4, 50, 100, {&"steel_bar": 3, &"spider_silk": 2}],
	[&"steel_sabatons", 3, 45, 90, {&"steel_bar": 2, &"spider_silk": 2}],
	# Obsidian: the epic six (plate in armor_loot.gd).
	[&"ashen_warhelm", 6, 180, 200, {&"obsidian_bar": 4, &"spirit_shard": 2}],
	[
		&"emberhorn_pauldrons",
		6,
		180,
		200,
		{&"obsidian_bar": 3, &"emberroot": 3, &"spirit_shard": 2}
	],
	[&"cinder_cloak", 7, 180, 200, {&"obsidian_bar": 2, &"spider_silk": 12, &"spirit_shard": 2}],
	[&"obsidian_legplates", 7, 180, 200, {&"obsidian_bar": 4, &"spirit_shard": 2}],
	[&"obsidian_sabatons", 6, 160, 190, {&"obsidian_bar": 3, &"spirit_shard": 2}],
]
## Orrin's forge: amber plate (rare) and red gold plate (epic); the helm and
## brigandine of the one and the cuirass of the other are in amber_items.gd.
const AMBER_SMELTING: Array[StringName] = [&"iron_bar", &"steel_bar", &"red_gold_bar"]
const PORT: Array[Array] = [
	[&"red_gold_pickaxe", 11, 400, 520, {&"red_gold_bar": 3, &"raw_amber": 4, &"opal": 1}],
	[&"caravaneer_spaulders", 7, 120, 220, {&"raw_amber": 5, &"iron_bar": 4}],
	[&"saltwind_cloak", 7, 120, 220, {&"raw_amber": 4, &"spider_silk": 10}],
	[&"caravaneer_chaps", 8, 140, 240, {&"raw_amber": 6, &"iron_bar": 4}],
	[&"caravaneer_boots", 8, 120, 220, {&"raw_amber": 5, &"iron_bar": 3}],
	[&"sunplate_helm", 10, 450, 560, {&"red_gold_bar": 4, &"spirit_shard": 2}],
	[&"sunplate_pauldrons", 10, 450, 560, {&"red_gold_bar": 4, &"spirit_shard": 2}],
	[&"goldthread_cape", 10, 420, 540, {&"red_gold_bar": 2, &"spider_silk": 20, &"opal": 1}],
	[&"sunplate_legguards", 11, 480, 580, {&"red_gold_bar": 5, &"spirit_shard": 2}],
	[&"sunplate_sabatons", 11, 450, 560, {&"red_gold_bar": 3, &"spirit_shard": 2}],
]
const COLLECT: int = QuestObjective.Kind.COLLECT
const CRAFT: int = QuestObjective.Kind.CRAFT
## id -> [title, giver, needs, goals [[kind, item, count, label], ..], offer,
## reminder, done, gold, xp, gear rarity (-1 none), gear tier, {item: count}]
const QUESTS: Dictionary[StringName, Array] = {
	&"smith_3_bars":
	[
		"Swing, Don't Scratch",
		"Tovin the Smith",
		[&"smith_1_ore"],
		[[CRAFT, &"iron_bar", 4, "Iron bars smelted"]],
		[
			"You've been begging ore off spiders. There's iron in the rocks, you know.",
			"Find a vein by the cliffs, hold on and keep swinging that pickaxe.",
			"Then smelt four bars here, at my forge. Two ore to a bar."
		],
		["Four iron bars, smelted by you. The veins sit along the north cliffs."],
		["Straight and clean. That old pickaxe is a disgrace, though. Take this one."],
		20,
		40,
		-1,
		1,
		{&"iron_pickaxe": 1}
	],
	&"smith_4_steel":
	[
		"Coal and Patience",
		"Tovin the Smith",
		[&"smith_3_bars"],
		[[COLLECT, COAL, 6, "Coal"], [CRAFT, &"steel_bar", 2, "Steel bars smelted"]],
		[
			"Iron bends. Steel argues.",
			"There's coal in Whisperwood and down in the Hollow. Six lumps for my fire,",
			"and two steel bars from your own hands. You'll need Mining 3."
		],
		["Six coal for me, two steel bars from you. Look in Whisperwood."],
		[
			"Hear that ring? That's steel.",
			"Take the garnet. Show me a piece of gear and I'll trade one bonus on it for another."
		],
		60,
		90,
		ItemData.Rarity.RARE,
		1,
		{&"garnet": 2}
	],
	&"orrin_red_gold":
	[
		"The Red in the Rock",
		"Orrin Brasshand",
		[&"elder_across"],
		[[COLLECT, &"red_gold_ore", 6, "Red gold ore"]],
		[
			"Amber I have. What I want is red gold, from the Mesa, where the rock bleeds.",
			"Six pieces. Mind your fingers: Mining 12, or it laughs at you."
		],
		["Six red gold ore, from Redstep Mesa. The tombs hide fatter veins, they say."],
		["Look at it. Look. Here, an opal. You brought me something better."],
		200,
		900,
		-1,
		2,
		{&"opal": 2}
	],
}

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Adds the ore, bars, gems and pickaxes to `items` (saved to data/items/).
func build_items(items: Dictionary[StringName, ItemData]) -> void:
	for def: Array in MATERIALS:
		var item: ItemData = _fill(ItemData.new(), def)
		item.stack_size = 99
		item.description = def[5]
		items[item.id] = _save(item, "res://data/items/%s.tres" % item.id)
	for def: Array in PICKAXES:
		var tool: ToolData = _fill(ToolData.new(), def)
		tool.kind = &"pickaxe"
		tool.speed = def[5]
		tool.bonus_yield = def[6]
		tool.description = def[7]
		items[tool.id] = _save(tool, "res://data/items/%s.tres" % tool.id)


## Every vein and its rich kind (data/gathering/).
func build_veins(items: Dictionary[StringName, ItemData]) -> void:
	for def: Array in VEINS:
		var vein: GatherData = _vein(def, items)
		_save(vein, "res://data/gathering/%s.tres" % vein.id)
		var rich: GatherData = _vein(def, items)
		var look: Array = RICH[vein.id]
		rich.id = StringName("rich_%s" % vein.id)
		rich.display_name = look[0]
		rich.region = _region(look[1])
		rich.spent_region = _region(look[2])
		rich.glint = look[3]
		rich.min_yield = RICH_YIELD.x
		rich.max_yield = RICH_YIELD.y
		rich.xp = roundi(vein.xp * RICH_XP)
		rich.work_time = RICH_WORK_TIME
		rich.gem_chance = vein.gem_chance * RICH_GEMS
		_save(rich, "res://data/gathering/%s.tres" % rich.id)


## Orrin's part of the forge in Port Amber, for amber_content.gd.
static func port_recipes() -> Array[Array]:
	var out: Array[Array] = []
	for bar: StringName in AMBER_SMELTING:
		out.append(SMELTING[bar])
	return out + PORT + LeatherContent.PORT_KNIVES + FishingContent.PORT_RODS


## Tovin's, for craft_content.gd.
static func haven_recipes() -> Array[Array]:
	var out: Array[Array] = []
	for bar: StringName in [&"iron_bar", &"steel_bar", &"obsidian_bar"]:
		out.append(SMELTING[bar])
	return out + HAVEN + LeatherContent.HAVEN_KNIVES + FishingContent.HAVEN_RODS


## The quests of every trade, the miners' first.
func build_trade_quests(items: Dictionary[StringName, ItemData]) -> void:
	build_quests(items, QUESTS)
	for trade: String in TRADES:
		var script: GDScript = load("res://tools/content/%s_content.gd" % trade)
		build_quests(items, script.get_script_constant_map()["QUESTS"])


## `quests`: rows like QUESTS.
func build_quests(items: Dictionary[StringName, ItemData], quests: Dictionary) -> void:
	for id: StringName in quests:
		var def: Array = quests[id]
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
		quest.reward_gear_tier = def[10]
		for item: StringName in def[11]:
			for i: int in def[11][item]:
				quest.reward_items.append(items[item])
		_save(quest, "res://data/quests/%s.tres" % id)


func _vein(def: Array, items: Dictionary[StringName, ItemData]) -> GatherData:
	var vein: GatherData = GatherData.new()
	vein.id = def[0]
	vein.display_name = def[1]
	vein.verb = "Mine"
	vein.item = items[def[2]]
	vein.skill = &"mining"
	vein.tool = &"pickaxe"
	vein.skill_level = def[3]
	vein.xp = def[4]
	vein.region = _region(def[5])
	vein.spent_region = _region(def[6])
	vein.gem = items[def[7]]
	vein.gem_chance = def[8]
	vein.work_time = WORK_TIME
	vein.respawn_time = RESPAWN
	return vein


func _fill(item: ItemData, def: Array) -> ItemData:
	item.id = def[0]
	item.display_name = def[1]
	item.icon = _builder.call(&"_icon", def[2].x, def[2].y)
	item.rarity = def[3]
	item.value = def[4]
	return item


func _save(resource: Resource, path: String) -> Resource:
	return _builder.call(&"_save", resource, path)


func _region(cell: Vector2i) -> Rect2:
	return Rect2(cell * 16, Vector2(16, 16))
