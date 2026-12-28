extends "res://tools/content/land_content.gd"
## Giantsfall (levels 28-40) for tools/build_content.gd: fourteen enemies with their shots
## and loot, the herbs that grow on a fallen giant and what is brewed from them, moor-hound
## hide and ram fleece, giant's bone and marrow, skyiron (the metal the giant brought down
## with it), Knucklebay's shop, forge, cauldron and workbench, and the quests. The land
## itself is in giant_layout.gd, roles and spells in enemy_roles.gd (which also sets the
## final HP and XP); the tables' formats are in land_content.gd. The gear (tier 5, like the
## Brass Reach's) is in giant_items.gd.
##
## Balance: Ribgate starts beside the Smokeflats (28-31, tier 4 drops); Marrowmoor crosses
## into tier 5 at 33 and Heartpit, to 40, expects the best of it.
##   Bonepicker 28       carves the giant for its bone, and you for practice
##   Ribwing 29          a pale bat that roosts under the ribs
##   Marrowtick 30       a tick the size of a dog, fat on marrow
##   Bonesetter 31       mends the giant's bones, and the pickers'; the cast to break
##   Gristlehound 31     a moor hound that chews the long bones
##   Dreamwisp 32        a dream of the giant's, got loose
##   Sleepwalker 33      a pilgrim asleep on the moor, walking in the giant's dream
##   Brow Ram 34         a ram of the brow, all horn and fleece
##   Skullcrow 35        a crow that nests in the giant's skull
##   Thoughtkeeper 36    keeps the giant's last thought from being thought; heals
##   Skullwarden 37      the elite: a guard made of the giant's own skull
##   Clotling 37         a clot of the giant's blood, crawling
##   Bloodmote 38        a drop of it, floating, hot
##   Pulsecaller 39      beats the drum the heart answers to

const GiantItems = preload("res://tools/content/giant_items.gd")
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const COLLECT: QuestObjective.Kind = QuestObjective.Kind.COLLECT
const EXPLORE: QuestObjective.Kind = QuestObjective.Kind.EXPLORE
const CRAFT: QuestObjective.Kind = QuestObjective.Kind.CRAFT
const RARE: int = ItemData.Rarity.RARE
const EPIC: int = ItemData.Rarity.EPIC
const NO_GEAR: int = -1

const PATTERNS: Dictionary[String, Dictionary] = {
	"setter_splints":
	{
		"count": 12,
		"spread_degrees": 360.0,
		"speed": 80.0,
		"damage": 22,
		"waves": 4,
		"wave_delay": 0.38,
		"rotation_per_wave_degrees": 15.0
	},
	"setter_chip": {"count": 3, "spread_degrees": 24.0, "speed": 132.0, "damage": 21},
	"wisp_drift":
	{
		"count": 3,
		"spread_degrees": 26.0,
		"speed": 140.0,
		"damage": 23,
		"waves": 3,
		"wave_delay": 0.18,
		"windup": 0.4
	},
	"sleeper_murmur":
	{
		"count": 14,
		"spread_degrees": 360.0,
		"speed": 80.0,
		"damage": 24,
		"waves": 4,
		"wave_delay": 0.4,
		"rotation_per_wave_degrees": 12.0
	},
	"sleeper_sigh":
	{
		"count": 3,
		"spread_degrees": 22.0,
		"speed": 138.0,
		"damage": 23,
		"waves": 2,
		"wave_delay": 0.22
	},
	"crow_caw":
	{
		"count": 5,
		"spread_degrees": 48.0,
		"speed": 140.0,
		"damage": 26,
		"waves": 2,
		"wave_delay": 0.24,
		"windup": 0.45
	},
	"keeper_notion":
	{
		"count": 16,
		"spread_degrees": 360.0,
		"speed": 84.0,
		"damage": 27,
		"waves": 4,
		"wave_delay": 0.42,
		"rotation_per_wave_degrees": 11.0
	},
	"keeper_whisper":
	{
		"count": 3,
		"spread_degrees": 22.0,
		"speed": 142.0,
		"damage": 26,
		"waves": 2,
		"wave_delay": 0.22
	},
	"mote_spurt":
	{
		"count": 1,
		"spread_degrees": 0.0,
		"speed": 168.0,
		"damage": 28,
		"waves": 6,
		"wave_delay": 0.1,
		"windup": 0.55
	},
	"pulse_beat":
	{
		"count": 20,
		"spread_degrees": 360.0,
		"speed": 84.0,
		"damage": 29,
		"waves": 4,
		"wave_delay": 0.44,
		"rotation_per_wave_degrees": 9.0
	},
	"pulse_throb":
	{
		"count": 3,
		"spread_degrees": 24.0,
		"speed": 142.0,
		"damage": 28,
		"waves": 2,
		"wave_delay": 0.22
	},
}
const ENEMIES: Dictionary[StringName, Array] = {
	&"bonepicker":
	[
		"Bonepicker",
		28,
		76,
		{&"attack": 45, &"defense": 19, &"move_speed": 52.0},
		{
			"steady": true,
			"aggro_range": 115.0,
			"leash_range": 245.0,
			"attack_range": 88.0,
			"attack_cooldown": 1.5
		},
		[24, 46, 0.5],
		[12, 3, {&"giant_bone": 1, &"nadir_ore": 1}]
	],
	&"ribwing":
	[
		"Ribwing",
		29,
		74,
		{&"attack": 46, &"defense": 15, &"move_speed": 84.0},
		{"aggro_range": 140.0, "leash_range": 270.0, "attack_range": 96.0, "attack_cooldown": 1.4},
		[24, 46, 0.45],
		[12, 3, {&"giant_bone": 1, &"bonebell": 1}]
	],
	&"marrowtick":
	[
		"Marrowtick",
		30,
		82,
		{&"attack": 48, &"defense": 22, &"move_speed": 60.0},
		{
			"steady": true,
			"aggro_range": 115.0,
			"leash_range": 245.0,
			"attack_range": 88.0,
			"attack_cooldown": 1.5
		},
		[26, 50, 0.5],
		[12, 3, {&"giant_marrow": 1, &"galvan_ore": 1}]
	],
	&"bonesetter":
	[
		"Bonesetter",
		31,
		90,
		{&"attack": 22, &"defense": 14, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 265.0,
			"attack_range": 148.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 102.0
		},
		[32, 58, 0.6],
		[11, 3, {&"bonebell": 2, &"giant_bone": 2}]
	],
	&"gristlehound":
	[
		"Gristlehound",
		31,
		86,
		{&"attack": 51, &"defense": 19, &"move_speed": 82.0},
		{
			"steady": true,
			"aggro_range": 130.0,
			"leash_range": 270.0,
			"attack_range": 100.0,
			"attack_cooldown": 1.5
		},
		[28, 52, 0.45],
		[12, 3, {&"marrowcap": 1}]
	],
	&"dreamwisp":
	[
		"Dreamwisp",
		32,
		86,
		{&"attack": 23, &"defense": 11, &"move_speed": 56.0},
		{
			"aggro_range": 165.0,
			"leash_range": 275.0,
			"attack_range": 148.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 100.0
		},
		[30, 54, 0.45],
		[12, 3, {&"marrowcap": 1, &"spirit_shard": 1}]
	],
	&"sleepwalker":
	[
		"Sleepwalker",
		33,
		98,
		{&"attack": 24, &"defense": 16, &"move_speed": 40.0},
		{
			"aggro_range": 160.0,
			"leash_range": 265.0,
			"attack_range": 150.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 104.0
		},
		[36, 64, 0.6],
		[10, 3, {&"marrowcap": 2, &"giant_marrow": 1, &"obdurite_ore": 1}]
	],
	&"brow_ram":
	[
		"Brow Ram",
		34,
		96,
		{&"attack": 58, &"defense": 24, &"move_speed": 70.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 260.0,
			"attack_range": 100.0,
			"attack_cooldown": 1.6
		},
		[32, 58, 0.45],
		[12, 3, {&"browmoss": 1}]
	],
	&"skullcrow":
	[
		"Skullcrow",
		35,
		92,
		{&"attack": 25, &"defense": 13, &"move_speed": 60.0},
		{
			"aggro_range": 170.0,
			"leash_range": 280.0,
			"attack_range": 150.0,
			"attack_cooldown": 1.7,
			"preferred_distance": 104.0
		},
		[34, 60, 0.5],
		[12, 3, {&"giant_bone": 1, &"browmoss": 1}]
	],
	&"thoughtkeeper":
	[
		"Thoughtkeeper",
		36,
		106,
		{&"attack": 26, &"defense": 17, &"move_speed": 40.0},
		{
			"aggro_range": 165.0,
			"leash_range": 270.0,
			"attack_range": 154.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 106.0
		},
		[40, 70, 0.6],
		[10, 3, {&"browmoss": 2, &"spirit_shard": 2, &"skyiron_ore": 1}]
	],
	&"skullwarden":
	[
		"Skullwarden",
		37,
		220,
		{&"attack": 80, &"defense": 40, &"move_speed": 44.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 245.0,
			"attack_range": 86.0,
			"attack_cooldown": 1.6
		},
		[100, 175, 0.85],
		[5, 6, {&"giant_bone": 3, &"skyiron_ore": 2, &"giant_marrow": 1}],
		true
	],
	&"clotling":
	[
		"Clotling",
		37,
		98,
		{&"attack": 62, &"defense": 22, &"move_speed": 78.0},
		{
			"steady": true,
			"aggro_range": 110.0,
			"leash_range": 265.0,
			"attack_range": 100.0,
			"attack_cooldown": 1.5
		},
		[36, 64, 0.45],
		[12, 3, {&"heartroot": 1}]
	],
	&"bloodmote":
	[
		"Bloodmote",
		38,
		100,
		{&"attack": 28, &"defense": 14, &"move_speed": 48.0},
		{
			"aggro_range": 165.0,
			"leash_range": 275.0,
			"attack_range": 140.0,
			"attack_cooldown": 1.8,
			"preferred_distance": 92.0
		},
		[38, 66, 0.5],
		[12, 3, {&"heartroot": 1, &"skyiron_ore": 1}]
	],
	&"pulsecaller":
	[
		"Pulsecaller",
		39,
		114,
		{&"attack": 29, &"defense": 19, &"move_speed": 40.0},
		{
			"aggro_range": 165.0,
			"leash_range": 270.0,
			"attack_range": 154.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 106.0
		},
		[44, 76, 0.6],
		[10, 3, {&"heartroot": 2, &"giant_marrow": 1, &"skyiron_ore": 1}]
	],
}
const ROW: int = 185
const METAL_ROW: int = 187
const MATERIALS: Array[Array] = [
	[
		&"bonebell",
		"Bonebell",
		Vector2i(4, ROW),
		1,
		76,
		"A white bell of a flower that rings when you pick it. It grows on the ribs' turf."
	],
	[
		&"marrowcap",
		"Marrowcap",
		Vector2i(5, ROW),
		2,
		92,
		"A pink mushroom of the moor. It glows a little, from the marrow it grew on."
	],
	[
		&"browmoss",
		"Browmoss",
		Vector2i(6, ROW),
		2,
		108,
		"Grey moss off the brow. It smells of a thought you almost had."
	],
	[
		&"heartroot",
		"Heartroot",
		Vector2i(7, ROW),
		2,
		124,
		"A red root of the pit. Hold it long enough and you feel it beat."
	],
	[
		&"gristle_hide",
		"Gristlehound Hide",
		Vector2i(10, ROW),
		2,
		128,
		"Tough as gristle, which is what the hounds eat. It takes a long time to chew through."
	],
	[
		&"ram_fleece",
		"Ram Fleece",
		Vector2i(11, ROW),
		2,
		150,
		"White as the brow it grew on, and so thick the wind gives up halfway through."
	],
	[
		&"giant_bone",
		"Giant's Bone",
		Vector2i(12, ROW),
		1,
		64,
		"A chip off the giant. Harder than stone, lighter than wood, and still a little warm."
	],
	[
		&"giant_marrow",
		"Giant's Marrow",
		Vector2i(13, ROW),
		3,
		360,
		"Pink, thick and glowing. It is said a drop of it keeps you awake for a week."
	],
	[
		&"skyiron_ore",
		"Skyiron Ore",
		Vector2i(3, METAL_ROW),
		2,
		150,
		"It fell with the giant. It is still cold from the sky, and it rings when struck."
	],
	[
		&"skyiron_bar",
		"Skyiron Bar",
		Vector2i(4, METAL_ROW),
		3,
		440,
		"Pale and blue and very light. Smiths say it wants to go back up."
	],
]
const POTIONS: Array[Array] = [
	[&"marrow_tonic", "Marrow Tonic", Vector2i(8, ROW), 3, 760, 940],
	[&"heartbeat_draught", "Heartbeat Draught", Vector2i(9, ROW), 3, 880, 1100],
]
## What enemies from level 33 on drop here: potion -> weight (potions_brass is the Reach's).
const DROPPED: Dictionary[StringName, int] = {
	&"steam_tonic": 3, &"marrow_tonic": 4, &"boiler_draught": 2, &"heartbeat_draught": 1
}
## One herb per region.
const NODES: Array[Array] = [
	[&"bonebell", "Bonebell", "Pick", &"bonebell", 28, 480, Vector2i(0, ROW), 120.0],
	[&"marrowcap", "Marrowcap", "Pick", &"marrowcap", 31, 560, Vector2i(1, ROW), 120.0],
	[&"browmoss", "Browmoss", "Scrape", &"browmoss", 34, 650, Vector2i(2, ROW), 120.0],
	[&"heartroot", "Heartroot", "Pull up", &"heartroot", 37, 740, Vector2i(3, ROW), 120.0],
]
const BREWS: Array[Array] = [
	[&"steam_tonic", 31, 440, 1200, {&"bonebell": 3, &"marrowcap": 2}, 2],
	[&"marrow_tonic", 33, 520, 1380, {&"marrowcap": 3, &"giant_marrow": 1}, 2],
	[&"boiler_draught", 34, 540, 1420, {&"browmoss": 3, &"bonebell": 2}, 2],
	[&"heartbeat_draught", 37, 640, 1640, {&"heartroot": 3, &"browmoss": 2}, 2],
]
const SMELTING: Array[Array] = [
	[&"skyiron_bar", 37, 140, 940, {&"skyiron_ore": 2, &"obdurite_ore": 1}],
]
const BENCH: Array[Array] = [
	[&"tent_kit", 2, 15, 60, {&"gristle_hide": 1, &"giant_bone": 2, &"firewood": 2}],
	[&"camp_kit", 5, 80, 160, {&"tent_kit": 1, &"ram_fleece": 2, &"coal": 3}],
	[&"hide_quiver", 3, 40, 90, {&"gristle_hide": 1, &"giant_bone": 2}],
	[&"delvers_pack", 4, 60, 120, {&"ram_fleece": 2, &"spider_silk": 6}],
]
## What Gerda makes the way the smiths of the other towns do.
const COMMON_FORGE: Array[StringName] = [&"iron_bar", &"steel_bar", &"barbed_arrow", &"ember_arrow"]
const BRASS_FORGE: Array[StringName] = [
	&"galvan_bar", &"obdurite_bar", &"obdurite_pickaxe", &"obdurite_knife", &"obdurite_rod"
]
const STOCK: Array[StringName] = [
	&"steam_tonic",
	&"marrow_tonic",
	&"plain_arrow",
	&"barbed_arrow",
	&"ember_arrow",
	&"coal",
	&"spider_silk",
	&"delvers_pack",
]
const BRANNOC: String = "Harbormaster Brannoc"
const GERDA: String = "Gerda Thew"
const ROOK: String = "Tanner Rook"
const NELL: String = "Herbwife Nell"
const TOBIN: String = "Ribwarden Tobin"
const ILSE: String = "Dreamwatcher Ilse"
const YARROW: String = "Elder Yarrow"
const MOLL: String = "Pulsewatcher Moll"
const QUESTS: Dictionary[StringName, Array] = {
	&"brannoc_1_pickers":
	[
		"Mind Your Manners",
		BRANNOC,
		[],
		[[KILL, &"bonepicker", 8, "Bonepickers sent off"]],
		[
			"Welcome to Knucklebay. Wipe your feet; you're on somebody's hand.",
			"The bonepickers have started carving the knuckles by the quay. Our knuckles.",
			"Eight of them, north of town under the ribs. Ask them to stop. Firmly."
		],
		["Eight bonepickers in Ribgate, north of town. They swing slow and hit hard."],
		["Eight. The carving's stopped. Hear that? That's the giant not minding. Lovely."],
		880,
		3200,
		RARE,
		4,
		[]
	],
	&"brannoc_2_hollow":
	[
		"Under the Lowest Rib",
		BRANNOC,
		[&"brannoc_1_pickers"],
		[[EXPLORE, &"rib_hollow", 1, "Reach Rib Hollow"]],
		[
			"Tobin keeps Rib Hollow, in the lee of the lowest rib. He hasn't sent word in a week.",
			"The ribwings have been bad this year. Follow the Knuckle Road north and look in.",
		],
		["North along the Knuckle Road to Rib Hollow."],
		["He's well? Just busy? ...Well. Busy is better than the other thing, on a giant."],
		760,
		2800,
		NO_GEAR,
		4,
		[&"steam_tonic"]
	],
	&"gerda_1_skyiron":
	[
		"Fell From the Sky",
		GERDA,
		[],
		[[COLLECT, &"skyiron_ore", 6, "Skyiron ore"]],
		[
			"When it fell, it brought the sky's own iron down in its bones. Skyiron.",
			"You'll find it where the bone shows through: the Skullcap, and the pit beyond.",
			"Six chunks. Mining 37. Don't drop it; it'll try to go back up."
		],
		["Six skyiron ore, from the veins of the Skullcap and Heartpit."],
		["Feel how light that is. I've been waiting forty years to hit this with a hammer."],
		2000,
		6400,
		EPIC,
		5,
		[&"skyiron_bar", &"skyiron_bar"]
	],
	&"rook_1_hides":
	[
		"Gristle and Fleece",
		ROOK,
		[],
		[
			[COLLECT, &"gristle_hide", 4, "Gristlehound hides"],
			[COLLECT, &"ram_fleece", 3, "Ram fleeces"]
		],
		[
			"The gristlehounds of the moor and the rams of the brow: that's leather, up here.",
			"Four hides and three fleeces. Skinning 31 for the hounds, 34 for the rams.",
		],
		["Four gristlehound hides from Marrowmoor, three ram fleeces from the Skullcap."],
		["Now that's a coat. The wind on the brow can keep trying."],
		1500,
		4800,
		RARE,
		5,
		[]
	],
	&"nell_1_bonebell":
	[
		"Ring Twice",
		NELL,
		[],
		[[COLLECT, &"bonebell", 5, "Bonebell"]],
		[
			"Bonebell grows on the turf between the ribs. It rings when you pick it.",
			"Rings twice if it likes you. Bring me five, Herbalism 28. Count the rings."
		],
		["Five bonebell from Ribgate. Herbalism 28."],
		["Twice each? Then they liked you. That's good. They don't like the pickers."],
		900,
		3000,
		NO_GEAR,
		4,
		[&"steam_tonic", &"steam_tonic"]
	],
	&"nell_2_marrowcap":
	[
		"Something to Sleep On",
		NELL,
		[&"nell_1_bonebell"],
		[[COLLECT, &"marrowcap", 5, "Marrowcap"]],
		[
			"Marrowcap grows on the moor, where the marrow seeps up. It glows.",
			"A little in a tonic and you sleep without dreaming. On a giant, that's a mercy.",
			"Five, Herbalism 31. Don't sleep out there while you pick it."
		],
		["Five marrowcap from Marrowmoor, south of town. Herbalism 31."],
		["Not a single dream last night. First time in years. Here, have a tonic."],
		1200,
		3800,
		RARE,
		5,
		[&"marrow_tonic"]
	],
	&"nell_3_browmoss":
	[
		"Almost a Thought",
		NELL,
		[&"nell_2_marrowcap"],
		[[COLLECT, &"browmoss", 5, "Browmoss"]],
		[
			"Up on the brow there's a grey moss that smells of a thought you almost had.",
			"The thoughtkeepers scrape it off. I'd like some before they've scraped it all.",
			"Five. Herbalism 34. And if you have the thought, don't tell anyone."
		],
		["Five browmoss from the Skullcap. Herbalism 34."],
		["...Oh. I nearly had it. Never mind. Put it in a draught; it keeps the wits sharp."],
		1500,
		4800,
		RARE,
		5,
		[&"boiler_draught"]
	],
	&"nell_4_heartroot":
	[
		"It Beats",
		NELL,
		[&"nell_3_browmoss"],
		[[COLLECT, &"heartroot", 5, "Heartroot"]],
		[
			"Heartroot. It grows in the red ground over the heart, and it beats.",
			"A draught of it and your own heart keeps time with the giant's. That's strong.",
			"Five, Herbalism 37. Pull it up gently; it doesn't like to stop."
		],
		["Five heartroot from Heartpit, far to the southeast. Herbalism 37."],
		["There. Feel it? Once a day, the giant's. Now once a breath, yours. Drink carefully."],
		1900,
		6000,
		EPIC,
		5,
		[&"heartbeat_draught"]
	],
	&"tobin_1_ribwings":
	[
		"Under the Ribs",
		TOBIN,
		[],
		[[KILL, &"ribwing", 8, "Ribwings"], [KILL, &"marrowtick", 4, "Marrowticks"]],
		[
			"The ribwings roost under the ribs and the ticks come up through the turf.",
			"Between them they've had half our goats. Eight wings and four ticks, if you can."
		],
		["Ribwings and marrowticks all over Ribgate, around Rib Hollow."],
		["The goats came out of the byre this morning on their own. That's a good sign."],
		1100,
		3600,
		RARE,
		4,
		[]
	],
	&"tobin_2_setters":
	[
		"Set in Their Ways",
		TOBIN,
		[&"tobin_1_ribwings"],
		[[KILL, &"bonesetter", 5, "Bonesetters"]],
		[
			"The bonesetters mend whatever the pickers break. The giant, the pickers, the lot.",
			"They want it whole again. A whole giant would stand up, I'd think. On us.",
			"Five of them. Break their casts, or they'll mend the pickers as fast as you can drop them."
		],
		["Bonesetters in the north of Ribgate. They mend others: stop the cast."],
		["Nothing mended today. I've never been so glad of something being broken."],
		1300,
		4200,
		RARE,
		5,
		[&"marrow_tonic"]
	],
	&"ilse_1_wisps":
	[
		"Loose Dreams",
		ILSE,
		[],
		[[KILL, &"dreamwisp", 8, "Dreamwisps"], [KILL, &"gristlehound", 4, "Gristlehounds"]],
		[
			"The giant dreams, and some of its dreams get loose. They drift about the moor.",
			"They're not cruel. They just don't know where they end. Neither do the hounds.",
			"Eight wisps and four hounds. Then the sleepers can sleep in peace."
		],
		["Dreamwisps and gristlehounds on Marrowmoor, around Mirestead."],
		["Quiet. The sleepers are only snoring now. That's the way I like them."],
		1400,
		4400,
		RARE,
		5,
		[]
	],
	&"ilse_2_walkers":
	[
		"Let Them Sleep",
		ILSE,
		[&"ilse_1_wisps"],
		[[KILL, &"sleepwalker", 6, "Sleepwalkers laid down"]],
		[
			"Some of them get up. They're still asleep, but they walk, and they fight.",
			"Lay them down. Gently, if you can. They won't remember. Six of them."
		],
		["Sleepwalkers on the far moor. They mend each other; break the cast."],
		["They're sleeping properly again. I'll sit with them till they wake. Thank you."],
		1700,
		5400,
		EPIC,
		5,
		[]
	],
	&"yarrow_1_rams":
	[
		"The Brow",
		YARROW,
		[],
		[[KILL, &"brow_ram", 6, "Brow rams"], [KILL, &"skullcrow", 6, "Skullcrows"]],
		[
			"Up here the rams butt anything that moves and the crows pick at what's left.",
			"Six of each, so we can walk to the Eye without being butted or picked."
		],
		["Brow rams and skullcrows on the Skullcap, around Browhold."],
		["You can walk to the Eye now. Don't look in it too long."],
		1700,
		5400,
		RARE,
		5,
		[]
	],
	&"yarrow_2_keepers":
	[
		"The Last Thought",
		YARROW,
		[&"yarrow_1_rams"],
		[[KILL, &"thoughtkeeper", 5, "Thoughtkeepers"], [KILL, &"skullwarden", 1, "A skullwarden"]],
		[
			"The thoughtkeepers guard the giant's last thought, so nobody thinks it through.",
			"But they've started guarding it from us. From Browhold. With wardens of bone.",
			"Five keepers and a warden. Then go and look in the Eye, and don't think too hard."
		],
		["Thoughtkeepers and skullwardens on the east of the Skullcap, by the Eye."],
		["Quiet up here. I can nearly hear it, you know. The thought. Nearly."],
		2200,
		7000,
		EPIC,
		5,
		[]
	],
	&"moll_1_clots":
	[
		"Bad Blood",
		MOLL,
		[],
		[[KILL, &"clotling", 8, "Clotlings"], [KILL, &"bloodmote", 6, "Bloodmotes"]],
		[
			"It beats once a day now. Every beat, some of its blood comes up through the ground.",
			"It clots, and the clots crawl, and the drops float about hot. Eight and six."
		],
		["Clotlings and bloodmotes in Heartpit, around Pulsewatch."],
		["Better. The ground's still red. It's always red. But it's not crawling."],
		2200,
		7000,
		RARE,
		5,
		[]
	],
	&"moll_2_callers":
	[
		"Don't Call It",
		MOLL,
		[&"moll_1_clots"],
		[
			[KILL, &"pulsecaller", 6, "Pulsecallers"],
			[EXPLORE, &"the_heart", 1, "Look at the Heart"]
		],
		[
			"The pulsecallers beat a drum by the Heart, and the Heart answers. Faster every year.",
			"Once a year, then once a month, now once a day. Stop the drummers. Six of them.",
			"Then go and look at it. Just look. Tell me it isn't getting bigger."
		],
		["Pulsecallers around the Heart, in the far southeast of Heartpit."],
		[
			"It is getting bigger. ...Well. Better we know. I'll keep counting.",
			"Somebody will have to go in, one day. Not today."
		],
		2600,
		8400,
		EPIC,
		5,
		[&"heartbeat_draught"]
	],
}


func build_items(items: Dictionary[StringName, ItemData]) -> void:
	make_items(MATERIALS + POTIONS, items)
	var table: LootTable = LootTable.new()
	for id: StringName in DROPPED:
		table.entries.append(_builder.call(&"_entry", id, DROPPED[id]))
	save(table, "res://data/loot_tables/potions_giant.tres")


func build_enemies() -> void:
	make_patterns(PATTERNS)
	make_enemies(ENEMIES)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	var shop: ShopData = ShopData.new()
	shop.id = &"giant_merchant"
	shop.display_name = "Knap & Knuckle"
	shop.greeting = "Carved bone, good salt, warm coats. Mind the floor, it's a palm."
	for id: StringName in STOCK + GiantItems.SHOP:
		shop.stock.append(items[id])
	save(shop, "res://data/shops/giant_merchant.tres")


## Gathering nodes, Gerda's forge, Nell's cauldron and Rook's workbench. Needs the forges
## of Haven and Tinwhistle.
func build_crafting(items: Dictionary[StringName, ItemData]) -> void:
	make_nodes(NODES, items)
	var pot: RecipeBook = _book(&"giant_cauldron", "Herbwife Nell's Cauldron", &"alchemy")
	pot.greeting = "Stir it slow. Things that grow on a giant don't like to be hurried."
	for def: Array in BREWS:
		pot.recipes.append(make_recipe(items, "giant_brew_", &"alchemy", def))
	save(pot, "res://data/crafting/giant_cauldron.tres")

	var forge: RecipeBook = _book(&"giant_forge", "Gerda's Forge", &"smithing")
	forge.greeting = "Skyiron's light. Hit it like you mean it, or it floats off the anvil."
	forge.recipes.append_array(borrow_recipes("haven_forge", COMMON_FORGE))
	forge.recipes.append_array(borrow_recipes("brass_forge", BRASS_FORGE))
	for def: Array in SMELTING + GiantItems.RECIPES:
		forge.recipes.append(make_recipe(items, "giant_", &"smithing", def))
	save(forge, "res://data/crafting/giant_forge.tres")

	var bench: RecipeBook = _book(&"giant_workbench", "Rook's Workbench", &"leatherworking")
	bench.greeting = "Hide on the left, fleece on the right. The fleece sheds. Everything sheds."
	for def: Array in BENCH + GiantItems.BENCH:
		bench.recipes.append(make_recipe(items, "giant_", &"leatherworking", def))
	save(bench, "res://data/crafting/giant_workbench.tres")


func build_quests(items: Dictionary[StringName, ItemData]) -> void:
	make_quests(QUESTS, items)


func _book(id: StringName, title: String, skill: StringName) -> RecipeBook:
	var book: RecipeBook = RecipeBook.new()
	book.id = id
	book.display_name = title
	book.skill = skill
	return book
