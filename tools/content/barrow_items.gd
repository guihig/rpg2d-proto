extends RefCounted
## What the three bosses of the Muster Barrow drop (dungeon_gear.gd reads this): two
## four-piece sets and eleven weapons, all epic and tier 3.
##
## Balance: on par with the Marches' own epics (marches_items.gd), a little stronger
## where the Unburied War drops it, and worn five levels earlier. Three pieces of a
## set give its full bonus.

const TIER: int = 3
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 297)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(8, 297)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"sergeant_tally": "Sergeant Tally",
	&"both_sides": "Both Sides",
	&"unburied_war": "the Unburied War",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"muster_helm":
	[
		"Muster Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 14], [&"max_hp", 18]],
		"The name inside is crossed out. So are the four above it.",
		&"sergeant_tally",
	],
	&"muster_pauldrons":
	[
		"Muster Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 12], [&"attack", 4], [&"max_hp", 12]],
		"One red, one blue. Whoever you meet, turn the right shoulder.",
		&"both_sides",
	],
	&"muster_plate":
	[
		"Muster Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 26], [&"attack", 5], [&"max_hp", 24]],
		"It has been buried twice and is not finished.",
		&"unburied_war",
	],
	&"muster_boots":
	[
		"Muster Boots",
		"FEET",
		"EPIC",
		[[&"defense", 13], [&"max_hp", 16]],
		"They stand up on their own when the drum starts.",
		&"unburied_war",
	],
	&"mourning_veil":
	[
		"Mourning Veil",
		"HEAD",
		"EPIC",
		[[&"magic", 6], [&"defense", 4], [&"max_mp", 14]],
		"Black, so that nobody has to ask.",
		&"unburied_war",
	],
	&"mourning_mantle":
	[
		"Mourning Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 5], [&"defense", 5], [&"max_hp", 12]],
		"Heavier on some days than on others.",
		&"both_sides",
	],
	&"mourning_robe":
	[
		"Mourning Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 10], [&"defense", 14], [&"max_hp", 20]],
		"Four hundred small buttons. It gave her something to do.",
		&"unburied_war",
	],
	&"mourning_slippers":
	[
		"Mourning Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 3], [&"defense", 6], [&"move_speed", 0, 0.05]],
		"Soft, for leaving a room without waking anyone.",
		&"sergeant_tally",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"tally_blade":
	[
		"Tally Blade",
		&"sword",
		"EPIC",
		[[&"attack", 23], [&"crit_chance", 0.05], [&"max_hp", 16]],
		"One notch for each. He ran out of blade and started on the hilt.",
		&"sergeant_tally",
	],
	&"drill_halberd":
	[
		"Drill Halberd",
		&"spear",
		"EPIC",
		[[&"attack", 23], [&"defense", 6], [&"crit_multiplier", 0.15]],
		"Left, left, left. It only knows the one side.",
		&"sergeant_tally",
	],
	&"heads_or_heads":
	[
		"Heads or Heads",
		&"axe",
		"EPIC",
		[[&"attack", 24], [&"crit_multiplier", 0.22]],
		"Two edges, two armies, one outcome.",
		&"both_sides",
	],
	&"last_leave":
	[
		"Last Leave",
		&"dagger",
		"EPIC",
		[[&"attack", 22], [&"crit_chance", 0.1], [&"move_speed", 0, 0.02]],
		"Granted, signed and stamped. Back by morning.",
		&"both_sides",
	],
	&"sewn_standard":
	[
		"The Sewn Standard",
		&"staff",
		"EPIC",
		[[&"magic", 23], [&"max_mp", 18], [&"max_hp", 12]],
		"Somebody's mother did this, at night, with the wrong color thread.",
		&"both_sides",
	],
	&"vigil_taper":
	[
		"Vigil Taper",
		&"rod",
		"EPIC",
		[[&"magic", 24], [&"max_mp", 18], [&"crit_chance", 0.03]],
		"Sit with them until it burns down. It doesn't burn down.",
		&"unburied_war",
	],
	&"next_of_kin":
	[
		"Next of Kin",
		&"totem",
		"EPIC",
		[[&"magic", 23], [&"defense", 8], [&"max_hp", 20]],
		"It has your nose. It says so to everybody.",
		&"unburied_war",
	],
	&"heartdrum_mace":
	[
		"Heartdrum Mace",
		&"hammer",
		"EPIC",
		[[&"attack", 24], [&"max_hp", 26], [&"defense", 5]],
		"It was still beating when you pulled it out. It is still beating.",
		&"unburied_war",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"ribcage_bow":
	[
		"Ribcage Bow",
		&"bow",
		"EPIC",
		[[&"shot", 12], [&"crit_chance", 0.07], [&"crit_multiplier", 0.15]],
		"Whoever he was, he was springy.",
		&"sergeant_tally",
	],
	&"return_fire":
	[
		"Return Fire",
		&"crossbow",
		"EPIC",
		[[&"shot", 13], [&"crit_multiplier", 0.3]],
		"They started it. Everybody down here agrees that they started it.",
		&"both_sides",
	],
	&"widows_light":
	[
		"Widow's Light",
		&"wand",
		"EPIC",
		[[&"shot", 12], [&"max_mp", 22], [&"crit_chance", 0.05]],
		"Left in the window for ninety years. He'll have seen it by now.",
		&"sergeant_tally",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"muster":
	[
		"Muster",
		&"",
		[&"muster_helm", &"muster_pauldrons", &"muster_plate", &"muster_boots"],
		[
			[2, [[&"max_hp", 34], [&"defense", 8]]],
			[
				3,
				[[&"attack", 0, 0.08]],
				{&"damage_taken": -0.08, &"attack_speed": 0.06},
				"You take 8% less damage and melee attacks are 6% faster.",
			],
		],
	],
	&"mourning":
	[
		"Mourning",
		&"",
		[&"mourning_veil", &"mourning_mantle", &"mourning_robe", &"mourning_slippers"],
		[
			[2, [[&"max_mp", 26], [&"max_hp", 20]]],
			[
				3,
				[[&"power", 0, 0.08]],
				{&"skill_cooldown": -0.1, &"heal_on_kill": 0.03},
				"Skills are ready 10% sooner and every kill heals 3% of your life.",
			],
		],
	],
}
