extends RefCounted
## What the three bosses of the Unsinkable drop (dungeon_gear.gd reads this): two
## four-piece sets and eleven weapons, all epic and tier 4.
##
## Balance: for levels 25-26, a step past the best of the open Undertide (tide_items.gd).

const TIER: int = 4
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 385)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(8, 385)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"old_clinker": "Old Clinker",
	&"madame_encore": "Madame Encore",
	&"captain_who_stayed": "the Captain Who Stayed",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"boilerplate_helm":
	[
		"Boilerplate Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 24], [&"max_hp", 30]],
		"The needle on it has been in the red since you put it on.",
		&"old_clinker",
	],
	&"boilerplate_pauldrons":
	[
		"Boilerplate Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 21], [&"attack", 6], [&"max_hp", 21]],
		"Guaranteed not to buckle. The guarantee is signed by a ghost.",
		&"captain_who_stayed",
	],
	&"boilerplate_plate":
	[
		"Boilerplate Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 44], [&"attack", 8], [&"max_hp", 42]],
		"Riveted by somebody who was paid by the rivet.",
		&"captain_who_stayed",
	],
	&"boilerplate_boots":
	[
		"Boilerplate Boots",
		"FEET",
		"EPIC",
		[[&"defense", 22], [&"max_hp", 28]],
		"They clang down the stairs a moment before you do.",
		&"madame_encore",
	],
	&"encore_circlet":
	[
		"Encore Circlet",
		"HEAD",
		"EPIC",
		[[&"magic", 9], [&"defense", 7], [&"max_mp", 25]],
		"Hold for applause. Hold. Hold.",
		&"madame_encore",
	],
	&"encore_mantle":
	[
		"Encore Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 9], [&"defense", 9], [&"max_hp", 20]],
		"Somebody threw roses. It kept the thorns, for the next review.",
		&"old_clinker",
	],
	&"encore_gown":
	[
		"Encore Gown",
		"CHEST",
		"EPIC",
		[[&"magic", 16], [&"defense", 25], [&"max_hp", 34]],
		"It takes four people to get into it, and one good line to get out.",
		&"captain_who_stayed",
	],
	&"encore_slippers":
	[
		"Encore Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 6], [&"defense", 11], [&"move_speed", 0, 0.05]],
		"One more turn around the floor. It's only slightly under water.",
		&"madame_encore",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"dress_sword":
	[
		"Dress Sword",
		&"sword",
		"EPIC",
		[[&"attack", 39], [&"crit_chance", 0.05], [&"max_hp", 26]],
		"For weddings, parades, and pointing at icebergs.",
		&"captain_who_stayed",
	],
	&"ice_warning":
	[
		"Ice Warning",
		&"axe",
		"EPIC",
		[[&"attack", 40], [&"crit_multiplier", 0.24]],
		"It was read, initialed, and put in a drawer.",
		&"old_clinker",
	],
	&"full_ahead":
	[
		"Full Ahead",
		&"hammer",
		"EPIC",
		[[&"attack", 40], [&"max_hp", 42], [&"defense", 9]],
		"The lever is stuck. It has always been a very confident lever.",
		&"old_clinker",
	],
	&"last_boathook":
	[
		"The Last Boathook",
		&"spear",
		"EPIC",
		[[&"attack", 39], [&"crit_chance", 0.05], [&"crit_multiplier", 0.15]],
		"There was room for one more. It has never forgiven itself.",
		&"captain_who_stayed",
	],
	&"fish_knife":
	[
		"First-Class Fish Knife",
		&"dagger",
		"EPIC",
		[[&"attack", 37], [&"crit_chance", 0.1], [&"crit_multiplier", 0.18]],
		"Outermost on the left. Get it wrong and the whole table turns to look.",
		&"madame_encore",
	],
	&"high_note":
	[
		"The High Note",
		&"staff",
		"EPIC",
		[[&"magic", 40], [&"max_mp", 30], [&"crit_chance", 0.04]],
		"Every glass in the room would like you to stop.",
		&"madame_encore",
	],
	&"conductors_baton":
	[
		"Conductor's Baton",
		&"rod",
		"EPIC",
		[[&"magic", 39], [&"max_mp", 30], [&"max_hp", 24]],
		"They'll come in when you point. They always come in when you point.",
		&"madame_encore",
	],
	&"engine_cat":
	[
		"Engine-Room Cat",
		&"totem",
		"EPIC",
		[[&"magic", 38], [&"defense", 14], [&"max_hp", 32]],
		"It knew. It had moved its kittens to the lifeboat by Thursday.",
		&"old_clinker",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"cello_bow":
	[
		"Cello Bow",
		&"bow",
		"EPIC",
		[[&"shot", 20], [&"crit_chance", 0.07], [&"crit_multiplier", 0.18]],
		"It gives you one long low note, and then the other fellow gives you his.",
		&"madame_encore",
	],
	&"unanswered_flare":
	[
		"Unanswered Flare",
		&"crossbow",
		"EPIC",
		[[&"shot", 20], [&"crit_multiplier", 0.34], [&"crit_chance", 0.04]],
		"White means help. Somebody across the water thought it was a party.",
		&"old_clinker",
	],
	&"champagne_flute":
	[
		"Champagne Flute",
		&"wand",
		"EPIC",
		[[&"shot", 20], [&"max_mp", 32], [&"crit_chance", 0.05]],
		"The bubbles are still going up. They've a long way to go.",
		&"captain_who_stayed",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"boilerplate":
	[
		"Boilerplate",
		&"",
		[&"boilerplate_helm", &"boilerplate_pauldrons", &"boilerplate_plate", &"boilerplate_boots"],
		[
			[2, [[&"max_hp", 55], [&"defense", 14]]],
			[
				3,
				[[&"attack", 0, 0.08]],
				{&"damage_taken": -0.08, &"charged_power": 0.12},
				"You take 8% less damage and charged attacks hit 12% harder.",
			],
		],
	],
	&"encore":
	[
		"Encore",
		&"",
		[&"encore_circlet", &"encore_mantle", &"encore_gown", &"encore_slippers"],
		[
			[2, [[&"max_mp", 42], [&"max_hp", 26]]],
			[
				3,
				[[&"power", 0, 0.09]],
				{&"skill_cooldown": -0.12, &"mana_regen": 0.12},
				"Skills are ready 12% sooner and mana comes back 12% faster.",
			],
		],
	],
}
