extends RefCounted
## What the three bosses of the Drowned Belfry drop (dungeon_gear.gd reads this): two
## four-piece sets and eleven weapons, all tier 1.
##
## Balance: Old Clapperclaw and the Drowned Organist drop rare pieces, the Thirteenth
## Bell epic ones, on par with the raid's (heart_items.gd). Three pieces of a set give
## its full bonus.

## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 167)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(8, 167)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"clapperclaw": "Old Clapperclaw",
	&"drowned_organist": "the Drowned Organist",
	&"thirteenth_bell": "the Thirteenth Bell",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"deepdiver_helm":
	[
		"Deepdiver Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 5], [&"max_hp", 8]],
		"One window. You see less, and mind less.",
		&"thirteenth_bell",
	],
	&"deepdiver_pauldrons":
	[
		"Deepdiver Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 4], [&"max_hp", 4]],
		"Riveted by somebody who had to go down in them.",
		&"drowned_organist",
	],
	&"deepdiver_suit":
	[
		"Deepdiver Suit",
		"CHEST",
		"EPIC",
		[[&"defense", 9], [&"max_hp", 12]],
		"Canvas, brass, and a patch where it mattered.",
		&"thirteenth_bell",
	],
	&"deepdiver_boots":
	[
		"Deepdiver Boots",
		"FEET",
		"RARE",
		[[&"defense", 3], [&"max_hp", 5]],
		"Twenty pounds each. The sea floor has opinions.",
		&"clapperclaw",
	],
	&"evensong_veil":
	[
		"Evensong Veil",
		"HEAD",
		"EPIC",
		[[&"magic", 3], [&"max_mp", 8]],
		"The hymn is stitched inside, for the last verse.",
		&"thirteenth_bell",
	],
	&"evensong_mantle":
	[
		"Evensong Mantle",
		"SHOULDERS",
		"RARE",
		[[&"magic", 2], [&"max_hp", 3]],
		"It moves a little when somebody sings.",
		&"clapperclaw",
	],
	&"evensong_robe":
	[
		"Evensong Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 5], [&"defense", 3], [&"max_mp", 8]],
		"Still pressed. Nobody knows by whom.",
		&"thirteenth_bell",
	],
	&"evensong_slippers":
	[
		"Evensong Slippers",
		"FEET",
		"RARE",
		[[&"max_mp", 5], [&"move_speed", 0, 0.03]],
		"Made for arriving late and not being heard.",
		&"drowned_organist",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"clapper_maul":
	[
		"Clapper Maul",
		&"axe",
		"RARE",
		[[&"attack", 6], [&"max_hp", 4]],
		"It used to hang inside something. Now it swings outside.",
		&"clapperclaw",
	],
	&"urchin_spike":
	[
		"Urchin Spike",
		&"dagger",
		"RARE",
		[[&"attack", 5], [&"crit_chance", 0.05]],
		"Hold it by the end that isn't.",
		&"clapperclaw",
	],
	&"bellhook_pike":
	[
		"Bellhook Pike",
		&"spear",
		"RARE",
		[[&"attack", 5], [&"defense", 2]],
		"For catching a rope that has already left.",
		&"clapperclaw",
	],
	&"coral_baton":
	[
		"Coral Baton",
		&"rod",
		"RARE",
		[[&"magic", 5], [&"max_mp", 7]],
		"The choir still starts when it comes down.",
		&"drowned_organist",
	],
	&"low_pipe":
	[
		"The Low Pipe",
		&"totem",
		"RARE",
		[[&"magic", 5], [&"max_hp", 7]],
		"You don't hear it. Your teeth do.",
		&"drowned_organist",
	],
	&"tuning_fork":
	[
		"Tuning Fork",
		&"staff",
		"RARE",
		[[&"magic", 6], [&"crit_chance", 0.02]],
		"Struck once, a hundred years ago. Listen.",
		&"drowned_organist",
	],
	&"last_peal":
	[
		"Last Peal",
		&"sword",
		"EPIC",
		[[&"attack", 8], [&"crit_chance", 0.03], [&"max_hp", 6]],
		"Cast from the piece that never came down.",
		&"thirteenth_bell",
	],
	&"undertone":
	[
		"Undertone",
		&"staff",
		"EPIC",
		[[&"magic", 8], [&"max_mp", 10]],
		"The note under the note.",
		&"thirteenth_bell",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"ropewalk_bow":
	[
		"Ropewalk Bow",
		&"bow",
		"RARE",
		[[&"shot", 3], [&"crit_chance", 0.03]],
		"Strung with bell rope. It rings when it misses.",
		&"clapperclaw",
	],
	&"divers_arbalest":
	[
		"Diver's Arbalest",
		&"crossbow",
		"EPIC",
		[[&"shot", 4], [&"crit_multiplier", 0.15], [&"defense", 2]],
		"Works as well wet. Works only wet.",
		&"thirteenth_bell",
	],
	&"vox_humana":
	[
		"Vox Humana",
		&"wand",
		"RARE",
		[[&"shot", 3], [&"max_mp", 6]],
		"One small pipe, with somebody's voice in it.",
		&"drowned_organist",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"deepdiver":
	[
		"Deepdiver",
		&"",
		[&"deepdiver_helm", &"deepdiver_pauldrons", &"deepdiver_suit", &"deepdiver_boots"],
		[
			[2, [[&"max_hp", 10], [&"defense", 2]]],
			[
				3,
				[[&"attack", 0, 0.05]],
				{&"damage_taken": -0.08},
				"You take 8% less damage.",
			],
		],
	],
	&"evensong":
	[
		"Evensong",
		&"",
		[&"evensong_veil", &"evensong_mantle", &"evensong_robe", &"evensong_slippers"],
		[
			[2, [[&"max_mp", 12], [&"max_hp", 6]]],
			[
				3,
				[[&"power", 0, 0.05]],
				{&"mana_regen": 0.25, &"skill_cooldown": -0.06},
				"Mana comes back 25% faster and skills are ready 6% sooner.",
			],
		],
	],
}
