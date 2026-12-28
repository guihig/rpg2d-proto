extends RefCounted
## What the three bosses of the Stormloft drop (dungeon_gear.gd reads this): two four-piece
## sets and eleven weapons, all epic and tier 6.
##
## Balance: for levels 42-43, the Marrow Well's flat stats x1.4 and percents x1.15: main stat
## about 92, a little above the Skyfold's open-world epics (90), as dungeons are.

const TIER: int = 6
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(16, 199)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(24, 199)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"jarred_gale": "the Jarred Gale",
	&"thunder_ram": "the Thunder Ram",
	&"the_bolt": "the Bolt That Stayed",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"rodguard_helm":
	[
		"Rodguard Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 56], [&"max_hp", 69]],
		"Copper, with a spike on top to take the strike instead of you. Mostly it does.",
		&"thunder_ram",
	],
	&"rodguard_pauldrons":
	[
		"Rodguard Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 49], [&"attack", 15], [&"max_hp", 49]],
		"Coiled copper wire, layer on layer. Your hair stands up when you put them on.",
		&"jarred_gale",
	],
	&"rodguard_plate":
	[
		"Rodguard Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 99], [&"attack", 18], [&"max_hp", 95]],
		"Plate with a copper strap down the back to carry a bolt to your boots and away.",
		&"the_bolt",
	],
	&"rodguard_boots":
	[
		"Rodguard Boots",
		"FEET",
		"EPIC",
		[[&"defense", 50], [&"max_hp", 62]],
		"Soled with copper. They earth whatever hits you, and leave scorch marks on the boards.",
		&"thunder_ram",
	],
	&"stormweave_cowl":
	[
		"Stormweave Cowl",
		"HEAD",
		"EPIC",
		[[&"magic", 21], [&"defense", 17], [&"max_mp", 56]],
		"Woven from cloud on a loom with copper pins. It smells of rain.",
		&"jarred_gale",
	],
	&"stormweave_mantle":
	[
		"Stormweave Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 21], [&"defense", 21], [&"max_hp", 46]],
		"Grey as the underside of a thunderhead, and it crackles when you shrug.",
		&"thunder_ram",
	],
	&"stormweave_robe":
	[
		"Stormweave Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 38], [&"defense", 56], [&"max_hp", 77]],
		"The stormsingers' own. Spells cast in it come out with a roll of thunder behind.",
		&"the_bolt",
	],
	&"stormweave_slippers":
	[
		"Stormweave Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 15], [&"defense", 22], [&"move_speed", 0, 0.057]],
		"So light they barely touch the boards. The wind has to hold them down.",
		&"jarred_gale",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"rodblade":
	[
		"Rodblade",
		&"sword",
		"EPIC",
		[[&"attack", 91], [&"crit_chance", 0.069], [&"max_hp", 57]],
		"Cut from the tip of an old lightning rod. Strike it on anything and it sparks.",
		&"thunder_ram",
	],
	&"jar_breaker":
	[
		"Jar Breaker",
		&"axe",
		"EPIC",
		[[&"attack", 94], [&"crit_multiplier", 0.38]],
		"The rodkeepers keep one by every rack, for jars that have to be let out quickly.",
		&"jarred_gale",
	],
	&"catwalk_pike":
	[
		"Catwalk Pike",
		&"spear",
		"EPIC",
		[[&"attack", 91], [&"crit_chance", 0.069], [&"crit_multiplier", 0.241]],
		"Long enough to reach a gustlet from the catwalk without leaning over.",
		&"the_bolt",
	],
	&"ram_horn_knife":
	[
		"Ram Horn Knife",
		&"dagger",
		"EPIC",
		[[&"attack", 87], [&"crit_chance", 0.138], [&"crit_multiplier", 0.287]],
		"A splinter off the Thunder Ram's horn. It is still a little charged.",
		&"thunder_ram",
	],
	&"conductor_rod":
	[
		"Conductor Rod",
		&"rod",
		"EPIC",
		[[&"magic", 94], [&"max_mp", 67], [&"crit_chance", 0.057]],
		"Copper wound round copper. A spell goes down it like lightning down a rod.",
		&"thunder_ram",
	],
	&"loftkeeper_staff":
	[
		"Loftkeeper Staff",
		&"staff",
		"EPIC",
		[[&"magic", 91], [&"max_mp", 67], [&"max_hp", 53]],
		"The loftmasters tap the jars with these. A full jar rings; a cracked one buzzes.",
		&"the_bolt",
	],
	&"jarred_totem":
	[
		"Jarred Totem",
		&"totem",
		"EPIC",
		[[&"magic", 88], [&"defense", 34], [&"max_hp", 71]],
		"A little storm in a little jar on a stick. The spirits come when it rumbles.",
		&"jarred_gale",
	],
	&"thunder_maul":
	[
		"Thunder Maul",
		&"hammer",
		"EPIC",
		[[&"attack", 94], [&"max_hp", 95], [&"defense", 21]],
		"A copper drum of a hammer. The bang comes a moment after the blow.",
		&"jarred_gale",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"forked_bow":
	[
		"Forked Bow",
		&"bow",
		"EPIC",
		[[&"shot", 46], [&"crit_chance", 0.103], [&"crit_multiplier", 0.287]],
		"Its string was a bolt of lightning once, for a moment. Its arrows fork.",
		&"thunder_ram",
	],
	&"static_crossbow":
	[
		"Static Crossbow",
		&"crossbow",
		"EPIC",
		[[&"shot", 46], [&"crit_multiplier", 0.517], [&"crit_chance", 0.057]],
		"Wind the crank and it charges up. Don't touch the bolt before you shoot it.",
		&"jarred_gale",
	],
	&"bottled_wand":
	[
		"Bottled Wand",
		&"wand",
		"EPIC",
		[[&"shot", 46], [&"max_mp", 71], [&"crit_chance", 0.069]],
		"A glass rod with a breath of storm stoppered in it. Shake before use.",
		&"the_bolt",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"rodguard":
	[
		"Rodguard",
		&"",
		[&"rodguard_helm", &"rodguard_pauldrons", &"rodguard_plate", &"rodguard_boots"],
		[
			[2, [[&"max_hp", 127], [&"defense", 34]]],
			[
				3,
				[[&"attack", 0, 0.12]],
				{&"damage_taken": -0.1, &"attack_speed": 0.08},
				"You take 10% less damage and swing 8% faster.",
			],
		],
	],
	&"stormweave":
	[
		"Stormweave",
		&"",
		[&"stormweave_cowl", &"stormweave_mantle", &"stormweave_robe", &"stormweave_slippers"],
		[
			[2, [[&"max_mp", 95], [&"max_hp", 57]]],
			[
				3,
				[[&"power", 0, 0.13]],
				{&"skill_cooldown": -0.15, &"mana_regen": 0.15},
				"Skills are ready 15% sooner and mana comes back 15% faster.",
			],
		],
	],
}
