extends RefCounted
## What the three bosses of the Burrows drop (dungeon_gear.gd reads this): two
## four-piece sets and eight weapons, a hero's first themed gear.
##
## Balance: Gnawjaw and the Rootknot drop uncommon pieces, the Overburden rare
## ones. The full bonus comes at three pieces of four, since a hero outgrows the
## place quickly; the bonuses are about half of what the Hollow's sets give.

## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 69)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(14, 69)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"gnawjaw": "Gnawjaw",
	&"rootknot": "the Rootknot",
	&"overburden": "the Overburden",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"delver_helm":
	[
		"Delver's Helm",
		"HEAD",
		"RARE",
		[[&"defense", 3], [&"max_hp", 3]],
		"The lamp stays lit. Nobody asks how.",
		&"overburden"
	],
	&"delver_pauldrons":
	[
		"Delver's Pauldrons",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 2], [&"max_hp", 2]],
		"Dented by falling rock, mostly.",
		&"rootknot"
	],
	&"delver_jack":
	[
		"Delver's Jack",
		"CHEST",
		"RARE",
		[[&"defense", 5], [&"max_hp", 5]],
		"Straps for six tools. Five are missing.",
		&"overburden"
	],
	&"delver_boots":
	[
		"Delver's Boots",
		"FEET",
		"UNCOMMON",
		[[&"defense", 1], [&"move_speed", 0, 0.02]],
		"Chewed at the heels.",
		&"gnawjaw"
	],
	&"rootwoven_crown":
	[
		"Rootwoven Crown",
		"HEAD",
		"RARE",
		[[&"magic", 2], [&"max_mp", 4]],
		"It flowers when nobody looks.",
		&"overburden"
	],
	&"rootwoven_mantle":
	[
		"Rootwoven Mantle",
		"SHOULDERS",
		"UNCOMMON",
		[[&"magic", 1], [&"max_mp", 3]],
		"Warm as turned earth.",
		&"rootknot"
	],
	&"rootwoven_robe":
	[
		"Rootwoven Robe",
		"CHEST",
		"RARE",
		[[&"magic", 3], [&"max_mp", 6]],
		"Grown, not sewn.",
		&"overburden"
	],
	&"rootwoven_sandals":
	[
		"Rootwoven Sandals",
		"FEET",
		"UNCOMMON",
		[[&"max_mp", 4], [&"move_speed", 0, 0.02]],
		"They would rather stand still.",
		&"gnawjaw"
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"spoilbreaker":
	[
		"Spoilbreaker",
		&"hammer",
		"RARE",
		[[&"attack", 4], [&"defense", 2], [&"crit_multiplier", 0.1]],
		"A piece of the thing that fell, on a stick.",
		&"overburden"
	],
	&"gnawtooth":
	[
		"Gnawtooth",
		&"dagger",
		"UNCOMMON",
		[[&"attack", 3], [&"crit_chance", 0.04]],
		"One of many. It grew back.",
		&"gnawjaw"
	],
	&"pit_pike":
	[
		"Pit Pike",
		&"spear",
		"UNCOMMON",
		[[&"attack", 3], [&"move_speed", 0, 0.02]],
		"For testing the ceiling from a distance.",
		&"gnawjaw"
	],
	&"lodelight_wand":
	[
		"Lodelight Wand",
		&"wand",
		"RARE",
		[[&"shot", 3], [&"crit_chance", 0.03]],
		"It points at gold. It is usually right.",
		&"overburden"
	],
	&"dowsing_rod":
	[
		"Dowsing Rod",
		&"rod",
		"UNCOMMON",
		[[&"magic", 3], [&"max_mp", 6]],
		"Finds water, and things that drink it.",
		&"rootknot"
	],
	&"taproot_totem":
	[
		"Taproot Totem",
		&"totem",
		"UNCOMMON",
		[[&"magic", 3], [&"defense", 1], [&"max_hp", 3]],
		"Still holding on to something down there.",
		&"rootknot"
	],
}
## Bows and crossbows, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"rootbender":
	[
		"Rootbender",
		&"bow",
		"UNCOMMON",
		[[&"shot", 2], [&"crit_chance", 0.03], [&"max_hp", 2]],
		"Cut from the living root. It still pulls back.",
		&"rootknot"
	],
	&"propsplitter":
	[
		"Propsplitter",
		&"crossbow",
		"RARE",
		[[&"shot", 3], [&"max_hp", 5]],
		"It held up the roof until somebody needed it more.",
		&"overburden"
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"delver":
	[
		"Delver",
		&"",
		[&"delver_helm", &"delver_pauldrons", &"delver_jack", &"delver_boots"],
		[
			[2, [[&"max_hp", 6], [&"defense", 2]]],
			[
				3,
				[[&"crit_chance", 0.04]],
				{&"charged_power": 0.12},
				"Charged attacks hit 12% harder."
			],
		]
	],
	&"rootwoven":
	[
		"Rootwoven",
		&"",
		[&"rootwoven_crown", &"rootwoven_mantle", &"rootwoven_robe", &"rootwoven_sandals"],
		[
			[2, [[&"max_mp", 8], [&"max_hp", 5]]],
			[3, [[&"power", 0, 0.05]], {&"mana_regen": 0.2}, "Mana comes back 20% faster."],
		]
	],
}
