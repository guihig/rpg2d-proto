extends "res://tools/content/land_content.gd"
## The Skyfold (levels 32-50) for tools/build_content.gd: sixteen enemies with their shots
## and loot, the herbs that grow on islands with hardly any soil and what is brewed from
## them, mistfox pelts and storm goat fleece, skystone and windglass, zephyrite (the ore the
## wind brings), Kitewharf's shop, forge, cauldron and workbench, and the quests. The land
## itself is in sky_layout.gd, roles and spells in enemy_roles.gd (which also sets the final
## HP and XP); the tables' formats are in land_content.gd. The gear (tier 6, the first of
## it) is in sky_items.gd. Patterns and enemies were made from Giantsfall's by
## .tmp/sky2/content.py (levels moved up, stats x1.04 a level).
##
## Balance: the Kite Isles start where Giantsfall's middle is (32-35, tier 4 and 5 drops);
## the Tempest Stair ends tier 5 at 41 and Zenith and the Open Blue drop tier 6, to 50.
##   Kite Reaver 32      flies a cut kite with knives on the line
##   Gustwing 33         a bat that rides the updrafts
##   Thistle Beetle 34   armored, and fat on windthistle
##   Windwright 35       mends the reavers' kites and the reavers; the cast to break
##   Mistfox 36          a white fox that hunts in the mist of the Gardens
##   Cloudling 37        a little cloud with a temper
##   Bloomwarden 38      the Gardens' old keepers, gone wild with them; heals
##   Storm Goat 39       a goat of the Stair, fleece full of static
##   Stormcrow 40        a crow that rides in front of the lightning
##   Rodkeeper 41        keeps the Rod's lightning for himself; heals
##   Sunmite 43          a mite gone gold from looking at the sun
##   Gildhawk 44         a hawk that shines too bright to look at
##   Sunwarden 45        the elite: a guard in gold that has stood in the sun for a century
##   Zephyr 47           a wind that wants something
##   Driftray 48         a ray that swims in air
##   Windcaller 49       calls the wind from past the edge; heals

const SkyItems = preload("res://tools/content/sky_items.gd")
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const COLLECT: QuestObjective.Kind = QuestObjective.Kind.COLLECT
const EXPLORE: QuestObjective.Kind = QuestObjective.Kind.EXPLORE
const CRAFT: QuestObjective.Kind = QuestObjective.Kind.CRAFT
const RARE: int = ItemData.Rarity.RARE
const EPIC: int = ItemData.Rarity.EPIC
const NO_GEAR: int = -1

const PATTERNS: Dictionary[String, Dictionary] = {
	"wright_gusts":
	{
		"count": 12,
		"spread_degrees": 360.0,
		"speed": 80.0,
		"damage": 26,
		"waves": 4,
		"wave_delay": 0.38,
		"rotation_per_wave_degrees": 15.0
	},
	"wright_chip": {"count": 3, "spread_degrees": 24.0, "speed": 132.0, "damage": 25},
	"cloudling_puff":
	{
		"count": 3,
		"spread_degrees": 26.0,
		"speed": 140.0,
		"damage": 28,
		"waves": 3,
		"wave_delay": 0.18,
		"windup": 0.4
	},
	"bloom_pollen":
	{
		"count": 14,
		"spread_degrees": 360.0,
		"speed": 80.0,
		"damage": 29,
		"waves": 4,
		"wave_delay": 0.4,
		"rotation_per_wave_degrees": 12.0
	},
	"bloom_sigh":
	{
		"count": 3,
		"spread_degrees": 22.0,
		"speed": 138.0,
		"damage": 28,
		"waves": 2,
		"wave_delay": 0.22
	},
	"stormcrow_crack":
	{
		"count": 5,
		"spread_degrees": 48.0,
		"speed": 140.0,
		"damage": 32,
		"waves": 2,
		"wave_delay": 0.24,
		"windup": 0.45
	},
	"rod_static":
	{
		"count": 16,
		"spread_degrees": 360.0,
		"speed": 84.0,
		"damage": 33,
		"waves": 4,
		"wave_delay": 0.42,
		"rotation_per_wave_degrees": 11.0
	},
	"rod_spark":
	{
		"count": 3,
		"spread_degrees": 22.0,
		"speed": 142.0,
		"damage": 32,
		"waves": 2,
		"wave_delay": 0.22
	},
	"zephyr_gust":
	{
		"count": 1,
		"spread_degrees": 0.0,
		"speed": 168.0,
		"damage": 40,
		"waves": 6,
		"wave_delay": 0.1,
		"windup": 0.55
	},
	"caller_gale":
	{
		"count": 20,
		"spread_degrees": 360.0,
		"speed": 84.0,
		"damage": 43,
		"waves": 4,
		"wave_delay": 0.44,
		"rotation_per_wave_degrees": 9.0
	},
	"caller_gust":
	{
		"count": 3,
		"spread_degrees": 24.0,
		"speed": 142.0,
		"damage": 41,
		"waves": 2,
		"wave_delay": 0.22
	},
	"gildhawk_glare":
	{
		"count": 5,
		"spread_degrees": 48.0,
		"speed": 140.0,
		"damage": 37,
		"waves": 2,
		"wave_delay": 0.24,
		"windup": 0.45
	},
}
const ENEMIES: Dictionary[StringName, Array] = {
	&"kite_reaver":
	[
		"Kite Reaver",
		32,
		89,
		{&"attack": 53, &"defense": 22, &"move_speed": 52.0},
		{
			"steady": true,
			"aggro_range": 115.0,
			"leash_range": 245.0,
			"attack_range": 88.0,
			"attack_cooldown": 1.5
		},
		[28, 54, 0.5],
		[12, 3, {&"skystone": 1, &"obdurite_ore": 1}]
	],
	&"gustwing":
	[
		"Gustwing",
		33,
		87,
		{&"attack": 54, &"defense": 18, &"move_speed": 84.0},
		{"aggro_range": 140.0, "leash_range": 270.0, "attack_range": 96.0, "attack_cooldown": 1.4},
		[28, 54, 0.45],
		[12, 3, {&"skystone": 1, &"windthistle": 1}]
	],
	&"thistle_beetle":
	[
		"Thistle Beetle",
		34,
		96,
		{&"attack": 56, &"defense": 26, &"move_speed": 60.0},
		{
			"steady": true,
			"aggro_range": 115.0,
			"leash_range": 245.0,
			"attack_range": 88.0,
			"attack_cooldown": 1.5
		},
		[30, 58, 0.5],
		[12, 3, {&"windthistle": 1, &"skyiron_ore": 1}]
	],
	&"windwright":
	[
		"Windwright",
		35,
		105,
		{&"attack": 26, &"defense": 16, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 265.0,
			"attack_range": 148.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 102.0
		},
		[37, 68, 0.6],
		[11, 3, {&"windthistle": 2, &"skystone": 2}]
	],
	&"mistfox":
	[
		"Mistfox",
		36,
		105,
		{&"attack": 62, &"defense": 23, &"move_speed": 82.0},
		{
			"steady": true,
			"aggro_range": 130.0,
			"leash_range": 270.0,
			"attack_range": 100.0,
			"attack_cooldown": 1.5
		},
		[34, 63, 0.45],
		[12, 3, {&"cloudbloom": 1}]
	],
	&"cloudling":
	[
		"Cloudling",
		37,
		105,
		{&"attack": 28, &"defense": 13, &"move_speed": 56.0},
		{
			"aggro_range": 165.0,
			"leash_range": 275.0,
			"attack_range": 148.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 100.0
		},
		[36, 66, 0.45],
		[12, 3, {&"cloudbloom": 1, &"spirit_shard": 1}]
	],
	&"bloomwarden":
	[
		"Bloomwarden",
		38,
		119,
		{&"attack": 29, &"defense": 19, &"move_speed": 40.0},
		{
			"aggro_range": 160.0,
			"leash_range": 265.0,
			"attack_range": 150.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 104.0
		},
		[44, 78, 0.6],
		[10, 3, {&"cloudbloom": 2, &"windglass": 1, &"skyiron_ore": 1}]
	],
	&"storm_goat":
	[
		"Storm Goat",
		39,
		117,
		{&"attack": 71, &"defense": 29, &"move_speed": 70.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 260.0,
			"attack_range": 100.0,
			"attack_cooldown": 1.6
		},
		[39, 71, 0.45],
		[12, 3, {&"stormcap": 1}]
	],
	&"stormcrow":
	[
		"Stormcrow",
		40,
		112,
		{&"attack": 30, &"defense": 16, &"move_speed": 60.0},
		{
			"aggro_range": 170.0,
			"leash_range": 280.0,
			"attack_range": 150.0,
			"attack_cooldown": 1.7,
			"preferred_distance": 104.0
		},
		[41, 73, 0.5],
		[12, 3, {&"skystone": 1, &"stormcap": 1}]
	],
	&"rodkeeper":
	[
		"Rodkeeper",
		41,
		129,
		{&"attack": 32, &"defense": 21, &"move_speed": 40.0},
		{
			"aggro_range": 165.0,
			"leash_range": 270.0,
			"attack_range": 154.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 106.0
		},
		[49, 85, 0.6],
		[10, 3, {&"stormcap": 2, &"spirit_shard": 2, &"zephyrite_ore": 1}]
	],
	&"sunmite":
	[
		"Sunmite",
		43,
		124,
		{&"attack": 78, &"defense": 28, &"move_speed": 78.0},
		{
			"steady": true,
			"aggro_range": 110.0,
			"leash_range": 265.0,
			"attack_range": 100.0,
			"attack_cooldown": 1.5
		},
		[46, 81, 0.45],
		[12, 3, {&"gildpetal": 1}]
	],
	&"gildhawk":
	[
		"Gildhawk",
		44,
		131,
		{&"attack": 36, &"defense": 19, &"move_speed": 60.0},
		{
			"aggro_range": 170.0,
			"leash_range": 280.0,
			"attack_range": 150.0,
			"attack_cooldown": 1.7,
			"preferred_distance": 104.0
		},
		[48, 85, 0.5],
		[12, 3, {&"skystone": 1, &"gildpetal": 1}]
	],
	&"sunwarden":
	[
		"Sunwarden",
		45,
		301,
		{&"attack": 109, &"defense": 55, &"move_speed": 44.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 245.0,
			"attack_range": 86.0,
			"attack_cooldown": 1.6
		},
		[137, 239, 0.85],
		[5, 6, {&"skystone": 3, &"zephyrite_ore": 2, &"windglass": 1}],
		true
	],
	&"zephyr":
	[
		"Zephyr",
		47,
		142,
		{&"attack": 40, &"defense": 20, &"move_speed": 48.0},
		{
			"aggro_range": 165.0,
			"leash_range": 275.0,
			"attack_range": 140.0,
			"attack_cooldown": 1.8,
			"preferred_distance": 92.0
		},
		[54, 94, 0.5],
		[12, 3, {&"skybell": 1, &"zephyrite_ore": 1}]
	],
	&"driftray":
	[
		"Driftray",
		48,
		156,
		{&"attack": 97, &"defense": 32, &"move_speed": 84.0},
		{"aggro_range": 140.0, "leash_range": 270.0, "attack_range": 96.0, "attack_cooldown": 1.4},
		[51, 97, 0.45],
		[12, 3, {&"skybell": 1, &"skystone": 1}]
	],
	&"windcaller":
	[
		"Windcaller",
		49,
		169,
		{&"attack": 43, &"defense": 28, &"move_speed": 40.0},
		{
			"aggro_range": 165.0,
			"leash_range": 270.0,
			"attack_range": 154.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 106.0
		},
		[65, 112, 0.6],
		[10, 3, {&"skybell": 2, &"windglass": 1, &"zephyrite_ore": 1}]
	],
}
## Its icons are in the right half of Giantsfall's rows (assets/_source/art/sky.txt).
const ROW: int = 185
const METAL_ROW: int = 187
const MATERIALS: Array[Array] = [
	[
		&"windthistle",
		"Windthistle",
		Vector2i(21, ROW),
		1,
		96,
		"A thistle whose seeds never land. You pick it before it can let go of them."
	],
	[
		&"cloudbloom",
		"Cloudbloom",
		Vector2i(22, ROW),
		2,
		112,
		"A white flower that grows on cloud. It is damp, always, and smells of rain."
	],
	[
		&"stormcap",
		"Stormcap",
		Vector2i(23, ROW),
		2,
		130,
		"A grey mushroom of the Stair. It crackles when you touch it, and you feel it in your teeth."
	],
	[
		&"gildpetal",
		"Gildpetal",
		Vector2i(24, ROW),
		2,
		150,
		"A gold flower of Zenith, where the sun never sets. It has never closed."
	],
	[
		&"skybell",
		"Skybell",
		Vector2i(25, ROW),
		3,
		176,
		"A blue bell that grows at the very edge. It rings with the wind from past it."
	],
	[
		&"mistfox_pelt",
		"Mistfox Pelt",
		Vector2i(28, ROW),
		2,
		170,
		"White and very soft. In the mist you can hardly see it, even in your hands."
	],
	[
		&"stormgoat_fleece",
		"Storm Goat Fleece",
		Vector2i(29, ROW),
		2,
		196,
		"Thick grey fleece that sparks when you brush it. It does not get wet."
	],
	[
		&"skystone",
		"Skystone",
		Vector2i(30, ROW),
		1,
		80,
		"Pale blue stone the islands are made of. It is lighter than it should be."
	],
	[
		&"windglass",
		"Windglass",
		Vector2i(31, ROW),
		3,
		460,
		"Clear glass with a wind caught inside. Hold it to your ear and it is still blowing."
	],
	[
		&"zephyrite_ore",
		"Zephyrite Ore",
		Vector2i(19, METAL_ROW),
		2,
		190,
		"Green-white ore the wind left in the rock. It hums, very softly, all the time."
	],
	[
		&"zephyrite_bar",
		"Zephyrite Bar",
		Vector2i(20, METAL_ROW),
		3,
		560,
		"It weighs almost nothing and rings like a bell. The smiths hold it down to work it."
	],
]
const POTIONS: Array[Array] = [
	[&"cloud_tonic", "Cloud Tonic", Vector2i(26, ROW), 3, 1040, 245],
	[&"sunlit_draught", "Sunlit Draught", Vector2i(27, ROW), 3, 1200, 250],
]
## What enemies from level 42 on drop here: potion -> weight (potions_giant is Giantsfall's).
const DROPPED: Dictionary[StringName, int] = {
	&"marrow_tonic": 2, &"heartbeat_draught": 3, &"cloud_tonic": 4, &"sunlit_draught": 2
}
## One herb per region.
const NODES: Array[Array] = [
	[&"windthistle", "Windthistle", "Pick", &"windthistle", 39, 830, Vector2i(16, ROW), 120.0],
	[&"cloudbloom", "Cloudbloom", "Pick", &"cloudbloom", 41, 920, Vector2i(17, ROW), 120.0],
	[&"stormcap", "Stormcap", "Pick", &"stormcap", 43, 1010, Vector2i(18, ROW), 120.0],
	[&"gildpetal", "Gildpetal", "Pick", &"gildpetal", 45, 1100, Vector2i(19, ROW), 120.0],
	[&"skybell", "Skybell", "Pick", &"skybell", 47, 1200, Vector2i(20, ROW), 120.0],
]
const BREWS: Array[Array] = [
	[&"marrow_tonic", 39, 600, 1600, {&"windthistle": 3, &"cloudbloom": 2}, 2],
	[&"cloud_tonic", 41, 700, 1800, {&"cloudbloom": 3, &"windthistle": 2}, 2],
	[&"heartbeat_draught", 43, 760, 1960, {&"stormcap": 3, &"cloudbloom": 2}, 2],
	[&"sunlit_draught", 45, 880, 2200, {&"gildpetal": 3, &"skybell": 2}, 2],
]
const SMELTING: Array[Array] = [
	[&"zephyrite_bar", 43, 160, 1100, {&"zephyrite_ore": 2, &"skyiron_ore": 1}],
]
const BENCH: Array[Array] = [
	[&"tent_kit", 2, 15, 60, {&"mistfox_pelt": 1, &"skystone": 2, &"firewood": 2}],
	[&"camp_kit", 5, 80, 160, {&"tent_kit": 1, &"stormgoat_fleece": 2, &"coal": 3}],
	[&"hide_quiver", 3, 40, 90, {&"mistfox_pelt": 1, &"skystone": 2}],
	[&"delvers_pack", 4, 60, 120, {&"stormgoat_fleece": 2, &"spider_silk": 6}],
]
## What Hal makes the way the smiths of the other towns do.
const COMMON_FORGE: Array[StringName] = [&"iron_bar", &"steel_bar", &"barbed_arrow", &"ember_arrow"]
const BRASS_FORGE: Array[StringName] = [&"obdurite_bar", &"obdurite_pickaxe", &"obdurite_knife"]
const GIANT_FORGE: Array[StringName] = [&"skyiron_bar"]
const STOCK: Array[StringName] = [
	&"marrow_tonic",
	&"cloud_tonic",
	&"plain_arrow",
	&"barbed_arrow",
	&"ember_arrow",
	&"coal",
	&"spider_silk",
	&"delvers_pack",
]
const QUILL: String = "Harbormaster Quill"
const TEAGUE: String = "Hal Teague"
const WYNN: String = "Tanner Wynn"
const LINNET: String = "Herbalist Linnet"
const ORIEL: String = "Kitemaster Oriel"
const BRYONY: String = "Gardener Bryony"
const KESTREL: String = "Rodwarden Kestrel"
const AUREL: String = "Sunkeeper Aurel"
const SABINE: String = "Edgewatcher Sabine"
const QUESTS: Dictionary[StringName, Array] = {
	&"quill_1_reavers":
	[
		"Cut Loose",
		QUILL,
		[],
		[[KILL, &"kite_reaver", 8, "Kite reavers grounded"]],
		[
			"Welcome to Kitewharf. You came up the Updraft; everyone does. Mind the edge.",
			"The kite reavers fly cut kites with knives on the lines. They cut ours for fun.",
			"Eight of them, east of town. Ground them. They come down slower than you'd think."
		],
		["Eight kite reavers on the Kite Isles, east of town."],
		["Eight. I watched the sky all morning and not one knife in it. Lovely."],
		1000,
		3600,
		RARE,
		5,
		[]
	],
	&"quill_2_tailwind":
	[
		"Where the Kites Go Up",
		QUILL,
		[&"quill_1_reavers"],
		[[EXPLORE, &"tailwind", 1, "Reach Tailwind"]],
		[
			"Oriel runs the kites at Tailwind. No kites have gone up in three days.",
			"Follow the Line Road south-east and see why. Take a coat; it's windy. It's always windy."
		],
		["South-east along the Line Road to Tailwind."],
		["Grounded? All of them? ...Well. Oriel will tell you more than I can."],
		880,
		3200,
		NO_GEAR,
		5,
		[&"marrow_tonic"]
	],
	&"teague_1_zephyrite":
	[
		"What the Wind Brings",
		TEAGUE,
		[],
		[[COLLECT, &"zephyrite_ore", 6, "Zephyrite ore"]],
		[
			"Down below you dig for iron. Up here the wind brings it, and leaves it in the rock.",
			"The best of it is zephyrite, on the Stair and above. It hums. Mining 43.",
			"Six chunks. Hold on to them in a gale; they'd like to leave."
		],
		["Six zephyrite ore, from the veins of the Tempest Stair, Zenith and the Open Blue."],
		["Hear it hum? That's a hammer's worth of song. I'll make you something that sings."],
		2400,
		7600,
		EPIC,
		6,
		[&"zephyrite_bar", &"zephyrite_bar"]
	],
	&"wynn_1_pelts":
	[
		"Fox and Goat",
		WYNN,
		[],
		[
			[COLLECT, &"mistfox_pelt", 4, "Mistfox pelts"],
			[COLLECT, &"stormgoat_fleece", 3, "Storm goat fleeces"]
		],
		[
			"Mistfox for the soft work and storm goat for the hard. That's leather, up here.",
			"Four pelts and three fleeces. Skinning 36 for the foxes, 39 for the goats.",
		],
		["Four mistfox pelts from the Cloud Gardens, three fleeces from the Tempest Stair."],
		["Feel that fleece crackle. Nothing will get through a coat of this. Not even weather."],
		1800,
		6000,
		RARE,
		5,
		[]
	],
	&"linnet_1_windthistle":
	[
		"Before It Lets Go",
		LINNET,
		[],
		[[COLLECT, &"windthistle", 5, "Windthistle"]],
		[
			"Windthistle seeds never land. They just go round the Skyfold, forever.",
			"Pick it before it lets go of them. Five, Herbalism 39. Hold your breath."
		],
		["Five windthistle from the Kite Isles. Herbalism 39."],
		["Every seed still on. You've a light hand. Here, a tonic of it."],
		1100,
		4000,
		NO_GEAR,
		5,
		[&"marrow_tonic", &"marrow_tonic"]
	],
	&"linnet_2_cloudbloom":
	[
		"Grown on Cloud",
		LINNET,
		[&"linnet_1_windthistle"],
		[[COLLECT, &"cloudbloom", 5, "Cloudbloom"]],
		[
			"Cloudbloom grows in the Gardens, north over the long bridge. It grows on cloud.",
			"It doesn't need soil, only damp. Five, Herbalism 41. Don't step where it grows."
		],
		["Five cloudbloom from the Cloud Gardens. Herbalism 41."],
		["Still damp. Perfect. A cloud tonic for you; it goes down like rain."],
		1400,
		4800,
		RARE,
		5,
		[&"cloud_tonic"]
	],
	&"linnet_3_stormcap":
	[
		"Static",
		LINNET,
		[&"linnet_2_cloudbloom"],
		[[COLLECT, &"stormcap", 5, "Stormcap"]],
		[
			"Stormcap grows on the Stair, in the storm. It crackles. That's the strength in it.",
			"Five, Herbalism 43. Wear gloves. Or don't, and learn something."
		],
		["Five stormcap from the Tempest Stair. Herbalism 43."],
		["Ow. Yes. That's the good kind. Here, a draught that keeps the heart going."],
		1700,
		5800,
		RARE,
		5,
		[&"heartbeat_draught"]
	],
	&"linnet_4_gildpetal":
	[
		"It Never Closed",
		LINNET,
		[&"linnet_3_stormcap"],
		[[COLLECT, &"gildpetal", 5, "Gildpetal"], [COLLECT, &"skybell", 3, "Skybell"]],
		[
			"Up at Zenith there's gildpetal. The sun never sets there, so it has never closed.",
			"And at the very edge, skybell. Five petals and three bells. Herbalism 45 and 47.",
			"Then I can brew what the Sunkeepers drink. You'll want some, where you're going."
		],
		["Five gildpetal from Zenith and three skybell from the Open Blue."],
		["Sunlight in a bottle. Drink it in the dark, if there's any dark left for you."],
		2600,
		8800,
		EPIC,
		6,
		[&"sunlit_draught", &"sunlit_draught"]
	],
	&"oriel_1_gustwings":
	[
		"Grounded",
		ORIEL,
		[],
		[[KILL, &"gustwing", 8, "Gustwings"], [KILL, &"thistle_beetle", 4, "Thistle beetles"]],
		[
			"The gustwings ride the same updrafts as the kites. They tear them. Then the lines.",
			"And the beetles eat the line, spool and all. Eight wings and four beetles."
		],
		["Gustwings and thistle beetles around Tailwind."],
		["The first kite went up this morning. It came down again, but in one piece."],
		1300,
		4400,
		RARE,
		5,
		[]
	],
	&"oriel_2_wrights":
	[
		"Who Mends the Knives",
		ORIEL,
		[&"oriel_1_gustwings"],
		[[KILL, &"windwright", 5, "Windwrights"]],
		[
			"The windwrights mend the reavers' kites as fast as you can cut them down.",
			"The reavers too. Five of them. Break the cast, or you'll be fighting the same reaver twice."
		],
		["Windwrights on the Kite Isles. They mend others: stop the cast."],
		["No more mended knives. I'll teach the next lot to fly honest kites."],
		1600,
		5200,
		RARE,
		5,
		[&"cloud_tonic"]
	],
	&"bryony_1_foxes":
	[
		"In the Mist",
		BRYONY,
		[],
		[[KILL, &"mistfox", 6, "Mistfoxes"], [KILL, &"cloudling", 8, "Cloudlings"]],
		[
			"The mistfoxes come in with the mist, and the cloudlings come in with them.",
			"They're spoiling the orchards. Six foxes, eight cloudlings, and the trees can breathe."
		],
		["Mistfoxes and cloudlings in the Cloud Gardens, around Cloudrest."],
		["The mist's gone out to the edge again. The pears will be all right this year."],
		1700,
		5600,
		RARE,
		5,
		[]
	],
	&"bryony_2_wardens":
	[
		"The Old Keepers",
		BRYONY,
		[&"bryony_1_foxes"],
		[[KILL, &"bloomwarden", 6, "Bloomwardens"]],
		[
			"The bloomwardens kept these gardens before us. They've gone wild with them.",
			"They mend each other with pollen. Six of them, and stop the mending."
		],
		["Bloomwardens deep in the Cloud Gardens. They mend each other: break the cast."],
		["They kept it well, once. We'll keep it now. I'll leave them a corner."],
		2000,
		6600,
		EPIC,
		5,
		[]
	],
	&"kestrel_1_goats":
	[
		"Weather Warning",
		KESTREL,
		[],
		[[KILL, &"storm_goat", 6, "Storm goats"], [KILL, &"stormcrow", 6, "Stormcrows"]],
		[
			"The goats butt you off the steps and the crows come down after the lightning.",
			"Six of each, and we can climb to the Rod without a rope round our middles."
		],
		["Storm goats and stormcrows on the Tempest Stair, around Rodholm."],
		["You can climb to the Rod now. Keep low on the top step all the same."],
		2000,
		6600,
		RARE,
		5,
		[]
	],
	&"kestrel_2_keepers":
	[
		"Share the Lightning",
		KESTREL,
		[&"kestrel_1_goats"],
		[[KILL, &"rodkeeper", 5, "Rodkeepers"], [EXPLORE, &"the_rod", 1, "Reach the Rod"]],
		[
			"The Rod on the top step catches the storm's lightning. It lit the whole Skyfold once.",
			"The rodkeepers keep it all now. Five of them, then go and touch the Rod.",
			"Not with your hand."
		],
		["Rodkeepers on the upper steps, around the Rod."],
		["The lamps in Rodholm came on last night. First time in years. Thank you."],
		2400,
		7800,
		EPIC,
		5,
		[&"heartbeat_draught"]
	],
	&"aurel_1_mites":
	[
		"Too Long in the Sun",
		AUREL,
		[],
		[[KILL, &"sunmite", 8, "Sunmites"], [KILL, &"gildhawk", 6, "Gildhawks"]],
		[
			"Things that look at the sun too long go gold. Then they go mad.",
			"The mites crawl into everything and the hawks dive out of the glare. Eight and six."
		],
		["Sunmites and gildhawks on Zenith, around Sunstep."],
		["We opened a shutter this morning. Just the one. Nothing came in. Good."],
		2600,
		8400,
		EPIC,
		6,
		[]
	],
	&"aurel_2_wardens":
	[
		"The Gate in the Sun",
		AUREL,
		[&"aurel_1_mites"],
		[
			[KILL, &"sunwarden", 2, "Sunwardens"],
			[EXPLORE, &"zenith_gate", 1, "Reach the Zenith Gate"]
		],
		[
			"The sunwardens have stood at the Zenith Gate for a hundred years, in full sun.",
			"They don't let anyone through. They don't let anyone near. Two of them, then look.",
			"Tell me what's through it. I've never seen. I've never been let."
		],
		["Sunwardens around the Zenith Gate, in the east of Zenith."],
		[
			"More sky? And dark, if you lean in? ...Dark. I'd forgotten there was a word for it.",
			"Stargazers went in, years back, to see some. Nobody thought they'd found any."
		],
		3000,
		9600,
		EPIC,
		6,
		[&"sunlit_draught"]
	],
	&"sabine_1_rays":
	[
		"From the Blue",
		SABINE,
		[],
		[[KILL, &"zephyr", 8, "Zephyrs"], [KILL, &"driftray", 6, "Driftrays"]],
		[
			"Things come in from the Open Blue. Rays that swim in air, winds that want something.",
			"Eight zephyrs and six rays, before they get to Driftmoor's washing."
		],
		["Zephyrs and driftrays on the Open Blue, around Driftmoor."],
		["Quiet out there. Just the blue. I'll take it."],
		3000,
		9600,
		EPIC,
		6,
		[]
	],
	&"sabine_2_callers":
	[
		"Past the Last Post",
		SABINE,
		[&"sabine_1_rays"],
		[
			[KILL, &"windcaller", 6, "Windcallers"],
			[EXPLORE, &"last_post", 1, "Reach the Last Post"]
		],
		[
			"The windcallers stand at the edge and call the wind in from past it.",
			"It comes, and it's stronger every year. One day it'll fold up the rest of the world.",
			"Six of them. Then go to the Last Post and look out. Tell me there's nothing there."
		],
		["Windcallers at the far edge of the Open Blue, by the Last Post."],
		[
			"It's come right up to the post? With a hole in it, and it's calm inside? ...Well.",
			"I've watched for that thing for thirty years and I never thought it'd have a door."
		],
		3400,
		11000,
		EPIC,
		6,
		[&"sunlit_draught", &"sunlit_draught"]
	],
}


func build_items(items: Dictionary[StringName, ItemData]) -> void:
	make_items(MATERIALS + POTIONS, items)
	var table: LootTable = LootTable.new()
	for id: StringName in DROPPED:
		table.entries.append(_builder.call(&"_entry", id, DROPPED[id]))
	save(table, "res://data/loot_tables/potions_sky.tres")


func build_enemies() -> void:
	make_patterns(PATTERNS)
	make_enemies(ENEMIES)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	var shop: ShopData = ShopData.new()
	shop.id = &"sky_merchant"
	shop.display_name = "Lofting's"
	shop.greeting = "Everything's tied down, so ask before you pick it up. Wind's coming."
	for id: StringName in STOCK + SkyItems.SHOP:
		shop.stock.append(items[id])
	save(shop, "res://data/shops/sky_merchant.tres")


## Gathering nodes, Hal's forge, Linnet's cauldron and Wynn's workbench. Needs the forges
## of Haven, Tinwhistle and Knucklebay.
func build_crafting(items: Dictionary[StringName, ItemData]) -> void:
	make_nodes(NODES, items)
	var pot: RecipeBook = _book(&"sky_cauldron", "Herbalist Linnet's Cauldron", &"alchemy")
	pot.greeting = "Lid on. Always the lid on, up here, or the wind has your brew."
	for def: Array in BREWS:
		pot.recipes.append(make_recipe(items, "sky_brew_", &"alchemy", def))
	save(pot, "res://data/crafting/sky_cauldron.tres")

	var forge: RecipeBook = _book(&"sky_forge", "Hal's Forge", &"smithing")
	forge.greeting = "Zephyrite sings when it's hot. Hit it on the beat."
	forge.recipes.append_array(borrow_recipes("haven_forge", COMMON_FORGE))
	forge.recipes.append_array(borrow_recipes("brass_forge", BRASS_FORGE))
	forge.recipes.append_array(borrow_recipes("giant_forge", GIANT_FORGE))
	for def: Array in SMELTING + SkyItems.RECIPES:
		forge.recipes.append(make_recipe(items, "sky_", &"smithing", def))
	save(forge, "res://data/crafting/sky_forge.tres")

	var bench: RecipeBook = _book(&"sky_workbench", "Wynn's Workbench", &"leatherworking")
	bench.greeting = "Pelt on the left, fleece on the right. Don't touch the fleece. It sparks."
	for def: Array in BENCH + SkyItems.BENCH:
		bench.recipes.append(make_recipe(items, "sky_", &"leatherworking", def))
	save(bench, "res://data/crafting/sky_workbench.tres")


func build_quests(items: Dictionary[StringName, ItemData]) -> void:
	make_quests(QUESTS, items)


func _book(id: StringName, title: String, skill: StringName) -> RecipeBook:
	var book: RecipeBook = RecipeBook.new()
	book.id = id
	book.display_name = title
	book.skill = skill
	return book
