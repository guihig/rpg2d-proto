extends RefCounted
## What the four bosses of the Hourglass Tombs drop (dungeon_gear.gd reads this): three
## five-piece sets, ten weapons and the King's cape, all epic and tier 2. The King of
## Hours also has the Amberlands' first legendaries, one weapon for each class, with a
## small weight (LEGENDS).
##
## Balance: pieces are on par with the land's other epics (amber_items.gd). The sets
## are the strongest so far, by a little.

const TIER: int = 2
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 112)
## The same for RANGED and LEGENDS.
const RANGED_ICONS: Vector2i = Vector2i(10, 111)
const LEGEND_ICONS: Vector2i = Vector2i(8, 112)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"sunroller": "the Sunroller",
	&"glasswright": "the Glasswright",
	&"wrapped_captain": "the Wrapped Captain",
	&"king_of_hours": "the King of Hours",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"tombguard_helm":
	[
		"Tombguard Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 8], [&"max_hp", 10]],
		"The stripes count the kings it outlived.",
		&"glasswright"
	],
	&"tombguard_pauldrons":
	[
		"Tombguard Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 7], [&"attack", 2], [&"max_hp", 6]],
		"Beaten thin, and still nobody got past.",
		&"king_of_hours"
	],
	&"tombguard_plate":
	[
		"Tombguard Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 14], [&"attack", 2], [&"max_hp", 15]],
		"Linen, gold, linen, gold. Forty layers.",
		&"king_of_hours"
	],
	&"tombguard_greaves":
	[
		"Tombguard Greaves",
		"LEGS",
		"EPIC",
		[[&"defense", 8], [&"max_hp", 10]],
		"They stood three hundred years. Their knees are fine.",
		&"wrapped_captain"
	],
	&"tombguard_sandals":
	[
		"Tombguard Sandals",
		"FEET",
		"EPIC",
		[[&"defense", 6], [&"max_hp", 10]],
		"Worn down on one side, where the door was.",
		&"sunroller"
	],
	&"scarabhide_hood":
	[
		"Scarabhide Hood",
		"HEAD",
		"EPIC",
		[[&"crit_chance", 0.06], [&"crit_multiplier", 0.18]],
		"The feelers move on their own. Mostly.",
		&"glasswright"
	],
	&"scarabhide_spaulders":
	[
		"Scarabhide Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 5], [&"crit_chance", 0.05]],
		"Two wing cases that never opened.",
		&"king_of_hours"
	],
	&"scarabhide_jerkin":
	[
		"Scarabhide Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 8], [&"attack", 3], [&"crit_chance", 0.05]],
		"Polished by something that only had sand.",
		&"king_of_hours"
	],
	&"scarabhide_leggings":
	[
		"Scarabhide Leggings",
		"LEGS",
		"EPIC",
		[[&"defense", 5], [&"crit_chance", 0.03], [&"max_hp", 7]],
		"They click when you hurry.",
		&"wrapped_captain"
	],
	&"scarabhide_boots":
	[
		"Scarabhide Boots",
		"FEET",
		"EPIC",
		[[&"defense", 4], [&"move_speed", 0, 0.07]],
		"For rolling away, or being rolled.",
		&"sunroller"
	],
	&"hourkeeper_cowl":
	[
		"Hourkeeper Cowl",
		"HEAD",
		"EPIC",
		[[&"magic", 4], [&"max_mp", 14]],
		"You will know when it is time.",
		&"glasswright"
	],
	&"hourkeeper_mantle":
	[
		"Hourkeeper Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 4], [&"max_mp", 12]],
		"Twelve gems. One goes dark every hour.",
		&"king_of_hours"
	],
	&"hourkeeper_robe":
	[
		"Hourkeeper Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 7], [&"defense", 5], [&"max_hp", 12]],
		"The sand down the front never reaches the hem.",
		&"king_of_hours"
	],
	&"hourkeeper_leggings":
	[
		"Hourkeeper Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 3], [&"defense", 4], [&"max_hp", 6]],
		"Cut for someone who sat a great deal.",
		&"wrapped_captain"
	],
	&"hourkeeper_slippers":
	[
		"Hourkeeper Slippers",
		"FEET",
		"EPIC",
		[[&"max_mp", 12], [&"move_speed", 0, 0.05]],
		"You arrive a moment before you left.",
		&"sunroller"
	],
	&"last_hour_cape":
	[
		"Cape of the Last Hour",
		"CLOAK",
		"EPIC",
		[[&"defense", 6], [&"max_hp", 14], [&"crit_chance", 0.02]],
		"He was saving it for later.",
		&"king_of_hours"
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"sunroller_maul":
	[
		"Little Sun",
		&"hammer",
		"EPIC",
		[[&"attack", 12], [&"max_hp", 14]],
		"It pushed this up every morning. Your turn.",
		&"sunroller"
	],
	&"scarab_fang":
	[
		"Scarab Fang",
		&"dagger",
		"EPIC",
		[[&"attack", 10], [&"crit_chance", 0.09], [&"crit_multiplier", 0.1]],
		"The beetle on the guard is not decoration.",
		&"sunroller"
	],
	&"glassblowers_staff":
	[
		"Glassblower's Staff",
		&"staff",
		"EPIC",
		[[&"magic", 11], [&"crit_chance", 0.06], [&"max_mp", 6]],
		"Breathe out slowly.",
		&"glasswright"
	],
	&"shard_wand":
	[
		"Shard Wand",
		&"wand",
		"EPIC",
		[[&"shot", 7], [&"crit_chance", 0.07]],
		"It was a window once, with a view.",
		&"glasswright"
	],
	&"captains_sickle":
	[
		"Captain's Sickle",
		&"sword",
		"EPIC",
		[[&"attack", 12], [&"crit_chance", 0.05], [&"max_hp", 6]],
		"He never sheathed it. There was never a relief.",
		&"wrapped_captain"
	],
	&"burial_spear":
	[
		"Burial Spear",
		&"spear",
		"EPIC",
		[[&"attack", 11], [&"defense", 4], [&"max_hp", 8]],
		"Set at the door, point up, in case.",
		&"wrapped_captain"
	],
	&"scepter_of_hours":
	[
		"Scepter of Hours",
		&"rod",
		"EPIC",
		[[&"magic", 11], [&"max_mp", 20]],
		"Turn it over and somebody wakes.",
		&"king_of_hours"
	],
	&"ancestor_jar":
	[
		"Ancestor Jar",
		&"totem",
		"EPIC",
		[[&"magic", 11], [&"defense", 5], [&"max_hp", 14]],
		"Grandfather has opinions.",
		&"king_of_hours"
	],
}
## Bows and crossbows, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"glass_recurve":
	[
		"Glass Recurve",
		&"bow",
		"EPIC",
		[[&"shot", 7], [&"crit_chance", 0.08]],
		"It should shatter. It is as surprised as you are.",
		&"glasswright"
	],
	&"tomb_sealer":
	[
		"Tomb Sealer",
		&"crossbow",
		"EPIC",
		[[&"shot", 7], [&"crit_multiplier", 0.2], [&"max_hp", 10]],
		"Built into a wall, facing the door.",
		&"wrapped_captain"
	],
}
## The land's legendaries, in the format of WEAPONS and then [class, specials, text]
## as in weapon_content.gd. They belong to the class's legendary set
## (legendary_sets.gd).
const LEGENDS: Dictionary[StringName, Array] = {
	&"noonbreaker":
	[
		"Noonbreaker",
		&"axe",
		"LEGENDARY",
		[[&"attack", 14], [&"crit_multiplier", 0.35], [&"max_hp", 14]],
		"The day has two halves because of this.",
		&"king_of_hours",
		&"warrior",
		{&"charged_power": 0.2, &"charge_time": -0.15},
		"Charged attacks hit 20% harder and are ready 15% sooner."
	],
	&"horizons_edge":
	[
		"Horizon's Edge",
		&"spear",
		"LEGENDARY",
		[[&"attack", 13], [&"crit_chance", 0.08], [&"move_speed", 0, 0.04]],
		"However far you throw it, it lands a little farther.",
		&"king_of_hours",
		&"ranger",
		{&"extra_shots": 1.0, &"dodge_cooldown": -0.1},
		"Basic attacks shoot one more arrow. Dodges are ready 10% sooner."
	],
	&"glass_meridian":
	[
		"Glass Meridian",
		&"staff",
		"LEGENDARY",
		[[&"magic", 14], [&"max_mp", 14], [&"crit_chance", 0.06]],
		"Every hour is in there somewhere. Don't shake it.",
		&"king_of_hours",
		&"mage",
		{&"skill_cooldown": -0.15, &"charged_power": 0.15},
		"Skills are ready 15% sooner and charged attacks hit 15% harder."
	],
	&"minutes_mercy":
	[
		"Minute's Mercy",
		&"dagger",
		"LEGENDARY",
		[[&"attack", 12], [&"crit_chance", 0.1], [&"crit_multiplier", 0.2]],
		"It gives you one. It gives them less.",
		&"king_of_hours",
		&"rogue",
		{&"attack_speed": 0.12, &"heal_on_kill": 0.03},
		"Melee attacks are 12% faster. Kills heal 3% of your health."
	],
	&"procession":
	[
		"Procession",
		&"rod",
		"LEGENDARY",
		[[&"magic", 13], [&"max_mp", 22]],
		"They were buried with him. They would rather follow you.",
		&"king_of_hours",
		&"summoner",
		{&"extra_minions": 1.0, &"minion_power": 0.1},
		"You can hold one more spirit, and spirits deal 10% more damage."
	],
	&"oldest_rain":
	[
		"The Oldest Rain",
		&"totem",
		"LEGENDARY",
		[[&"magic", 13], [&"defense", 6], [&"max_hp", 18]],
		"The desert remembers one storm. This remembers the desert.",
		&"king_of_hours",
		&"druid",
		{&"bloom_heal": 0.4, &"charged_power": 0.15},
		"Bloom heals 40% more and charged attacks hit 15% harder."
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"tombguard":
	[
		"Tombguard",
		&"",
		[
			&"tombguard_helm",
			&"tombguard_pauldrons",
			&"tombguard_plate",
			&"tombguard_greaves",
			&"tombguard_sandals"
		],
		[
			[2, [[&"max_hp", 20], [&"defense", 6]]],
			[
				4,
				[[&"attack", 0, 0.08]],
				{&"damage_taken": -0.12, &"charged_power": 0.1},
				"You take 12% less damage and charged attacks hit 10% harder."
			],
		]
	],
	&"scarabhide":
	[
		"Scarabhide",
		&"",
		[
			&"scarabhide_hood",
			&"scarabhide_spaulders",
			&"scarabhide_jerkin",
			&"scarabhide_leggings",
			&"scarabhide_boots"
		],
		[
			[2, [[&"crit_chance", 0.06], [&"max_hp", 14]]],
			[
				4,
				[[&"crit_multiplier", 0.35]],
				{&"dodge_cooldown": -0.2, &"attack_speed": 0.06},
				"Dodges are ready 20% sooner and melee attacks are 6% faster."
			],
		]
	],
	&"hourkeeper":
	[
		"Hourkeeper",
		&"",
		[
			&"hourkeeper_cowl",
			&"hourkeeper_mantle",
			&"hourkeeper_robe",
			&"hourkeeper_leggings",
			&"hourkeeper_slippers"
		],
		[
			[2, [[&"max_mp", 18], [&"power", 0, 0.06]]],
			[
				4,
				[[&"max_hp", 16]],
				{&"skill_cooldown": -0.18, &"charge_time": -0.1},
				"Skills are ready 18% sooner and charged attacks 10% sooner."
			],
		]
	],
}
