extends "res://tools/content/land_content.gd"
## The Rimelands (levels 14-25) for tools/build_content.gd: twelve enemies with their
## shots and loot, the herbs that grow in snow and what is brewed from them, Thawmouth's
## shop, forge, cauldron and workbench, and the quests. The metals, tools and the gear
## table are shared with the Russet Marches (marches_content.gd), whose levels these are.
## The gear is in rime_items.gd, the land itself in rime_layout.gd, roles and spells in
## enemy_roles.gd (which also sets the final HP and XP); the tables' formats are in
## land_content.gd.
##
## Balance: level for level as strong as the Marches, with other habits.
##   Woolram 14          lowers its head and comes straight at you
##   Snowkin 15          snowballs, and it never misses winter
##   Hoarsinger 16       ice up from the ground, a slow hymn of frost
##   Floetusk 17         the longest charge on the lake
##   Harpooner 18        one heavy harpoon from very far off
##   Lamp Widow 19       mends the others; the cast to break on Glasswater
##   Hushowl 20          flies without a sound and sheds icy quills
##   Stair Pilgrim 21    sits still until you are close
##   Bellmonk 22         rings the mountain down on you
##   Snowmaw 23          the fastest thing in the north
##   Winterguard 24      the elite: slow, hard, holds the door
##   Skyweaver 25        curtains of light, and lightning underfoot

const RimeItems = preload("res://tools/content/rime_items.gd")

const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const COLLECT: QuestObjective.Kind = QuestObjective.Kind.COLLECT
const EXPLORE: QuestObjective.Kind = QuestObjective.Kind.EXPLORE
const CRAFT: QuestObjective.Kind = QuestObjective.Kind.CRAFT
const UNCOMMON: int = ItemData.Rarity.UNCOMMON
const RARE: int = ItemData.Rarity.RARE
const EPIC: int = ItemData.Rarity.EPIC
const NO_GEAR: int = -1

const PATTERNS: Dictionary[String, Dictionary] = {
	"snowkin_toss":
	{
		"count": 2,
		"spread_degrees": 18.0,
		"speed": 132.0,
		"damage": 8,
		"waves": 2,
		"wave_delay": 0.24,
		"windup": 0.45
	},
	"hoar_hymn":
	{
		"count": 3,
		"spread_degrees": 360.0,
		"speed": 76.0,
		"damage": 9,
		"waves": 8,
		"wave_delay": 0.14,
		"rotation_per_wave_degrees": 22.0
	},
	"hoar_pinch":
	{
		"count": 2,
		"spread_degrees": 20.0,
		"speed": 112.0,
		"damage": 8,
		"waves": 2,
		"wave_delay": 0.22
	},
	"harpooner_cast":
	{"count": 2, "spread_degrees": 8.0, "speed": 190.0, "damage": 14, "windup": 0.6},
	"widow_ring":
	{
		"count": 14,
		"spread_degrees": 360.0,
		"speed": 74.0,
		"damage": 11,
		"waves": 3,
		"wave_delay": 0.4,
		"rotation_per_wave_degrees": 13.0
	},
	"widow_spark": {"count": 3, "spread_degrees": 30.0, "speed": 118.0, "damage": 10},
	"owl_quills":
	{"count": 5, "spread_degrees": 40.0, "speed": 158.0, "damage": 12, "windup": 0.45},
	"monk_peal":
	{
		"count": 4,
		"spread_degrees": 360.0,
		"speed": 80.0,
		"damage": 13,
		"waves": 8,
		"wave_delay": 0.15,
		"rotation_per_wave_degrees": 17.0
	},
	"monk_chime":
	{
		"count": 2,
		"spread_degrees": 16.0,
		"speed": 126.0,
		"damage": 12,
		"waves": 2,
		"wave_delay": 0.2
	},
	"weaver_curtain":
	{
		"count": 8,
		"spread_degrees": 360.0,
		"speed": 82.0,
		"damage": 15,
		"waves": 5,
		"wave_delay": 0.26,
		"rotation_per_wave_degrees": 19.0
	},
	"weaver_bolt":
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
	&"woolram":
	[
		"Woolram",
		14,
		29,
		{&"attack": 18, &"defense": 9, &"move_speed": 56.0},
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
	&"snowkin":
	[
		"Snowkin",
		15,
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
		[13, 3, {&"frostberry": 1, &"raw_amber": 1}]
	],
	&"hoarsinger":
	[
		"Hoarsinger",
		16,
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
		[12, 3, {&"frostberry": 2, &"spirit_shard": 2}]
	],
	&"floetusk":
	[
		"Floetusk",
		17,
		36,
		{&"attack": 23, &"defense": 14, &"move_speed": 54.0},
		{
			"steady": true,
			"aggro_range": 140.0,
			"leash_range": 255.0,
			"attack_range": 92.0,
			"attack_cooldown": 1.7
		},
		[14, 28, 0.55],
		[13, 3, {&"wolfram_ore": 2}]
	],
	&"harpooner":
	[
		"Harpooner",
		18,
		38,
		{&"attack": 10, &"defense": 7, &"move_speed": 48.0},
		{
			"aggro_range": 170.0,
			"leash_range": 280.0,
			"attack_range": 165.0,
			"attack_cooldown": 1.8,
			"preferred_distance": 115.0
		},
		[15, 30, 0.55],
		[13, 3, {&"wolfram_ore": 1, &"spider_silk": 1}]
	],
	&"lampwidow":
	[
		"Lamp Widow",
		19,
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
		[11, 3, {&"glasswort": 2, &"wolfram_ore": 1}]
	],
	&"hushowl":
	[
		"Hushowl",
		20,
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
		[13, 3, {&"hushmoss": 1}]
	],
	&"stair_pilgrim":
	[
		"Stair Pilgrim",
		21,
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
		[13, 3, {&"hushmoss": 2, &"spider_silk": 1}]
	],
	&"bellmonk":
	[
		"Bellmonk",
		22,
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
		[11, 3, {&"spirit_shard": 2, &"hushmoss": 1}]
	],
	&"snowmaw":
	[
		"Snowmaw",
		23,
		54,
		{&"attack": 34, &"defense": 13, &"move_speed": 70.0},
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
	&"winterguard":
	[
		"Winterguard",
		24,
		122,
		{&"attack": 44, &"defense": 24, &"move_speed": 46.0},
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
	&"skyweaver":
	[
		"Skyweaver",
		25,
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
		[10, 3, {&"spirit_shard": 2, &"skybloom": 2}]
	],
}

const MATERIALS: Array[Array] = [
	[&"frostberry", "Frostberry", Vector2i(4, 313), 1, 28, "Cold, sweet, and slightly smug."],
	[
		&"glasswort",
		"Glasswort",
		Vector2i(5, 313),
		1,
		36,
		"You can read through it. It reads back, a little."
	],
	[
		&"hushmoss",
		"Hushmoss",
		Vector2i(6, 313),
		2,
		46,
		"Hold it to your ear. There. Isn't that better?"
	],
	[
		&"skybloom",
		"Skybloom",
		Vector2i(7, 313),
		2,
		60,
		"Opens at night, for whoever is looking up."
	],
	[&"woolram_fleece", "Woolram Fleece", Vector2i(10, 313), 1, 38, "Still warm. Still annoyed."],
	[&"snowmaw_pelt", "Snowmaw Pelt", Vector2i(11, 313), 2, 72, "It fluffs up when you're rude."],
]
const POTIONS: Array[Array] = [
	[&"rimewine", "Rimewine", Vector2i(8, 313), 3, 200, 260],
	[&"aurora_elixir", "Aurora Elixir", Vector2i(9, 313), 3, 270, 350],
]
## One herb per region, three levels of Herbalism apart.
const NODES: Array[Array] = [
	[&"frostberry", "Frostberries", "Pick", &"frostberry", 14, 130, Vector2i(0, 313), 120.0],
	[&"glasswort", "Glasswort", "Pick", &"glasswort", 17, 175, Vector2i(1, 313), 120.0],
	[&"hushmoss", "Hushmoss", "Pick", &"hushmoss", 20, 230, Vector2i(2, 313), 120.0],
	[&"skybloom", "Skybloom", "Pick", &"skybloom", 23, 290, Vector2i(3, 313), 120.0],
]
const BREWS: Array[Array] = [
	[&"superior_potion", 8, 10, 90, {&"frostberry": 1}, 3],
	[&"stormroot_tonic", 14, 70, 240, {&"frostberry": 4, &"glasswort": 1}],
	[&"rimewine", 16, 90, 300, {&"glasswort": 3, &"frostberry": 2}, 2],
	[&"aurora_elixir", 22, 140, 460, {&"skybloom": 3, &"hushmoss": 2}, 2],
]
const BENCH: Array[Array] = [
	[&"tent_kit", 2, 15, 60, {&"woolram_fleece": 1, &"spider_silk": 3, &"firewood": 2}],
	[&"camp_kit", 5, 80, 160, {&"tent_kit": 1, &"woolram_fleece": 3, &"coal": 3}],
	[&"hide_quiver", 3, 40, 90, {&"woolram_fleece": 2, &"spider_silk": 3}],
	[&"delvers_pack", 4, 60, 120, {&"woolram_fleece": 3, &"spider_silk": 6}],
	[&"stovewood_cap", 13, 300, 400, {&"woolram_fleece": 4, &"frostberry": 2}],
	[&"stovewood_mantle", 13, 300, 400, {&"woolram_fleece": 4, &"frostberry": 2}],
	[&"stovewood_coat", 14, 420, 520, {&"woolram_fleece": 7, &"frostberry": 3}],
	[&"stovewood_trousers", 14, 300, 400, {&"woolram_fleece": 5, &"frostberry": 2}],
	[&"stovewood_boots", 13, 300, 400, {&"woolram_fleece": 3, &"frostberry": 2}],
	[&"snowdrift_cloak", 13, 300, 400, {&"woolram_fleece": 4, &"frostberry": 4}],
	[&"hushfeather_hood", 16, 540, 660, {&"woolram_fleece": 6, &"hushmoss": 3}],
	[&"hushfeather_mantle", 16, 540, 660, {&"woolram_fleece": 6, &"hushmoss": 3}],
	[&"hushfeather_vest", 17, 756, 858, {&"woolram_fleece": 10, &"hushmoss": 5}],
	[&"hushfeather_leggings", 17, 540, 660, {&"woolram_fleece": 7, &"hushmoss": 4}],
	[&"hushfeather_boots", 16, 540, 660, {&"woolram_fleece": 5, &"hushmoss": 2}],
	[&"pilgrim_hat", 16, 540, 660, {&"spider_silk": 14, &"glasswort": 4, &"spirit_shard": 2}],
	[&"pilgrim_mantle", 16, 540, 660, {&"spider_silk": 14, &"glasswort": 4, &"spirit_shard": 2}],
	[&"pilgrim_robe", 17, 756, 858, {&"spider_silk": 24, &"glasswort": 7, &"spirit_shard": 3}],
	[&"pilgrim_hose", 17, 540, 660, {&"spider_silk": 17, &"glasswort": 5, &"spirit_shard": 2}],
	[&"pilgrim_sandals", 16, 540, 660, {&"spider_silk": 11, &"glasswort": 3, &"spirit_shard": 2}],
	[&"sealskin_cape", 16, 540, 660, {&"woolram_fleece": 5, &"glasswort": 4}],
	[&"whitemaw_hood", 20, 1200, 1150, {&"snowmaw_pelt": 5, &"hushmoss": 4, &"jacinth": 1}],
	[&"whitemaw_spaulders", 20, 1200, 1150, {&"snowmaw_pelt": 5, &"hushmoss": 4, &"jacinth": 1}],
	[&"whitemaw_jerkin", 21, 1680, 1495, {&"snowmaw_pelt": 8, &"hushmoss": 7, &"jacinth": 2}],
	[&"whitemaw_leggings", 21, 1200, 1150, {&"snowmaw_pelt": 6, &"hushmoss": 5, &"jacinth": 1}],
	[&"whitemaw_boots", 20, 1200, 1150, {&"snowmaw_pelt": 4, &"hushmoss": 3, &"jacinth": 1}],
	[&"skyweave_circlet", 20, 1200, 1150, {&"spider_silk": 20, &"skybloom": 5, &"jacinth": 1}],
	[&"skyweave_mantle", 20, 1200, 1150, {&"spider_silk": 20, &"skybloom": 5, &"jacinth": 1}],
	[&"skyweave_robe", 21, 1680, 1495, {&"spider_silk": 34, &"skybloom": 8, &"jacinth": 2}],
	[&"skyweave_leggings", 21, 1200, 1150, {&"spider_silk": 24, &"skybloom": 6, &"jacinth": 1}],
	[&"skyweave_slippers", 20, 1200, 1150, {&"spider_silk": 16, &"skybloom": 4, &"jacinth": 1}],
	[&"aurora_cape", 20, 1200, 1150, {&"snowmaw_pelt": 5, &"skybloom": 4, &"jacinth": 1}],
]
## What Runa makes the way the smiths of the other towns do.
const COMMON_FORGE: Array[StringName] = [&"iron_bar", &"steel_bar", &"barbed_arrow", &"ember_arrow"]
const AMBER_FORGE: Array[StringName] = [&"red_gold_bar", &"red_gold_pickaxe", &"red_gold_rod"]
const MARCHES_FORGE: Array[StringName] = [
	&"wolfram_bar", &"kingsilver_bar", &"kingsilver_pickaxe", &"kingsilver_knife", &"kingsilver_rod"
]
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
	&"eskil_1_rams":
	[
		"Heads Down",
		"Harbormaster Eskil",
		[],
		[[KILL, &"woolram", 8, "Woolrams turned back"]],
		[
			"Welcome to Thawmouth! Hot water, cold everything else. Mind the sheep.",
			"They're not sheep. They're woolrams, and they've decided the pier is theirs.",
			"Eight, please. They look at you, they put the head down, and then you step aside."
		],
		["Eight woolrams, in the woods west of town. Step aside, then swing."],
		["The pier is ours again! ...No, there's one. That one can stay. That one's polite."],
		300,
		820,
		UNCOMMON,
		3,
		[]
	],
	&"eskil_2_stovewood":
	[
		"Where the Wood Went",
		"Harbormaster Eskil",
		[&"eskil_1_rams"],
		[[EXPLORE, &"stovewood", 1, "Reach Stovewood"]],
		[
			"The wood comes from Stovewood, west along the road. It came every morning.",
			"Four mornings now, no wood. The pool's warm, but you can't cook an egg on a pool.",
			"You can, actually. It takes a day. Go and ask Halla what's wrong."
		],
		["West along the Wool Road, to the smoke."],
		["The snow is throwing things? Well, it never did that when I was a boy."],
		260,
		640,
		NO_GEAR,
		3,
		[&"rimewine"]
	],
	&"runa_1_cold":
	[
		"Cold Iron, Colder Smith",
		"Runa Coldhammer",
		[],
		[[COLLECT, &"wolfram_ore", 6, "Wolfram ore"]],
		[
			"You heat it, you hit it, you put it in the snow. The snow is the secret. Free snow!",
			"What isn't free is wolfram. Six chunks from the hills. Mining 15.",
			"The Marchers fought a war over it. Up here we just use it to hold doors shut."
		],
		["Six wolfram ore. The wooded hills south and west of town have some."],
		["Listen to that ring. That's a door that stays shut. We need those."],
		420,
		1000,
		RARE,
		3,
		[&"wolfram_bar", &"wolfram_bar"]
	],
	&"uff_1_fleece":
	[
		"A Coat Is a Conversation",
		"Grandfather Uff",
		[],
		[[COLLECT, &"woolram_fleece", 5, "Woolram fleeces"]],
		[
			"Seventy winters. Well. One winter, seventy years. That's how it feels.",
			"You know how I got to seventy? Coats. Five woolram fleeces, and I'll show you.",
			"Take it off in one piece. If you hear bleating, you were too early."
		],
		["Five woolram fleeces. Skinning 14 will do it."],
		["Feel that! Now put your face in it. Everybody does. Go on, I'll look away."],
		330,
		840,
		UNCOMMON,
		3,
		[]
	],
	&"fennika_1_berries":
	[
		"Tastes of July",
		"Sister Fennika",
		[],
		[[COLLECT, &"frostberry", 5, "Frostberries"]],
		[
			"Tongue out. Hmm. Blue. Everybody's is, don't worry about it.",
			"Frostberries, five. They're the only thing out there that's warmer than it looks.",
			"Herbalism 14. Don't eat them on the way, you'll be no use to anyone till summer."
		],
		["Five frostberries, by the road through Pinefall."],
		["You ate one. No, it's fine. What was it like? ...July. Yes. I'd forgotten the bees."],
		300,
		780,
		NO_GEAR,
		3,
		[&"stormroot_tonic", &"stormroot_tonic"]
	],
	&"fennika_2_glasswort":
	[
		"Something to Keep Warm With",
		"Sister Fennika",
		[&"fennika_1_berries"],
		[[COLLECT, &"glasswort", 5, "Glasswort"], [CRAFT, &"rimewine", 2, "Rimewine brewed"]],
		[
			"The fishers out on Glasswater wear three coats. It isn't enough. It's never enough.",
			"So we make rimewine. Glasswort, five stems, from the edges of the dark holes.",
			"The edges. Not the holes. Herbalism 17. Then brew two bottles at my cauldron."
		],
		["Five glasswort from the lake, then two bottles of rimewine in the cauldron."],
		["One for the fishers, and one for whoever has to walk it out there. That's you. Cheers."],
		440,
		1100,
		NO_GEAR,
		3,
		[&"rimewine", &"rimewine"]
	],
	&"fennika_3_hushmoss":
	[
		"A Little Quiet",
		"Sister Fennika",
		[&"fennika_2_glasswort"],
		[[COLLECT, &"hushmoss", 5, "Hushmoss"]],
		[
			"My patients can't sleep. It's the wind. It says things, if you lie there long enough.",
			"On the White Stair grows a moss that eats noise. Five cushions. Herbalism 20.",
			"Talk to it while you pick. It likes that. You won't hear yourself, but it does."
		],
		["Five cushions of hushmoss, along the White Stair."],
		["...", "Sorry. I had it in my ears. It's wonderful. What did you say?"],
		580,
		1500,
		NO_GEAR,
		3,
		[&"rimewine", &"rimewine"]
	],
	&"fennika_4_skybloom":
	[
		"For Whoever Looks Up",
		"Sister Fennika",
		[&"fennika_3_hushmoss"],
		[[COLLECT, &"skybloom", 5, "Skyblooms"]],
		[
			"I came north for one flower. I was twenty. Then somebody needed a cough looked at.",
			"It grows on Stormcrown, under the lights. Skybloom. Five of them. Herbalism 23.",
			"If I went myself, someone would cough. You know they would."
		],
		["Five skyblooms, from the summit, under the northern lights."],
		["Oh. Oh, it's smaller than the book said. It's much better than the book said."],
		780,
		2050,
		NO_GEAR,
		3,
		[&"aurora_elixir", &"aurora_elixir"]
	],
	&"halla_1_snowkin":
	[
		"It Started It",
		"Foreman Halla",
		[],
		[[KILL, &"snowkin", 8, "Snowkin knocked down"]],
		[
			"Built a snowman, the children did. Nice one. Carrot and everything.",
			"Next morning there's nine of them, and they've got my axe, and they've got aim.",
			"Knock down eight. They throw two at a time. Walk sideways, like you mean it."
		],
		["Eight snowkin, in the woods around Stovewood. Keep moving sideways."],
		["And the axe? ...No? It's wearing it as a nose. Of course it is."],
		350,
		900,
		UNCOMMON,
		3,
		[]
	],
	&"halla_2_song":
	[
		"The Song in the Trees",
		"Foreman Halla",
		[&"halla_1_snowkin"],
		[[EXPLORE, &"tenhole", 1, "Reach Tenhole"], [KILL, &"hoarsinger", 5, "Hoarsingers hushed"]],
		[
			"Snow doesn't get up by itself. Somebody sings to it. I've heard them, at dusk.",
			"Hoarsingers. Used to be the church choir. Went out to practice, came back frost.",
			"Hush five. When the ice comes up under your feet, it's too late to clap. Cut them off.",
			"Then cross to Tenhole and tell Aslaug. She thinks it's the lake that's singing."
		],
		["Five hoarsingers, in the deep woods. Interrupt the song. Then north, to Tenhole."],
		["Practicing for a dinner? Whose dinner? ...No. Don't tell me. I know whose."],
		460,
		1200,
		RARE,
		3,
		[]
	],
	&"aslaug_1_tusks":
	[
		"The Lake Has Teeth",
		"Fisher Aslaug",
		[],
		[[KILL, &"floetusk", 8, "Floetusks driven off"]],
		[
			"Good fishing, bad neighbors. The floetusks come up through the holes. My holes.",
			"They slide. Four hundred stone of blubber on its belly, faster than you run.",
			"Eight. Stand by an ice block and let it find the block."
		],
		["Eight floetusks, all over the lake. Put something hard between you."],
		["Quiet out there tonight. Listen. ...No, that's my stomach. Still. Quiet."],
		480,
		1350,
		RARE,
		3,
		[]
	],
	&"aslaug_2_lamps":
	[
		"One Lamp for Each Boat",
		"Fisher Aslaug",
		[&"aslaug_1_tusks"],
		[
			[EXPLORE, &"the_breathing_hole", 1, "Reach the Breathing Hole"],
			[KILL, &"lampwidow", 5, "Lamp Widows sent home"],
			[KILL, &"harpooner", 5, "Harpooners unbarbed"]
		],
		[
			"We hang a lamp for each boat that isn't back. It's nice. It's a nice custom.",
			"Some of them went out to look, with the lamps. They're still looking. For forty years.",
			"They keep the dead boats' crews on their feet. Put out the light first, then the rest.",
			"And look into the Breathing Hole, east of here. It breathes. I'd like to know who."
		],
		["East, to the Breathing Hole. Interrupt the widows, or they mend the harpooners."],
		["In. And out. ...Yes, it does that. But it used to be slower."],
		580,
		1650,
		RARE,
		3,
		[&"rimewine"]
	],
	&"aslaug_3_ship":
	[
		"She Came for One Night",
		"Fisher Aslaug",
		[&"aslaug_2_lamps"],
		[
			[EXPLORE, &"frozen_ship", 1, "Find the One Night"],
			[KILL, &"harpooner", 6, "Harpooners unbarbed"]
		],
		[
			"There's a ship out west in the ice. The One Night. That was her name before, too.",
			"She brought him. The guest. Tied up, said thank you, and the water went hard behind her.",
			"Her crew never signed off. Six of them still throw at anything warm. See to it."
		],
		["West over the ice, to the ship. Six harpooners on the way."],
		["The gangplank was down? On the inside, frost, and one set of prints. Going up the hill."],
		660,
		1850,
		EPIC,
		3,
		[]
	],
	&"pell_1_owls":
	[
		"Not a Sound",
		"Brother Pell",
		[],
		[[KILL, &"hushowl", 8, "Hushowls grounded"]],
		[
			"Shh. ...Did you hear that? No. Exactly. That's an owl.",
			"They take the hats first. Then the pilgrims. I had a very good hat.",
			"Eight of them. If it suddenly gets very quiet, that isn't peace. Duck."
		],
		["Eight hushowls, over the Stair. They keep their distance and shed quills."],
		["You found a hat! It isn't mine. Mine had a bell. ...Whose is this, then?"],
		620,
		1800,
		RARE,
		3,
		[]
	],
	&"pell_2_shrine":
	[
		"The Shrine of Sitting Down",
		"Brother Pell",
		[&"pell_1_owls"],
		[
			[EXPLORE, &"stair_shrine", 1, "Reach the Shrine"],
			[KILL, &"stair_pilgrim", 6, "Pilgrims laid to rest"],
			[KILL, &"bellmonk", 5, "Bellmonks silenced"]
		],
		[
			"You climb the Stair to ask for one thing. Everybody asks for the same thing. Spring.",
			"Further up is a shrine for resting. They rested. They're still resting, until you pass.",
			"And the monks up there ring for an answer. The mountain answers. It comes down.",
			"Six of the ones who sat, five of the ones who ring. And don't sit. Promise me."
		],
		["Up, past Halfway. A pilgrim sits until you're close. Interrupt the bells."],
		["You didn't sit down? Good. Me? I'm only... I'm getting up. I'm getting up now."],
		760,
		2200,
		EPIC,
		3,
		[]
	],
	&"yrsa_1_maws":
	[
		"Wood for the Last Stove",
		"Stove-Keeper Yrsa",
		[],
		[[KILL, &"snowmaw", 6, "Snowmaws felled"]],
		[
			"Shut the... thank you. Nobody ever shuts it. This is the last stove before the end.",
			"Eleven woodcutters went out since autumn. The snowmaws are very fat this year.",
			"Six of them. You see them when they want you to. Step out of the jump, not back from it."
		],
		["Six snowmaws, on the black rock around Lastfire. Sidestep the pounce."],
		["Three logs, a boot and a mitten. That'll burn till morning. All of it will."],
		780,
		2250,
		RARE,
		3,
		[]
	],
	&"yrsa_2_door":
	[
		"Who Left It Open",
		"Stove-Keeper Yrsa",
		[&"yrsa_1_maws"],
		[
			[EXPLORE, &"winter_door", 1, "Reach Winter's Door"],
			[KILL, &"winterguard", 4, "Winterguards relieved"],
			[KILL, &"skyweaver", 5, "Skyweavers unpicked"]
		],
		[
			"He came for one night, and we were polite. That's all that happened. We were polite.",
			"But a guest comes in by a door. And somebody never shut it. It's been forty years.",
			"It's up east, past the last cairn. His guard stands there, and the weavers dress the sky.",
			"Relieve four, unpick five, and look at that door. When the sky gets close, stop them."
		],
		["East along the summit, to the Door. Interrupt the weavers. Give the guards room."],
		["It wasn't left open. It's being held. From the other side? ...What's holding it?"],
		1040,
		2980,
		EPIC,
		3,
		[&"aurora_elixir"]
	],
}


func build_items(items: Dictionary[StringName, ItemData]) -> void:
	make_items(MATERIALS + POTIONS, items)


func build_enemies() -> void:
	make_patterns(PATTERNS)
	make_enemies(ENEMIES)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	var shop: ShopData = ShopData.new()
	shop.id = &"rime_merchant"
	shop.display_name = "Bodil's Second Kettle"
	shop.greeting = "Come in, sit down, there's tea. It's not a trick. It's just tea."
	for id: StringName in STOCK + RimeItems.SHOP:
		shop.stock.append(items[id])
	save(shop, "res://data/shops/rime_merchant.tres")


## Gathering nodes, Runa's forge, Sister Fennika's cauldron and Uff's workbench.
## Needs the forges of Haven, Port Amber and Windfall.
func build_crafting(items: Dictionary[StringName, ItemData]) -> void:
	make_nodes(NODES, items)
	var pot: RecipeBook = _book(&"rime_cauldron", "Sister Fennika's Cauldron", &"alchemy")
	pot.greeting = "Something hot. Doctor's orders."
	for def: Array in BREWS:
		pot.recipes.append(make_recipe(items, "rime_brew_", &"alchemy", def))
	save(pot, "res://data/crafting/rime_cauldron.tres")

	var forge: RecipeBook = _book(&"rime_forge", "Runa's Forge", &"smithing")
	forge.greeting = "Hot side, cold side, sharp side. What'll it be?"
	forge.recipes.append_array(borrow_recipes("haven_forge", COMMON_FORGE))
	forge.recipes.append_array(borrow_recipes("amber_forge", AMBER_FORGE))
	forge.recipes.append_array(borrow_recipes("marches_forge", MARCHES_FORGE))
	for def: Array in RimeItems.RECIPES:
		forge.recipes.append(make_recipe(items, "rime_", &"smithing", def))
	save(forge, "res://data/crafting/rime_forge.tres")

	var bench: RecipeBook = _book(&"rime_workbench", "Uff's Workbench", &"leatherworking")
	bench.greeting = "Sit by the stove. Try it on. Now you can't take it off, can you?"
	for def: Array in BENCH:
		bench.recipes.append(make_recipe(items, "rime_", &"leatherworking", def))
	save(bench, "res://data/crafting/rime_workbench.tres")


func build_quests(items: Dictionary[StringName, ItemData]) -> void:
	make_quests(QUESTS, items)


func _book(id: StringName, title: String, skill: StringName) -> RecipeBook:
	var book: RecipeBook = RecipeBook.new()
	book.id = id
	book.display_name = title
	book.skill = skill
	return book
