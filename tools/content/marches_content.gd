extends "res://tools/content/land_content.gd"
## The Russet Marches (levels 13-24) for tools/build_content.gd: twelve enemies with their
## shots and loot, the herbs of an endless autumn and what is brewed from them, wolfram and
## kingsilver, Windfall's shop, forge, cauldron and workbench, and the quests. The gear is
## in marches_items.gd, the land itself in marches_layout.gd, roles and spells in
## enemy_roles.gd (which also sets the final HP and XP); the tables' formats are in
## land_content.gd.
##
## Balance: the first land past level 15. Applemere is as strong as the ends of the
## Amberlands and the Greenmaw; from Bannerfield on, gear of tier 3 is expected.
##   Bramblehog 13          a rolling charge in a straight line
##   Pipkin 14              throws apples from its own basket
##   Hedgewitch 15          rot underfoot that slows, leaves in a spiral
##   Levyman 16             steps in and thrusts; always with others
##   Volleyer 17            three arrows from very far off
##   Bannerman 18           mends the line; the cast to break on Bannerfield
##   Gallowcrow 19          flies, and sheds feathers like knives
##   Strawman 20            a scarecrow, until you are close
##   Crowcaller 21          a murder of crows in circles
##   Crownhart 22           the fastest charge there is
##   Kingless Knight 23     the elite: slow, hard, and never far from the chair
##   Courtless Magister 24  the crown's shards around you, and laws underfoot

const MarchesItems = preload("res://tools/content/marches_items.gd")

const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const COLLECT: QuestObjective.Kind = QuestObjective.Kind.COLLECT
const EXPLORE: QuestObjective.Kind = QuestObjective.Kind.EXPLORE
const CRAFT: QuestObjective.Kind = QuestObjective.Kind.CRAFT
const UNCOMMON: int = ItemData.Rarity.UNCOMMON
const RARE: int = ItemData.Rarity.RARE
const EPIC: int = ItemData.Rarity.EPIC
const NO_GEAR: int = -1

const PATTERNS: Dictionary[String, Dictionary] = {
	"pipkin_toss":
	{
		"count": 2,
		"spread_degrees": 18.0,
		"speed": 132.0,
		"damage": 8,
		"waves": 2,
		"wave_delay": 0.24,
		"windup": 0.45
	},
	"hedge_leaves":
	{
		"count": 3,
		"spread_degrees": 360.0,
		"speed": 76.0,
		"damage": 9,
		"waves": 8,
		"wave_delay": 0.14,
		"rotation_per_wave_degrees": 22.0
	},
	"hedge_pinch":
	{
		"count": 2,
		"spread_degrees": 20.0,
		"speed": 112.0,
		"damage": 8,
		"waves": 2,
		"wave_delay": 0.22
	},
	"volley_flight":
	{"count": 3, "spread_degrees": 24.0, "speed": 172.0, "damage": 11, "windup": 0.5},
	"banner_ring":
	{
		"count": 14,
		"spread_degrees": 360.0,
		"speed": 74.0,
		"damage": 11,
		"waves": 3,
		"wave_delay": 0.4,
		"rotation_per_wave_degrees": 13.0
	},
	"banner_bark": {"count": 3, "spread_degrees": 30.0, "speed": 118.0, "damage": 10},
	"crow_feathers":
	{"count": 5, "spread_degrees": 40.0, "speed": 158.0, "damage": 12, "windup": 0.45},
	"caller_murder":
	{
		"count": 4,
		"spread_degrees": 360.0,
		"speed": 80.0,
		"damage": 13,
		"waves": 8,
		"wave_delay": 0.15,
		"rotation_per_wave_degrees": 17.0
	},
	"caller_caw":
	{
		"count": 2,
		"spread_degrees": 16.0,
		"speed": 126.0,
		"damage": 12,
		"waves": 2,
		"wave_delay": 0.2
	},
	"magister_regalia":
	{
		"count": 8,
		"spread_degrees": 360.0,
		"speed": 82.0,
		"damage": 15,
		"waves": 5,
		"wave_delay": 0.26,
		"rotation_per_wave_degrees": 19.0
	},
	"magister_shard":
	{
		"count": 3,
		"spread_degrees": 26.0,
		"speed": 134.0,
		"damage": 14,
		"waves": 2,
		"wave_delay": 0.22
	},
}
const ENEMIES: Dictionary[StringName, Array] = {
	&"bramblehog":
	[
		"Bramblehog",
		13,
		29,
		{&"attack": 16, &"defense": 9, &"move_speed": 56.0},
		{
			"steady": true,
			"aggro_range": 110.0,
			"leash_range": 235.0,
			"attack_range": 88.0,
			"attack_cooldown": 1.6
		},
		[10, 20, 0.4],
		[14, 3, {&"wolfram_ore": 1}]
	],
	&"pipkin":
	[
		"Pipkin",
		14,
		31,
		{&"attack": 6, &"defense": 5, &"move_speed": 50.0},
		{
			"aggro_range": 145.0,
			"leash_range": 255.0,
			"attack_range": 132.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 88.0
		},
		[11, 22, 0.5],
		[13, 3, {&"goldenrod": 1, &"raw_amber": 1}]
	],
	&"hedgewitch":
	[
		"Hedgewitch",
		15,
		37,
		{&"attack": 7, &"defense": 6, &"move_speed": 38.0},
		{
			"aggro_range": 155.0,
			"leash_range": 260.0,
			"attack_range": 142.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 100.0
		},
		[13, 25, 0.55],
		[12, 3, {&"goldenrod": 2, &"spirit_shard": 2}]
	],
	&"levyman":
	[
		"Levyman",
		16,
		36,
		{&"attack": 20, &"defense": 12, &"move_speed": 62.0},
		{
			"steady": true,
			"aggro_range": 140.0,
			"leash_range": 255.0,
			"attack_range": 76.0,
			"attack_cooldown": 1.3
		},
		[14, 28, 0.55],
		[13, 3, {&"wolfram_ore": 2}]
	],
	&"volleyer":
	[
		"Volleyer",
		17,
		38,
		{&"attack": 9, &"defense": 7, &"move_speed": 48.0},
		{
			"aggro_range": 170.0,
			"leash_range": 280.0,
			"attack_range": 158.0,
			"attack_cooldown": 1.6,
			"preferred_distance": 115.0
		},
		[15, 30, 0.55],
		[13, 3, {&"wolfram_ore": 1, &"spider_silk": 1}]
	],
	&"bannerman":
	[
		"Bannerman",
		18,
		46,
		{&"attack": 9, &"defense": 10, &"move_speed": 42.0},
		{
			"aggro_range": 155.0,
			"leash_range": 260.0,
			"attack_range": 140.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 95.0
		},
		[18, 34, 0.6],
		[11, 3, {&"sentry_poppy": 2, &"wolfram_ore": 1}]
	],
	&"gallowcrow":
	[
		"Gallowcrow",
		19,
		42,
		{&"attack": 12, &"defense": 7, &"move_speed": 64.0},
		{
			"aggro_range": 165.0,
			"leash_range": 280.0,
			"attack_range": 148.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 100.0
		},
		[15, 30, 0.4],
		[13, 3, {&"crowfoot": 1}]
	],
	&"strawman":
	[
		"Strawman",
		20,
		46,
		{&"attack": 29, &"defense": 10, &"move_speed": 68.0},
		{
			"steady": true,
			"aggro_range": 82.0,
			"leash_range": 240.0,
			"attack_range": 76.0,
			"attack_cooldown": 1.2
		},
		[16, 32, 0.45],
		[13, 3, {&"crowfoot": 2, &"spider_silk": 1}]
	],
	&"crowcaller":
	[
		"Crowcaller",
		21,
		54,
		{&"attack": 13, &"defense": 9, &"move_speed": 40.0},
		{
			"aggro_range": 160.0,
			"leash_range": 265.0,
			"attack_range": 146.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 102.0
		},
		[20, 38, 0.55],
		[11, 3, {&"spirit_shard": 2, &"crowfoot": 1}]
	],
	&"crownhart":
	[
		"Crownhart",
		22,
		54,
		{&"attack": 33, &"defense": 13, &"move_speed": 70.0},
		{
			"steady": true,
			"aggro_range": 125.0,
			"leash_range": 260.0,
			"attack_range": 96.0,
			"attack_cooldown": 1.6
		},
		[18, 36, 0.45],
		[12, 3, {&"kingsilver_ore": 1}]
	],
	&"kingless":
	[
		"Kingless Knight",
		23,
		122,
		{&"attack": 43, &"defense": 24, &"move_speed": 46.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 245.0,
			"attack_range": 80.0,
			"attack_cooldown": 1.6
		},
		[55, 95, 0.85],
		[5, 6, {&"kingsilver_ore": 3, &"jacinth": 1}],
		true
	],
	&"magister":
	[
		"Courtless Magister",
		24,
		66,
		{&"attack": 16, &"defense": 11, &"move_speed": 40.0},
		{
			"aggro_range": 165.0,
			"leash_range": 270.0,
			"attack_range": 152.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 105.0
		},
		[26, 48, 0.6],
		[10, 3, {&"spirit_shard": 2, &"crownleaf": 2}]
	],
}

const MATERIALS: Array[Array] = [
	[&"goldenrod", "Goldenrod", Vector2i(4, 265), 1, 26, "Yellow to the elbows, by the third one."],
	[
		&"sentry_poppy",
		"Sentry Poppy",
		Vector2i(5, 265),
		1,
		34,
		"They only grow where somebody stood for a long time."
	],
	[
		&"crowfoot",
		"Crowfoot",
		Vector2i(6, 265),
		2,
		44,
		"Points in three directions. All of them wrong."
	],
	[&"crownleaf", "Crownleaf", Vector2i(7, 265), 2, 58, "Falls up, if you don't hold it."],
	[&"bramblehog_hide", "Bramblehog Hide", Vector2i(10, 265), 1, 36, "Pins included."],
	[
		&"crownhart_hide",
		"Crownhart Hide",
		Vector2i(11, 265),
		2,
		70,
		"There's gold in the grain, if you turn it."
	],
	[
		&"wolfram_ore",
		"Wolfram Ore",
		Vector2i(6, 272),
		2,
		34,
		"Heavy as a grudge, and dug for the same reasons."
	],
	[
		&"kingsilver_ore",
		"Kingsilver Ore",
		Vector2i(7, 272),
		2,
		52,
		"It shines brighter when you bow. Nobody likes to mention it."
	],
	[
		&"wolfram_bar",
		"Wolfram Bar",
		Vector2i(8, 272),
		2,
		90,
		"Two armies wanted this. Here, hold it a moment."
	],
	[
		&"kingsilver_bar",
		"Kingsilver Bar",
		Vector2i(9, 272),
		3,
		140,
		"It has never once tarnished in front of company."
	],
	[
		&"jacinth",
		"Jacinth",
		Vector2i(10, 272),
		2,
		150,
		"An ember that never went out. Your gear gets ideas."
	],
]
const POTIONS: Array[Array] = [
	[&"autumn_draught", "Autumn Draught", Vector2i(8, 265), 3, 190, 250],
	[&"crownleaf_elixir", "Crownleaf Elixir", Vector2i(9, 265), 3, 260, 340],
]
## What a potion drop is from level 16 on.
const DROPPED: Dictionary[StringName, int] = {
	&"brine_tonic": 4, &"stormroot_tonic": 5, &"autumn_draught": 2
}
## One herb per region, three levels of Herbalism apart.
const NODES: Array[Array] = [
	[&"goldenrod", "Goldenrod", "Pick", &"goldenrod", 14, 130, Vector2i(0, 265), 120.0],
	[&"sentry_poppy", "Sentry Poppy", "Pick", &"sentry_poppy", 17, 175, Vector2i(1, 265), 120.0],
	[&"crowfoot", "Crowfoot", "Dig up", &"crowfoot", 20, 230, Vector2i(2, 265), 120.0],
	[&"crownleaf", "Crownleaf", "Pick", &"crownleaf", 23, 290, Vector2i(3, 265), 120.0],
]
const BREWS: Array[Array] = [
	[&"superior_potion", 8, 10, 90, {&"goldenrod": 1}, 3],
	[&"stormroot_tonic", 14, 70, 240, {&"goldenrod": 4, &"sentry_poppy": 1}],
	[&"autumn_draught", 16, 90, 300, {&"sentry_poppy": 3, &"goldenrod": 2}, 2],
	[&"crownleaf_elixir", 22, 140, 460, {&"crownleaf": 3, &"crowfoot": 2}, 2],
]
## Hessa's metals and tools, before the gear.
const SMELTING: Array[Array] = [
	[&"wolfram_bar", 14, 20, 190, {&"wolfram_ore": 2, &"coal": 2}],
	[&"kingsilver_bar", 18, 35, 290, {&"kingsilver_ore": 2, &"wolfram_ore": 1}],
]
const TOOLS: Array[Array] = [
	[&"kingsilver_pickaxe", 19, 900, 1100, {&"kingsilver_bar": 3, &"goldenrod": 4, &"jacinth": 1}],
	[
		&"kingsilver_knife",
		19,
		820,
		1050,
		{&"kingsilver_bar": 2, &"bramblehog_hide": 3, &"jacinth": 1}
	],
	[&"kingsilver_rod", 19, 820, 1050, {&"kingsilver_bar": 2, &"spider_silk": 16, &"jacinth": 1}],
]
const BENCH: Array[Array] = [
	[&"tent_kit", 2, 15, 60, {&"bramblehog_hide": 1, &"spider_silk": 3, &"firewood": 2}],
	[&"camp_kit", 5, 80, 160, {&"tent_kit": 1, &"bramblehog_hide": 3, &"coal": 3}],
	[&"hide_quiver", 3, 40, 90, {&"bramblehog_hide": 2, &"spider_silk": 3}],
	[&"delvers_pack", 4, 60, 120, {&"bramblehog_hide": 3, &"spider_silk": 6}],
	[&"orchardhand_hat", 13, 300, 400, {&"bramblehog_hide": 4, &"goldenrod": 2}],
	[&"orchardhand_spaulders", 13, 300, 400, {&"bramblehog_hide": 4, &"goldenrod": 2}],
	[&"orchardhand_jerkin", 14, 420, 520, {&"bramblehog_hide": 7, &"goldenrod": 3}],
	[&"orchardhand_trousers", 14, 300, 400, {&"bramblehog_hide": 5, &"goldenrod": 2}],
	[&"orchardhand_boots", 13, 300, 400, {&"bramblehog_hide": 3, &"goldenrod": 2}],
	[&"leaffall_cloak", 13, 300, 400, {&"bramblehog_hide": 4, &"goldenrod": 4}],
	[&"crowfeather_hood", 16, 540, 660, {&"bramblehog_hide": 6, &"crowfoot": 3}],
	[&"crowfeather_mantle", 16, 540, 660, {&"bramblehog_hide": 6, &"crowfoot": 3}],
	[&"crowfeather_vest", 17, 756, 858, {&"bramblehog_hide": 10, &"crowfoot": 5}],
	[&"crowfeather_leggings", 17, 540, 660, {&"bramblehog_hide": 7, &"crowfoot": 4}],
	[&"crowfeather_boots", 16, 540, 660, {&"bramblehog_hide": 5, &"crowfoot": 2}],
	[&"magister_cap", 16, 540, 660, {&"spider_silk": 14, &"sentry_poppy": 4, &"spirit_shard": 2}],
	[
		&"magister_mantle",
		16,
		540,
		660,
		{&"spider_silk": 14, &"sentry_poppy": 4, &"spirit_shard": 2}
	],
	[&"magister_robe", 17, 756, 858, {&"spider_silk": 24, &"sentry_poppy": 7, &"spirit_shard": 3}],
	[&"magister_hose", 17, 540, 660, {&"spider_silk": 17, &"sentry_poppy": 5, &"spirit_shard": 2}],
	[
		&"magister_slippers",
		16,
		540,
		660,
		{&"spider_silk": 11, &"sentry_poppy": 3, &"spirit_shard": 2}
	],
	[&"truce_cape", 16, 540, 660, {&"bramblehog_hide": 5, &"sentry_poppy": 4}],
	[&"harthide_hood", 20, 1200, 1150, {&"crownhart_hide": 5, &"crowfoot": 4, &"jacinth": 1}],
	[&"harthide_spaulders", 20, 1200, 1150, {&"crownhart_hide": 5, &"crowfoot": 4, &"jacinth": 1}],
	[&"harthide_jerkin", 21, 1680, 1495, {&"crownhart_hide": 8, &"crowfoot": 7, &"jacinth": 2}],
	[&"harthide_leggings", 21, 1200, 1150, {&"crownhart_hide": 6, &"crowfoot": 5, &"jacinth": 1}],
	[&"harthide_boots", 20, 1200, 1150, {&"crownhart_hide": 4, &"crowfoot": 3, &"jacinth": 1}],
	[&"leafcourt_crown", 20, 1200, 1150, {&"spider_silk": 20, &"crownleaf": 5, &"jacinth": 1}],
	[&"leafcourt_mantle", 20, 1200, 1150, {&"spider_silk": 20, &"crownleaf": 5, &"jacinth": 1}],
	[&"leafcourt_robe", 21, 1680, 1495, {&"spider_silk": 34, &"crownleaf": 8, &"jacinth": 2}],
	[&"leafcourt_leggings", 21, 1200, 1150, {&"spider_silk": 24, &"crownleaf": 6, &"jacinth": 1}],
	[&"leafcourt_slippers", 20, 1200, 1150, {&"spider_silk": 16, &"crownleaf": 4, &"jacinth": 1}],
	[&"regent_cape", 20, 1200, 1150, {&"crownhart_hide": 5, &"crownleaf": 4, &"jacinth": 1}],
]
## What Hessa makes the way the smiths of the other towns do.
const COMMON_FORGE: Array[StringName] = [&"iron_bar", &"steel_bar", &"barbed_arrow", &"ember_arrow"]
const AMBER_FORGE: Array[StringName] = [&"red_gold_bar", &"red_gold_pickaxe", &"red_gold_rod"]
const STOCK: Array[StringName] = [
	&"superior_potion",
	&"brine_tonic",
	&"stormroot_tonic",
	&"plain_arrow",
	&"barbed_arrow",
	&"ember_arrow",
	&"coal",
	&"spider_silk",
	&"delvers_pack",
]
const QUESTS: Dictionary[StringName, Array] = {
	&"osmund_1_hogs":
	[
		"Pins and Needles",
		"Harbor Reeve Osmund",
		[],
		[[KILL, &"bramblehog", 8, "Bramblehogs turned back"]],
		[
			"Welcome to Windfall. Mind the hedge. No, the other hedge. That one is walking.",
			"Bramblehogs roll into the carts for the apples and roll out with a wheel on.",
			"Eight of them, please. They charge in a straight line. Do not be in the line."
		],
		["Eight bramblehogs, in the orchards outside the wall. Step aside, then swing."],
		["A whole cart arrived this morning. With all four wheels! I nearly cried."],
		280,
		780,
		UNCOMMON,
		3,
		[]
	],
	&"osmund_2_press":
	[
		"The Mill That Won't Stop",
		"Harbor Reeve Osmund",
		[&"osmund_1_hogs"],
		[[EXPLORE, &"old_press", 1, "Reach the Old Press"]],
		[
			"East along the King's Road is Pressfold, and the Old Press, where cider is born.",
			'Odo runs it. He sends me a letter a day. Yesterday\'s was only the word "apples".',
			"Go and see if he's well. The windmill is hard to miss."
		],
		["East by the King's Road, to the windmill."],
		["Walking apples. He wrote that too, and I thought he was being poetic."],
		240,
		600,
		NO_GEAR,
		3,
		[&"autumn_draught"]
	],
	&"hessa_1_wolfram":
	[
		"What They Fought For",
		"Hessa Nailwright",
		[],
		[[COLLECT, &"wolfram_ore", 6, "Wolfram ore"]],
		[
			"You'd think it was the crown. It was this. Wolfram. Heavy, dull, never bends.",
			"Six chunks from the hills. Mining 15, and a pick that isn't sorry for itself.",
			"There's more of it east, under the battlefield. Funny, that."
		],
		["Six wolfram ore. The first veins are in the hills past the Mere."],
		["Feel that. A war's worth, near enough. I'll make you something kinder out of it."],
		420,
		1000,
		RARE,
		3,
		[&"wolfram_bar", &"wolfram_bar"]
	],
	&"fenwick_1_spines":
	[
		"Mostly Pins",
		"Old Fenwick",
		[],
		[[COLLECT, &"bramblehog_hide", 5, "Bramblehog hides"]],
		[
			"Forty years I've made coats. You know what a coat needs? Pins. Know what has pins?",
			"Five bramblehog hides. Skin them from the tail, and skin them slowly."
		],
		["Five bramblehog hides. Skinning 14 will do it."],
		["Count the pins. ...Two hundred and six. You kept one, didn't you? In the thumb."],
		320,
		820,
		UNCOMMON,
		3,
		[]
	],
	&"quince_1_goldenrod":
	[
		"A Sneeze in the Right Place",
		"Sister Quince",
		[],
		[[COLLECT, &"goldenrod", 5, "Goldenrod"]],
		[
			"Bless you. No, not yet. In a moment. It's the goldenrod, it gets everybody.",
			"Five stems from the roadsides. Herbalism 14. Breathe out while you pick."
		],
		["Five goldenrods, along the roads of Applemere."],
		["Now we boil it, and it goes from the cause to the cure. Most things do."],
		280,
		740,
		NO_GEAR,
		3,
		[&"stormroot_tonic", &"stormroot_tonic"]
	],
	&"quince_2_poppies":
	[
		"Where Somebody Stood",
		"Sister Quince",
		[&"quince_1_goldenrod"],
		[
			[COLLECT, &"sentry_poppy", 5, "Sentry poppies"],
			[CRAFT, &"autumn_draught", 2, "Autumn Draughts brewed"]
		],
		[
			"On Bannerfield the poppies grow in rows. Nobody planted them in rows.",
			"Five of them, and be polite about it. Herbalism 17.",
			"Then brew two Autumn Draughts at my cauldron. The levies need them more than we do."
		],
		["Five sentry poppies from Bannerfield, then two Autumn Draughts in the cauldron."],
		["I sent one to each side. They'll never know they had the same medicine."],
		420,
		1050,
		NO_GEAR,
		3,
		[&"autumn_draught", &"autumn_draught"]
	],
	&"quince_3_crowfoot":
	[
		"Three Wrong Directions",
		"Sister Quince",
		[&"quince_2_poppies"],
		[[COLLECT, &"crowfoot", 5, "Crowfoot"]],
		[
			"There's a root in Crowgate shaped like a bird's foot. Follow where it points.",
			"Then go the other way. Crowfoot, five of them. Herbalism 20."
		],
		["Five crowfoots from Crowgate. If a scarecrow waves, it isn't one."],
		["Did it point at you? Well. It points at everyone sooner or later."],
		560,
		1450,
		NO_GEAR,
		3,
		[&"autumn_draught", &"autumn_draught"]
	],
	&"quince_4_crownleaf":
	[
		"One Moment Before",
		"Sister Quince",
		[&"quince_3_crowfoot"],
		[[COLLECT, &"crownleaf", 5, "Crownleaves"]],
		[
			"Under the Broken Crown there is a leaf that falls up. I've seen it once.",
			"It must be picked one moment before it lets go. Five. Herbalism 23."
		],
		["Five crownleaves, from the red hills in the north-east."],
		["Ah. ...I've waited thirty autumns to brew this. Or one. It's hard to tell here."],
		760,
		2000,
		NO_GEAR,
		3,
		[&"crownleaf_elixir", &"crownleaf_elixir"]
	],
	&"odo_1_pipkins":
	[
		"The Harvest Walks",
		"Pressmaster Odo",
		[],
		[[KILL, &"pipkin", 8, "Pipkins picked"]],
		[
			"An apple a day! Do you know what I get? A thousand a day! And now they've got feet!",
			"Pipkins. They throw their own cousins at me. It's a very low thing to do.",
			"Eight. Pick them. Keep moving, they lead their throws badly."
		],
		["Eight pipkins, all around Pressfold. Sidestep, sidestep, stomp."],
		["Into the press with them. ...Don't look like that. It's what they'd have wanted."],
		330,
		860,
		UNCOMMON,
		3,
		[]
	],
	&"odo_2_mere":
	[
		"Something in the Mere",
		"Pressmaster Odo",
		[&"odo_1_pipkins"],
		[
			[EXPLORE, &"the_mere", 1, "Reach the Mere"],
			[KILL, &"hedgewitch", 5, "Hedgewitches quieted"]
		],
		[
			"Apples don't grow feet. Somebody gives them feet. Somebody with a hat.",
			"The hedgewitches sit around the Mere, north of here, muttering at the fruit.",
			"Go and quiet five. When the ground starts to rot, break the spell or get off it."
		],
		["North, to the Mere. Interrupt the witches when they reach for the ground."],
		['They said what? "Practice for the king"? What does a king want with my apples?'],
		440,
		1150,
		RARE,
		3,
		[]
	],
	&"maud_1_levy":
	[
		"Nobody Told Them",
		"Sergeant Maud",
		[],
		[[KILL, &"levyman", 8, "Levymen dismissed"]],
		[
			"The war ended. I was there, there was a bit of paper. Nobody told the levy.",
			"So they march, and they hold the line, and there's no line, and there's no levy.",
			"Dismiss eight of them. Politely if you can. Watch the spear, it reaches."
		],
		["Eight levymen on Bannerfield. They step before they stab."],
		["Funny. I read out their names, and not one of them had been born yet."],
		460,
		1300,
		RARE,
		3,
		[]
	],
	&"maud_2_line":
	[
		"The Last Line",
		"Sergeant Maud",
		[&"maud_1_levy"],
		[
			[EXPLORE, &"last_line", 1, "Reach the Last Line"],
			[KILL, &"bannerman", 5, "Bannermen lowered"],
			[KILL, &"volleyer", 5, "Volleyers unstrung"]
		],
		[
			"East of here is the Last Line. The one nobody crossed, so both of them won.",
			"As long as a banner's up, they get up again. So take down the banners. Five.",
			"And five archers, or you'll never reach the banners. Shout when they shout."
		],
		["East to the Last Line. Interrupt the bannermen, or they mend the others."],
		["You crossed it? Just walked over? ...Ninety years. It took ninety years."],
		560,
		1600,
		RARE,
		3,
		[&"autumn_draught"]
	],
	&"maud_3_barrow":
	[
		"The Muster Barrow",
		"Sergeant Maud",
		[&"maud_2_line"],
		[
			[EXPLORE, &"muster_barrow", 1, "Find the Muster Barrow"],
			[KILL, &"volleyer", 6, "Volleyers unstrung"]
		],
		[
			"Every spring there are more of them. We don't have spring. So where do they come from?",
			"There's a barrow in the south, where both armies put their dead. One barrow. Shared.",
			"Go and look at the door. Only look. And clear the archers around it."
		],
		["The Muster Barrow, south of the Last Line. Six volleyers on the way."],
		["Drums? From inside? ...They're calling the roll. Somebody's still calling the roll."],
		640,
		1800,
		EPIC,
		3,
		[]
	],
	&"wystan_1_crows":
	[
		"Counting Past Nine",
		"Crow-Reader Wystan",
		[],
		[[KILL, &"gallowcrow", 8, "Gallowcrows scattered"]],
		[
			"One for sorrow, two for joy. There's a verse for every number up to ten.",
			"This morning there were nine hundred. I don't know that verse. I don't want to.",
			"Scatter eight. They keep their distance and shed feathers like knives."
		],
		["Eight gallowcrows, over the fields of Crowgate."],
		['Eight fewer. "Eight for a wish." Quick, wish! ...Too late. It\'s nine again.'],
		600,
		1750,
		RARE,
		3,
		[]
	],
	&"wystan_2_gate":
	[
		"The Gate and the Guest",
		"Crow-Reader Wystan",
		[&"wystan_1_crows"],
		[
			[EXPLORE, &"crow_gate", 1, "Reach the Crow Gate"],
			[KILL, &"strawman", 6, "Strawmen unstuffed"],
			[KILL, &"crowcaller", 5, "Crowcallers hushed"]
		],
		[
			"There's a gate up here with no wall. The crows go over. Everything else goes around.",
			"Except the callers. They stand in front and knock, and call somebody by name.",
			"Hush five of them, unstuff six of the straw ones, and see if the gate's still shut."
		],
		["North to the Crow Gate. A strawman stands still until you're close. Interrupt callers."],
		["Shut? Good. And the name? ...That was the old king's. He'd be a hundred and forty."],
		740,
		2150,
		EPIC,
		3,
		[]
	],
	&"philippa_1_harts":
	[
		"The Royal Hunt",
		"Steward Philippa",
		[],
		[[KILL, &"crownhart", 6, "Crownharts felled"]],
		[
			"The harts used to bow to the crown. Then it fell on them. In pieces, and gilded.",
			"They have opinions now. They act on them at a gallop. The gardeners have resigned.",
			"Six, if you would. His Majesty will thank you himself. Shortly."
		],
		["Six crownharts, in the red woods. Step out of the charge at the last moment."],
		["His Majesty is delighted. I'm sure he is. I'll ask him, when he comes."],
		760,
		2200,
		RARE,
		3,
		[]
	],
	&"philippa_2_crown":
	[
		"The Crownless Gate",
		"Steward Philippa",
		[&"philippa_1_harts"],
		[
			[EXPLORE, &"crownless_gate", 1, "Reach the Crownless Gate"],
			[KILL, &"kingless", 4, "Kingless Knights relieved"],
			[KILL, &"magister", 5, "Magisters adjourned"]
		],
		[
			'I\'m the seventh steward to say "shortly". I would like very much to be the last.',
			"Behind the Broken Crown is the hall. The door has begun to open. From the inside.",
			"Relieve four of the knights and adjourn five of the magisters, and look at that door.",
			"Take the magisters' words from them. When they finish a sentence, it becomes law."
		],
		["North, to the Crownless Gate. Interrupt the magisters. Give the knights room."],
		["Somebody is sitting in the chair? Nobody may sit in the chair. ...Who is it?"],
		1000,
		2900,
		EPIC,
		3,
		[&"crownleaf_elixir"]
	],
}


func build_items(items: Dictionary[StringName, ItemData]) -> void:
	make_items(MATERIALS + POTIONS, items)
	var table: LootTable = LootTable.new()
	for id: StringName in DROPPED:
		table.entries.append(_builder.call(&"_entry", id, DROPPED[id]))
	save(table, "res://data/loot_tables/potions_marches.tres")


func build_enemies() -> void:
	make_patterns(PATTERNS)
	make_enemies(ENEMIES)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	var shop: ShopData = ShopData.new()
	shop.id = &"marches_merchant"
	shop.display_name = "Tilda's Bushel"
	shop.greeting = "Everything's falling, prices too. No, that was a joke."
	for id: StringName in STOCK + MarchesItems.SHOP:
		shop.stock.append(items[id])
	save(shop, "res://data/shops/marches_merchant.tres")


## Gathering nodes, Hessa's forge, Sister Quince's cauldron and Fenwick's workbench.
## Needs the forges of Haven and Port Amber.
func build_crafting(items: Dictionary[StringName, ItemData]) -> void:
	make_nodes(NODES, items)
	var pot: RecipeBook = _book(&"marches_cauldron", "Sister Quince's Cauldron", &"alchemy")
	pot.greeting = "Pick it one moment before it falls. Then stir."
	for def: Array in BREWS:
		pot.recipes.append(make_recipe(items, "marches_brew_", &"alchemy", def))
	save(pot, "res://data/crafting/marches_cauldron.tres")

	var forge: RecipeBook = _book(&"marches_forge", "Hessa's Forge", &"smithing")
	forge.greeting = "Same price for every banner. What'll it be?"
	forge.recipes.append_array(borrow_recipes("haven_forge", COMMON_FORGE))
	forge.recipes.append_array(borrow_recipes("amber_forge", AMBER_FORGE))
	for def: Array in SMELTING + TOOLS + MarchesItems.RECIPES:
		forge.recipes.append(make_recipe(items, "marches_", &"smithing", def))
	save(forge, "res://data/crafting/marches_forge.tres")

	var bench: RecipeBook = _book(&"marches_workbench", "Fenwick's Workbench", &"leatherworking")
	bench.greeting = "Mind the pins. All of it is pins."
	for def: Array in BENCH:
		bench.recipes.append(make_recipe(items, "marches_", &"leatherworking", def))
	save(bench, "res://data/crafting/marches_workbench.tres")


func build_quests(items: Dictionary[StringName, ItemData]) -> void:
	make_quests(QUESTS, items)


func _book(id: StringName, title: String, skill: StringName) -> RecipeBook:
	var book: RecipeBook = RecipeBook.new()
	book.id = id
	book.display_name = title
	book.skill = skill
	return book
