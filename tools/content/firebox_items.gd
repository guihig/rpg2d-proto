extends RefCounted
## What the four bosses of the Firebox drop (dungeon_gear.gd reads this): two four-piece sets
## and eleven weapons, all epic and tier 5.
##
## Balance: for levels 36-37, Noonfall's numbers x1.58 on weapons, x1.55 on other flat stats
## and a quarter more on percents: a step past the Assembly's.

const TIER: int = 5
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 503)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(8, 503)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"the_bellows": "the Bellows",
	&"sister_valve": "Sister Valve",
	&"flue_wyrm": "the Flue Wyrm",
	&"the_mainspring": "the Mainspring",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"firedoor_helm":
	[
		"Firedoor Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 42], [&"max_hp", 51]],
		"A visor cut from the firebox door. Through the slot, everything looks warm.",
		&"sister_valve",
	],
	&"firedoor_pauldrons":
	[
		"Firedoor Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 36], [&"attack", 11], [&"max_hp", 36]],
		"Hinges and all. They swing open a little when you shrug.",
		&"the_bellows",
	],
	&"firedoor_plate":
	[
		"Firedoor Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 74], [&"attack", 14], [&"max_hp", 71]],
		"Iron that has stood between the fire and the stokers for forty years. It knows the job.",
		&"the_mainspring",
	],
	&"firedoor_boots":
	[
		"Firedoor Boots",
		"FEET",
		"EPIC",
		[[&"defense", 37], [&"max_hp", 46]],
		"Soled with fire brick. The Ashpan's floor is the coolest thing they have stood on.",
		&"flue_wyrm",
	],
	&"smokeweave_circlet":
	[
		"Smokeweave Circlet",
		"HEAD",
		"EPIC",
		[[&"magic", 16], [&"defense", 12], [&"max_mp", 42]],
		"A band of grey cloth that never quite stops smoking. It smells of a good fire.",
		&"the_bellows",
	],
	&"smokeweave_mantle":
	[
		"Smokeweave Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 16], [&"defense", 16], [&"max_hp", 34]],
		"Woven by the stokers' grandmothers from flue soot and patience.",
		&"sister_valve",
	],
	&"smokeweave_robe":
	[
		"Smokeweave Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 28], [&"defense", 42], [&"max_hp", 57]],
		"It drifts at the hem like smoke out of a chimney on a still day.",
		&"the_mainspring",
	],
	&"smokeweave_slippers":
	[
		"Smokeweave Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 11], [&"defense", 17], [&"move_speed", 0, 0.05]],
		"Soft, grey and warm. They leave little puffs where you stepped.",
		&"flue_wyrm",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"stoking_poker":
	[
		"Stoking Poker",
		&"sword",
		"EPIC",
		[[&"attack", 68], [&"crit_chance", 0.06], [&"max_hp", 43]],
		"Long, straight and red at the end. The fire has always done what it says.",
		&"sister_valve",
	],
	&"clinker_axe":
	[
		"Clinker Axe",
		&"axe",
		"EPIC",
		[[&"attack", 70], [&"crit_multiplier", 0.33]],
		"For breaking up clinker on the grate. Anything else breaks up the same way.",
		&"the_bellows",
	],
	&"flue_spear":
	[
		"Flue Spear",
		&"spear",
		"EPIC",
		[[&"attack", 68], [&"crit_chance", 0.06], [&"crit_multiplier", 0.21]],
		"A length of stovepipe with a point. The Wyrm's teeth are on the end of it.",
		&"the_mainspring",
	],
	&"ember_knife":
	[
		"Ember Knife",
		&"dagger",
		"EPIC",
		[[&"attack", 65], [&"crit_chance", 0.12], [&"crit_multiplier", 0.25]],
		"Forged in the firebox and never cooled. Sheathe it in something you dislike.",
		&"flue_wyrm",
	],
	&"damper_rod":
	[
		"Damper Rod",
		&"rod",
		"EPIC",
		[[&"magic", 70], [&"max_mp", 50], [&"crit_chance", 0.05]],
		"It opens and shuts the flues. Spells go up it like smoke.",
		&"sister_valve",
	],
	&"stoking_staff":
	[
		"Stoking Staff",
		&"staff",
		"EPIC",
		[[&"magic", 68], [&"max_mp", 50], [&"max_hp", 40]],
		"A stoker's long iron, with a coal stuck on the end that has never gone out.",
		&"the_mainspring",
	],
	&"bellows_totem":
	[
		"Bellows Totem",
		&"totem",
		"EPIC",
		[[&"magic", 66], [&"defense", 25], [&"max_hp", 53]],
		"A little pair of bellows on a stick. The spirits come when it breathes.",
		&"flue_wyrm",
	],
	&"anvil_hammer":
	[
		"Anvil Hammer",
		&"hammer",
		"EPIC",
		[[&"attack", 70], [&"max_hp", 71], [&"defense", 16]],
		"It was the anvil, once. Then somebody gave it a handle.",
		&"the_bellows",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"boiler_bow":
	[
		"Boiler Bow",
		&"bow",
		"EPIC",
		[[&"shot", 34], [&"crit_chance", 0.09], [&"crit_multiplier", 0.25]],
		"Bent from a boiler tube while it was hot. The string sings in a draught.",
		&"sister_valve",
	],
	&"valve_crossbow":
	[
		"Valve Crossbow",
		&"crossbow",
		"EPIC",
		[[&"shot", 34], [&"crit_multiplier", 0.45], [&"crit_chance", 0.05]],
		"Cock it with the wheel. It lets go the moment the pressure is right.",
		&"the_bellows",
	],
	&"spring_wand":
	[
		"Spring Wand",
		&"wand",
		"EPIC",
		[[&"shot", 34], [&"max_mp", 53], [&"crit_chance", 0.06]],
		"A coil off the Mainspring. Wound once, it shoots till it runs down.",
		&"the_mainspring",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"firedoor":
	[
		"Firedoor",
		&"",
		[&"firedoor_helm", &"firedoor_pauldrons", &"firedoor_plate", &"firedoor_boots"],
		[
			[2, [[&"max_hp", 95], [&"defense", 25]]],
			[
				3,
				[[&"attack", 0, 0.11]],
				{&"damage_taken": -0.1, &"charged_power": 0.15},
				"You take 10% less damage and charged attacks hit 15% harder.",
			],
		],
	],
	&"smokeweave":
	[
		"Smokeweave",
		&"",
		[&"smokeweave_circlet", &"smokeweave_mantle", &"smokeweave_robe", &"smokeweave_slippers"],
		[
			[2, [[&"max_mp", 71], [&"max_hp", 43]]],
			[
				3,
				[[&"power", 0, 0.12]],
				{&"skill_cooldown": -0.15, &"mana_regen": 0.15},
				"Skills are ready 15% sooner and mana comes back 15% faster.",
			],
		],
	],
}
