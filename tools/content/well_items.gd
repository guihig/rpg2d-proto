extends RefCounted
## What the three bosses of the Marrow Well drop (dungeon_gear.gd reads this): two four-piece
## sets and eleven weapons, all epic and tier 5.
##
## Balance: for levels 35-36, the Firebox's numbers x0.96 on flat stats (percents kept): between
## the Assembly's and the Firebox's.

const TIER: int = 5
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 199)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(8, 199)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"marrow_mother": "the Marrow Mother",
	&"old_nightmare": "the Old Nightmare",
	&"the_long_fall": "the Long Fall",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"marrowguard_helm":
	[
		"Marrowguard Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 40], [&"max_hp", 49]],
		"Grown, not made: the marrow built it in the dark around a dreamer's head.",
		&"old_nightmare",
	],
	&"marrowguard_pauldrons":
	[
		"Marrowguard Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 35], [&"attack", 11], [&"max_hp", 35]],
		"Two of the giant's kneecaps, strapped on. They shrug when you shrug.",
		&"marrow_mother",
	],
	&"marrowguard_plate":
	[
		"Marrowguard Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 71], [&"attack", 13], [&"max_hp", 68]],
		"Bone grown thick over pink. Knock on it and the well knocks back.",
		&"the_long_fall",
	],
	&"marrowguard_boots":
	[
		"Marrowguard Boots",
		"FEET",
		"EPIC",
		[[&"defense", 36], [&"max_hp", 44]],
		"Soled with spongebone. You walk softly in them, so the dreamers don't wake.",
		&"old_nightmare",
	],
	&"lullcloth_cowl":
	[
		"Lullcloth Cowl",
		"HEAD",
		"EPIC",
		[[&"magic", 15], [&"defense", 12], [&"max_mp", 40]],
		"Soft as a pillow and nearly as warm. You feel a little sleepy, and a lot calmer.",
		&"marrow_mother",
	],
	&"lullcloth_mantle":
	[
		"Lullcloth Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 15], [&"defense", 15], [&"max_hp", 33]],
		"Woven by the sleepwardens from dreamflower down. It hums when it is quiet.",
		&"old_nightmare",
	],
	&"lullcloth_robe":
	[
		"Lullcloth Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 27], [&"defense", 40], [&"max_hp", 55]],
		"The colour of the moor at dusk. Spells cast in it come out slow and dreamy, then land.",
		&"the_long_fall",
	],
	&"lullcloth_slippers":
	[
		"Lullcloth Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 11], [&"defense", 16], [&"move_speed", 0, 0.05]],
		"Felted marrowcap. Made for walking among sleepers without a sound.",
		&"marrow_mother",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"marrowblade":
	[
		"Marrow Blade",
		&"sword",
		"EPIC",
		[[&"attack", 65], [&"crit_chance", 0.06], [&"max_hp", 41]],
		"Cut from the inside of a thighbone. It is still warm, and so is what it touches.",
		&"old_nightmare",
	],
	&"splinter_axe":
	[
		"Splinter Axe",
		&"axe",
		"EPIC",
		[[&"attack", 67], [&"crit_multiplier", 0.33]],
		"A shard of the giant's shin on a haft. It never needed sharpening: it broke sharp.",
		&"marrow_mother",
	],
	&"sleepers_pike":
	[
		"Sleeper's Pike",
		&"spear",
		"EPIC",
		[[&"attack", 65], [&"crit_chance", 0.06], [&"crit_multiplier", 0.21]],
		"The dreamers stand one by the door at night. Nightmares don't like the look of it.",
		&"the_long_fall",
	],
	&"nightmare_tooth":
	[
		"Nightmare Tooth",
		&"dagger",
		"EPIC",
		[[&"attack", 62], [&"crit_chance", 0.12], [&"crit_multiplier", 0.25]],
		"One of very many. It wants to go back in a mouth, and any mouth will do.",
		&"old_nightmare",
	],
	&"dreaming_rod":
	[
		"Dreaming Rod",
		&"rod",
		"EPIC",
		[[&"magic", 67], [&"max_mp", 48], [&"crit_chance", 0.05]],
		"Soft bone. Hold it while you sleep and you wake up knowing the spell.",
		&"old_nightmare",
	],
	&"wellwarden_staff":
	[
		"Wellwarden Staff",
		&"staff",
		"EPIC",
		[[&"magic", 65], [&"max_mp", 48], [&"max_hp", 38]],
		"The sleepwardens tap the bone with these, listening for who is dreaming what.",
		&"the_long_fall",
	],
	&"lullaby_totem":
	[
		"Lullaby Totem",
		&"totem",
		"EPIC",
		[[&"magic", 63], [&"defense", 24], [&"max_hp", 51]],
		"A little carved giant, curled up asleep. The spirits rock it, and come when it stirs.",
		&"marrow_mother",
	],
	&"marrowmaul":
	[
		"Marrow Maul",
		&"hammer",
		"EPIC",
		[[&"attack", 67], [&"max_hp", 68], [&"defense", 15]],
		"A knucklebone on a shaft. Whatever it hits remembers falling.",
		&"marrow_mother",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"longfall_bow":
	[
		"Longfall Bow",
		&"bow",
		"EPIC",
		[[&"shot", 33], [&"crit_chance", 0.09], [&"crit_multiplier", 0.25]],
		"Strung with a sinew that fell out of the sky. Its arrows come down hard.",
		&"old_nightmare",
	],
	&"jolt_crossbow":
	[
		"Jolt Crossbow",
		&"crossbow",
		"EPIC",
		[[&"shot", 33], [&"crit_multiplier", 0.45], [&"crit_chance", 0.05]],
		"Named for the jolt as you fall asleep. Whatever the bolt hits feels it too.",
		&"marrow_mother",
	],
	&"dream_wand":
	[
		"Dream Wand",
		&"wand",
		"EPIC",
		[[&"shot", 33], [&"max_mp", 51], [&"crit_chance", 0.06]],
		"A hollow bone full of something soft and violet. Shake it and it whispers.",
		&"the_long_fall",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"marrowguard":
	[
		"Marrowguard",
		&"",
		[&"marrowguard_helm", &"marrowguard_pauldrons", &"marrowguard_plate", &"marrowguard_boots"],
		[
			[2, [[&"max_hp", 91], [&"defense", 24]]],
			[
				3,
				[[&"attack", 0, 0.11]],
				{&"damage_taken": -0.1, &"heal_on_kill": 0.025},
				"You take 10% less damage and kills heal 2.5% of your health.",
			],
		],
	],
	&"lullcloth":
	[
		"Lullcloth",
		&"",
		[&"lullcloth_cowl", &"lullcloth_mantle", &"lullcloth_robe", &"lullcloth_slippers"],
		[
			[2, [[&"max_mp", 68], [&"max_hp", 41]]],
			[
				3,
				[[&"power", 0, 0.12]],
				{&"charge_time": -0.18, &"mana_regen": 0.15},
				"Charged attacks are ready 18% sooner and mana comes back 15% faster.",
			],
		],
	],
}
