extends RefCounted
## What the three bosses of the Chrysalis drop (dungeon_gear.gd reads this): two
## four-piece sets and eleven weapons, all epic and tier 4.
##
## Balance: for levels 26-27, between the Unsinkable's and the Drain's.

const TIER: int = 4
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 424)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(8, 424)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"dame_dustwing": "Dame Dustwing",
	&"candle_thief": "the Candle Thief",
	&"the_unhatched": "the Unhatched",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"lampwarden_helm":
	[
		"Lampwarden Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 25], [&"max_hp", 31]],
		"A lantern with room for a head. Somebody has to be the light.",
		&"candle_thief",
	],
	&"lampwarden_pauldrons":
	[
		"Lampwarden Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 22], [&"attack", 6], [&"max_hp", 22]],
		"Brass, blacked with soot on the side that faced the wick.",
		&"dame_dustwing",
	],
	&"lampwarden_plate":
	[
		"Lampwarden Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 46], [&"attack", 8], [&"max_hp", 44]],
		"Moths beat at it all night. In the morning there are more of them, and fewer.",
		&"the_unhatched",
	],
	&"lampwarden_boots":
	[
		"Lampwarden Boots",
		"FEET",
		"EPIC",
		[[&"defense", 23], [&"max_hp", 29]],
		"They walk the lamp out every evening, and back every morning that comes.",
		&"the_unhatched",
	],
	&"dustweave_hood":
	[
		"Dustweave Hood",
		"HEAD",
		"EPIC",
		[[&"magic", 10], [&"defense", 7], [&"max_mp", 26]],
		"Spun from the dust off a moth's wing. Breathe out slowly.",
		&"the_unhatched",
	],
	&"dustweave_mantle":
	[
		"Dustweave Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 9], [&"defense", 10], [&"max_hp", 21]],
		"Two great eyes on the back, so nothing creeps up on you. Nothing ever did.",
		&"dame_dustwing",
	],
	&"dustweave_robe":
	[
		"Dustweave Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 17], [&"defense", 26], [&"max_hp", 35]],
		"Grey in the lamp, silver in the dark, and the dark is most of the time.",
		&"the_unhatched",
	],
	&"dustweave_slippers":
	[
		"Dustweave Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 6], [&"defense", 11], [&"move_speed", 0, 0.05]],
		"Soft enough to steal in. Ask the Thief.",
		&"candle_thief",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"silk_shears":
	[
		"Silk Shears",
		&"sword",
		"EPIC",
		[[&"attack", 41], [&"crit_chance", 0.05], [&"max_hp", 27]],
		"One blade from a pair. The other is still cutting, somewhere, by itself.",
		&"dame_dustwing",
	],
	&"dust_axe":
	[
		"Dust Axe",
		&"axe",
		"EPIC",
		[[&"attack", 42], [&"crit_multiplier", 0.25]],
		"Every swing leaves a grey cloud. Every cloud leaves somebody coughing.",
		&"dame_dustwing",
	],
	&"wickhook":
	[
		"Wickhook",
		&"spear",
		"EPIC",
		[[&"attack", 41], [&"crit_chance", 0.05], [&"crit_multiplier", 0.16]],
		"For reaching the high lamps. It reaches other things as well.",
		&"candle_thief",
	],
	&"snuffer":
	[
		"The Snuffer",
		&"dagger",
		"EPIC",
		[[&"attack", 39], [&"crit_chance", 0.1], [&"crit_multiplier", 0.19]],
		"It puts things out. It is not fussy about what.",
		&"candle_thief",
	],
	&"moon_wand":
	[
		"Moon on a Stick",
		&"rod",
		"EPIC",
		[[&"magic", 42], [&"max_mp", 31], [&"crit_chance", 0.04]],
		"What the moths were circling before they found the sun.",
		&"dame_dustwing",
	],
	&"cocoon_staff":
	[
		"Cocoon Staff",
		&"staff",
		"EPIC",
		[[&"magic", 41], [&"max_mp", 31], [&"max_hp", 25]],
		"Something inside it turns over in its sleep.",
		&"the_unhatched",
	],
	&"moth_totem":
	[
		"Moth Totem",
		&"totem",
		"EPIC",
		[[&"magic", 40], [&"defense", 15], [&"max_hp", 33]],
		"The spirits come to it as moths come to a lamp: all at once, and too close.",
		&"the_unhatched",
	],
	&"lamp_maul":
	[
		"Lamp Maul",
		&"hammer",
		"EPIC",
		[[&"attack", 42], [&"max_hp", 44], [&"defense", 9]],
		"A street lamp, cut down at the ankle. It still comes on at dusk.",
		&"the_unhatched",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"silk_bow":
	[
		"Silk Bow",
		&"bow",
		"EPIC",
		[[&"shot", 21], [&"crit_chance", 0.07], [&"crit_multiplier", 0.19]],
		"Strung with a single thread the Dame let go of.",
		&"dame_dustwing",
	],
	&"wick_crossbow":
	[
		"Wick Crossbow",
		&"crossbow",
		"EPIC",
		[[&"shot", 21], [&"crit_multiplier", 0.35], [&"crit_chance", 0.04]],
		"Light the bolt, then let it go. It finds its own way to the dark.",
		&"candle_thief",
	],
	&"ember_wand":
	[
		"Stolen Ember",
		&"wand",
		"EPIC",
		[[&"shot", 21], [&"max_mp", 33], [&"crit_chance", 0.05]],
		"The last coal of the sun, before the moths took the rest.",
		&"the_unhatched",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"lampwarden":
	[
		"Lampwarden",
		&"",
		[&"lampwarden_helm", &"lampwarden_pauldrons", &"lampwarden_plate", &"lampwarden_boots"],
		[
			[2, [[&"max_hp", 58], [&"defense", 15]]],
			[
				3,
				[[&"attack", 0, 0.08]],
				{&"damage_taken": -0.08, &"heal_on_kill": 0.02},
				"You take 8% less damage and kills heal 2% of your health.",
			],
		],
	],
	&"dustweave":
	[
		"Dustweave",
		&"",
		[&"dustweave_hood", &"dustweave_mantle", &"dustweave_robe", &"dustweave_slippers"],
		[
			[2, [[&"max_mp", 44], [&"max_hp", 27]]],
			[
				3,
				[[&"power", 0, 0.09]],
				{&"charge_time": -0.15, &"skill_cooldown": -0.1},
				"Charged attacks are ready 15% sooner and skills 10% sooner.",
			],
		],
	],
}
