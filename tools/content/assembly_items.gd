extends RefCounted
## What the three bosses of the Assembly drop (dungeon_gear.gd reads this): two four-piece
## sets and eleven weapons, all epic and tier 5.
##
## Balance: for levels 33-34, the Chrysalis's numbers x1.55 on weapons, x1.5 on other flat
## stats and a fifth more on percents: a step past the Brass Reach's own epics.

const TIER: int = 5
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 486)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(8, 486)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"mother_press": "Mother Press",
	&"the_timekeeper": "the Timekeeper",
	&"the_prototype": "the Prototype",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"pressguard_helm":
	[
		"Pressguard Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 38], [&"max_hp", 46]],
		"A face plate stamped in one blow. Mother Press made a great many; she liked this one.",
		&"the_timekeeper",
	],
	&"pressguard_pauldrons":
	[
		"Pressguard Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 33], [&"attack", 9], [&"max_hp", 33]],
		"Offcuts from the big die, riveted on. They still have the shape of what was cut out.",
		&"mother_press",
	],
	&"pressguard_plate":
	[
		"Pressguard Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 69], [&"attack", 12], [&"max_hp", 66]],
		"Built for the first machine, which never grew into it. You might.",
		&"the_prototype",
	],
	&"pressguard_boots":
	[
		"Pressguard Boots",
		"FEET",
		"EPIC",
		[[&"defense", 34], [&"max_hp", 44]],
		"Iron toes, for standing under things that come down.",
		&"the_prototype",
	],
	&"blueprint_hood":
	[
		"Blueprint Hood",
		"HEAD",
		"EPIC",
		[[&"magic", 16], [&"defense", 10], [&"max_mp", 39]],
		"Blue cloth with white lines all over it. They are the plans of the hood.",
		&"the_prototype",
	],
	&"blueprint_mantle":
	[
		"Blueprint Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 14], [&"defense", 15], [&"max_hp", 32]],
		"The Drawing Office's dust sheets. Under the dust: the whole city, folded.",
		&"mother_press",
	],
	&"blueprint_robe":
	[
		"Blueprint Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 26], [&"defense", 39], [&"max_hp", 52]],
		"Every line on it is a part of something. Stand still and it nearly makes sense.",
		&"the_prototype",
	],
	&"blueprint_slippers":
	[
		"Blueprint Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 9], [&"defense", 16], [&"move_speed", 0, 0.05]],
		"For walking on the drawings without smudging them. The Makers were particular.",
		&"the_timekeeper",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"shear_blade":
	[
		"Shear Blade",
		&"sword",
		"EPIC",
		[[&"attack", 64], [&"crit_chance", 0.06], [&"max_hp", 40]],
		"One jaw of the plate shear, ground to a sword. It still wants to close on something.",
		&"mother_press",
	],
	&"press_axe":
	[
		"Press Axe",
		&"axe",
		"EPIC",
		[[&"attack", 65], [&"crit_multiplier", 0.30]],
		"A die from the press on a handle. Everything it hits comes out the same shape.",
		&"mother_press",
	],
	&"drive_shaft":
	[
		"Drive Shaft",
		&"spear",
		"EPIC",
		[[&"attack", 64], [&"crit_chance", 0.06], [&"crit_multiplier", 0.19]],
		"It turned the whole Long Line once. Now it turns one person at a time.",
		&"the_timekeeper",
	],
	&"hole_punch":
	[
		"Hole Punch",
		&"dagger",
		"EPIC",
		[[&"attack", 60], [&"crit_chance", 0.12], [&"crit_multiplier", 0.23]],
		"For putting holes in plates, in a neat row. It is not fussy about the plates.",
		&"the_timekeeper",
	],
	&"gauge_rod":
	[
		"Gauge Rod",
		&"rod",
		"EPIC",
		[[&"magic", 65], [&"max_mp", 46], [&"crit_chance", 0.05]],
		"The needle is always in the red. That is where the spells come from.",
		&"mother_press",
	],
	&"piston_staff":
	[
		"Piston Staff",
		&"staff",
		"EPIC",
		[[&"magic", 64], [&"max_mp", 46], [&"max_hp", 38]],
		"It goes up and down by itself, very gently, as if it were breathing.",
		&"the_prototype",
	],
	&"spare_totem":
	[
		"Spare Head",
		&"totem",
		"EPIC",
		[[&"magic", 62], [&"defense", 22], [&"max_hp", 50]],
		"A head off the line that never got a body. The spirits are glad to borrow it.",
		&"the_prototype",
	],
	&"stamp_hammer":
	[
		"Stamp Hammer",
		&"hammer",
		"EPIC",
		[[&"attack", 65], [&"max_hp", 66], [&"defense", 14]],
		"PASSED, it says on the face, backwards. Whatever it hits has passed.",
		&"the_prototype",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"coil_bow":
	[
		"Coil Bow",
		&"bow",
		"EPIC",
		[[&"shot", 32], [&"crit_chance", 0.08], [&"crit_multiplier", 0.23]],
		"Its limbs are two great springs. Wind it once in the morning and it shoots all day.",
		&"mother_press",
	],
	&"rivet_crossbow":
	[
		"Rivet Crossbow",
		&"crossbow",
		"EPIC",
		[[&"shot", 32], [&"crit_multiplier", 0.42], [&"crit_chance", 0.05]],
		"Shoots rivets, red hot. They hold whatever they hit together, or apart.",
		&"the_timekeeper",
	],
	&"spark_wand":
	[
		"Spark Gap",
		&"wand",
		"EPIC",
		[[&"shot", 32], [&"max_mp", 50], [&"crit_chance", 0.06]],
		"Two brass prongs with lightning between them. Keep your thumb off the gap.",
		&"the_prototype",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"pressguard":
	[
		"Pressguard",
		&"",
		[&"pressguard_helm", &"pressguard_pauldrons", &"pressguard_plate", &"pressguard_boots"],
		[
			[2, [[&"max_hp", 87], [&"defense", 23]]],
			[
				3,
				[[&"attack", 0, 0.1]],
				{&"damage_taken": -0.1, &"heal_on_kill": 0.025},
				"You take 10% less damage and kills heal 2.5% of your health.",
			],
		],
	],
	&"blueprint":
	[
		"Blueprint",
		&"",
		[&"blueprint_hood", &"blueprint_mantle", &"blueprint_robe", &"blueprint_slippers"],
		[
			[2, [[&"max_mp", 66], [&"max_hp", 40]]],
			[
				3,
				[[&"power", 0, 0.11]],
				{&"charge_time": -0.18, &"skill_cooldown": -0.12},
				"Charged attacks are ready 18% sooner and skills 12% sooner.",
			],
		],
	],
}
