extends "res://tools/content/land_content.gd"
## The Duskmere (levels 22-33) for tools/build_content.gd: thirteen enemies with their
## shots and loot, the herbs of a land without sun and what is brewed from them, two
## metals, gloamiron and daysilver, Wickwater's shop, forge, cauldron and workbench, and
## the quests. The gear is in dusk_items.gd, the land itself in dusk_layout.gd, roles and
## spells in enemy_roles.gd (which also sets the final HP and XP); the tables' formats are
## in land_content.gd.
##
## Balance: the first two regions are as strong as Wreckwall and the Long Trench at the
## same levels, and the last two go on from there. Everything from level 25 on drops
## tier 4, the last tier so far.
##   Wickthief 22      a hook with a lamp on it; quick on its feet
##   Blindgull 23      three quills in a fan, two gaps
##   Snuffer 24        smoke that slows, rings of it
##   Motheaten Elk 25  puts the head down, then runs
##   Lampmoth 26       wide double fans of dust
##   Veilspinner 27    mends the others; the cast to break in the Mothwood
##   Reflection 28     fences exactly as well as you
##   Shardling 29      splinters, quick and narrow
##   Glazier 30        glass underfoot, and wide rings of it
##   Hushhound 31      the fastest thing here, and the least audible
##   Standstill 32     one arrow: slow to come, hard to forget
##   Shusher 32        silence that hurts, in a spiral
##   Longshadow 33     the elite: slow, hard, stands around the lighthouse

const DuskItems = preload("res://tools/content/dusk_items.gd")

const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const COLLECT: QuestObjective.Kind = QuestObjective.Kind.COLLECT
const EXPLORE: QuestObjective.Kind = QuestObjective.Kind.EXPLORE
const CRAFT: QuestObjective.Kind = QuestObjective.Kind.CRAFT
const UNCOMMON: int = ItemData.Rarity.UNCOMMON
const RARE: int = ItemData.Rarity.RARE
const EPIC: int = ItemData.Rarity.EPIC
const NO_GEAR: int = -1

const PATTERNS: Dictionary[String, Dictionary] = {
	"gull_quills":
	{"count": 3, "spread_degrees": 26.0, "speed": 150.0, "damage": 14, "windup": 0.45},
	"snuffer_rings":
	{
		"count": 12,
		"spread_degrees": 360.0,
		"speed": 80.0,
		"damage": 15,
		"waves": 3,
		"wave_delay": 0.36,
		"rotation_per_wave_degrees": 15.0
	},
	"snuffer_puff":
	{
		"count": 2,
		"spread_degrees": 18.0,
		"speed": 126.0,
		"damage": 14,
		"waves": 2,
		"wave_delay": 0.2
	},
	"moth_dust":
	{
		"count": 9,
		"spread_degrees": 80.0,
		"speed": 104.0,
		"damage": 16,
		"waves": 2,
		"wave_delay": 0.34,
		"rotation_per_wave_degrees": 5.0,
		"windup": 0.5
	},
	"spinner_weave":
	{
		"count": 4,
		"spread_degrees": 360.0,
		"speed": 84.0,
		"damage": 18,
		"waves": 9,
		"wave_delay": 0.14,
		"rotation_per_wave_degrees": -17.0
	},
	"spinner_stitch": {"count": 1, "speed": 158.0, "damage": 17, "waves": 3, "wave_delay": 0.16},
	"shard_splinters":
	{
		"count": 5,
		"spread_degrees": 46.0,
		"speed": 148.0,
		"damage": 20,
		"waves": 2,
		"wave_delay": 0.24,
		"windup": 0.45
	},
	"glazier_pane":
	{
		"count": 18,
		"spread_degrees": 360.0,
		"speed": 88.0,
		"damage": 21,
		"waves": 3,
		"wave_delay": 0.4,
		"rotation_per_wave_degrees": 10.0
	},
	"glazier_drop":
	{
		"count": 3,
		"spread_degrees": 34.0,
		"speed": 130.0,
		"damage": 20,
		"waves": 2,
		"wave_delay": 0.22
	},
	"still_arrow": {"count": 1, "speed": 235.0, "damage": 34, "windup": 0.9},
	"shusher_hush":
	{
		"count": 5,
		"spread_degrees": 360.0,
		"speed": 82.0,
		"damage": 23,
		"waves": 8,
		"wave_delay": 0.16,
		"rotation_per_wave_degrees": 21.0
	},
	"shusher_tut": {"count": 1, "speed": 145.0, "damage": 21, "waves": 3, "wave_delay": 0.22},
}
const ENEMIES: Dictionary[StringName, Array] = {
	&"wickthief":
	[
		"Wickthief",
		22,
		54,
		{&"attack": 31, &"defense": 15, &"move_speed": 62.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 250.0,
			"attack_range": 80.0,
			"attack_cooldown": 1.3
		},
		[20, 38, 0.55],
		[12, 3, {&"wicklily": 1, &"tideiron_ore": 1}]
	],
	&"blindgull":
	[
		"Blindgull",
		23,
		54,
		{&"attack": 13, &"defense": 8, &"move_speed": 66.0},
		{
			"aggro_range": 165.0,
			"leash_range": 280.0,
			"attack_range": 148.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 100.0
		},
		[20, 38, 0.45],
		[12, 3, {&"wicklily": 1}]
	],
	&"snuffer":
	[
		"Snuffer",
		24,
		64,
		{&"attack": 15, &"defense": 12, &"move_speed": 40.0},
		{
			"aggro_range": 160.0,
			"leash_range": 265.0,
			"attack_range": 144.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 100.0
		},
		[24, 44, 0.6],
		[11, 3, {&"gloamiron_ore": 1, &"spirit_shard": 2}]
	],
	&"motheaten":
	[
		"Motheaten Elk",
		25,
		65,
		{&"attack": 38, &"defense": 16, &"move_speed": 66.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 260.0,
			"attack_range": 92.0,
			"attack_cooldown": 1.6
		},
		[22, 42, 0.45],
		[12, 3, {&"mothmallow": 1}]
	],
	&"lampmoth":
	[
		"Lampmoth",
		26,
		64,
		{&"attack": 17, &"defense": 9, &"move_speed": 64.0},
		{
			"aggro_range": 165.0,
			"leash_range": 280.0,
			"attack_range": 146.0,
			"attack_cooldown": 1.6,
			"preferred_distance": 98.0
		},
		[23, 44, 0.45],
		[12, 3, {&"mothmallow": 2}]
	],
	&"veilspinner":
	[
		"Veilspinner",
		27,
		77,
		{&"attack": 18, &"defense": 12, &"move_speed": 40.0},
		{
			"aggro_range": 160.0,
			"leash_range": 265.0,
			"attack_range": 148.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 103.0
		},
		[28, 52, 0.6],
		[11, 3, {&"mothmallow": 2, &"spider_silk": 2}]
	],
	&"reflection":
	[
		"Reflection",
		28,
		76,
		{&"attack": 45, &"defense": 17, &"move_speed": 68.0},
		{
			"steady": true,
			"aggro_range": 125.0,
			"leash_range": 265.0,
			"attack_range": 84.0,
			"attack_cooldown": 1.3
		},
		[26, 50, 0.5],
		[12, 3, {&"noonmint": 1}]
	],
	&"shardling":
	[
		"Shardling",
		29,
		78,
		{&"attack": 20, &"defense": 14, &"move_speed": 44.0},
		{
			"aggro_range": 165.0,
			"leash_range": 275.0,
			"attack_range": 148.0,
			"attack_cooldown": 1.6,
			"preferred_distance": 96.0
		},
		[27, 52, 0.45],
		[12, 3, {&"daysilver_ore": 1}]
	],
	&"glazier":
	[
		"Glazier",
		30,
		92,
		{&"attack": 20, &"defense": 14, &"move_speed": 40.0},
		{
			"aggro_range": 165.0,
			"leash_range": 270.0,
			"attack_range": 152.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 105.0
		},
		[34, 62, 0.6],
		[10, 3, {&"noonmint": 2, &"daysilver_ore": 2}]
	],
	&"hushhound":
	[
		"Hushhound",
		31,
		88,
		{&"attack": 51, &"defense": 17, &"move_speed": 80.0},
		{
			"steady": true,
			"aggro_range": 130.0,
			"leash_range": 275.0,
			"attack_range": 100.0,
			"attack_cooldown": 1.5
		},
		[28, 54, 0.45],
		[12, 3, {&"stillwort": 1}]
	],
	&"standstill":
	[
		"Standstill",
		32,
		90,
		{&"attack": 24, &"defense": 17, &"move_speed": 34.0},
		{
			"aggro_range": 185.0,
			"leash_range": 300.0,
			"attack_range": 180.0,
			"attack_cooldown": 2.0,
			"preferred_distance": 125.0
		},
		[30, 58, 0.55],
		[12, 3, {&"stillwort": 1, &"daysilver_ore": 1}]
	],
	&"shusher":
	[
		"Shusher",
		32,
		102,
		{&"attack": 22, &"defense": 15, &"move_speed": 40.0},
		{
			"aggro_range": 165.0,
			"leash_range": 270.0,
			"attack_range": 152.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 105.0
		},
		[37, 68, 0.6],
		[10, 3, {&"stillwort": 2, &"spirit_shard": 2}]
	],
	&"longshadow":
	[
		"Longshadow",
		33,
		206,
		{&"attack": 63, &"defense": 33, &"move_speed": 50.0},
		{
			"steady": true,
			"aggro_range": 125.0,
			"leash_range": 255.0,
			"attack_range": 84.0,
			"attack_cooldown": 1.6
		},
		[90, 155, 0.85],
		[5, 6, {&"daysilver_ore": 3, &"dusk_opal": 1}],
		true
	],
}
const MATERIALS: Array[Array] = [
	[
		&"wicklily",
		"Wicklily",
		Vector2i(4, 401),
		2,
		56,
		"A flower with a light in it. Do not blow on it to see what happens."
	],
	[
		&"mothmallow",
		"Mothmallow",
		Vector2i(5, 401),
		2,
		68,
		"Soft pink petals, each with an eye. It sees you. It likes you."
	],
	[
		&"noonmint",
		"Noonmint",
		Vector2i(6, 401),
		2,
		82,
		"It only grows in daylight, so it grows where the daylight landed."
	],
	[
		&"stillwort",
		"Stillwort",
		Vector2i(7, 401),
		2,
		96,
		"There is a breeze. It has not been told."
	],
	[
		&"motheaten_hide",
		"Motheaten Hide",
		Vector2i(10, 401),
		2,
		90,
		"About two thirds of a hide. The holes are included."
	],
	[
		&"hushhound_hide",
		"Hushhound Hide",
		Vector2i(11, 401),
		2,
		118,
		"You can clap in front of it and hear nothing."
	],
	[
		&"gloamiron_ore",
		"Gloamiron Ore",
		Vector2i(6, 402),
		1,
		66,
		"Dark, until you look away. Then it is darker."
	],
	[
		&"daysilver_ore",
		"Daysilver Ore",
		Vector2i(7, 402),
		2,
		98,
		"The edges of the sky, where it broke. Still warm."
	],
	[
		&"gloamiron_bar",
		"Gloamiron Bar",
		Vector2i(8, 402),
		2,
		146,
		"It takes an edge that you only see from the side, and then only once."
	],
	[
		&"daysilver_bar",
		"Daysilver Bar",
		Vector2i(9, 402),
		3,
		262,
		"Hold it up on a dark night. Now it isn't one."
	],
	[
		&"dusk_opal",
		"Dusk Opal",
		Vector2i(10, 402),
		2,
		290,
		"The last evening, still going on in there, very small."
	],
]
const POTIONS: Array[Array] = [
	[&"evening_cordial", "Evening Cordial", Vector2i(8, 401), 3, 430, 560],
	[&"quiet_elixir", "Quiet Elixir", Vector2i(9, 401), 3, 540, 700],
]
## What enemies from level 30 on drop: potion -> weight.
const DROPPED: Dictionary[StringName, int] = {
	&"rimewine": 4, &"pearl_cordial": 5, &"evening_cordial": 2
}
## One herb per region.
const NODES: Array[Array] = [
	[&"wicklily", "Wicklilies", "Pick", &"wicklily", 22, 275, Vector2i(0, 401), 120.0],
	[&"mothmallow", "Mothmallow", "Pick", &"mothmallow", 25, 335, Vector2i(1, 401), 120.0],
	[&"noonmint", "Noonmint", "Pick", &"noonmint", 28, 410, Vector2i(2, 401), 120.0],
	[&"stillwort", "Stillwort", "Cut", &"stillwort", 30, 470, Vector2i(3, 401), 120.0],
]
const BREWS: Array[Array] = [
	[&"pearl_cordial", 22, 130, 460, {&"wicklily": 4}, 2],
	[&"deepwater_elixir", 25, 200, 640, {&"wicklily": 2, &"mothmallow": 3}, 2],
	[&"evening_cordial", 26, 240, 760, {&"mothmallow": 3, &"wicklily": 2}, 2],
	[&"quiet_elixir", 30, 330, 1050, {&"stillwort": 3, &"noonmint": 2}, 2],
]
const SMELTING: Array[Array] = [
	[&"gloamiron_bar", 24, 60, 470, {&"gloamiron_ore": 2, &"coal": 3}],
	[&"daysilver_bar", 28, 95, 640, {&"daysilver_ore": 2, &"gloamiron_ore": 1}],
]
const TOOLS: Array[Array] = [
	[&"daysilver_pickaxe", 29, 3100, 3000, {&"daysilver_bar": 3, &"noonmint": 4, &"dusk_opal": 1}],
	[
		&"daysilver_knife",
		29,
		2900,
		2900,
		{&"daysilver_bar": 2, &"hushhound_hide": 3, &"dusk_opal": 1}
	],
	[&"daysilver_rod", 29, 2900, 2900, {&"daysilver_bar": 2, &"spider_silk": 24, &"dusk_opal": 1}],
]
const BENCH: Array[Array] = [
	[&"tent_kit", 2, 15, 60, {&"motheaten_hide": 1, &"spider_silk": 3, &"firewood": 2}],
	[&"camp_kit", 5, 80, 160, {&"tent_kit": 1, &"motheaten_hide": 3, &"coal": 3}],
	[&"hide_quiver", 3, 40, 90, {&"motheaten_hide": 2, &"spider_silk": 3}],
	[&"delvers_pack", 4, 60, 120, {&"motheaten_hide": 3, &"spider_silk": 6}],
	[&"lamplighter_cap", 23, 1000, 1500, {&"motheaten_hide": 3, &"wicklily": 3}],
	[&"lamplighter_mantle", 23, 1000, 1500, {&"motheaten_hide": 3, &"wicklily": 3}],
	[&"lamplighter_vest", 24, 1400, 1950, {&"motheaten_hide": 5, &"wicklily": 5}],
	[&"lamplighter_trousers", 24, 1000, 1500, {&"motheaten_hide": 4, &"wicklily": 4}],
	[&"lamplighter_boots", 23, 1000, 1500, {&"motheaten_hide": 2, &"wicklily": 2}],
	[&"blackout_cloak", 23, 1000, 1500, {&"spider_silk": 18, &"wicklily": 3}],
	[&"mothwing_hood", 25, 1700, 2300, {&"motheaten_hide": 5, &"mothmallow": 4}],
	[&"mothwing_mantle", 25, 1700, 2300, {&"motheaten_hide": 5, &"mothmallow": 4}],
	[&"mothwing_leathers", 26, 2380, 2990, {&"motheaten_hide": 8, &"mothmallow": 6}],
	[&"mothwing_leggings", 26, 1700, 2300, {&"motheaten_hide": 6, &"mothmallow": 5}],
	[&"mothwing_boots", 25, 1700, 2300, {&"motheaten_hide": 4, &"mothmallow": 3}],
	[&"stargazer_hat", 25, 1700, 2300, {&"spider_silk": 22, &"mothmallow": 5, &"spirit_shard": 3}],
	[
		&"stargazer_mantle",
		25,
		1700,
		2300,
		{&"spider_silk": 22, &"mothmallow": 5, &"spirit_shard": 3}
	],
	[&"stargazer_robe", 26, 2380, 2990, {&"spider_silk": 35, &"mothmallow": 8, &"spirit_shard": 5}],
	[&"stargazer_hose", 26, 1700, 2300, {&"spider_silk": 26, &"mothmallow": 6, &"spirit_shard": 4}],
	[
		&"stargazer_shoes",
		25,
		1700,
		2300,
		{&"spider_silk": 18, &"mothmallow": 4, &"spirit_shard": 2}
	],
	[&"evening_cape", 25, 1700, 2300, {&"motheaten_hide": 6, &"mothmallow": 5}],
	[&"longshadow_hood", 29, 3500, 3800, {&"hushhound_hide": 7, &"stillwort": 4, &"dusk_opal": 1}],
	[
		&"longshadow_spaulders",
		29,
		3500,
		3800,
		{&"hushhound_hide": 7, &"stillwort": 4, &"dusk_opal": 1}
	],
	[
		&"longshadow_jerkin",
		30,
		4900,
		4940,
		{&"hushhound_hide": 11, &"stillwort": 6, &"dusk_opal": 2}
	],
	[
		&"longshadow_leggings",
		30,
		3500,
		3800,
		{&"hushhound_hide": 8, &"stillwort": 5, &"dusk_opal": 1}
	],
	[&"longshadow_boots", 29, 3500, 3800, {&"hushhound_hide": 6, &"stillwort": 3, &"dusk_opal": 1}],
	[&"daybreak_halo", 29, 3500, 3800, {&"spider_silk": 30, &"noonmint": 6, &"dusk_opal": 1}],
	[&"daybreak_mantle", 29, 3500, 3800, {&"spider_silk": 30, &"noonmint": 6, &"dusk_opal": 1}],
	[&"daybreak_robe", 30, 4900, 4940, {&"spider_silk": 48, &"noonmint": 10, &"dusk_opal": 2}],
	[&"daybreak_leggings", 30, 3500, 3800, {&"spider_silk": 36, &"noonmint": 7, &"dusk_opal": 1}],
	[&"daybreak_slippers", 29, 3500, 3800, {&"spider_silk": 24, &"noonmint": 5, &"dusk_opal": 1}],
	[&"duskfall_cape", 29, 3500, 3800, {&"hushhound_hide": 6, &"stillwort": 5, &"dusk_opal": 1}],
]
## What Garrick makes the way the smiths of the other towns do.
const COMMON_FORGE: Array[StringName] = [&"iron_bar", &"steel_bar", &"barbed_arrow", &"ember_arrow"]
const TIDE_FORGE: Array[StringName] = [
	&"tideiron_bar", &"nadir_bar", &"nadir_pickaxe", &"nadir_knife", &"nadir_rod"
]
const STOCK: Array[StringName] = [
	&"rimewine",
	&"stormroot_tonic",
	&"plain_arrow",
	&"barbed_arrow",
	&"ember_arrow",
	&"coal",
	&"spider_silk",
	&"delvers_pack",
]
const QUESTS: Dictionary[StringName, Array] = {
	&"verity_1_thieves":
	[
		"Light Fingers",
		"First Lamplighter Verity",
		[],
		[[KILL, &"wickthief", 8, "Wickthieves lightened"]],
		[
			"Mind the step. No, there. Welcome to Wickwater! We're the ones with the lights on.",
			"And there are eleven fewer than yesterday. Somebody comes out of the dark with a sack.",
			"They don't want the lamps. Only the light. Eight of them, on the shore. Look for the glow."
		],
		["Eight wickthieves, west of town. The sack shines. They forget that."],
		[
			"That's Mill Lane back! And the bakery. And, oh, that one's not ours. That's from before."
		],
		820,
		2300,
		UNCOMMON,
		4,
		[]
	],
	&"verity_2_round":
	[
		"The Round",
		"First Lamplighter Verity",
		[&"verity_1_thieves"],
		[[EXPLORE, &"lit_lamp", 5, "Cold lamps lit"], [EXPLORE, &"lampend", 1, "Reach Lampend"]],
		[
			"There used to be a lamp every hundred paces, right around the Mere.",
			"My grandmother did the round.",
			"Now they're cold past the town gate. It's not that we can't. It's that nobody comes back.",
			"You come back. I've noticed. Light five. Any five. They burn until morning, so to speak.",
			"Then say hello to Old Tobit in Lampend. It's the last lamp. He'll tell you it's the first."
		],
		["Light five cold lamps along the roads, then go to Lampend, northwest of town."],
		[
			"I saw them! From the pier! One, and then another one, going away along the shore.",
			"...I'm fine. It's the smoke."
		],
		860,
		2450,
		NO_GEAR,
		4,
		[&"evening_cordial"]
	],
	&"garrick_1_gloam":
	[
		"Iron After Dark",
		"Garrick Cole",
		[],
		[[COLLECT, &"gloamiron_ore", 6, "Gloamiron ore"]],
		[
			"You can't harden steel by the color any more. Everything's the same color. It's dark.",
			"Gloamiron never knew any better. It grew up like this.",
			"Six chunks, from the hills on the shore.",
			"Mining 24. If you can't find it, turn your lantern off. It's the part that's even darker."
		],
		["Six gloamiron ore, from the hills around the shore and the Mothwood."],
		["Ah. Now, look at that. No, you can't, can you? Take my word for it. Lovely."],
		950,
		2650,
		RARE,
		4,
		[&"gloamiron_bar", &"gloamiron_bar"]
	],
	&"posy_1_hide":
	[
		"Holes and All",
		"Posy Thread",
		[],
		[[COLLECT, &"motheaten_hide", 5, "Motheaten hides"]],
		[
			"Everything I own has been let out, taken in, and eaten. In that order. Moths.",
			"So I've stopped fighting. We start with the holes, and sew around them. Very modern.",
			"Five elk hides, from the Mothwood. The elk don't mind. There's hardly any elk left in them."
		],
		["Five motheaten hides, from the Mothwood. Skinning 25."],
		["Perfect! This hole's a sleeve. This one's a sleeve. This one's... a conversation."],
		1000,
		2950,
		RARE,
		4,
		[]
	],
	&"nettle_1_lilies":
	[
		"Something to Sleep By",
		"Nurse Nettle",
		[],
		[[COLLECT, &"wicklily", 5, "Wicklilies"]],
		[
			"Nobody here can sleep.",
			"You'd think they would, with the night they've got. But it never ends.",
			"So I give them one of these, by the bed. When it closes, that's bedtime. It's only a flower.",
			"Five wicklilies, from the shore. Herbalism 22. Don't sniff them. Your eyebrows."
		],
		["Five wicklilies, along the roads of the Lanternless Shore."],
		["There. Everybody's asleep by ten. I decide when it's ten."],
		780,
		2250,
		NO_GEAR,
		4,
		[&"pearl_cordial", &"pearl_cordial"]
	],
	&"nettle_2_mallow":
	[
		"Nightlights",
		"Nurse Nettle",
		[&"nettle_1_lilies"],
		[
			[COLLECT, &"mothmallow", 5, "Mothmallow"],
			[CRAFT, &"evening_cordial", 2, "Evening Cordial brewed"]
		],
		[
			"The young ones have never seen it get light. The old ones have, and that's worse.",
			"This is for the old ones. It tastes like about half past seven, in June.",
			"Five mothmallow from the Mothwood, Herbalism 25. Then two bottles from my cauldron."
		],
		["Five mothmallow, then brew two bottles of Evening Cordial."],
		[
			"He drank it and he said, 'We should go in, it's getting late.' And he smiled.",
			"That's all I wanted."
		],
		1000,
		3000,
		NO_GEAR,
		4,
		[&"evening_cordial", &"evening_cordial"]
	],
	&"nettle_3_mint":
	[
		"It Must Have Fallen Somewhere",
		"Nurse Nettle",
		[&"nettle_2_mallow"],
		[[COLLECT, &"noonmint", 5, "Noonmint"]],
		[
			"When it went dark, the sky cracked first.",
			"I heard it. Everybody says thunder. It wasn't thunder.",
			"The pieces came down in the west, and it's still that afternoon in them. Things grow there.",
			"Five noonmint. Herbalism 28. If you see a picnic in the glass, don't wave. It upsets them."
		],
		["Five noonmint, from the Shatterfields, in the west."],
		["Oh, smell that. Cut grass. ...I'd forgotten that there was cut grass."],
		1350,
		4150,
		NO_GEAR,
		4,
		[&"evening_cordial", &"evening_cordial"]
	],
	&"nettle_4_wort":
	[
		"Not a Leaf",
		"Nurse Nettle",
		[&"nettle_3_mint"],
		[[COLLECT, &"stillwort", 5, "Stillwort"]],
		[
			"My brother went south to ask them to be a bit less quiet.",
			"Forty years. He's very polite, he'll be waiting.",
			"I could wake him. I think.",
			"Stillwort doesn't move, but it isn't dead. It's holding its breath.",
			"Five, from the Quiet. Herbalism 30. Pick them quickly and don't stand there looking at them."
		],
		["Five stillwort, from the Quiet, in the south."],
		["A tall man? With a hat? And a basket? ...That's him. He was only going out for bread."],
		1550,
		4900,
		NO_GEAR,
		4,
		[&"quiet_elixir", &"quiet_elixir"]
	],
	&"tobit_1_gulls":
	[
		"They Fly by Memory",
		"Old Tobit",
		[],
		[[KILL, &"blindgull", 8, "Blindgulls grounded"]],
		[
			"Careful! Duck! ...There. That one always comes past at this time.",
			"There used to be a gap there.",
			"They can't see a thing, the gulls.",
			"They remember where everything was. You weren't there, before.",
			"Eight of them, please. They let go of three feathers at a time. Stand in between."
		],
		["Eight blindgulls, along the shore. Three quills, two gaps."],
		["Quieter already. I do miss the one with the bad wing. He used to knock."],
		840,
		2400,
		RARE,
		4,
		[]
	],
	&"tobit_2_snuffers":
	[
		"Good Night, Good Night",
		"Old Tobit",
		[&"tobit_1_gulls"],
		[[KILL, &"snuffer", 6, "Snuffers put out"], [EXPLORE, &"lit_lamp", 3, "Cold lamps lit"]],
		[
			"I've lit this lamp fourteen thousand times. You'd think it'd be enough to have done it once.",
			"But they come behind me with the brass hats on. The snuffers. They think they're helping.",
			"Six of them. Break off the smoke before it's all around you.",
			"And light three more, for spite."
		],
		["Six snuffers. Interrupt the smoke. And light three cold lamps."],
		[
			"You know what one said to me?",
			"'You must be tired.' And do you know, I was. That's how it starts."
		],
		900,
		2600,
		RARE,
		4,
		[]
	],
	&"hollis_1_elk":
	[
		"Eaten Out of House",
		"Aunt Hollis",
		[],
		[[KILL, &"motheaten", 8, "Motheaten elk put out"]],
		[
			"Come in, dear, mind the curtain. That IS the door.",
			"The door was eaten. We hung a curtain. Then, well.",
			"They come out of the woods, the elk. There's nothing in them but moths, moths and habit.",
			"Eight. They put the head down and then they run. Don't be where the head was pointing."
		],
		["Eight motheaten elk, around Mothering. Step out of the way of the antlers."],
		[
			"They all came out at once? In a cloud?",
			"...And they went east. Everything goes east. To the wardrobe."
		],
		1020,
		3050,
		UNCOMMON,
		4,
		[]
	],
	&"hollis_2_wardrobe":
	[
		"Something in the Wardrobe",
		"Aunt Hollis",
		[&"hollis_1_elk"],
		[
			[EXPLORE, &"the_wardrobe", 1, "Look at the Wardrobe"],
			[KILL, &"lampmoth", 5, "Lampmoths swatted"],
			[KILL, &"veilspinner", 5, "Veilspinners unpicked"]
		],
		[
			"There's a wardrobe in the wood. Nobody put it there.",
			"It's a good deal bigger than it was in spring.",
			"The spinners bring it things. Dresses, coats, wedding veils. And a whole tree, last week.",
			"Unpick five, and swat five of the big moths. They mend each other, so stop the needle first.",
			"Then go and look at it. Only look. If the door's open, dear, don't close it. That's rude."
		],
		[
			"Interrupt the veilspinners.",
			"Five of them, five lampmoths, and visit the Wardrobe in the north."
		],
		["Eyes? Behind the coats? ...How many? No. Don't tell me. I'll put the kettle on."],
		1150,
		3500,
		EPIC,
		4,
		[&"evening_cordial"]
	],
	&"lorcan_1_reflections":
	[
		"Not Quite You",
		"Skywatcher Lorcan",
		[],
		[[KILL, &"reflection", 8, "Reflections broken"]],
		[
			"Hello again! ...Oh. You weren't here a minute ago?",
			"With a slightly nicer coat? I see. That's them.",
			"You walk past a piece of the sky, and it keeps you. Then it gets out, and it wants the rest.",
			"Eight. They fence very well. Exactly as well as you, I'm afraid.",
			"But they start on the wrong foot."
		],
		["Eight reflections, in the Shatterfields. They raise the blade before they come."],
		["Which one are you? No, wait. Raise your right hand. ...Good. Good! Welcome back."],
		1300,
		3950,
		RARE,
		4,
		[]
	],
	&"lorcan_2_sky":
	[
		"A Piece of the Sky",
		"Skywatcher Lorcan",
		[&"lorcan_1_reflections"],
		[
			[EXPLORE, &"fallen_sky", 1, "Stand before the Fallen Sky"],
			[KILL, &"shardling", 5, "Shardlings settled"],
			[KILL, &"glazier", 5, "Glaziers dismissed"]
		],
		[
			"I've counted the pieces.",
			"I drew them all, and cut them out, and put them back together. Like a jigsaw.",
			"It's all there. There's a hole in it, though. In the middle. Round. About as big as the sun.",
			"The glaziers are putting it back wrong, on purpose. Dismiss five, before the pane goes up.",
			"And look at the big piece, in the west. Tell me what time it is in there."
		],
		["Interrupt the glaziers. Five of them, five shardlings, and visit the Fallen Sky."],
		["Ten to four. And no shadow under the birds? ...It didn't set. Somebody took it DOWN."],
		1500,
		4700,
		EPIC,
		4,
		[&"evening_cordial"]
	],
	&"hester_1_hounds":
	[
		"Please Be Quiet",
		"Librarian Hester",
		[],
		[[KILL, &"hushhound", 8, "Hushhounds sent home"]],
		[
			"[The librarian holds up a card.] WELCOME TO THE READING ROOM.",
			"PLEASE DO NOT SPEAK. IT ISN'T US WHO MIND.",
			"[Another card.] THE HOUNDS COME TO ANY SOUND.",
			"YOUR BOOTS ARE A SOUND. YOU HAVE PERHAPS A MINUTE.",
			"[A third, already worn at the corners.] EIGHT WOULD HELP.",
			"THEY CROUCH BEFORE THEY JUMP. THANK YOU."
		],
		["[A card.] EIGHT HUSHHOUNDS. ANYWHERE BUT IN HERE."],
		[
			"[She writes this one while you wait.] I HEARD THE CLOCK TICK.",
			"JUST ONCE. THANK YOU. I HAD MISSED IT."
		],
		1550,
		4900,
		RARE,
		4,
		[]
	],
	&"hester_2_still":
	[
		"They Are Only Waiting",
		"Librarian Hester",
		[&"hester_1_hounds"],
		[
			[EXPLORE, &"six_oclock", 1, "Visit Six O'Clock"],
			[KILL, &"standstill", 6, "Standstills moved along"]
		],
		[
			"[A card.] THE CLOCK TOWER STOPPED AT SIX.",
			"WE ALL AGREED TO WAIT UNTIL IT WENT ON. THAT WAS THE MISTAKE.",
			"[Another.] IF YOU WAIT LONG ENOUGH, YOU GO GREY, AND THEN YOU GO HARD, AND THEN YOU GUARD IT.",
			"[Another.] SIX OF THEM HAVE BOWS. PLEASE MOVE THEM ALONG.",
			"AND SEE IF THE CLOCK NEEDS WINDING."
		],
		["[A card.] SIX STANDSTILLS. THE ARROW IS SLOW TO COME. THEN IT ISN'T. THE TOWER IS EAST."],
		["[She looks at the card for a long time.] IT ISN'T BROKEN? SOMEBODY IS HOLDING THE HAND?"],
		1650,
		5200,
		RARE,
		4,
		[&"quiet_elixir"]
	],
	&"hester_3_light":
	[
		"The Last Light",
		"Librarian Hester",
		[&"hester_2_still"],
		[
			[EXPLORE, &"last_lighthouse", 1, "Reach the Last Lighthouse"],
			[KILL, &"longshadow", 4, "Longshadows shortened"],
			[KILL, &"shusher", 5, "Shushers answered"]
		],
		[
			"[A whole letter, this time.] The night it happened there was one light left.",
			"The lighthouse, in the Mere.",
			"A keeper lived there who couldn't bear to watch it flicker.",
			"So they put it somewhere safe. All of it.",
			"The long shadows stand around it now.",
			"A shadow only gets that long when there's a light behind it.",
			"Do you see? It's still burning. Go and look at the door.",
			"Cut the shushers off, or you won't get a word in."
		],
		["[A card.] NORTH, ACROSS THE CAUSEWAY. FOUR LONGSHADOWS, FIVE SHUSHERS. INTERRUPT THEM."],
		[
			"[She opens her mouth. It takes her a moment.] ...Warm?",
			"The door was warm? ...Then we'd better knock."
		],
		1950,
		6200,
		EPIC,
		4,
		[&"quiet_elixir"]
	],
}


func build_items(items: Dictionary[StringName, ItemData]) -> void:
	make_items(MATERIALS + POTIONS, items)
	var table: LootTable = LootTable.new()
	for id: StringName in DROPPED:
		table.entries.append(_builder.call(&"_entry", id, DROPPED[id]))
	save(table, "res://data/loot_tables/potions_dusk.tres")


func build_enemies() -> void:
	make_patterns(PATTERNS)
	make_enemies(ENEMIES)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	var shop: ShopData = ShopData.new()
	shop.id = &"dusk_merchant"
	shop.display_name = "Tapper's, Late Opening"
	shop.greeting = "Come in, come in, you're letting the dark in. Matches are on the left."
	for id: StringName in STOCK + DuskItems.SHOP:
		shop.stock.append(items[id])
	save(shop, "res://data/shops/dusk_merchant.tres")


## Gathering nodes, Garrick's forge, Nurse Nettle's cauldron and Posy's workbench.
## Needs the forges of Haven and Hangwater.
func build_crafting(items: Dictionary[StringName, ItemData]) -> void:
	make_nodes(NODES, items)
	var pot: RecipeBook = _book(&"dusk_cauldron", "Nurse Nettle's Cauldron", &"alchemy")
	pot.greeting = "Stir until it glows. If it doesn't glow, stir until you don't mind."
	for def: Array in BREWS:
		pot.recipes.append(make_recipe(items, "dusk_brew_", &"alchemy", def))
	save(pot, "res://data/crafting/dusk_cauldron.tres")

	var forge: RecipeBook = _book(&"dusk_forge", "Garrick's Forge", &"smithing")
	forge.greeting = "The one place in town where nobody asks you to shut the door."
	forge.recipes.append_array(borrow_recipes("haven_forge", COMMON_FORGE))
	forge.recipes.append_array(borrow_recipes("tide_forge", TIDE_FORGE))
	for def: Array in SMELTING + TOOLS + DuskItems.RECIPES:
		forge.recipes.append(make_recipe(items, "dusk_", &"smithing", def))
	save(forge, "res://data/crafting/dusk_forge.tres")

	var bench: RecipeBook = _book(&"dusk_workbench", "Posy's Workbench", &"leatherworking")
	bench.greeting = "Hold the candle. Closer. Not that close. That was the pattern."
	for def: Array in BENCH:
		bench.recipes.append(make_recipe(items, "dusk_", &"leatherworking", def))
	save(bench, "res://data/crafting/dusk_workbench.tres")


func build_quests(items: Dictionary[StringName, ItemData]) -> void:
	make_quests(QUESTS, items)


func _book(id: StringName, title: String, skill: StringName) -> RecipeBook:
	var book: RecipeBook = RecipeBook.new()
	book.id = id
	book.display_name = title
	book.skill = skill
	return book
