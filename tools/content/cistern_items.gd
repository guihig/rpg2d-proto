extends RefCounted
## What the three bosses of the Sunken Cistern drop (dungeon_gear.gd reads this): two
## four-piece sets and ten weapons, all tier 2.
##
## Balance: Old Brassback and the Lotus Matron drop rare pieces, the Cupbearer epic
## ones, all on par with the Amberlands' other gear (amber_items.gd). The full bonus
## comes at three pieces of four.

const TIER: int = 2
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 111)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(8, 111)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"brassback": "Old Brassback",
	&"lotus_matron": "the Lotus Matron",
	&"cupbearer": "the Cupbearer",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"sluicewarden_helm":
	[
		"Sluicewarden Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 8], [&"max_hp", 9]],
		"Turn the crest left and your ears pop.",
		&"cupbearer"
	],
	&"sluicewarden_pauldrons":
	[
		"Sluicewarden Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 6], [&"max_hp", 5]],
		"Barnacles on the left one. They came with it.",
		&"lotus_matron"
	],
	&"sluicewarden_plate":
	[
		"Sluicewarden Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 13], [&"attack", 2], [&"max_hp", 14]],
		"Holds water out, or in, as you like.",
		&"cupbearer"
	],
	&"sluicewarden_boots":
	[
		"Sluicewarden Boots",
		"FEET",
		"RARE",
		[[&"defense", 5], [&"max_hp", 6]],
		"Weighted. Sink with confidence.",
		&"brassback"
	],
	&"lotusborne_crown":
	[
		"Lotusborne Crown",
		"HEAD",
		"EPIC",
		[[&"magic", 4], [&"max_mp", 12]],
		"It closes at dusk. Tilt your head and let it.",
		&"cupbearer"
	],
	&"lotusborne_mantle":
	[
		"Lotusborne Mantle",
		"SHOULDERS",
		"RARE",
		[[&"magic", 3], [&"max_hp", 5]],
		"Petals never wilt while somebody wears them.",
		&"brassback"
	],
	&"lotusborne_robe":
	[
		"Lotusborne Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 6], [&"defense", 5], [&"max_hp", 12]],
		"Always a little damp. Never cold.",
		&"cupbearer"
	],
	&"lotusborne_sandals":
	[
		"Lotusborne Sandals",
		"FEET",
		"RARE",
		[[&"max_mp", 8], [&"move_speed", 0, 0.04]],
		"They do not sink where they should.",
		&"lotus_matron"
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"shellsplitter":
	[
		"Shellsplitter",
		&"axe",
		"RARE",
		[[&"attack", 9], [&"max_hp", 8], [&"move_speed", 0, -0.02]],
		"Two halves of one shell, still arguing.",
		&"brassback"
	],
	&"snapjaw":
	[
		"Snapjaw",
		&"dagger",
		"RARE",
		[[&"attack", 8], [&"crit_chance", 0.06]],
		"Keep your fingers behind the teeth.",
		&"brassback"
	],
	&"sluice_pike":
	[
		"Sluice Pike",
		&"spear",
		"RARE",
		[[&"attack", 8], [&"defense", 4]],
		"For opening gates that would rather stay shut.",
		&"brassback"
	],
	&"lily_totem":
	[
		"Lily Totem",
		&"totem",
		"RARE",
		[[&"magic", 8], [&"max_hp", 12]],
		"The flower is only a hat.",
		&"lotus_matron"
	],
	&"croaking_rod":
	[
		"Croaking Rod",
		&"rod",
		"RARE",
		[[&"magic", 8], [&"max_mp", 12]],
		"It answers back.",
		&"lotus_matron"
	],
	&"dewdrop_wand":
	[
		"Dewdrop Wand",
		&"wand",
		"RARE",
		[[&"shot", 6], [&"max_mp", 10]],
		"One drop, held for three hundred years.",
		&"lotus_matron"
	],
	&"kingspour":
	[
		"King's Pour",
		&"sword",
		"EPIC",
		[[&"attack", 11], [&"crit_chance", 0.04], [&"max_hp", 12]],
		"It cuts the way water does: slowly, then all at once.",
		&"cupbearer"
	],
	&"overflow":
	[
		"Overflow",
		&"staff",
		"EPIC",
		[[&"magic", 11], [&"max_mp", 16]],
		"No king ever said enough.",
		&"cupbearer"
	],
}
## Bows and crossbows, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"reedsong":
	[
		"Reedsong",
		&"bow",
		"RARE",
		[[&"shot", 6], [&"crit_chance", 0.05]],
		"It hums in a crosswind, a little flat.",
		&"lotus_matron"
	],
	&"floodgate":
	[
		"Floodgate",
		&"crossbow",
		"EPIC",
		[[&"shot", 7], [&"crit_multiplier", 0.2], [&"defense", 4]],
		"Pull the lever and stand well to one side.",
		&"cupbearer"
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"sluicewarden":
	[
		"Sluicewarden",
		&"",
		[
			&"sluicewarden_helm",
			&"sluicewarden_pauldrons",
			&"sluicewarden_plate",
			&"sluicewarden_boots"
		],
		[
			[2, [[&"max_hp", 14], [&"defense", 4]]],
			[3, [[&"attack", 0, 0.05]], {&"damage_taken": -0.1}, "You take 10% less damage."],
		]
	],
	&"lotusborne":
	[
		"Lotusborne",
		&"",
		[&"lotusborne_crown", &"lotusborne_mantle", &"lotusborne_robe", &"lotusborne_sandals"],
		[
			[2, [[&"max_mp", 16], [&"max_hp", 10]]],
			[
				3,
				[[&"power", 0, 0.06]],
				{&"mana_regen": 0.25, &"heal_on_kill": 0.02},
				"Mana comes back 25% faster and kills heal 2% of your health."
			],
		]
	],
}
