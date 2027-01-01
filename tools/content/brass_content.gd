extends "res://tools/content/land_content.gd"
## The Brass Reach (levels 25-37) for tools/build_content.gd: thirteen enemies with their
## shots and loot, the herbs that grow in a city that winds itself and what is brewed from
## them, soot hound hide, cogwork and mainsprings, the metals of tier 5 (galvan and
## obdurite, with spinel), Tinwhistle's shop, forge, cauldron and workbench, and the
## quests. The land itself is in brass_layout.gd, roles and spells in enemy_roles.gd (which
## also sets the final HP and XP); the tables' formats are in land_content.gd. The gear of
## tier 5 is in brass_items.gd.
##
## Balance: Cogwater starts beside the Mothwood (25-28, tier 4 drops); the Idle Works cross
## into tier 5 at 33 and Boilerheart expects a full set of it.
##   Cogling 25          a gear that walks on its teeth; rolls at you
##   Sluicer 26          a canal machine that sprays the cut at you
##   Oilwright 27        oils the others; the cast to break in Cogwater
##   Soot Hound 28       a feral dog that lives off the chimneys' warmth
##   Smog Wisp 29        a cough of smoke that coughs back
##   Coalheaver 30       shovels hot coal at you, and under you
##   Rustjack 31         a works machine with a wrench and no patience
##   Riveter 32          a turret that hops, and rivets whatever it sees
##   Foreman 33          winds the others up; throws cogs
##   Idle Colossus 33    the elite: a machine of the works that got up again
##   Scaldling 34        a kettle that boiled over and kept going
##   Redline 35          a gauge whose needle has gone past the red
##   Whistler 36         the steam whistle of the shift, screaming the end of it

const BrassItems = preload("res://tools/content/brass_items.gd")
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const COLLECT: QuestObjective.Kind = QuestObjective.Kind.COLLECT
const EXPLORE: QuestObjective.Kind = QuestObjective.Kind.EXPLORE
const CRAFT: QuestObjective.Kind = QuestObjective.Kind.CRAFT
const RARE: int = ItemData.Rarity.RARE
const EPIC: int = ItemData.Rarity.EPIC
const NO_GEAR: int = -1

const PATTERNS: Dictionary[String, Dictionary] = {
	"sluice_spray":
	{
		"count": 5,
		"spread_degrees": 44.0,
		"speed": 136.0,
		"damage": 17,
		"waves": 2,
		"wave_delay": 0.22,
		"windup": 0.45
	},
	"oil_slick_ring":
	{
		"count": 12,
		"spread_degrees": 360.0,
		"speed": 80.0,
		"damage": 18,
		"waves": 4,
		"wave_delay": 0.36,
		"rotation_per_wave_degrees": 15.0
	},
	"oil_squirt": {"count": 3, "spread_degrees": 24.0, "speed": 130.0, "damage": 17},
	"smog_cough":
	{
		"count": 3,
		"spread_degrees": 26.0,
		"speed": 142.0,
		"damage": 20,
		"waves": 3,
		"wave_delay": 0.18,
		"windup": 0.4
	},
	"heaver_shovel":
	{
		"count": 7,
		"spread_degrees": 70.0,
		"speed": 120.0,
		"damage": 21,
		"waves": 2,
		"wave_delay": 0.3,
		"windup": 0.45
	},
	"heaver_spark":
	{
		"count": 2,
		"spread_degrees": 12.0,
		"speed": 138.0,
		"damage": 20,
		"waves": 3,
		"wave_delay": 0.18
	},
	"riveter_burst":
	{
		"count": 1,
		"spread_degrees": 0.0,
		"speed": 170.0,
		"damage": 22,
		"waves": 6,
		"wave_delay": 0.1,
		"windup": 0.55
	},
	"foreman_quota":
	{
		"count": 16,
		"spread_degrees": 360.0,
		"speed": 82.0,
		"damage": 24,
		"waves": 4,
		"wave_delay": 0.42,
		"rotation_per_wave_degrees": 11.0
	},
	"foreman_memo":
	{
		"count": 3,
		"spread_degrees": 22.0,
		"speed": 140.0,
		"damage": 23,
		"waves": 2,
		"wave_delay": 0.22
	},
	"redline_needle":
	{
		"count": 12,
		"spread_degrees": 360.0,
		"speed": 96.0,
		"damage": 25,
		"waves": 2,
		"wave_delay": 0.5,
		"rotation_per_wave_degrees": 15.0,
		"windup": 0.55
	},
	"whistle_shriek":
	{
		"count": 20,
		"spread_degrees": 360.0,
		"speed": 82.0,
		"damage": 26,
		"waves": 4,
		"wave_delay": 0.44,
		"rotation_per_wave_degrees": 9.0
	},
	"whistle_peep":
	{
		"count": 3,
		"spread_degrees": 24.0,
		"speed": 142.0,
		"damage": 25,
		"waves": 2,
		"wave_delay": 0.22
	},
}
const ENEMIES: Dictionary[StringName, Array] = {
	&"cogling":
	[
		"Cogling",
		25,
		66,
		{&"attack": 39, &"defense": 17, &"move_speed": 58.0},
		{
			"steady": true,
			"aggro_range": 115.0,
			"leash_range": 245.0,
			"attack_range": 88.0,
			"attack_cooldown": 1.5
		},
		[22, 42, 0.5],
		[12, 3, {&"cogwork": 1, &"tideiron_ore": 1}]
	],
	&"sluicer":
	[
		"Sluicer",
		26,
		68,
		{&"attack": 17, &"defense": 10, &"move_speed": 48.0},
		{
			"aggro_range": 160.0,
			"leash_range": 270.0,
			"attack_range": 146.0,
			"attack_cooldown": 1.6,
			"preferred_distance": 100.0
		},
		[22, 42, 0.5],
		[12, 3, {&"cogwork": 1, &"copperleaf": 1}]
	],
	&"oilwright":
	[
		"Oilwright",
		27,
		76,
		{&"attack": 18, &"defense": 12, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 265.0,
			"attack_range": 146.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 100.0
		},
		[27, 50, 0.6],
		[11, 3, {&"copperleaf": 2, &"cogwork": 2}]
	],
	&"soot_hound":
	[
		"Soot Hound",
		28,
		76,
		{&"attack": 45, &"defense": 17, &"move_speed": 80.0},
		{
			"steady": true,
			"aggro_range": 130.0,
			"leash_range": 270.0,
			"attack_range": 100.0,
			"attack_cooldown": 1.5
		},
		[24, 46, 0.45],
		[12, 3, {&"smokebloom": 1}]
	],
	&"smog_wisp":
	[
		"Smog Wisp",
		29,
		78,
		{&"attack": 20, &"defense": 9, &"move_speed": 56.0},
		{
			"aggro_range": 165.0,
			"leash_range": 275.0,
			"attack_range": 148.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 100.0
		},
		[26, 48, 0.45],
		[12, 3, {&"smokebloom": 1, &"spirit_shard": 1}]
	],
	&"coalheaver":
	[
		"Coalheaver",
		30,
		90,
		{&"attack": 21, &"defense": 14, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 265.0,
			"attack_range": 150.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 102.0
		},
		[32, 58, 0.6],
		[11, 3, {&"smokebloom": 2, &"galvan_ore": 1}]
	],
	&"rustjack":
	[
		"Rustjack",
		31,
		84,
		{&"attack": 52, &"defense": 23, &"move_speed": 50.0},
		{
			"steady": true,
			"aggro_range": 110.0,
			"leash_range": 240.0,
			"attack_range": 88.0,
			"attack_cooldown": 1.6
		},
		[30, 54, 0.5],
		[12, 3, {&"cogwork": 2, &"galvan_ore": 1}]
	],
	&"riveter":
	[
		"Riveter",
		32,
		86,
		{&"attack": 23, &"defense": 13, &"move_speed": 44.0},
		{
			"aggro_range": 170.0,
			"leash_range": 280.0,
			"attack_range": 150.0,
			"attack_cooldown": 1.7,
			"preferred_distance": 104.0
		},
		[30, 54, 0.5],
		[12, 3, {&"cogwork": 1, &"oilthistle": 1}]
	],
	&"foreman":
	[
		"Foreman",
		33,
		98,
		{&"attack": 24, &"defense": 16, &"move_speed": 42.0},
		{
			"aggro_range": 165.0,
			"leash_range": 270.0,
			"attack_range": 152.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 105.0
		},
		[36, 64, 0.6],
		[10, 3, {&"oilthistle": 2, &"cogwork": 2, &"obdurite_ore": 1}]
	],
	&"idle_colossus":
	[
		"Idle Colossus",
		33,
		200,
		{&"attack": 70, &"defense": 36, &"move_speed": 44.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 245.0,
			"attack_range": 86.0,
			"attack_cooldown": 1.6
		},
		[90, 160, 0.85],
		[5, 6, {&"cogwork": 3, &"obdurite_ore": 2, &"mainspring": 1}],
		true
	],
	&"scaldling":
	[
		"Scaldling",
		34,
		92,
		{&"attack": 57, &"defense": 20, &"move_speed": 80.0},
		{
			"steady": true,
			"aggro_range": 110.0,
			"leash_range": 265.0,
			"attack_range": 100.0,
			"attack_cooldown": 1.5
		},
		[32, 58, 0.45],
		[12, 3, {&"kettleroot": 1}]
	],
	&"redline":
	[
		"Redline",
		35,
		94,
		{&"attack": 25, &"defense": 14, &"move_speed": 44.0},
		{
			"aggro_range": 165.0,
			"leash_range": 275.0,
			"attack_range": 140.0,
			"attack_cooldown": 1.8,
			"preferred_distance": 92.0
		},
		[34, 60, 0.5],
		[12, 3, {&"kettleroot": 1, &"obdurite_ore": 1}]
	],
	&"whistler":
	[
		"Whistler",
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
		[10, 3, {&"kettleroot": 2, &"spirit_shard": 2, &"obdurite_ore": 1}]
	],
}
const ROW: int = 469
const METAL_ROW: int = 471
const MATERIALS: Array[Array] = [
	[
		&"copperleaf",
		"Copperleaf",
		Vector2i(4, ROW),
		1,
		70,
		"It grows where the pipes leak, and goes green where they rust. Good for the lungs."
	],
	[
		&"smokebloom",
		"Smokebloom",
		Vector2i(5, ROW),
		2,
		86,
		"A grey flower that opens when the chimneys smoke. It is always open."
	],
	[
		&"oilthistle",
		"Oilthistle",
		Vector2i(6, ROW),
		2,
		100,
		"The spines are slick. It has been oiling itself since the works stopped."
	],
	[
		&"kettleroot",
		"Kettleroot",
		Vector2i(7, ROW),
		2,
		116,
		"Pull it up and the hole whistles. Do not put your hand in the hole."
	],
	[
		&"soot_hound_hide",
		"Soot Hound Hide",
		Vector2i(10, ROW),
		2,
		120,
		"Black right through, and still warm. It will never be clean. It does not want to be."
	],
	[
		&"cogwork",
		"Cogwork",
		Vector2i(11, ROW),
		1,
		60,
		"Springs, teeth and little wheels that still try to go round when you shake them."
	],
	[
		&"mainspring",
		"Mainspring",
		Vector2i(12, ROW),
		3,
		340,
		"The coiled heart of a great machine. It is wound tight, and it remembers how."
	],
	[
		&"galvan_ore",
		"Galvan Ore",
		Vector2i(6, METAL_ROW),
		2,
		96,
		"Soft for a metal of the Reach, which is to say it only bends when it agrees to."
	],
	[
		&"obdurite_ore",
		"Obdurite Ore",
		Vector2i(7, METAL_ROW),
		2,
		130,
		"The Makers' own stone. It does not bend, and it does not want to be asked."
	],
	[
		&"galvan_bar",
		"Galvan Bar",
		Vector2i(8, METAL_ROW),
		3,
		260,
		"It shines like the Reach does when the steam clears, which it never does."
	],
	[
		&"obdurite_bar",
		"Obdurite Bar",
		Vector2i(9, METAL_ROW),
		3,
		380,
		"Hit it and it hits back. Smiths who work it wear gloves on their gloves."
	],
	[
		&"spinel",
		"Spinel",
		Vector2i(10, METAL_ROW),
		2,
		300,
		"Red as a gauge in the red. A smith can trade it for a new bonus."
	],
]
const POTIONS: Array[Array] = [
	[&"steam_tonic", "Steam Tonic", Vector2i(8, ROW), 3, 680, 155],
	[&"boiler_draught", "Boiler Draught", Vector2i(9, ROW), 3, 800, 170],
]
## What enemies from level 33 on drop: potion -> weight.
const DROPPED: Dictionary[StringName, int] = {
	&"bottled_morning": 4, &"steam_tonic": 4, &"wickwater": 2
}
## One herb per region.
const NODES: Array[Array] = [
	[&"copperleaf", "Copperleaf", "Pick", &"copperleaf", 25, 400, Vector2i(0, ROW), 120.0],
	[&"smokebloom", "Smokebloom", "Pick", &"smokebloom", 28, 470, Vector2i(1, ROW), 120.0],
	[&"oilthistle", "Oilthistle", "Cut", &"oilthistle", 31, 560, Vector2i(2, ROW), 120.0],
	[&"kettleroot", "Kettleroot", "Pull up", &"kettleroot", 34, 650, Vector2i(3, ROW), 120.0],
]
const BREWS: Array[Array] = [
	[&"wickwater", 25, 260, 820, {&"copperleaf": 3, &"smokebloom": 1}, 2],
	[&"bottled_morning", 30, 360, 1020, {&"smokebloom": 3, &"oilthistle": 1}, 2],
	[&"steam_tonic", 31, 440, 1200, {&"copperleaf": 3, &"oilthistle": 2}, 2],
	[&"boiler_draught", 34, 540, 1420, {&"kettleroot": 3, &"oilthistle": 2}, 2],
]
const SMELTING: Array[Array] = [
	[&"galvan_bar", 29, 90, 640, {&"galvan_ore": 2, &"coal": 3}],
	[&"obdurite_bar", 33, 120, 800, {&"obdurite_ore": 2, &"galvan_ore": 1}],
]
const TOOLS: Array[Array] = [
	[&"obdurite_pickaxe", 34, 3600, 3200, {&"obdurite_bar": 3, &"cogwork": 6, &"spinel": 1}],
	[&"obdurite_knife", 34, 3400, 3000, {&"obdurite_bar": 2, &"soot_hound_hide": 3, &"spinel": 1}],
	[&"obdurite_rod", 34, 3400, 3000, {&"obdurite_bar": 2, &"spider_silk": 24, &"spinel": 1}],
]
const BENCH: Array[Array] = [
	[&"tent_kit", 2, 15, 60, {&"soot_hound_hide": 1, &"cogwork": 2, &"firewood": 2}],
	[&"camp_kit", 5, 80, 160, {&"tent_kit": 1, &"soot_hound_hide": 2, &"coal": 3}],
	[&"hide_quiver", 3, 40, 90, {&"soot_hound_hide": 1, &"cogwork": 2}],
	[&"delvers_pack", 4, 60, 120, {&"soot_hound_hide": 2, &"spider_silk": 6}],
]
## What Orsa makes the way the smiths of the other towns do.
const COMMON_FORGE: Array[StringName] = [&"iron_bar", &"steel_bar", &"barbed_arrow", &"ember_arrow"]
const TIDE_FORGE: Array[StringName] = [&"tideiron_bar", &"nadir_bar", &"nadir_pickaxe"]
const STOCK: Array[StringName] = [
	&"pearl_cordial",
	&"wickwater",
	&"plain_arrow",
	&"barbed_arrow",
	&"ember_arrow",
	&"coal",
	&"spider_silk",
	&"delvers_pack",
]
const QUILL: String = "Harbormaster Quill"
const ORSA: String = "Orsa Flange"
const TAM: String = "Tam Hobnail"
const VELL: String = "Apothecary Vell"
const ODO: String = "Lockkeeper Odo"
const CORRA: String = "Sweep Corra"
const IBB: String = "Shiftworker Ibb"
const SENNA: String = "Gaugewatcher Senna"
const QUESTS: Dictionary[StringName, Array] = {
	&"quill_1_coglings":
	[
		"Wound Too Tight",
		QUILL,
		[],
		[[KILL, &"cogling", 8, "Coglings stopped"]],
		[
			"Welcome to Tinwhistle. Don't touch anything that's turning. Most things are turning.",
			"The coglings have got loose again. Little gears that roll about on their own teeth.",
			"They've been chewing the mooring lines. Eight of them, east of town. Put them down."
		],
		["Eight coglings in Cogwater, east of town. They roll at you: step aside."],
		["Eight. Lovely. You can hear the ropes creaking again. That's the good kind of creak."],
		820,
		3000,
		RARE,
		4,
		[]
	],
	&"quill_2_lockside":
	[
		"Up the Cut",
		QUILL,
		[&"quill_1_coglings"],
		[[EXPLORE, &"lockside", 1, "Reach Lockside"]],
		[
			"Odo keeps the locks up the Long Cut. Kept, I should say. They keep themselves.",
			"He hasn't sent the boat down in three days. The locks still open on time. Odd.",
			"Follow the Harbor Road east to Lockside. See that he's well."
		],
		["East along the Harbor Road to Lockside, on the Long Cut."],
		["He's fine? He's just watching them? ...Well. Somebody should, I suppose."],
		700,
		2600,
		NO_GEAR,
		4,
		[&"pearl_cordial"]
	],
	&"orsa_1_galvan":
	[
		"Something That Bends",
		ORSA,
		[],
		[[COLLECT, &"galvan_ore", 6, "Galvan ore"]],
		[
			"The Makers' metal is perfect. Doesn't rust, doesn't bend, doesn't take an edge.",
			"Useless. I want galvan. It's in the slag of the Smokeflats and the yards of the works.",
			"Six chunks. Mining 29. And mind the hounds, they like the warm veins."
		],
		["Six galvan ore, from the veins of the Smokeflats and the Idle Works."],
		["Look at that. It bends. It bends! Nobody here has bent anything in a hundred years."],
		1700,
		5200,
		RARE,
		5,
		[&"galvan_bar", &"galvan_bar"]
	],
	&"tam_1_hounds":
	[
		"Warm as a Stove",
		TAM,
		[],
		[[COLLECT, &"soot_hound_hide", 5, "Soot hound hides"]],
		[
			"The soot hounds came for the warmth of the chimneys and stayed for the coal.",
			"Their hides hold heat like a stone holds the sun. Five of them, from the Smokeflats.",
			"Skinning 28. They bite, mind. They're not anybody's dogs anymore."
		],
		["Five soot hound hides, from the Smokeflats. Skinning 28."],
		["Feel that. Still warm. I'll make you something you can sleep outside in."],
		1200,
		3800,
		RARE,
		4,
		[]
	],
	&"vell_1_copperleaf":
	[
		"Breathe Out",
		VELL,
		[],
		[[COLLECT, &"copperleaf", 5, "Copperleaf"]],
		[
			"Everyone in Tinwhistle coughs. The children cough in their sleep. The dogs cough.",
			"Copperleaf helps. It grows by the cuts where the pipes leak. It's green, like brass.",
			"Five, Herbalism 25. ...And stop holding your breath, you'll only cough more later."
		],
		["Five copperleaf, by the canals of Cogwater."],
		["Lovely. I'll have a pot on by dark. It's always dark, but you know what I mean."],
		760,
		2700,
		NO_GEAR,
		4,
		[&"pearl_cordial", &"pearl_cordial"]
	],
	&"vell_2_smokebloom":
	[
		"Something to Drink",
		VELL,
		[&"vell_1_copperleaf"],
		[[COLLECT, &"smokebloom", 5, "Smokebloom"], [CRAFT, &"wickwater", 2, "Wickwater brewed"]],
		[
			"The sweeps come back from the flats grey to the eyes. Wickwater clears them.",
			"Five smokebloom, from the Smokeflats. Herbalism 28.",
			"Then brew two bottles at the cauldron. The Duskmere's recipe. It works here too."
		],
		["Five smokebloom, then two bottles of Wickwater in the cauldron."],
		["Two bottles. The sweeps will thank you. They won't say it. They'll cough it."],
		1200,
		4000,
		NO_GEAR,
		4,
		[&"wickwater", &"wickwater"]
	],
	&"vell_3_oilthistle":
	[
		"Slick",
		VELL,
		[&"vell_2_smokebloom"],
		[[COLLECT, &"oilthistle", 5, "Oilthistle"]],
		[
			"The works stopped and the thistles moved in. They oil themselves. I'd like to know how.",
			"A tonic of it keeps the joints going. Mine, I mean. Not the machines'.",
			"Five, from the yards of the Idle Works. Herbalism 31."
		],
		["Five oilthistle, in the yards of the Idle Works."],
		["Slick as anything. Give my knees a week and they'll squeak less than the Clock."],
		1500,
		4900,
		NO_GEAR,
		5,
		[&"steam_tonic", &"steam_tonic"]
	],
	&"vell_4_kettleroot":
	[
		"Where the Ground Boils",
		VELL,
		[&"vell_3_oilthistle"],
		[[COLLECT, &"kettleroot", 5, "Kettleroot"]],
		[
			"Up by the Boiler the ground is hot enough to brew in. Things grow there anyway.",
			"Kettleroot. Pull it up and the hole whistles. Pull it up quickly.",
			"Five. Herbalism 34. Wear the thick gloves. Wear two pairs."
		],
		["Five kettleroot, in the hot ground of Boilerheart."],
		["Still warm. Hotter than last year's, too. ...Senna says everything up there is."],
		1900,
		6200,
		NO_GEAR,
		5,
		[&"boiler_draught", &"boiler_draught"]
	],
	&"odo_1_locks":
	[
		"Who Oils the Locks",
		ODO,
		[&"quill_2_lockside"],
		[[KILL, &"sluicer", 6, "Sluicers stopped"], [KILL, &"oilwright", 4, "Oilwrights stopped"]],
		[
			"The locks open on time. I never touch them. Something else does: the oilwrights.",
			"They oil the sluicers and the sluicers spray anyone near the gates. Me, mostly.",
			"Stop an oilwright before it finishes. Oiled, a sluicer never runs dry."
		],
		["Six sluicers and four oilwrights along the cuts. Interrupt the oilwrights."],
		["Quiet. Just the water. I'd forgotten the water had a sound of its own."],
		1300,
		4200,
		RARE,
		4,
		[]
	],
	&"odo_2_wheel":
	[
		"The Great Wheel",
		ODO,
		[&"odo_1_locks"],
		[[EXPLORE, &"great_wheel", 1, "Visit the Great Wheel"]],
		[
			"The Old Cut turns the Great Wheel, and the Wheel turns half of Cogwater.",
			"It's been turning backwards since Tuesday. Hesk, the miller, says it's fine.",
			"Go and see Hesk. If it's fine, I'll believe it. If he says so twice, I won't."
		],
		["South along the Old Cut, to the Great Wheel."],
		["Backwards, but on time. Hesk says it's running the whole town in reverse. Slowly."],
		1000,
		3500,
		NO_GEAR,
		4,
		[&"wickwater"]
	],
	&"corra_1_wisps":
	[
		"Chimney Sweep",
		CORRA,
		[],
		[[KILL, &"smog_wisp", 8, "Smog wisps cleared"]],
		[
			"Somebody has to sweep the chimneys. These days the smoke sweeps back.",
			"It gets up out of the stacks in lumps and coughs embers at people. At me.",
			"Eight of them. They come at you in threes, the coughs. Step between."
		],
		["Eight smog wisps on the Smokeflats. They cough embers in threes."],
		["You've soot on your face. Here. No, worse now. Leave it, it suits you."],
		1400,
		4500,
		RARE,
		4,
		[]
	],
	&"corra_2_heavers":
	[
		"Banking the Fires",
		CORRA,
		[&"corra_1_wisps"],
		[
			[KILL, &"coalheaver", 5, "Coalheavers stopped"],
			[EXPLORE, &"tall_stack", 1, "Reach the Tall Stack"]
		],
		[
			"The coalheavers keep feeding the fires. Nobody tells them to. Nobody tells them to stop.",
			"Five of them. They'll throw coals under your feet. Get them before they do.",
			"Then go up to the Tall Stack and look down. Tell me if the smoke's getting thicker."
		],
		["Five coalheavers on the flats, then the Tall Stack in the northwest."],
		["Thicker. And warmer. It's coming from the east, from the Boiler. It never used to."],
		1700,
		5500,
		EPIC,
		4,
		[&"bottled_morning"]
	],
	&"ibb_1_rustjacks":
	[
		"Clocking In",
		IBB,
		[],
		[[KILL, &"rustjack", 8, "Rustjacks stopped"]],
		[
			"My grandmother's shift was the last. The machines stopped. Then they didn't.",
			"Rustjacks. They walk the yards with their wrenches, fixing things that aren't broken.",
			"And people. They try to fix people. Eight of them, please, before they fix me."
		],
		["Eight rustjacks in the yards of the Idle Works. Hard shells, short charges."],
		["Thank you. My arm was getting tightened. You don't want your arm tightened."],
		1800,
		5800,
		RARE,
		5,
		[]
	],
	&"ibb_2_foreman":
	[
		"The Foreman",
		IBB,
		[&"ibb_1_rustjacks"],
		[
			[EXPLORE, &"foreman", 1, "Reach the Foreman"],
			[KILL, &"riveter", 6, "Riveters stopped"],
			[KILL, &"idle_colossus", 3, "Idle colossi put down"]
		],
		[
			"There's a machine to the southeast the size of a hill. We call it the Foreman.",
			"It stopped mid-step. Grandmother said if you listened you could hear it counting.",
			"It's stopped counting. The big ones around it have started walking. See why."
		],
		["Southeast to the Foreman. Six riveters and three idle colossi."],
		["Counting down? From what? ...To what? I think I'd rather it was still counting up."],
		2000,
		6600,
		EPIC,
		5,
		[&"steam_tonic"]
	],
	&"senna_1_scaldlings":
	[
		"Boiling Over",
		SENNA,
		[],
		[[KILL, &"scaldling", 8, "Scaldlings cooled"]],
		[
			"Every needle on this hill has gone up. The kettles have noticed. They've got up.",
			"Scaldlings, we call them. They boil over and run at you, all spout and spite.",
			"Eight. Don't let them get behind you; they're hotter at the back."
		],
		["Eight scaldlings in the hot ground of Boilerheart. They come fast."],
		["Cooled. Good. I'll write it down: needle down a hair. The first time in years."],
		2100,
		6800,
		RARE,
		5,
		[]
	],
	&"senna_2_boiler":
	[
		"The Boiler",
		SENNA,
		[&"senna_1_scaldlings"],
		[
			[EXPLORE, &"boiler", 1, "Reach the Boiler"],
			[KILL, &"redline", 5, "Redlines broken"],
			[KILL, &"whistler", 5, "Whistlers silenced"]
		],
		[
			"East of here is the Boiler. The heart of the Reach. It's never been this hot.",
			"The gauges around it have gone past the red and kept going. The whistles won't stop.",
			"Break the gauges. Stop the whistles mid-scream. Then look at the firebox door."
		],
		["East to the Boiler. Five redlines, five whistlers: stop every scream."],
		[
			"Open? The firebox door was open? From the inside?",
			"Then the Makers aren't asleep in there. Somebody's stoking it. And it's not us."
		],
		2400,
		7600,
		EPIC,
		5,
		[&"boiler_draught"]
	],
}


func build_items(items: Dictionary[StringName, ItemData]) -> void:
	make_items(MATERIALS + POTIONS, items)
	var table: LootTable = LootTable.new()
	for id: StringName in DROPPED:
		table.entries.append(_builder.call(&"_entry", id, DROPPED[id]))
	save(table, "res://data/loot_tables/potions_brass.tres")


func build_enemies() -> void:
	make_patterns(PATTERNS)
	make_enemies(ENEMIES)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	var shop: ShopData = ShopData.new()
	shop.id = &"brass_merchant"
	shop.display_name = "Sprocket & Daughters"
	shop.greeting = "Everything's wound and oiled. If it ticks, it's meant to. Mostly."
	for id: StringName in STOCK + BrassItems.SHOP:
		shop.stock.append(items[id])
	save(shop, "res://data/shops/brass_merchant.tres")


## Gathering nodes, Orsa's forge, the apothecary's cauldron and Tam's workbench. Needs the
## forges of Haven and Hangwater.
func build_crafting(items: Dictionary[StringName, ItemData]) -> void:
	make_nodes(NODES, items)
	var pot: RecipeBook = _book(&"brass_cauldron", "Apothecary Vell's Cauldron", &"alchemy")
	pot.greeting = "Keep the lid on. Everything here wants to whistle."
	for def: Array in BREWS:
		pot.recipes.append(make_recipe(items, "brass_brew_", &"alchemy", def))
	save(pot, "res://data/crafting/brass_cauldron.tres")

	var forge: RecipeBook = _book(&"brass_forge", "Orsa's Forge", &"smithing")
	forge.greeting = "Galvan for things that bend. Obdurite for things that mustn't."
	forge.recipes.append_array(borrow_recipes("haven_forge", COMMON_FORGE))
	forge.recipes.append_array(borrow_recipes("tide_forge", TIDE_FORGE))
	for def: Array in SMELTING + TOOLS + BrassItems.RECIPES:
		forge.recipes.append(make_recipe(items, "brass_", &"smithing", def))
	save(forge, "res://data/crafting/brass_forge.tres")

	var bench: RecipeBook = _book(&"brass_workbench", "Tam's Workbench", &"leatherworking")
	bench.greeting = "Oilcloth on the left, hide on the right. Don't mix them up; they argue."
	for def: Array in BENCH + BrassItems.BENCH:
		bench.recipes.append(make_recipe(items, "brass_", &"leatherworking", def))
	save(bench, "res://data/crafting/brass_workbench.tres")


func build_quests(items: Dictionary[StringName, ItemData]) -> void:
	make_quests(QUESTS, items)


func _book(id: StringName, title: String, skill: StringName) -> RecipeBook:
	var book: RecipeBook = RecipeBook.new()
	book.id = id
	book.display_name = title
	book.skill = skill
	return book
