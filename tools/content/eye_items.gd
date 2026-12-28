extends RefCounted
## What the four bosses of Behind the Eye drop (dungeon_gear.gd reads this): two four-piece sets
## and eleven weapons, all epic and tier 5.
##
## Balance: for levels 38-39, the Firebox's numbers x1.05 on flat stats (percents kept): a step
## past it, below the raid's legendaries.

const TIER: int = 5
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 405)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(8, 405)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"the_iris": "the Iris",
	&"old_grudge": "the Old Grudge",
	&"the_forgotten": "the Forgotten",
	&"the_last_thought": "the Last Thought",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"suturebound_helm":
	[
		"Suturebound Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 44], [&"max_hp", 54]],
		"Skull plates grown shut along a seam. It thinks a little, on its own, when you sleep.",
		&"old_grudge",
	],
	&"suturebound_pauldrons":
	[
		"Suturebound Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 38], [&"attack", 12], [&"max_hp", 38]],
		"Two pieces of brow, stitched with the bone's own zigzag. They never come apart.",
		&"the_iris",
	],
	&"suturebound_plate":
	[
		"Suturebound Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 78], [&"attack", 15], [&"max_hp", 75]],
		"White bone sealed seam to seam. Whatever is inside it is kept, like a thought.",
		&"the_last_thought",
	],
	&"suturebound_boots":
	[
		"Suturebound Boots",
		"FEET",
		"EPIC",
		[[&"defense", 39], [&"max_hp", 48]],
		"Hard and quiet. The listeners wear them so the skull does not hear them coming.",
		&"the_forgotten",
	],
	&"mindweave_circlet":
	[
		"Mindweave Circlet",
		"HEAD",
		"EPIC",
		[[&"magic", 17], [&"defense", 13], [&"max_mp", 44]],
		"A thread of thought, wound round the brow. It hums the end of tunes you forgot.",
		&"the_iris",
	],
	&"mindweave_mantle":
	[
		"Mindweave Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 17], [&"defense", 17], [&"max_hp", 36]],
		"Woven in the Listening Room from what the giant almost said. It sits lightly.",
		&"old_grudge",
	],
	&"mindweave_robe":
	[
		"Mindweave Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 29], [&"defense", 44], [&"max_hp", 60]],
		"Pale as the inside of a skull and full of little lights, like ideas starting.",
		&"the_last_thought",
	],
	&"mindweave_slippers":
	[
		"Mindweave Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 12], [&"defense", 18], [&"move_speed", 0, 0.05]],
		"So soft you forget you have them on. That is rather the point, in here.",
		&"the_forgotten",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"suture_saw":
	[
		"Suture Saw",
		&"sword",
		"EPIC",
		[[&"attack", 71], [&"crit_chance", 0.06], [&"max_hp", 45]],
		"A blade with the zigzag of the skull's seams. It opens things that were shut.",
		&"old_grudge",
	],
	&"browsplitter":
	[
		"Browsplitter",
		&"axe",
		"EPIC",
		[[&"attack", 74], [&"crit_multiplier", 0.33]],
		"A wedge of the giant's brow on a haft. It ends arguments, and the people having them.",
		&"the_iris",
	],
	&"optic_lance":
	[
		"Optic Lance",
		&"spear",
		"EPIC",
		[[&"attack", 71], [&"crit_chance", 0.06], [&"crit_multiplier", 0.21]],
		"Straight as a look. Whatever it points at, it sees; whatever it sees, it hits.",
		&"the_last_thought",
	],
	&"grudge_knife":
	[
		"Grudge Knife",
		&"dagger",
		"EPIC",
		[[&"attack", 68], [&"crit_chance", 0.12], [&"crit_multiplier", 0.25]],
		"It remembers every cut. It would like to make more, for old times' sake.",
		&"the_forgotten",
	],
	&"notion_rod":
	[
		"Notion Rod",
		&"rod",
		"EPIC",
		[[&"magic", 74], [&"max_mp", 52], [&"crit_chance", 0.05]],
		"A small idea on a stick. Wave it and bigger ones come.",
		&"old_grudge",
	],
	&"listeners_staff":
	[
		"Listener's Staff",
		&"staff",
		"EPIC",
		[[&"magic", 71], [&"max_mp", 52], [&"max_hp", 42]],
		"Tap the bone with it and listen. Then tap whatever is in the way, harder.",
		&"the_last_thought",
	],
	&"memory_totem":
	[
		"Memory Totem",
		&"totem",
		"EPIC",
		[[&"magic", 69], [&"defense", 26], [&"max_hp", 56]],
		"A carved head with its eyes shut, remembering. The spirits come to hear what.",
		&"the_forgotten",
	],
	&"thinking_cap":
	[
		"Thinking Cap",
		&"hammer",
		"EPIC",
		[[&"attack", 74], [&"max_hp", 75], [&"defense", 17]],
		"A great hammer of skull bone. It was meant to be worn; it hits better.",
		&"the_iris",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"lash_bow":
	[
		"Lash Bow",
		&"bow",
		"EPIC",
		[[&"shot", 36], [&"crit_chance", 0.09], [&"crit_multiplier", 0.25]],
		"Strung with an eyelash as long as a man. It blinks the arrows away.",
		&"old_grudge",
	],
	&"glance_crossbow":
	[
		"Glance Crossbow",
		&"crossbow",
		"EPIC",
		[[&"shot", 36], [&"crit_multiplier", 0.45], [&"crit_chance", 0.05]],
		"It shoots where you look, a moment after. Try not to look away.",
		&"the_iris",
	],
	&"tear_wand":
	[
		"Tear Wand",
		&"wand",
		"EPIC",
		[[&"shot", 36], [&"max_mp", 56], [&"crit_chance", 0.06]],
		"A drop of the Eye's water in a glass of bone. It never quite falls.",
		&"the_last_thought",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"suturebound":
	[
		"Suturebound",
		&"",
		[&"suturebound_helm", &"suturebound_pauldrons", &"suturebound_plate", &"suturebound_boots"],
		[
			[2, [[&"max_hp", 100], [&"defense", 26]]],
			[
				3,
				[[&"attack", 0, 0.11]],
				{&"damage_taken": -0.1, &"boss_foes": 0.1},
				"You take 10% less damage and hit bosses 10% harder.",
			],
		],
	],
	&"mindweave":
	[
		"Mindweave",
		&"",
		[&"mindweave_circlet", &"mindweave_mantle", &"mindweave_robe", &"mindweave_slippers"],
		[
			[2, [[&"max_mp", 75], [&"max_hp", 45]]],
			[
				3,
				[[&"power", 0, 0.12]],
				{&"skill_cooldown": -0.15, &"bullet_reach": 0.25},
				"Skills are ready 15% sooner and your shots fly a quarter farther.",
			],
		],
	],
}
