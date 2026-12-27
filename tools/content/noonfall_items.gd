extends RefCounted
## What the four bosses of Noonfall drop (dungeon_gear.gd reads this): two
## four-piece sets and eleven weapons, all epic and tier 4.
##
## Balance: for levels 29-30, a step past the Drain's.

const TIER: int = 4
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 433)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(8, 433)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"the_gaffer": "the Gaffer",
	&"lady_facet": "Lady Facet",
	&"the_last_spark": "the Last Spark",
	&"high_noon": "High Noon",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"furnaceguard_helm":
	[
		"Furnaceguard Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 27], [&"max_hp", 33]],
		"Smoked glass in the visor. You can look at the sun through it, once.",
		&"lady_facet",
	],
	&"furnaceguard_pauldrons":
	[
		"Furnaceguard Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 23], [&"attack", 7], [&"max_hp", 23]],
		"Iron, blacked at the furnace mouth, and dented where the bubbles burst.",
		&"the_gaffer",
	],
	&"furnaceguard_plate":
	[
		"Furnaceguard Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 48], [&"attack", 9], [&"max_hp", 46]],
		"Worn by whoever stands nearest the fire. In Shardrest that is a promotion.",
		&"high_noon",
	],
	&"furnaceguard_boots":
	[
		"Furnaceguard Boots",
		"FEET",
		"EPIC",
		[[&"defense", 24], [&"max_hp", 30]],
		"Soles three fingers thick. The glass is never as cool as it looks.",
		&"the_last_spark",
	],
	&"prismweave_circlet":
	[
		"Prismweave Circlet",
		"HEAD",
		"EPIC",
		[[&"magic", 10], [&"defense", 8], [&"max_mp", 27]],
		"A thin band with one clear stone. It throws a rainbow on whoever you talk to.",
		&"the_gaffer",
	],
	&"prismweave_mantle":
	[
		"Prismweave Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 10], [&"defense", 10], [&"max_hp", 22]],
		"Every thread is a different color, and every color is the same light.",
		&"lady_facet",
	],
	&"prismweave_robe":
	[
		"Prismweave Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 18], [&"defense", 27], [&"max_hp", 37]],
		"White in the dark. In the light, all of them at once.",
		&"high_noon",
	],
	&"prismweave_slippers":
	[
		"Prismweave Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 7], [&"defense", 11], [&"move_speed", 0, 0.05]],
		"They leave little colors where you stepped, for a breath or two.",
		&"the_last_spark",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"glass_edge":
	[
		"Glass Edge",
		&"sword",
		"EPIC",
		[[&"attack", 43], [&"crit_chance", 0.05], [&"max_hp", 28]],
		"Black glass, ground to an edge you could shave a shadow with.",
		&"lady_facet",
	],
	&"slag_axe":
	[
		"Slag Axe",
		&"axe",
		"EPIC",
		[[&"attack", 44], [&"crit_multiplier", 0.26]],
		"A lump of what went wrong at the furnace, on a handle. It went very wrong.",
		&"the_gaffer",
	],
	&"sunpike":
	[
		"Sunpike",
		&"spear",
		"EPIC",
		[[&"attack", 43], [&"crit_chance", 0.05], [&"crit_multiplier", 0.17]],
		"A splinter of the fall on a pole. The tip is still warm, and always will be.",
		&"high_noon",
	],
	&"glass_shiv":
	[
		"Glass Shiv",
		&"dagger",
		"EPIC",
		[[&"attack", 41], [&"crit_chance", 0.1], [&"crit_multiplier", 0.2]],
		"It breaks off in the wound. Then it grows back. Nobody knows how.",
		&"the_last_spark",
	],
	&"prism_rod":
	[
		"Prism Rod",
		&"rod",
		"EPIC",
		[[&"magic", 44], [&"max_mp", 32], [&"crit_chance", 0.04]],
		"Put one light in and seven come out, all of them cross.",
		&"lady_facet",
	],
	&"noon_staff":
	[
		"Noon Staff",
		&"staff",
		"EPIC",
		[[&"magic", 43], [&"max_mp", 32], [&"max_hp", 26]],
		"The top of it is exactly as bright as twelve o'clock.",
		&"high_noon",
	],
	&"spark_totem":
	[
		"Spark Totem",
		&"totem",
		"EPIC",
		[[&"magic", 42], [&"defense", 16], [&"max_hp", 34]],
		"A coal from the Spark's back, in a cage of bone. The spirits sit close to it, like dogs.",
		&"the_last_spark",
	],
	&"glass_hammer":
	[
		"Glass Hammer",
		&"hammer",
		"EPIC",
		[[&"attack", 44], [&"max_hp", 46], [&"defense", 10]],
		"It ought to break. It has broken everything else.",
		&"the_gaffer",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"ray_bow":
	[
		"Ray Bow",
		&"bow",
		"EPIC",
		[[&"shot", 22], [&"crit_chance", 0.07], [&"crit_multiplier", 0.2]],
		"Strung with a line of light that never quite goes out.",
		&"lady_facet",
	],
	&"facet_crossbow":
	[
		"Facet Crossbow",
		&"crossbow",
		"EPIC",
		[[&"shot", 22], [&"crit_multiplier", 0.36], [&"crit_chance", 0.04]],
		"Its bolts are cut like gems. They find the one soft spot and split there.",
		&"the_gaffer",
	],
	&"noon_wand":
	[
		"Wand of Noon",
		&"wand",
		"EPIC",
		[[&"shot", 22], [&"max_mp", 34], [&"crit_chance", 0.05]],
		"A sliver of the fall in a black handle. Point it away from your face.",
		&"high_noon",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"furnaceguard":
	[
		"Furnaceguard",
		&"",
		[
			&"furnaceguard_helm",
			&"furnaceguard_pauldrons",
			&"furnaceguard_plate",
			&"furnaceguard_boots"
		],
		[
			[2, [[&"max_hp", 61], [&"defense", 16]]],
			[
				3,
				[[&"attack", 0, 0.09]],
				{&"damage_taken": -0.08, &"charged_power": 0.12},
				"You take 8% less damage and charged attacks hit 12% harder.",
			],
		],
	],
	&"prismweave":
	[
		"Prismweave",
		&"",
		[&"prismweave_circlet", &"prismweave_mantle", &"prismweave_robe", &"prismweave_slippers"],
		[
			[2, [[&"max_mp", 46], [&"max_hp", 28]]],
			[
				3,
				[[&"power", 0, 0.1]],
				{&"skill_cooldown": -0.12, &"mana_regen": 0.12},
				"Skills are ready 12% sooner and mana comes back 12% faster.",
			],
		],
	],
}
