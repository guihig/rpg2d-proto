extends "res://tools/content/land_content.gd"
## The Undertide (levels 16-29) for tools/build_content.gd: thirteen enemies with their
## shots and loot, the herbs of the sea floor and what is brewed from them, two metals,
## tideiron and nadir, Hangwater's shop, forge, cauldron and workbench, and the quests.
## The gear is in tide_items.gd, the land itself in tide_layout.gd, roles and spells in
## enemy_roles.gd (which also sets the final HP and XP); the tables' formats are in
## land_content.gd.
##
## Balance: the first two regions are as strong as the Marches and the Rimelands at the
## same levels. Wreckwall starts beside their last regions and goes on from there: from
## level 25 enemies drop tier 4, and the Long Trench expects it.
##   Chimney Crab 16       wears a chimney; hard shell, short charge
##   Pufferling 17         a fan of spines when it takes offense
##   Reefsinger 18         an undertow that slows, a hymn that turns the wrong way
##   Oysterman 19          sits shut until you are close
##   Unridden Seahorse 20  fast, spits pearls, three at a time
##   Pearlkeeper 21        mends the others; the cast to break in the Pearlfields
##   Figurehead 23         one long oak arm
##   Drowned Gunner 24     a single cannonball: slow to fire, hard to forget
##   Logkeeper 25          ink underfoot, and a spiral of it
##   Gulpjaw 26            waits, then doesn't
##   Lantern Jelly 27      wide double fans of light
##   Deepwarden 28         the elite: slow, hard, stands on the Grate
##   Depthspeaker 29       pressure from above, wide rings

const TideItems = preload("res://tools/content/tide_items.gd")

const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const COLLECT: QuestObjective.Kind = QuestObjective.Kind.COLLECT
const EXPLORE: QuestObjective.Kind = QuestObjective.Kind.EXPLORE
const CRAFT: QuestObjective.Kind = QuestObjective.Kind.CRAFT
const UNCOMMON: int = ItemData.Rarity.UNCOMMON
const RARE: int = ItemData.Rarity.RARE
const EPIC: int = ItemData.Rarity.EPIC
const NO_GEAR: int = -1

const PATTERNS: Dictionary[String, Dictionary] = {
	"puffer_burst":
	{"count": 5, "spread_degrees": 54.0, "speed": 128.0, "damage": 10, "windup": 0.5},
	"singer_hymn":
	{
		"count": 3,
		"spread_degrees": 360.0,
		"speed": 76.0,
		"damage": 11,
		"waves": 8,
		"wave_delay": 0.14,
		"rotation_per_wave_degrees": -23.0
	},
	"singer_note":
	{
		"count": 2,
		"spread_degrees": 20.0,
		"speed": 114.0,
		"damage": 10,
		"waves": 2,
		"wave_delay": 0.22
	},
	"seahorse_spit":
	{
		"count": 3,
		"spread_degrees": 20.0,
		"speed": 150.0,
		"damage": 12,
		"waves": 2,
		"wave_delay": 0.2,
		"windup": 0.4
	},
	"keeper_string":
	{
		"count": 12,
		"spread_degrees": 360.0,
		"speed": 76.0,
		"damage": 13,
		"waves": 4,
		"wave_delay": 0.34,
		"rotation_per_wave_degrees": 15.0
	},
	"keeper_glint": {"count": 3, "spread_degrees": 30.0, "speed": 122.0, "damage": 12},
	"gunner_shot": {"count": 1, "speed": 205.0, "damage": 24, "windup": 0.8},
	"log_reckoning":
	{
		"count": 4,
		"spread_degrees": 360.0,
		"speed": 82.0,
		"damage": 16,
		"waves": 8,
		"wave_delay": 0.15,
		"rotation_per_wave_degrees": 19.0
	},
	"log_ditto":
	{
		"count": 2,
		"spread_degrees": 14.0,
		"speed": 130.0,
		"damage": 15,
		"waves": 3,
		"wave_delay": 0.18
	},
	"jelly_flash":
	{
		"count": 7,
		"spread_degrees": 70.0,
		"speed": 120.0,
		"damage": 17,
		"waves": 2,
		"wave_delay": 0.3,
		"windup": 0.5
	},
	"speaker_sounding":
	{
		"count": 16,
		"spread_degrees": 360.0,
		"speed": 80.0,
		"damage": 19,
		"waves": 4,
		"wave_delay": 0.42,
		"rotation_per_wave_degrees": 11.0
	},
	"speaker_ping":
	{
		"count": 3,
		"spread_degrees": 24.0,
		"speed": 138.0,
		"damage": 18,
		"waves": 2,
		"wave_delay": 0.22
	},
}
const ENEMIES: Dictionary[StringName, Array] = {
	&"chimneycrab":
	[
		"Chimney Crab",
		16,
		35,
		{&"attack": 21, &"defense": 15, &"move_speed": 50.0},
		{
			"steady": true,
			"aggro_range": 105.0,
			"leash_range": 230.0,
			"attack_range": 84.0,
			"attack_cooldown": 1.6
		},
		[13, 25, 0.45],
		[13, 3, {&"wolfram_ore": 1}]
	],
	&"pufferling":
	[
		"Pufferling",
		17,
		35,
		{&"attack": 8, &"defense": 7, &"move_speed": 48.0},
		{
			"aggro_range": 145.0,
			"leash_range": 255.0,
			"attack_range": 126.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 84.0
		},
		[13, 25, 0.45],
		[13, 3, {&"reefbloom": 1, &"raw_amber": 1}]
	],
	&"reefsinger":
	[
		"Reefsinger",
		18,
		43,
		{&"attack": 9, &"defense": 7, &"move_speed": 38.0},
		{
			"aggro_range": 155.0,
			"leash_range": 260.0,
			"attack_range": 142.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 100.0
		},
		[16, 31, 0.55],
		[12, 3, {&"reefbloom": 2, &"spirit_shard": 2}]
	],
	&"oysterman":
	[
		"Oysterman",
		19,
		42,
		{&"attack": 26, &"defense": 15, &"move_speed": 60.0},
		{
			"steady": true,
			"aggro_range": 80.0,
			"leash_range": 235.0,
			"attack_range": 76.0,
			"attack_cooldown": 1.3
		},
		[16, 31, 0.55],
		[12, 3, {&"wolfram_ore": 2}]
	],
	&"seahorse":
	[
		"Unridden Seahorse",
		20,
		43,
		{&"attack": 11, &"defense": 8, &"move_speed": 66.0},
		{
			"aggro_range": 160.0,
			"leash_range": 275.0,
			"attack_range": 144.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 98.0
		},
		[15, 30, 0.45],
		[13, 3, {&"nacre_lily": 1}]
	],
	&"pearlkeeper":
	[
		"Pearlkeeper",
		21,
		54,
		{&"attack": 11, &"defense": 11, &"move_speed": 42.0},
		{
			"aggro_range": 155.0,
			"leash_range": 260.0,
			"attack_range": 140.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 96.0
		},
		[20, 38, 0.6],
		[11, 3, {&"nacre_lily": 2, &"kingsilver_ore": 1}]
	],
	&"figurehead":
	[
		"Figurehead",
		23,
		57,
		{&"attack": 34, &"defense": 16, &"move_speed": 58.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 250.0,
			"attack_range": 84.0,
			"attack_cooldown": 1.4
		},
		[20, 38, 0.5],
		[12, 3, {&"kingsilver_ore": 1, &"rustweed": 1}]
	],
	&"cannoneer":
	[
		"Drowned Gunner",
		24,
		58,
		{&"attack": 17, &"defense": 11, &"move_speed": 44.0},
		{
			"aggro_range": 175.0,
			"leash_range": 285.0,
			"attack_range": 170.0,
			"attack_cooldown": 2.0,
			"preferred_distance": 120.0
		},
		[22, 42, 0.55],
		[12, 3, {&"tideiron_ore": 1}]
	],
	&"logkeeper":
	[
		"Logkeeper",
		25,
		68,
		{&"attack": 16, &"defense": 12, &"move_speed": 40.0},
		{
			"aggro_range": 160.0,
			"leash_range": 265.0,
			"attack_range": 146.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 102.0
		},
		[25, 46, 0.6],
		[11, 3, {&"rustweed": 2, &"spirit_shard": 2}]
	],
	&"gulpjaw":
	[
		"Gulpjaw",
		26,
		68,
		{&"attack": 40, &"defense": 15, &"move_speed": 72.0},
		{
			"steady": true,
			"aggro_range": 125.0,
			"leash_range": 265.0,
			"attack_range": 98.0,
			"attack_cooldown": 1.6
		},
		[23, 44, 0.45],
		[12, 3, {&"glowkelp": 1}]
	],
	&"lanternjelly":
	[
		"Lantern Jelly",
		27,
		69,
		{&"attack": 18, &"defense": 9, &"move_speed": 46.0},
		{
			"aggro_range": 160.0,
			"leash_range": 270.0,
			"attack_range": 145.0,
			"attack_cooldown": 1.6,
			"preferred_distance": 95.0
		},
		[24, 46, 0.45],
		[12, 3, {&"glowkelp": 2}]
	],
	&"deepwarden":
	[
		"Deepwarden",
		28,
		154,
		{&"attack": 54, &"defense": 30, &"move_speed": 46.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 245.0,
			"attack_range": 82.0,
			"attack_cooldown": 1.6
		},
		[72, 125, 0.85],
		[5, 6, {&"nadir_ore": 3, &"aquamarine": 1}],
		true
	],
	&"depthspeaker":
	[
		"Depthspeaker",
		29,
		86,
		{&"attack": 19, &"defense": 14, &"move_speed": 40.0},
		{
			"aggro_range": 165.0,
			"leash_range": 270.0,
			"attack_range": 152.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 105.0
		},
		[33, 60, 0.6],
		[10, 3, {&"spirit_shard": 2, &"nadir_ore": 2}]
	],
}
const MATERIALS: Array[Array] = [
	[
		&"reefbloom",
		"Reefbloom",
		Vector2i(4, 343),
		1,
		34,
		"It opens when nobody is watching. Pretend to look at something else."
	],
	[
		&"nacre_lily",
		"Nacre Lily",
		Vector2i(5, 343),
		2,
		44,
		"Each petal is a very small, very patient shell."
	],
	[
		&"rustweed",
		"Rustweed",
		Vector2i(6, 343),
		2,
		58,
		"It eats anchors. It takes a while, but it has a while."
	],
	[
		&"glowkelp",
		"Glowkelp",
		Vector2i(7, 343),
		2,
		74,
		"Bright enough to read by. The fish do not read, but they come anyway."
	],
	[
		&"seahorse_hide",
		"Seahorse Hide",
		Vector2i(10, 343),
		1,
		56,
		"Ridged, light, and still trying to curl up."
	],
	[
		&"gulpjaw_hide",
		"Gulpjaw Hide",
		Vector2i(11, 343),
		2,
		96,
		"It stretches. It stretches quite a lot."
	],
	[
		&"tideiron_ore",
		"Tideiron Ore",
		Vector2i(6, 353),
		1,
		58,
		"It sank as something else. It would rather not talk about it."
	],
	[
		&"nadir_ore",
		"Nadir Ore",
		Vector2i(7, 353),
		2,
		82,
		"The lowest rock there is. It pulls, very gently, further down."
	],
	[
		&"tideiron_bar",
		"Tideiron Bar",
		Vector2i(8, 353),
		2,
		128,
		"It has finished rusting. All that is left is the part that wouldn't."
	],
	[
		&"nadir_bar",
		"Nadir Bar",
		Vector2i(9, 353),
		3,
		220,
		"It weighs what it weighs, and then a bit more, for emphasis."
	],
	[
		&"aquamarine",
		"Aquamarine",
		Vector2i(10, 353),
		2,
		230,
		"A drop that stayed when the rest went up."
	],
]
const POTIONS: Array[Array] = [
	[&"pearl_cordial", "Pearl Cordial", Vector2i(8, 343), 3, 300, 400],
	[&"deepwater_elixir", "Deepwater Elixir", Vector2i(9, 343), 3, 390, 500],
]
## What enemies from level 25 on drop: potion -> weight.
const DROPPED: Dictionary[StringName, int] = {
	&"stormroot_tonic": 4, &"rimewine": 5, &"pearl_cordial": 2
}
## One herb per region.
const NODES: Array[Array] = [
	[&"reefbloom", "Reefbloom", "Pick", &"reefbloom", 16, 160, Vector2i(0, 343), 120.0],
	[&"nacre_lily", "Nacre Lilies", "Pick", &"nacre_lily", 19, 215, Vector2i(1, 343), 120.0],
	[&"rustweed", "Rustweed", "Scrape off", &"rustweed", 23, 290, Vector2i(2, 343), 120.0],
	[&"glowkelp", "Glowkelp", "Cut", &"glowkelp", 26, 360, Vector2i(3, 343), 120.0],
]
const BREWS: Array[Array] = [
	[&"stormroot_tonic", 14, 70, 240, {&"reefbloom": 4}, 2],
	[&"rimewine", 17, 95, 330, {&"reefbloom": 3, &"nacre_lily": 1}, 2],
	[&"pearl_cordial", 20, 130, 440, {&"nacre_lily": 3, &"reefbloom": 2}, 2],
	[&"deepwater_elixir", 26, 200, 680, {&"glowkelp": 3, &"rustweed": 2}, 2],
]
const SMELTING: Array[Array] = [
	[&"tideiron_bar", 21, 45, 390, {&"tideiron_ore": 2, &"coal": 3}],
	[&"nadir_bar", 25, 70, 520, {&"nadir_ore": 2, &"tideiron_ore": 1}],
]
const TOOLS: Array[Array] = [
	[&"nadir_pickaxe", 26, 2000, 2200, {&"nadir_bar": 3, &"rustweed": 4, &"aquamarine": 1}],
	[&"nadir_knife", 26, 1850, 2100, {&"nadir_bar": 2, &"gulpjaw_hide": 3, &"aquamarine": 1}],
	[&"nadir_rod", 26, 1850, 2100, {&"nadir_bar": 2, &"spider_silk": 20, &"aquamarine": 1}],
]
const BENCH: Array[Array] = [
	[&"tent_kit", 2, 15, 60, {&"seahorse_hide": 1, &"spider_silk": 3, &"firewood": 2}],
	[&"camp_kit", 5, 80, 160, {&"tent_kit": 1, &"seahorse_hide": 3, &"coal": 3}],
	[&"hide_quiver", 3, 40, 90, {&"seahorse_hide": 2, &"spider_silk": 3}],
	[&"delvers_pack", 4, 60, 120, {&"seahorse_hide": 3, &"spider_silk": 6}],
	[&"pufferskin_cap", 18, 700, 820, {&"seahorse_hide": 6, &"nacre_lily": 3}],
	[&"pufferskin_mantle", 18, 700, 820, {&"seahorse_hide": 6, &"nacre_lily": 3}],
	[&"pufferskin_vest", 19, 980, 1066, {&"seahorse_hide": 10, &"nacre_lily": 5}],
	[&"pufferskin_leggings", 19, 700, 820, {&"seahorse_hide": 7, &"nacre_lily": 4}],
	[&"pufferskin_boots", 18, 700, 820, {&"seahorse_hide": 5, &"nacre_lily": 2}],
	[&"nacre_crown", 18, 700, 820, {&"spider_silk": 16, &"nacre_lily": 4, &"spirit_shard": 2}],
	[&"nacre_mantle", 18, 700, 820, {&"spider_silk": 16, &"nacre_lily": 4, &"spirit_shard": 2}],
	[&"nacre_robe", 19, 980, 1066, {&"spider_silk": 26, &"nacre_lily": 6, &"spirit_shard": 3}],
	[&"nacre_hose", 19, 700, 820, {&"spider_silk": 19, &"nacre_lily": 5, &"spirit_shard": 2}],
	[&"nacre_slippers", 18, 700, 820, {&"spider_silk": 13, &"nacre_lily": 3, &"spirit_shard": 2}],
	[&"shipwright_bandana", 21, 900, 1300, {&"gulpjaw_hide": 3, &"rustweed": 2}],
	[&"shipwright_mantle", 21, 900, 1300, {&"gulpjaw_hide": 3, &"rustweed": 2}],
	[&"shipwright_vest", 22, 1260, 1690, {&"gulpjaw_hide": 5, &"rustweed": 3}],
	[&"shipwright_trousers", 22, 900, 1300, {&"gulpjaw_hide": 4, &"rustweed": 2}],
	[&"shipwright_boots", 21, 900, 1300, {&"gulpjaw_hide": 2, &"rustweed": 2}],
	[&"sailcloth_cloak", 21, 900, 1300, {&"spider_silk": 16, &"rustweed": 3}],
	[&"inkrunner_hood", 23, 1500, 2000, {&"gulpjaw_hide": 5, &"rustweed": 4}],
	[&"inkrunner_mantle", 23, 1500, 2000, {&"gulpjaw_hide": 5, &"rustweed": 4}],
	[&"inkrunner_leathers", 24, 2100, 2600, {&"gulpjaw_hide": 8, &"rustweed": 6}],
	[&"inkrunner_leggings", 24, 1500, 2000, {&"gulpjaw_hide": 6, &"rustweed": 5}],
	[&"inkrunner_boots", 23, 1500, 2000, {&"gulpjaw_hide": 4, &"rustweed": 3}],
	[&"purser_hat", 23, 1500, 2000, {&"spider_silk": 20, &"rustweed": 5, &"spirit_shard": 3}],
	[&"purser_mantle", 23, 1500, 2000, {&"spider_silk": 20, &"rustweed": 5, &"spirit_shard": 3}],
	[&"purser_coat", 24, 2100, 2600, {&"spider_silk": 32, &"rustweed": 8, &"spirit_shard": 5}],
	[&"purser_hose", 24, 1500, 2000, {&"spider_silk": 24, &"rustweed": 6, &"spirit_shard": 4}],
	[&"purser_shoes", 23, 1500, 2000, {&"spider_silk": 16, &"rustweed": 4, &"spirit_shard": 2}],
	[&"signal_cape", 23, 1500, 2000, {&"seahorse_hide": 6, &"rustweed": 5}],
	[&"gulpjaw_hood", 27, 3000, 3300, {&"gulpjaw_hide": 7, &"glowkelp": 4, &"aquamarine": 1}],
	[&"gulpjaw_spaulders", 27, 3000, 3300, {&"gulpjaw_hide": 7, &"glowkelp": 4, &"aquamarine": 1}],
	[&"gulpjaw_jerkin", 28, 4200, 4290, {&"gulpjaw_hide": 11, &"glowkelp": 6, &"aquamarine": 2}],
	[&"gulpjaw_leggings", 28, 3000, 3300, {&"gulpjaw_hide": 8, &"glowkelp": 5, &"aquamarine": 1}],
	[&"gulpjaw_boots", 27, 3000, 3300, {&"gulpjaw_hide": 6, &"glowkelp": 3, &"aquamarine": 1}],
	[&"glimmerveil_hood", 27, 3000, 3300, {&"spider_silk": 28, &"glowkelp": 6, &"aquamarine": 1}],
	[&"glimmerveil_mantle", 27, 3000, 3300, {&"spider_silk": 28, &"glowkelp": 6, &"aquamarine": 1}],
	[&"glimmerveil_robe", 28, 4200, 4290, {&"spider_silk": 45, &"glowkelp": 10, &"aquamarine": 2}],
	[
		&"glimmerveil_leggings",
		28,
		3000,
		3300,
		{&"spider_silk": 34, &"glowkelp": 7, &"aquamarine": 1}
	],
	[
		&"glimmerveil_slippers",
		27,
		3000,
		3300,
		{&"spider_silk": 22, &"glowkelp": 5, &"aquamarine": 1}
	],
	[&"nightwater_cape", 27, 3000, 3300, {&"gulpjaw_hide": 6, &"glowkelp": 5, &"aquamarine": 1}],
]
## What Dorrit makes the way the smiths of the other towns do.
const COMMON_FORGE: Array[StringName] = [&"iron_bar", &"steel_bar", &"barbed_arrow", &"ember_arrow"]
const MARCHES_FORGE: Array[StringName] = [
	&"wolfram_bar", &"kingsilver_bar", &"kingsilver_pickaxe", &"kingsilver_knife", &"kingsilver_rod"
]
const STOCK: Array[StringName] = [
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
	&"plimm_1_crabs":
	[
		"Somebody Lives There",
		"Harbormaster Plimm",
		[],
		[[KILL, &"chimneycrab", 8, "Chimney Crabs moved along"]],
		[
			"Welcome to Hangwater! Look up. No, further. That's the sea. It moved. We didn't.",
			"Trouble is, so did the crabs. They've taken to wearing chimneys. Ours. With the fires in.",
			"Eight of them, out on the Steps. They back up before they charge. Don't be in front."
		],
		["Eight chimney crabs, east of town. When one backs up, step aside."],
		[
			"Eight chimneys! One of them's still warm.",
			"That'll be the Ballasts'. They thought it was a draft."
		],
		380,
		1050,
		RARE,
		3,
		[]
	],
	&"plimm_2_branchwick":
	[
		"No Word from Branchwick",
		"Harbormaster Plimm",
		[&"plimm_1_crabs"],
		[[EXPLORE, &"branchwick", 1, "Reach Branchwick"]],
		[
			"Branchwick's an hour east, on the Tide Road. They grow houses there. Lovely people. Slow.",
			"They send a fish every morning, to say good morning. Three days, no fish.",
			"Go and see. If they're only being slow, tell them I worried."
		],
		["East along the Tide Road, to Branchwick."],
		["The reef's singing? By itself? Well. That'd put me off my good mornings, too."],
		320,
		820,
		NO_GEAR,
		3,
		[&"pearl_cordial"]
	],
	&"dorrit_1_deep":
	[
		"It Sank Already",
		"Dorrit Rivet",
		[],
		[[COLLECT, &"tideiron_ore", 6, "Tideiron ore"]],
		[
			"Everything rusts here. Hinges, spoons, my left knee. You know what doesn't? Tideiron.",
			"It lies in Wreckwall, where the ships went. It rusted until only the stubborn part was left.",
			"Six chunks. Mining 23. And a good hammer, because it's had enough of people."
		],
		["Six tideiron ore, from the banks of silt in Wreckwall."],
		["Look at that. Not a spot. That's what I want to be when I'm old."],
		900,
		2500,
		RARE,
		4,
		[&"tideiron_bar", &"tideiron_bar"]
	],
	&"hob_1_hide":
	[
		"Something That Bends",
		"Hob Fender",
		[],
		[[COLLECT, &"seahorse_hide", 5, "Seahorse hides"]],
		[
			"Ever tried to sit down in crab? No. That's why I'm asking for seahorse.",
			"Five hides. They run in the Pearlfields.",
			"Nobody rides them any more, and it's gone to their heads.",
			"Skinning 19. Cut along the ridges. Across the ridges you'll be there all day."
		],
		["Five seahorse hides, from the Pearlfields. Skinning 19."],
		["See how it curls? It'll do that on you, too. Very flattering at the waist."],
		520,
		1500,
		RARE,
		3,
		[]
	],
	&"limpet_1_reefbloom":
	[
		"Breathe Normally",
		"Doctor Limpet",
		[],
		[[COLLECT, &"reefbloom", 5, "Reefblooms"]],
		[
			"Say ah. Now hold it. ...Longer. Good. You'd be amazed how many people forget to start again.",
			"It's the light. It makes them think they're under water.",
			"They ARE under water. It's complicated.",
			"Reefbloom tea helps. Five, from the Steps. Herbalism 16. Breathe while you pick."
		],
		["Five reefblooms, by the roads on the Coral Steps."],
		["Lovely. Half for the patients, half for me. I've been holding mine since breakfast."],
		360,
		980,
		NO_GEAR,
		3,
		[&"rimewine", &"rimewine"]
	],
	&"limpet_2_lilies":
	[
		"Nerves",
		"Doctor Limpet",
		[&"limpet_1_reefbloom"],
		[
			[COLLECT, &"nacre_lily", 5, "Nacre lilies"],
			[CRAFT, &"pearl_cordial", 2, "Pearl Cordial brewed"]
		],
		[
			"Every patient asks the same thing. 'Doctor, what if it comes back down?'",
			"I say: take this. It doesn't answer the question, but you'll stop asking.",
			"Five nacre lilies from the Pearlfields, Herbalism 19. Then brew two cordials in my cauldron."
		],
		["Five nacre lilies, then two bottles of Pearl Cordial in the cauldron."],
		["One for the waiting room. One for the doctor. ...What? What if it does come back down?"],
		560,
		1650,
		NO_GEAR,
		3,
		[&"pearl_cordial", &"pearl_cordial"]
	],
	&"limpet_3_rustweed":
	[
		"An Iron Constitution",
		"Doctor Limpet",
		[&"limpet_2_lilies"],
		[[COLLECT, &"rustweed", 5, "Rustweed"]],
		[
			"Captain Wick's crew have gone pale. They eat biscuit. The biscuit is older than the crew.",
			"Rustweed is what they need. It grows on the wrecks and it's nine parts anchor.",
			"Five bunches. Herbalism 23. Wear gloves, or you'll be magnetic for a week."
		],
		["Five bunches of rustweed, on the wrecks of Wreckwall."],
		["Good color! ...Not you. The weed. You I'd like to see again on Thursday."],
		820,
		2400,
		NO_GEAR,
		4,
		[&"pearl_cordial", &"pearl_cordial"]
	],
	&"limpet_4_glowkelp":
	[
		"The Last Light Down There",
		"Doctor Limpet",
		[&"limpet_3_rustweed"],
		[[COLLECT, &"glowkelp", 5, "Glowkelp"]],
		[
			"When I was small my father showed me a jar with a light in it.",
			"From the very bottom, he said.",
			"He went back for a second one.",
			"That was the year before the sea went up. He'd have been so close.",
			"It's glowkelp. It grows in the Long Trench. Five. Herbalism 26. Take a cordial. Take two."
		],
		["Five glowkelp, from the Long Trench."],
		[
			"That's it. That's the light. ...There was a jar, you say? Standing there? Empty, and washed?"
		],
		1100,
		3300,
		NO_GEAR,
		4,
		[&"deepwater_elixir", &"deepwater_elixir"]
	],
	&"merrow_1_puffers":
	[
		"They Take It Personally",
		"Gardener Merrow",
		[],
		[[KILL, &"pufferling", 8, "Pufferlings let down"]],
		[
			"Shh. Talk low, and nicely. There's a pufferling behind you. There's always one behind you.",
			"They used to float off when they were cross. Now they've nowhere to float to, so they burst.",
			"Let the air out of eight. Not by the houses. The houses are at a sensitive age."
		],
		["Eight pufferlings, around Branchwick. They fire in a fan. Stand between two spines."],
		["All eight? And the pantry's stopped shaking! It'll have a second shelf by winter."],
		430,
		1200,
		UNCOMMON,
		3,
		[]
	],
	&"merrow_2_song":
	[
		"Sung Flat",
		"Gardener Merrow",
		[&"merrow_1_puffers"],
		[
			[EXPLORE, &"coral_organ", 1, "Listen at the Coral Organ"],
			[KILL, &"reefsinger", 5, "Reefsingers silenced"]
		],
		[
			"The reef has always hummed.",
			"When the tide turned, the Organ played, and the reef hummed along.",
			"But there's no tide now, not down here. So the reefsingers are doing the tide's part. Badly.",
			"It's pulling at everything. My houses lean. Silence five, and break off the undertow song.",
			"And go by the Organ, north of the road. Tell me if anybody's playing it."
		],
		[
			"Five reefsingers. Interrupt them, or the ground pulls you in. And visit the Coral Organ."
		],
		["Nobody at the keys? And it was playing? ...Then somebody up there is turning the tide."],
		540,
		1550,
		RARE,
		3,
		[]
	],
	&"annick_1_oysters":
	[
		"Closed on Mondays",
		"Diver Annick",
		[],
		[[KILL, &"oysterman", 8, "Oystermen opened"]],
		[
			"You see an oyster. It's sitting there, it's shut.",
			"You think, that's a big oyster. You walk past.",
			"That's how they get you. There's a man in it. There's been a man in it since the sea left.",
			"Open eight. If it's shut and it's on the path, it's waiting. Poke it from far away."
		],
		["Eight oystermen, on the pearl beds. They sit shut until you're close."],
		["What did they say? ...'Shut the door.' Yes. They always say that. It's sad, really."],
		560,
		1650,
		RARE,
		3,
		[]
	],
	&"annick_2_keepers":
	[
		"For Safekeeping",
		"Diver Annick",
		[&"annick_1_oysters"],
		[
			[EXPLORE, &"old_mother", 1, "Visit Old Mother"],
			[KILL, &"pearlkeeper", 5, "Pearlkeepers relieved"],
			[KILL, &"seahorse", 5, "Seahorses turned"]
		],
		[
			"The sea left things behind when it went. Pearls.",
			"You don't leave your pearls if you're not coming back.",
			"The pearlkeepers were asked to look after them.",
			"They mend whoever fights for them. Stop that first.",
			"Then go east and see Old Mother. She's the biggest clam there is. She watched it go.",
			"Don't touch the pearl. Just look, and tell me whether she's looking up."
		],
		["Interrupt the pearlkeepers, turn the seahorses, and visit Old Mother in the east."],
		["She closed? While you were standing there? ...She did that the day before, last time."],
		700,
		2100,
		EPIC,
		3,
		[]
	],
	&"wick_1_figureheads":
	[
		"A Bit of a Stare",
		"Captain Wick",
		[],
		[[KILL, &"figurehead", 8, "Figureheads unscrewed"]],
		[
			"Ah! New crew? No? Pity. We're short nine hundred. They're all out there, still aboard.",
			"When the water went, the ships sat down in a row.",
			"Splendid sight. Then the figureheads got off.",
			"They've pointed forward for a hundred years, and now they've got legs.",
			"Unscrew eight of them.",
			"Don't let one point at you. I mean it. The arm's oak."
		],
		["Eight figureheads, in Wreckwall. Give the arm some room."],
		[
			"Eight! Did one of them have a chipped nose? No?",
			"Good. ...That's my wife. The likeness, I mean."
		],
		900,
		2500,
		RARE,
		4,
		[]
	],
	&"wick_2_log":
	[
		"Nothing to Report",
		"Captain Wick",
		[&"wick_1_figureheads"],
		[
			[EXPLORE, &"unsinkable", 1, "Board the Unsinkable"],
			[KILL, &"cannoneer", 5, "Gunners stood down"],
			[KILL, &"logkeeper", 5, "Logs closed"]
		],
		[
			"My ship is the Unsinkable. She didn't sink. I want that to be clear. It's in the log.",
			"The log's the trouble. The logkeepers never stopped writing. 'Sea returns. All hands saved.'",
			"And whatever they write gets a bit wetter. Look at your boots! That's page four hundred.",
			"Close five, before they finish the sentence.",
			"And the gunners, five, they're only following orders."
		],
		["Interrupt the logkeepers. Five of them, five gunners, and visit the Unsinkable."],
		[
			"The last page was blank? No date, no weather?",
			"In my own hand? ...I was never any good at endings."
		],
		1050,
		3100,
		EPIC,
		4,
		[&"pearl_cordial"]
	],
	&"eluned_1_jaws":
	[
		"What the Light Is For",
		"Sounder Eluned",
		[],
		[[KILL, &"gulpjaw", 8, "Gulpjaws shut"]],
		[
			"Stay in the lamp. Whatever you see out there that's pretty, and small, and glowing: no.",
			"Behind the light there's a mouth. Behind the mouth there's Oswin, and Little Oswin.",
			"Eight of them. They wait, and then they don't. Go sideways when the jaw drops."
		],
		["Eight gulpjaws, in the Trench. Sidestep the lunge."],
		["Oswin! Little Oswin! ...They're all right! They say it was roomy. They'd like a bath."],
		1100,
		3250,
		RARE,
		4,
		[]
	],
	&"eluned_2_jellies":
	[
		"Lights Out",
		"Sounder Eluned",
		[&"eluned_1_jaws"],
		[
			[KILL, &"lanternjelly", 6, "Lantern Jellies dimmed"],
			[COLLECT, &"nadir_ore", 4, "Nadir ore"]
		],
		[
			"I let the line down, I count the knots, I write the number. The number's getting bigger.",
			"The floor's sinking. Something pulls at it. Nadir does that, a bit. This is more than a bit.",
			"Bring me four nadir ore, Mining 26.",
			"And dim six jellies, I can't read my own knots for the glare."
		],
		["Six lantern jellies, and four nadir ore from the Trench's cliffs."],
		["It's leaning. See, on the table? Not down. That way. Toward the Grate."],
		1200,
		3600,
		RARE,
		4,
		[&"deepwater_elixir"]
	],
	&"eluned_3_grate":
	[
		"The Drain",
		"Sounder Eluned",
		[&"eluned_2_jellies"],
		[
			[EXPLORE, &"the_grate", 1, "Reach the Grate"],
			[KILL, &"deepwarden", 4, "Deepwardens passed"],
			[KILL, &"depthspeaker", 5, "Depthspeakers hushed"]
		],
		[
			"Every tub has one. A hole at the bottom, with a lid. Why would the sea be any different?",
			"The Grate's at the end of the Trench.",
			"The deepwardens stand on it. The speakers talk down it.",
			"All the water went up, you know. Up. I've wondered for years what it was running away from.",
			"Get past the wardens.",
			"Stop the speakers mid-word, the pressure will kill you. Look at the lock."
		],
		[
			"Southeast, down to the Grate. Four wardens, five speakers. Interrupt every pressure cast."
		],
		[
			"It's locked from this side? Then it isn't to keep us out.",
			"...Something answered them, didn't it?"
		],
		1450,
		4400,
		EPIC,
		4,
		[&"deepwater_elixir"]
	],
}


func build_items(items: Dictionary[StringName, ItemData]) -> void:
	make_items(MATERIALS + POTIONS, items)
	var table: LootTable = LootTable.new()
	for id: StringName in DROPPED:
		table.entries.append(_builder.call(&"_entry", id, DROPPED[id]))
	save(table, "res://data/loot_tables/potions_tide.tres")


func build_enemies() -> void:
	make_patterns(PATTERNS)
	make_enemies(ENEMIES)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	var shop: ShopData = ShopData.new()
	shop.id = &"tide_merchant"
	shop.display_name = "The Last Dry Place"
	shop.greeting = "Wipe your feet. Then wring them. Everything on this side is dry. Ish."
	for id: StringName in STOCK + TideItems.SHOP:
		shop.stock.append(items[id])
	save(shop, "res://data/shops/tide_merchant.tres")


## Gathering nodes, Dorrit's forge, Doctor Limpet's cauldron and Hob's workbench.
## Needs the forges of Haven and Windfall.
func build_crafting(items: Dictionary[StringName, ItemData]) -> void:
	make_nodes(NODES, items)
	var pot: RecipeBook = _book(&"tide_cauldron", "Doctor Limpet's Cauldron", &"alchemy")
	pot.greeting = "Stir it downward. It keeps wanting to go up."
	for def: Array in BREWS:
		pot.recipes.append(make_recipe(items, "tide_brew_", &"alchemy", def))
	save(pot, "res://data/crafting/tide_cauldron.tres")

	var forge: RecipeBook = _book(&"tide_forge", "Dorrit's Forge", &"smithing")
	forge.greeting = "Mind the sparks. They float."
	forge.recipes.append_array(borrow_recipes("haven_forge", COMMON_FORGE))
	forge.recipes.append_array(borrow_recipes("marches_forge", MARCHES_FORGE))
	for def: Array in SMELTING + TOOLS + TideItems.RECIPES:
		forge.recipes.append(make_recipe(items, "tide_", &"smithing", def))
	save(forge, "res://data/crafting/tide_forge.tres")

	var bench: RecipeBook = _book(&"tide_workbench", "Hob's Workbench", &"leatherworking")
	bench.greeting = "Needle's in the cork, cork's in the bottle, bottle's in the ceiling. Grab it."
	for def: Array in BENCH:
		bench.recipes.append(make_recipe(items, "tide_", &"leatherworking", def))
	save(bench, "res://data/crafting/tide_workbench.tres")


func build_quests(items: Dictionary[StringName, ItemData]) -> void:
	make_quests(QUESTS, items)


func _book(id: StringName, title: String, skill: StringName) -> RecipeBook:
	var book: RecipeBook = RecipeBook.new()
	book.id = id
	book.display_name = title
	book.skill = skill
	return book
