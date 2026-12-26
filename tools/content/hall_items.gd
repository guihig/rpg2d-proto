extends RefCounted
## What the four bosses of the Crownless Hall drop (dungeon_gear.gd reads this): three
## four-piece sets, a cape and thirteen weapons, all epic and tier 3.
##
## Balance: a step past the Marches' own epics (marches_items.gd), and the best there is
## at level 25. Three pieces of a set give its full bonus.

const TIER: int = 3
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 298)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(9, 298)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"master_sippet": "Master Sippet",
	&"herald_of_nobody": "the Herald of Nobody",
	&"family_portrait": "the Family Portrait",
	&"nobody_first": "Nobody the First",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"standing_helm":
	[
		"Standing Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 16], [&"max_hp", 20]],
		"Nobody has looked out of it before. It was for looking at.",
		&"nobody_first",
	],
	&"standing_pauldrons":
	[
		"Standing Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 14], [&"attack", 4], [&"max_hp", 14]],
		"Polished on Thursdays, for a hundred and forty years.",
		&"herald_of_nobody",
	],
	&"standing_plate":
	[
		"Standing Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 29], [&"attack", 6], [&"max_hp", 28]],
		"Kindly do not touch the exhibits, says a small brass sign.",
		&"nobody_first",
	],
	&"standing_boots":
	[
		"Standing Boots",
		"FEET",
		"EPIC",
		[[&"defense", 15], [&"max_hp", 18]],
		"They came with the pedestal. You had to pull.",
		&"family_portrait",
	],
	&"livery_wig":
	[
		"Livery Wig",
		"HEAD",
		"EPIC",
		[[&"defense", 9], [&"attack", 5], [&"crit_chance", 0.05]],
		"Powdered. It leaves a trail, so walk in circles.",
		&"master_sippet",
	],
	&"livery_epaulettes":
	[
		"Livery Epaulettes",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 9], [&"attack", 5], [&"crit_multiplier", 0.12]],
		"Somebody of no rank at all, magnificently.",
		&"herald_of_nobody",
	],
	&"livery_coat":
	[
		"Livery Coat",
		"CHEST",
		"EPIC",
		[[&"defense", 20], [&"attack", 8], [&"max_hp", 20]],
		"Eleven pockets, and a spoon in every one.",
		&"nobody_first",
	],
	&"livery_pumps":
	[
		"Livery Pumps",
		"FEET",
		"EPIC",
		[[&"defense", 9], [&"attack", 4], [&"move_speed", 0, 0.06]],
		"For arriving just before you are called.",
		&"family_portrait",
	],
	&"masque_mask":
	[
		"Masque Mask",
		"HEAD",
		"EPIC",
		[[&"magic", 7], [&"defense", 4], [&"crit_chance", 0.04]],
		"At midnight everyone takes theirs off. It has never been midnight.",
		&"family_portrait",
	],
	&"masque_ruff":
	[
		"Masque Ruff",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 6], [&"defense", 6], [&"max_mp", 18]],
		"Your head, served on a very good plate.",
		&"master_sippet",
	],
	&"masque_gown":
	[
		"Masque Gown",
		"CHEST",
		"EPIC",
		[[&"magic", 11], [&"defense", 16], [&"max_hp", 23]],
		"Still warm from the last dance.",
		&"nobody_first",
	],
	&"masque_slippers":
	[
		"Masque Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 4], [&"defense", 7], [&"move_speed", 0, 0.05]],
		"They know the steps. Let them.",
		&"herald_of_nobody",
	],
	&"throne_drape":
	[
		"Throne Drape",
		"CLOAK",
		"EPIC",
		[[&"defense", 11], [&"max_hp", 22], [&"crit_chance", 0.03]],
		"It kept the dust off the chair. You are now the furniture.",
		&"nobody_first",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"tasting_fork":
	[
		"Tasting Fork",
		&"spear",
		"EPIC",
		[[&"attack", 25], [&"crit_chance", 0.05], [&"max_hp", 14]],
		"One bite of everything, before anybody else.",
		&"master_sippet",
	],
	&"second_helping":
	[
		"Second Helping",
		&"dagger",
		"EPIC",
		[[&"attack", 24], [&"crit_chance", 0.09], [&"crit_multiplier", 0.2]],
		"The first one was to see if you'd notice.",
		&"master_sippet",
	],
	&"loud_hailer":
	[
		"Loud Hailer",
		&"staff",
		"EPIC",
		[[&"magic", 25], [&"max_mp", 20], [&"crit_multiplier", 0.15]],
		"Whisper into the small end.",
		&"herald_of_nobody",
	],
	&"announcement":
	[
		"Announcement",
		&"axe",
		"EPIC",
		[[&"attack", 26], [&"crit_multiplier", 0.25]],
		"Hear ye. That was all of it.",
		&"herald_of_nobody",
	],
	&"family_likeness":
	[
		"Family Likeness",
		&"totem",
		"EPIC",
		[[&"magic", 24], [&"defense", 10], [&"max_hp", 20]],
		"The eyes follow you. After a while the rest does too.",
		&"family_portrait",
	],
	&"last_varnish":
	[
		"Last Varnish",
		&"rod",
		"EPIC",
		[[&"magic", 25], [&"max_hp", 18], [&"max_mp", 16]],
		"One more coat and he'd have been perfect. He said so himself.",
		&"family_portrait",
	],
	&"nobodys_sword":
	[
		"Nobody's Sword",
		&"sword",
		"EPIC",
		[[&"attack", 26], [&"crit_chance", 0.06], [&"max_hp", 18]],
		"Who drew it? Nobody. Who fears it? Nobody. It is very lonely.",
		&"nobody_first",
	],
	&"vacant_scepter":
	[
		"Vacant Scepter",
		&"staff",
		"EPIC",
		[[&"magic", 26], [&"max_mp", 20], [&"crit_chance", 0.05]],
		"Point it at a thing, and the thing belongs to no one.",
		&"nobody_first",
	],
	&"kingmaker":
	[
		"Kingmaker",
		&"hammer",
		"EPIC",
		[[&"attack", 26], [&"max_hp", 28], [&"defense", 6]],
		"You kneel, it taps your shoulder. It has never learned how hard.",
		&"nobody_first",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"courtly_bow":
	[
		"Courtly Bow",
		&"bow",
		"EPIC",
		[[&"shot", 14], [&"crit_chance", 0.07], [&"crit_multiplier", 0.2]],
		"From the waist, with one foot back. Then you let go.",
		&"herald_of_nobody",
	],
	&"stage_whisper":
	[
		"Stage Whisper",
		&"crossbow",
		"EPIC",
		[[&"shot", 13], [&"crit_multiplier", 0.3], [&"crit_chance", 0.04]],
		"Everybody hears it. Everybody pretends they didn't.",
		&"master_sippet",
	],
	&"raised_glass":
	[
		"Raised Glass",
		&"wand",
		"EPIC",
		[[&"shot", 14], [&"max_mp", 24], [&"crit_chance", 0.05]],
		"To absent friends. Look, there they come.",
		&"master_sippet",
	],
	&"royal_refusal":
	[
		"Royal Refusal",
		&"crossbow",
		"EPIC",
		[[&"shot", 14], [&"crit_multiplier", 0.35], [&"max_hp", 14]],
		"No.",
		&"nobody_first",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"standing":
	[
		"Standing",
		&"",
		[&"standing_helm", &"standing_pauldrons", &"standing_plate", &"standing_boots"],
		[
			[2, [[&"max_hp", 40], [&"defense", 10]]],
			[
				3,
				[[&"attack", 0, 0.08]],
				{&"damage_taken": -0.1, &"boss_foes": 0.08},
				"You take 10% less damage and deal 8% more to bosses.",
			],
		],
	],
	&"livery":
	[
		"Livery",
		&"",
		[&"livery_wig", &"livery_epaulettes", &"livery_coat", &"livery_pumps"],
		[
			[2, [[&"crit_chance", 0.06], [&"move_speed", 0, 0.03]]],
			[
				3,
				[[&"crit_multiplier", 0.3]],
				{&"attack_speed": 0.08, &"dodge_cooldown": -0.15},
				"Melee attacks are 8% faster and dodges are ready 15% sooner.",
			],
		],
	],
	&"masque":
	[
		"Masque",
		&"",
		[&"masque_mask", &"masque_ruff", &"masque_gown", &"masque_slippers"],
		[
			[2, [[&"max_mp", 30], [&"crit_chance", 0.05]]],
			[
				3,
				[[&"power", 0, 0.1]],
				{&"skill_cooldown": -0.1, &"mana_regen": 0.2},
				"Skills are ready 10% sooner and mana comes back 20% faster.",
			],
		],
	],
}
