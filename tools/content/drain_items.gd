extends RefCounted
## What the four bosses of the Drain drop (dungeon_gear.gd reads this): three four-piece
## sets, a cloak and thirteen weapons, all epic and tier 4.
##
## Balance: a step past the Unsinkable's (liner_items.gd), and the best there is at level
## 29. Three pieces of a set give its full bonus.

const TIER: int = 4
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 386)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(10, 386)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"the_stopper": "the Stopper",
	&"mother_limescale": "Mother Limescale",
	&"the_tangle": "the Tangle",
	&"long_thirst": "the Long Thirst",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"stopcock_helm":
	[
		"Stopcock Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 27], [&"max_hp", 34]],
		"Righty tighty. It has saved more lives than most kings.",
		&"long_thirst",
	],
	&"stopcock_pauldrons":
	[
		"Stopcock Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 24], [&"attack", 7], [&"max_hp", 24]],
		"Solid brass, and only green where it's proud.",
		&"the_stopper",
	],
	&"stopcock_plate":
	[
		"Stopcock Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 48], [&"attack", 10], [&"max_hp", 48]],
		"Rated to nine hundred feet of somebody else's problem.",
		&"long_thirst",
	],
	&"stopcock_boots":
	[
		"Stopcock Boots",
		"FEET",
		"EPIC",
		[[&"defense", 25], [&"max_hp", 31]],
		"They leak. That's how you know there's still water in the world.",
		&"mother_limescale",
	],
	&"pipecrawler_hood":
	[
		"Pipecrawler Hood",
		"HEAD",
		"EPIC",
		[[&"defense", 16], [&"attack", 8], [&"crit_chance", 0.05]],
		"Goggles down, elbows in, and think of somewhere else.",
		&"the_tangle",
	],
	&"pipecrawler_spaulders":
	[
		"Pipecrawler Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 16], [&"attack", 8], [&"crit_multiplier", 0.14]],
		"Greased. You would have come out otherwise. Probably.",
		&"the_stopper",
	],
	&"pipecrawler_jerkin":
	[
		"Pipecrawler Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 34], [&"attack", 13], [&"max_hp", 35]],
		"It has been round every bend there is, and it sends its regards.",
		&"long_thirst",
	],
	&"pipecrawler_boots":
	[
		"Pipecrawler Boots",
		"FEET",
		"EPIC",
		[[&"defense", 16], [&"attack", 7], [&"move_speed", 0, 0.06]],
		"Nobody hears you coming. They only hear the pipes.",
		&"mother_limescale",
	],
	&"clearwater_cowl":
	[
		"Clearwater Cowl",
		"HEAD",
		"EPIC",
		[[&"magic", 12], [&"defense", 7], [&"crit_chance", 0.04]],
		"Three drops that have decided not to fall today.",
		&"mother_limescale",
	],
	&"clearwater_mantle":
	[
		"Clearwater Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 10], [&"defense", 10], [&"max_mp", 30]],
		"Let it run a minute first. There. Now it's cold.",
		&"the_tangle",
	],
	&"clearwater_robe":
	[
		"Clearwater Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 18], [&"defense", 28], [&"max_hp", 39]],
		"You can see right to the bottom of it.",
		&"long_thirst",
	],
	&"clearwater_slippers":
	[
		"Clearwater Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 7], [&"defense", 13], [&"move_speed", 0, 0.05]],
		"Wet footprints, going the other way.",
		&"the_stopper",
	],
	&"shower_curtain":
	[
		"The Shower Curtain",
		"CLOAK",
		"EPIC",
		[[&"defense", 18], [&"max_hp", 38], [&"crit_chance", 0.03]],
		"Little blue waves on white. You are perfectly safe behind it. Everyone thinks so.",
		&"long_thirst",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"straight_pipe":
	[
		"The Straight Pipe",
		&"sword",
		"EPIC",
		[[&"attack", 42], [&"crit_chance", 0.05], [&"max_hp", 29]],
		"There's one in every system. All the rest are bends.",
		&"the_stopper",
	],
	&"plunger":
	[
		"The Plunger",
		&"hammer",
		"EPIC",
		[[&"attack", 43], [&"max_hp", 46], [&"defense", 10]],
		"Nobody is glad to see it until they are very glad to see it.",
		&"the_stopper",
	],
	&"pipe_cutter":
	[
		"Pipe Cutter",
		&"axe",
		"EPIC",
		[[&"attack", 43], [&"crit_multiplier", 0.26]],
		"Turn off the water first. Go on. We'll wait.",
		&"mother_limescale",
	],
	&"drain_snake":
	[
		"Drain Snake",
		&"spear",
		"EPIC",
		[[&"attack", 42], [&"crit_chance", 0.05], [&"crit_multiplier", 0.16]],
		"It goes round corners. You only have to be sure which.",
		&"the_tangle",
	],
	&"lost_razor":
	[
		"Lost Razor",
		&"dagger",
		"EPIC",
		[[&"attack", 40], [&"crit_chance", 0.11], [&"crit_multiplier", 0.2]],
		"It went down in a bad year for beards, and has been thinking.",
		&"the_tangle",
	],
	&"long_pin":
	[
		"The Long Pin",
		&"dagger",
		"EPIC",
		[[&"attack", 40], [&"crit_chance", 0.09], [&"move_speed", 0, 0.03]],
		"It held up a very tall hairdo, and one or two suitors.",
		&"the_tangle",
	],
	&"cold_tap":
	[
		"The Cold Tap",
		&"staff",
		"EPIC",
		[[&"magic", 43], [&"max_mp", 33], [&"crit_chance", 0.05]],
		"It drips at night. You'll never find out where.",
		&"long_thirst",
	],
	&"shower_rose":
	[
		"Shower Rose",
		&"staff",
		"EPIC",
		[[&"magic", 42], [&"max_mp", 33], [&"max_hp", 27]],
		"Lukewarm for you. Scalding for whoever flushes.",
		&"mother_limescale",
	],
	&"hot_and_cold":
	[
		"Hot and Cold",
		&"rod",
		"EPIC",
		[[&"magic", 42], [&"max_mp", 33], [&"max_hp", 27]],
		"There is one perfect place between them, a hair wide.",
		&"mother_limescale",
	],
	&"rubber_duck":
	[
		"The Rubber Duck",
		&"totem",
		"EPIC",
		[[&"magic", 41], [&"defense", 16], [&"max_hp", 35]],
		"Down there with all that, all those years, and still smiling.",
		&"the_tangle",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"hair_bow":
	[
		"Hair Bow",
		&"bow",
		"EPIC",
		[[&"shot", 22], [&"crit_chance", 0.08], [&"crit_multiplier", 0.2]],
		"Strung with it, too. It sings a little when it's damp.",
		&"the_tangle",
	],
	&"pressure_valve":
	[
		"Pressure Valve",
		&"crossbow",
		"EPIC",
		[[&"shot", 22], [&"crit_multiplier", 0.36], [&"crit_chance", 0.04]],
		"Do not stand in front of. Do not stand behind either.",
		&"the_stopper",
	],
	&"toothbrush":
	[
		"The Other Toothbrush",
		&"wand",
		"EPIC",
		[[&"shot", 22], [&"max_mp", 35], [&"crit_chance", 0.05]],
		"Whose is this? No, really. Whose is this?",
		&"long_thirst",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"stopcock":
	[
		"Stopcock",
		&"",
		[&"stopcock_helm", &"stopcock_pauldrons", &"stopcock_plate", &"stopcock_boots"],
		[
			[2, [[&"max_hp", 62], [&"defense", 16]]],
			[
				3,
				[[&"attack", 0, 0.09]],
				{&"damage_taken": -0.1, &"heal_on_kill": 0.02},
				"You take 10% less damage and kills heal 2% of your health.",
			],
		],
	],
	&"pipecrawler":
	[
		"Pipecrawler",
		&"",
		[
			&"pipecrawler_hood",
			&"pipecrawler_spaulders",
			&"pipecrawler_jerkin",
			&"pipecrawler_boots"
		],
		[
			[2, [[&"attack", 8], [&"crit_chance", 0.04]]],
			[
				3,
				[[&"attack", 0, 0.08], [&"move_speed", 0, 0.05]],
				{&"crit_hits": 0.12, &"dodge_cooldown": -0.15},
				"Critical hits deal 12% more damage and dodges are ready 15% sooner.",
			],
		],
	],
	&"clearwater":
	[
		"Clearwater",
		&"",
		[&"clearwater_cowl", &"clearwater_mantle", &"clearwater_robe", &"clearwater_slippers"],
		[
			[2, [[&"max_mp", 48], [&"max_hp", 30]]],
			[
				3,
				[[&"power", 0, 0.1]],
				{&"charge_time": -0.15, &"mana_on_kill": 4.0},
				"Charged attacks are ready 15% sooner and kills restore 4 MP.",
			],
		],
	],
}
