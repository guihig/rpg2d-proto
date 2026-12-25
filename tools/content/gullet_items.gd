extends RefCounted
## What the four bosses of the Gullet drop (dungeon_gear.gd reads this): three
## four-piece sets, a cloak and fourteen weapons, all tier 2.
##
## Balance: the three lieutenants drop rare pieces, Old Hunger epic ones, on par with
## the Sunken Cistern's (cistern_items.gd), which has the same levels. Three pieces of
## a set give its full bonus.

const TIER: int = 2
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 168)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(10, 168)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"long_moray": "the Long Moray",
	&"maiden_prow": "the Maiden Prow",
	&"ninth_mate": "the Ninth Mate",
	&"old_hunger": "Old Hunger",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"jawbound_helm":
	[
		"Jawbound Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 8], [&"max_hp", 9]],
		"You look out between the teeth. It is a strange comfort.",
		&"old_hunger",
	],
	&"jawbound_pauldrons":
	[
		"Jawbound Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 6], [&"max_hp", 5]],
		"It lost these biting an anchor.",
		&"ninth_mate",
	],
	&"jawbound_plate":
	[
		"Jawbound Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 13], [&"attack", 2], [&"max_hp", 14]],
		"Already eaten once. Found too tough.",
		&"old_hunger",
	],
	&"jawbound_boots":
	[
		"Jawbound Boots",
		"FEET",
		"RARE",
		[[&"defense", 5], [&"max_hp", 6]],
		"They grip. Sometimes before you step.",
		&"long_moray",
	],
	&"blackwake_tricorn":
	[
		"Blackwake Tricorn",
		"HEAD",
		"RARE",
		[[&"defense", 3], [&"crit_chance", 0.04]],
		"Every hole in it has a story and a debt.",
		&"ninth_mate",
	],
	&"blackwake_spaulders":
	[
		"Blackwake Spaulders",
		"SHOULDERS",
		"RARE",
		[[&"defense", 3], [&"crit_multiplier", 0.12]],
		"Tarred twice, for luck and for rain.",
		&"maiden_prow",
	],
	&"blackwake_coat":
	[
		"Blackwake Coat",
		"CHEST",
		"EPIC",
		[[&"defense", 7], [&"attack", 4], [&"crit_chance", 0.05]],
		"The pockets are deeper than the coat.",
		&"old_hunger",
	],
	&"blackwake_boots":
	[
		"Blackwake Boots",
		"FEET",
		"RARE",
		[[&"defense", 2], [&"move_speed", 0, 0.05]],
		"They know the way off any ship.",
		&"long_moray",
	],
	&"brinewoven_crown":
	[
		"Brinewoven Crown",
		"HEAD",
		"EPIC",
		[[&"magic", 4], [&"max_mp", 12]],
		"Salt, grown to size.",
		&"old_hunger",
	],
	&"brinewoven_mantle":
	[
		"Brinewoven Mantle",
		"SHOULDERS",
		"RARE",
		[[&"magic", 3], [&"max_hp", 5]],
		"It dries white and never quite dries.",
		&"ninth_mate",
	],
	&"brinewoven_robe":
	[
		"Brinewoven Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 6], [&"defense", 5], [&"max_hp", 12]],
		"Woven on a loom nobody has the other half of.",
		&"old_hunger",
	],
	&"brinewoven_slippers":
	[
		"Brinewoven Slippers",
		"FEET",
		"RARE",
		[[&"max_mp", 8], [&"move_speed", 0, 0.04]],
		"They leave the tide's footprints, not yours.",
		&"maiden_prow",
	],
	&"topsail_cape":
	[
		"Tattered Topsail",
		"CLOAK",
		"EPIC",
		[[&"defense", 5], [&"max_hp", 12], [&"move_speed", 0, 0.03]],
		"It still fills, though there is no wind down there.",
		&"old_hunger",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"moraytooth":
	[
		"Moraytooth",
		&"dagger",
		"RARE",
		[[&"attack", 8], [&"crit_chance", 0.06]],
		"The second row was worse.",
		&"long_moray",
	],
	&"eelspine":
	[
		"Eelspine",
		&"spear",
		"RARE",
		[[&"attack", 8], [&"crit_chance", 0.03], [&"defense", 2]],
		"It bends round corners if you ask it.",
		&"long_moray",
	],
	&"anchorfall":
	[
		"Anchorfall",
		&"axe",
		"RARE",
		[[&"attack", 9], [&"max_hp", 8], [&"move_speed", 0, -0.02]],
		"Drop it where you want to stay.",
		&"ninth_mate",
	],
	&"mates_share":
	[
		"The Mate's Share",
		&"sword",
		"RARE",
		[[&"attack", 9], [&"max_hp", 6]],
		"He always cut it evenly. Everything else, less so.",
		&"ninth_mate",
	],
	&"prowsplinter":
	[
		"Prowsplinter",
		&"staff",
		"RARE",
		[[&"magic", 9], [&"max_mp", 8]],
		"Her hand came with it. It points at land.",
		&"maiden_prow",
	],
	&"lullaby_rod":
	[
		"Lullaby Rod",
		&"rod",
		"RARE",
		[[&"magic", 8], [&"max_mp", 12]],
		"Hum along and you've already lost.",
		&"maiden_prow",
	],
	&"driftwood_saint":
	[
		"Driftwood Saint",
		&"totem",
		"RARE",
		[[&"magic", 8], [&"max_hp", 12]],
		"Nobody remembers of what.",
		&"maiden_prow",
	],
	&"long_swallow":
	[
		"The Long Swallow",
		&"sword",
		"EPIC",
		[[&"attack", 11], [&"crit_chance", 0.04], [&"max_hp", 12]],
		"It goes in easily. That is the trick of it.",
		&"old_hunger",
	],
	&"swallowed_moon":
	[
		"Swallowed Moon",
		&"staff",
		"EPIC",
		[[&"magic", 11], [&"max_mp", 16]],
		"So that is where the tide has been going.",
		&"old_hunger",
	],
	&"aftertaste":
	[
		"Aftertaste",
		&"dagger",
		"EPIC",
		[[&"attack", 10], [&"crit_chance", 0.07]],
		"Lingers.",
		&"old_hunger",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"riggingsong":
	[
		"Riggingsong",
		&"bow",
		"RARE",
		[[&"shot", 6], [&"crit_chance", 0.05]],
		"Every rope on a ship has a note. This was the high one.",
		&"maiden_prow",
	],
	&"deck_gun":
	[
		"Deck Gun",
		&"crossbow",
		"RARE",
		[[&"shot", 6], [&"defense", 4]],
		"Small for a cannon. Large for everything else.",
		&"ninth_mate",
	],
	&"swallowtail":
	[
		"Swallowtail",
		&"bow",
		"EPIC",
		[[&"shot", 7], [&"crit_chance", 0.05], [&"move_speed", 0, 0.02]],
		"Two tips, one string, no patience.",
		&"old_hunger",
	],
	&"glowgut_wand":
	[
		"Glowgut Wand",
		&"wand",
		"EPIC",
		[[&"shot", 7], [&"max_mp", 12]],
		"The light it used to show you the way down.",
		&"old_hunger",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"jawbound":
	[
		"Jawbound",
		&"",
		[&"jawbound_helm", &"jawbound_pauldrons", &"jawbound_plate", &"jawbound_boots"],
		[
			[2, [[&"max_hp", 16], [&"defense", 4]]],
			[
				3,
				[[&"attack", 0, 0.05]],
				{&"heal_on_kill": 0.04},
				"Kills heal 4% of your health.",
			],
		],
	],
	&"blackwake":
	[
		"Blackwake",
		&"",
		[&"blackwake_tricorn", &"blackwake_spaulders", &"blackwake_coat", &"blackwake_boots"],
		[
			[2, [[&"crit_chance", 0.04], [&"move_speed", 0, 0.03]]],
			[
				3,
				[[&"attack", 0, 0.06]],
				{&"unhurt_foes": 0.2},
				"You deal 20% more damage to foes at full health.",
			],
		],
	],
	&"brinewoven":
	[
		"Brinewoven",
		&"",
		[&"brinewoven_crown", &"brinewoven_mantle", &"brinewoven_robe", &"brinewoven_slippers"],
		[
			[2, [[&"max_mp", 16], [&"max_hp", 10]]],
			[
				3,
				[[&"power", 0, 0.06]],
				{&"far_foes": 0.12},
				"You deal 12% more damage to foes 5 tiles away or more.",
			],
		],
	],
}
