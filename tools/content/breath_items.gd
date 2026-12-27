extends RefCounted
## What the three bosses of the Breathing Hole drop (dungeon_gear.gd reads this): two
## four-piece sets and eleven weapons, all epic and tier 3.
##
## Balance: for levels 20-21, between the Muster Barrow's and the Crownless Hall's.

const TIER: int = 3
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 337)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(8, 337)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"skipper_below": "the Skipper Below",
	&"got_away": "the One That Got Away",
	&"slow_breather": "the Slow Breather",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"fathom_helm":
	[
		"Fathom Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 15], [&"max_hp", 19]],
		"Three small windows, and something looking in at each.",
		&"skipper_below",
	],
	&"fathom_pauldrons":
	[
		"Fathom Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 13], [&"attack", 4], [&"max_hp", 13]],
		"Lead, under the brass. You walk along the bottom like a citizen.",
		&"got_away",
	],
	&"fathom_plate":
	[
		"Fathom Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 27], [&"attack", 5], [&"max_hp", 26]],
		"Tested to forty fathoms. Nobody came up to say how it went.",
		&"slow_breather",
	],
	&"fathom_boots":
	[
		"Fathom Boots",
		"FEET",
		"EPIC",
		[[&"defense", 14], [&"max_hp", 17]],
		"One for each foot, and one for the lake. Mind you find the right two.",
		&"slow_breather",
	],
	&"heldbreath_hood":
	[
		"Held Breath Hood",
		"HEAD",
		"EPIC",
		[[&"magic", 6], [&"defense", 4], [&"max_mp", 16]],
		"It keeps a little air for later.",
		&"slow_breather",
	],
	&"heldbreath_mantle":
	[
		"Held Breath Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 6], [&"defense", 5], [&"max_hp", 13]],
		"In. Then you wait. Then you wait a bit longer.",
		&"skipper_below",
	],
	&"heldbreath_robe":
	[
		"Held Breath Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 10], [&"defense", 15], [&"max_hp", 21]],
		"It moves as if there were a current, and there is always a current.",
		&"slow_breather",
	],
	&"heldbreath_slippers":
	[
		"Held Breath Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 3], [&"defense", 6], [&"move_speed", 0, 0.05]],
		"You touch the floor when you feel like it.",
		&"got_away",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"long_saw":
	[
		"The Long Saw",
		&"sword",
		"EPIC",
		[[&"attack", 24], [&"crit_chance", 0.05], [&"max_hp", 17]],
		"For cutting a hole to fish through. It fits you exactly.",
		&"skipper_below",
	],
	&"kedge":
	[
		"The Kedge",
		&"axe",
		"EPIC",
		[[&"attack", 25], [&"crit_multiplier", 0.23]],
		"Throw it ahead and pull yourself after. It works on people as well.",
		&"skipper_below",
	],
	&"leister":
	[
		"Leister",
		&"spear",
		"EPIC",
		[[&"attack", 24], [&"crit_chance", 0.05], [&"crit_multiplier", 0.15]],
		"Three points, in case the first two are only wounding remarks.",
		&"got_away",
	],
	&"filleting_knife":
	[
		"Filleting Knife",
		&"dagger",
		"EPIC",
		[[&"attack", 23], [&"crit_chance", 0.1], [&"move_speed", 0, 0.02]],
		"It has always known where the bones are.",
		&"got_away",
	],
	&"glass_float":
	[
		"Glass Float",
		&"rod",
		"EPIC",
		[[&"magic", 25], [&"max_mp", 19], [&"crit_chance", 0.03]],
		"It got loose from its net and has been trying to go up ever since.",
		&"got_away",
	],
	&"held_breath":
	[
		"The Held Breath",
		&"staff",
		"EPIC",
		[[&"magic", 25], [&"max_mp", 19], [&"max_hp", 14]],
		"One bubble. Nobody has asked who it belonged to.",
		&"slow_breather",
	],
	&"little_breather":
	[
		"Little Breather",
		&"totem",
		"EPIC",
		[[&"magic", 24], [&"defense", 9], [&"max_hp", 20]],
		"It snores. Put it beside the bed and you'll never sleep alone.",
		&"slow_breather",
	],
	&"ballast":
	[
		"Ballast",
		&"hammer",
		"EPIC",
		[[&"attack", 25], [&"max_hp", 27], [&"defense", 5]],
		"What keeps a ship upright, until somebody swings it.",
		&"slow_breather",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"heaving_line":
	[
		"Heaving Line",
		&"crossbow",
		"EPIC",
		[[&"shot", 13], [&"crit_multiplier", 0.3], [&"crit_chance", 0.04]],
		"Meant for saving people. Aim beside them.",
		&"skipper_below",
	],
	&"whalerib_bow":
	[
		"Whalerib Bow",
		&"bow",
		"EPIC",
		[[&"shot", 13], [&"crit_chance", 0.07], [&"crit_multiplier", 0.15]],
		"It still bends toward the sea.",
		&"got_away",
	],
	&"last_bubble":
	[
		"Last Bubble",
		&"wand",
		"EPIC",
		[[&"shot", 13], [&"max_mp", 23], [&"crit_chance", 0.05]],
		"Pop, and a word comes out. It's never the word you hoped.",
		&"slow_breather",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"fathom":
	[
		"Fathom",
		&"",
		[&"fathom_helm", &"fathom_pauldrons", &"fathom_plate", &"fathom_boots"],
		[
			[2, [[&"max_hp", 36], [&"defense", 9]]],
			[
				3,
				[[&"attack", 0, 0.08]],
				{&"damage_taken": -0.1, &"heal_on_kill": 0.02},
				"You take 10% less damage and kills heal 2% of your health.",
			],
		],
	],
	&"heldbreath":
	[
		"Held Breath",
		&"",
		[&"heldbreath_hood", &"heldbreath_mantle", &"heldbreath_robe", &"heldbreath_slippers"],
		[
			[2, [[&"max_mp", 28], [&"max_hp", 16]]],
			[
				3,
				[[&"power", 0, 0.09]],
				{&"charge_time": -0.15, &"charged_power": 0.12},
				"Charged attacks are ready 15% sooner and hit 12% harder.",
			],
		],
	],
}
