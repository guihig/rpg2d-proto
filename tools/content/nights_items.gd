extends RefCounted
## What the four bosses of the Hundred Nights drop (dungeon_gear.gd reads this): two four-piece
## sets and eleven weapons, all epic and tier 6.
##
## Balance: for levels 46-47, the Stormloft's flat stats x1.07, percents about x1.04: main
## stat about 98, between the Stormloft's (92) and what the land's raid at 50 should give.

const TIER: int = 6
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(16, 206)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(24, 206)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"unrisen_moon": "the Unrisen Moon",
	&"star_heron": "the Nine-Star Heron",
	&"late_comet": "the Late Comet",
	&"hundredth_night": "the Hundredth Night",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"evenguard_helm":
	[
		"Evenguard Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 60], [&"max_hp", 74]],
		"Night-blue, with a new moon for a crest. The sunwardens have the other half of the pair.",
		&"star_heron",
	],
	&"evenguard_pauldrons":
	[
		"Evenguard Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 52], [&"attack", 16], [&"max_hp", 52]],
		"Made to carry one end of a folded night. The other porter never came back from lunch.",
		&"late_comet",
	],
	&"evenguard_plate":
	[
		"Evenguard Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 106], [&"attack", 19], [&"max_hp", 102]],
		"Whoever shuts a gate on the night ought to be dressed for it. Cool to the touch, always.",
		&"hundredth_night",
	],
	&"evenguard_boots":
	[
		"Evenguard Boots",
		"FEET",
		"EPIC",
		[[&"defense", 54], [&"max_hp", 66]],
		"They make no sound after sunset. It took a hundred years for anyone to find that out.",
		&"unrisen_moon",
	],
	&"nightloom_hood":
	[
		"Nightloom Hood",
		"HEAD",
		"EPIC",
		[[&"magic", 22], [&"defense", 18], [&"max_mp", 60]],
		"Cut from the corner of a night nobody had signed for. Two of the stars still move.",
		&"unrisen_moon",
	],
	&"nightloom_mantle":
	[
		"Nightloom Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 22], [&"defense", 22], [&"max_hp", 49]],
		"It lies on your shoulders like the hour after supper.",
		&"late_comet",
	],
	&"nightloom_robe":
	[
		"Nightloom Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 41], [&"defense", 60], [&"max_hp", 82]],
		"A whole night, taken in at the waist. Look long enough and you can find the heron in it.",
		&"hundredth_night",
	],
	&"nightloom_slippers":
	[
		"Nightloom Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 16], [&"defense", 24], [&"move_speed", 0, 0.06]],
		"For coming downstairs in the dark without waking anybody.",
		&"star_heron",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"evening_edge":
	[
		"Evening Edge",
		&"sword",
		"EPIC",
		[[&"attack", 97], [&"crit_chance", 0.072], [&"max_hp", 61]],
		"The line between a day and a night, ground sharp. It has not been used in a century.",
		&"hundredth_night",
	],
	&"crescent_axe":
	[
		"Crescent Axe",
		&"axe",
		"EPIC",
		[[&"attack", 101], [&"crit_multiplier", 0.395]],
		"A sliver off the moon's dark side, on a handle. It is heavier when the moon is full.",
		&"unrisen_moon",
	],
	&"heron_bill":
	[
		"Heron Bill",
		&"spear",
		"EPIC",
		[[&"attack", 97], [&"crit_chance", 0.072], [&"crit_multiplier", 0.25]],
		"It waits a long time and then it is already over. There is a star at the point.",
		&"star_heron",
	],
	&"minute_hand":
	[
		"Minute Hand",
		&"dagger",
		"EPIC",
		[[&"attack", 93], [&"crit_chance", 0.144], [&"crit_multiplier", 0.3]],
		"Off the clock on the Long Platform. It was pointing at you when it stopped.",
		&"late_comet",
	],
	&"comet_rod":
	[
		"Comet Rod",
		&"rod",
		"EPIC",
		[[&"magic", 101], [&"max_mp", 72], [&"crit_chance", 0.06]],
		"A splinter of ice from very far out. Spells leave it in a hurry.",
		&"late_comet",
	],
	&"mooncrook":
	[
		"Mooncrook",
		&"staff",
		"EPIC",
		[[&"magic", 97], [&"max_mp", 72], [&"max_hp", 57]],
		"Clerks hook the moon down with it to count the craters. All present, last time.",
		&"unrisen_moon",
	],
	&"night_totem":
	[
		"Small Night on a Stick",
		&"totem",
		"EPIC",
		[[&"magic", 94], [&"defense", 36], [&"max_hp", 76]],
		"One of the short summer ones. The spirits come out as soon as you hold it up.",
		&"hundredth_night",
	],
	&"moonfall":
	[
		"Moonfall",
		&"hammer",
		"EPIC",
		[[&"attack", 101], [&"max_hp", 102], [&"defense", 22]],
		"A moon that was being kept as a spare. Mind your feet; mind everybody's feet.",
		&"unrisen_moon",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"nine_star_bow":
	[
		"Nine-Star Bow",
		&"bow",
		"EPIC",
		[[&"shot", 49], [&"crit_chance", 0.108], [&"crit_multiplier", 0.3]],
		"Join up the stars on it and you get a bow. That is how it was made.",
		&"star_heron",
	],
	&"departure_crossbow":
	[
		"Departure Crossbow",
		&"crossbow",
		"EPIC",
		[[&"shot", 49], [&"crit_multiplier", 0.54], [&"crit_chance", 0.06]],
		"It says LATE on the stock in very small gold letters. The bolts never are.",
		&"late_comet",
	],
	&"wishing_wand":
	[
		"Wishing Wand",
		&"wand",
		"EPIC",
		[[&"shot", 49], [&"max_mp", 76], [&"crit_chance", 0.072]],
		"A fallen star with something to hold it by. It grants the kind of wish that flies.",
		&"star_heron",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"evenguard":
	[
		"Evenguard",
		&"",
		[&"evenguard_helm", &"evenguard_pauldrons", &"evenguard_plate", &"evenguard_boots"],
		[
			[2, [[&"max_hp", 136], [&"defense", 36]]],
			[
				3,
				[[&"attack", 0, 0.125]],
				{&"damage_taken": -0.1, &"unhurt_foes": 0.25},
				"You take 10% less damage and hit unhurt enemies 25% harder.",
			],
		],
	],
	&"nightloom":
	[
		"Nightloom",
		&"",
		[&"nightloom_hood", &"nightloom_mantle", &"nightloom_robe", &"nightloom_slippers"],
		[
			[2, [[&"max_mp", 102], [&"max_hp", 61]]],
			[
				3,
				[[&"power", 0, 0.135]],
				{&"skill_cooldown": -0.15, &"far_foes": 0.12},
				"Skills are ready 15% sooner and you hit far enemies 12% harder.",
			],
		],
	],
}
