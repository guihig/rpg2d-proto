extends RefCounted
## What the three bosses of the Honeyed Door drop (dungeon_gear.gd reads this): two
## four-piece sets and eleven weapons, all tier 2.
##
## Balance: the first gear of tier 2 a hero of the Greenmaw meets (levels 9-10), so a
## little under the Sunken Cistern's (cistern_items.gd): the lieutenants drop rare
## pieces, the Humming Queen epic ones. Three pieces of a set give its full bonus.

const TIER: int = 2
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 234)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(8, 234)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"waxwright": "the Waxwright",
	&"sugarpaw": "Sugarpaw",
	&"humming_queen": "the Humming Queen",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"combplate_helm":
	[
		"Combplate Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 7], [&"max_hp", 8]],
		"Six sides, and every one of them faces you.",
		&"humming_queen",
	],
	&"combplate_pauldrons":
	[
		"Combplate Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 5], [&"max_hp", 5]],
		"Still sticky. That is what holds them on.",
		&"sugarpaw",
	],
	&"combplate_plate":
	[
		"Combplate Cuirass",
		"CHEST",
		"EPIC",
		[[&"defense", 12], [&"attack", 2], [&"max_hp", 12]],
		"Ten thousand small rooms, all of them empty, all of them yours.",
		&"humming_queen",
	],
	&"combplate_boots":
	[
		"Combplate Boots",
		"FEET",
		"RARE",
		[[&"defense", 4], [&"max_hp", 6]],
		"They leave little hexagons.",
		&"waxwright",
	],
	&"vigil_crown":
	[
		"Vigil Crown",
		"HEAD",
		"EPIC",
		[[&"magic", 4], [&"max_mp", 10]],
		"Five candles. It is polite to keep your head up.",
		&"humming_queen",
	],
	&"vigil_mantle":
	[
		"Vigil Mantle",
		"SHOULDERS",
		"RARE",
		[[&"magic", 3], [&"max_hp", 4]],
		"Dripped, not sewn.",
		&"waxwright",
	],
	&"vigil_robe":
	[
		"Vigil Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 6], [&"defense", 4], [&"max_hp", 10]],
		"She wore it to wait up for someone. It has had practice.",
		&"humming_queen",
	],
	&"vigil_slippers":
	[
		"Vigil Slippers",
		"FEET",
		"RARE",
		[[&"max_mp", 7], [&"move_speed", 0, 0.04]],
		"For walking a dark hall without waking the hall.",
		&"sugarpaw",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"combcleaver":
	[
		"Combcleaver",
		&"axe",
		"RARE",
		[[&"attack", 8], [&"max_hp", 8]],
		"It was a paddle until he bit the end off.",
		&"sugarpaw",
	],
	&"sweet_tooth":
	[
		"Sweet Tooth",
		&"dagger",
		"RARE",
		[[&"attack", 7], [&"crit_chance", 0.06]],
		"His last one. Do not lick it.",
		&"sugarpaw",
	],
	&"honeyed_idol":
	[
		"Honeyed Idol",
		&"totem",
		"RARE",
		[[&"magic", 7], [&"max_hp", 12]],
		"He prayed to the pot, and the pot was always full.",
		&"sugarpaw",
	],
	&"long_taper":
	[
		"Long Taper",
		&"staff",
		"RARE",
		[[&"magic", 8], [&"max_mp", 8]],
		"Burns at both ends if you hold it wrong.",
		&"waxwright",
	],
	&"wick_rod":
	[
		"Wick Rod",
		&"rod",
		"RARE",
		[[&"magic", 7], [&"max_mp", 12]],
		"Snuff it and somebody sighs.",
		&"waxwright",
	],
	&"queensting":
	[
		"Queensting",
		&"spear",
		"EPIC",
		[[&"attack", 9], [&"crit_chance", 0.05], [&"max_hp", 6]],
		"She only gets to use it once. You may use it as often as you like.",
		&"humming_queen",
	],
	&"royal_decree":
	[
		"Royal Decree",
		&"sword",
		"EPIC",
		[[&"attack", 10], [&"crit_chance", 0.03], [&"max_hp", 10]],
		"Signed in wax, delivered by hand.",
		&"humming_queen",
	],
	&"amber_hour":
	[
		"The Amber Hour",
		&"staff",
		"EPIC",
		[[&"magic", 10], [&"max_mp", 14]],
		"The last light of an afternoon, kept in a jar and then on a stick.",
		&"humming_queen",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"dronestring":
	[
		"Dronestring",
		&"bow",
		"RARE",
		[[&"shot", 5], [&"crit_chance", 0.05]],
		"One low note. The arrow is almost an afterthought.",
		&"waxwright",
	],
	&"swarmcaster":
	[
		"Swarmcaster",
		&"crossbow",
		"RARE",
		[[&"shot", 5], [&"max_hp", 8]],
		"Shake before use.",
		&"sugarpaw",
	],
	&"humming_wand":
	[
		"Humming Wand",
		&"wand",
		"EPIC",
		[[&"shot", 6], [&"max_mp", 10]],
		"It knows one song, and so, soon, will you.",
		&"humming_queen",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"combplate":
	[
		"Combplate",
		&"",
		[&"combplate_helm", &"combplate_pauldrons", &"combplate_plate", &"combplate_boots"],
		[
			[2, [[&"max_hp", 12], [&"defense", 4]]],
			[
				3,
				[[&"attack", 0, 0.05]],
				{&"damage_taken": -0.06, &"heal_on_kill": 0.02},
				"You take 6% less damage and kills heal 2% of your health.",
			],
		],
	],
	&"vigil":
	[
		"Vigil",
		&"",
		[&"vigil_crown", &"vigil_mantle", &"vigil_robe", &"vigil_slippers"],
		[
			[2, [[&"max_mp", 14], [&"max_hp", 8]]],
			[
				3,
				[[&"power", 0, 0.05]],
				{&"charge_time": -0.1, &"mana_regen": 0.15},
				"Charged attacks are ready 10% sooner and mana comes back 15% faster.",
			],
		],
	],
}
