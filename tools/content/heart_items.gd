extends RefCounted
## What the four bosses of the Warden's Heart drop (dungeon_gear.gd reads this):
## three five-piece sets, eight weapons and the Warden's cloak, all epic. The
## Warden's list also holds what only it gave before: legendaries, the Wisp Echo
## and the best bag, with small weights.
##
## Balance: pieces are on par with, or a little over, other epics
## (armor_loot.gd); the sets are the strongest of the dungeon sets.

## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(6, 69)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(8, 54)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"cinder_maw": "the Cinder Maw",
	&"ashen_vow": "the Ashen Vow",
	&"marrow_choir": "the Marrow Choir",
	&"hollow_warden": "the Hollow Warden",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"vowkeeper_helm":
	[
		"Vowkeeper Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 5], [&"max_hp", 7]],
		"Nobody inside. It still turns to look.",
		&"marrow_choir"
	],
	&"vowkeeper_pauldrons":
	[
		"Vowkeeper Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 5], [&"max_hp", 7]],
		"The oath is carved where only the wearer can feel it.",
		&"hollow_warden"
	],
	&"vowkeeper_plate":
	[
		"Vowkeeper Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 9], [&"max_hp", 12]],
		"Warm on the left side, always.",
		&"hollow_warden"
	],
	&"vowkeeper_greaves":
	[
		"Vowkeeper Greaves",
		"LEGS",
		"EPIC",
		[[&"defense", 5], [&"max_hp", 5]],
		"They have only ever walked forward.",
		&"ashen_vow"
	],
	&"vowkeeper_sabatons":
	[
		"Vowkeeper Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 4], [&"max_hp", 6]],
		"Fused once in the slag, and pried apart.",
		&"cinder_maw"
	],
	&"slagscale_hood":
	[
		"Slagscale Hood",
		"HEAD",
		"EPIC",
		[[&"crit_chance", 0.05], [&"crit_multiplier", 0.15]],
		"It hisses in the rain.",
		&"marrow_choir"
	],
	&"slagscale_spaulders":
	[
		"Slagscale Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 3], [&"crit_chance", 0.05]],
		"Shed scales, still glowing at the edge.",
		&"hollow_warden"
	],
	&"slagscale_jerkin":
	[
		"Slagscale Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 5], [&"attack", 3], [&"crit_chance", 0.05]],
		"Cooled on the outside.",
		&"hollow_warden"
	],
	&"slagscale_leggings":
	[
		"Slagscale Leggings",
		"LEGS",
		"EPIC",
		[[&"defense", 3], [&"crit_chance", 0.03], [&"crit_multiplier", 0.1]],
		"Cut from the belly, where it bends.",
		&"ashen_vow"
	],
	&"slagscale_boots":
	[
		"Slagscale Boots",
		"FEET",
		"EPIC",
		[[&"defense", 2], [&"move_speed", 0, 0.07]],
		"You leave small fires.",
		&"cinder_maw"
	],
	&"marrowsong_cowl":
	[
		"Marrowsong Cowl",
		"HEAD",
		"EPIC",
		[[&"magic", 3], [&"max_mp", 8]],
		"You can hear the low part from inside.",
		&"marrow_choir"
	],
	&"marrowsong_mantle":
	[
		"Marrowsong Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 3], [&"max_mp", 8]],
		"Forty small bones, all in tune.",
		&"hollow_warden"
	],
	&"marrowsong_robe":
	[
		"Marrowsong Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 6], [&"max_mp", 12]],
		"The Choir made it for whoever comes last.",
		&"hollow_warden"
	],
	&"marrowsong_leggings":
	[
		"Marrowsong Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 2], [&"max_mp", 9]],
		"The knight kept them folded under his shield.",
		&"ashen_vow"
	],
	&"marrowsong_slippers":
	[
		"Marrowsong Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 2], [&"move_speed", 0, 0.03]],
		"Not a sound on ash.",
		&"cinder_maw"
	],
	&"wardens_shroud":
	[
		"The Warden's Shroud",
		"CLOAK",
		"EPIC",
		[[&"max_hp", 14], [&"defense", 4]],
		"It covered the Heart. Now it covers yours.",
		&"hollow_warden"
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"last_oath":
	[
		"Last Oath",
		&"sword",
		"EPIC",
		[[&"attack", 8], [&"defense", 3], [&"max_hp", 6]],
		"I will stand here. That was all of it.",
		&"ashen_vow"
	],
	&"slagcleaver":
	[
		"Slagcleaver",
		&"axe",
		"EPIC",
		[[&"attack", 9], [&"crit_multiplier", 0.2], [&"move_speed", 0, -0.04]],
		"The edge is the part that never cooled.",
		&"cinder_maw"
	],
	&"oathsplinter":
	[
		"Oathsplinter",
		&"dagger",
		"EPIC",
		[[&"attack", 7], [&"crit_chance", 0.08]],
		"Broken off, like a promise.",
		&"ashen_vow"
	],
	&"magma_pike":
	[
		"Magma Pike",
		&"spear",
		"EPIC",
		[[&"attack", 8], [&"move_speed", 0, 0.04]],
		"Hold the dark end.",
		&"cinder_maw"
	],
	&"chorister_rod":
	[
		"Chorister's Rod",
		&"rod",
		"EPIC",
		[[&"magic", 7], [&"max_mp", 16]],
		"Raise it, and somebody sings.",
		&"marrow_choir"
	],
	&"grinning_totem":
	[
		"Grinning Totem",
		&"totem",
		"EPIC",
		[[&"magic", 7], [&"defense", 4], [&"max_hp", 8]],
		"Three heads agree on nothing.",
		&"marrow_choir"
	],
	&"heartspire":
	[
		"Heartspire",
		&"staff",
		"EPIC",
		[[&"magic", 8], [&"crit_chance", 0.05], [&"max_mp", 8]],
		"It beats once a day. Your hand learns to wait.",
		&"hollow_warden"
	],
	&"marrow_wand":
	[
		"Marrow Wand",
		&"wand",
		"EPIC",
		[[&"shot", 4], [&"crit_chance", 0.06]],
		"The tune in it has no end, only rests.",
		&"marrow_choir"
	],
}
## Bows and crossbows, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"ribcage_arbalest":
	[
		"Ribcage Arbalest",
		&"crossbow",
		"EPIC",
		[[&"shot", 4], [&"crit_multiplier", 0.2]],
		"It draws a breath before every shot.",
		&"marrow_choir"
	],
	&"heartstring":
	[
		"Heartstring",
		&"bow",
		"EPIC",
		[[&"shot", 4], [&"crit_chance", 0.06], [&"move_speed", 0, 0.03]],
		"Pluck it once and the whole mountain hears.",
		&"hollow_warden"
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"vowkeeper":
	[
		"Vowkeeper",
		&"",
		[
			&"vowkeeper_helm",
			&"vowkeeper_pauldrons",
			&"vowkeeper_plate",
			&"vowkeeper_greaves",
			&"vowkeeper_sabatons",
		],
		[
			[2, [[&"max_hp", 14], [&"defense", 4]]],
			[
				4,
				[[&"attack", 0, 0.06]],
				{&"damage_taken": -0.12, &"heal_on_kill": 0.02},
				"You take 12% less damage and kills heal 2% of your health."
			],
		]
	],
	&"slagscale":
	[
		"Slagscale",
		&"",
		[
			&"slagscale_hood",
			&"slagscale_spaulders",
			&"slagscale_jerkin",
			&"slagscale_leggings",
			&"slagscale_boots",
		],
		[
			[2, [[&"crit_chance", 0.06], [&"max_hp", 8]]],
			[
				4,
				[[&"crit_multiplier", 0.35]],
				{&"charge_time": -0.15, &"dodge_cooldown": -0.15},
				"Charged attacks and dodges are ready 15% sooner."
			],
		]
	],
	&"marrowsong":
	[
		"Marrowsong",
		&"",
		[
			&"marrowsong_cowl",
			&"marrowsong_mantle",
			&"marrowsong_robe",
			&"marrowsong_leggings",
			&"marrowsong_slippers",
		],
		[
			[2, [[&"max_mp", 14], [&"power", 0, 0.06]]],
			[
				4,
				[[&"max_hp", 10]],
				{&"skill_cooldown": -0.15, &"charged_power": 0.12},
				"Skills are ready 15% sooner and charged attacks hit 12% harder."
			],
		]
	],
}
## Things that can also drop from a boss, though not only there: [id, weight]. An
## item of the boss's own has weight OWN_WEIGHT; legendaries made for another
## class are left out (LootTable.is_for).
const OWN_WEIGHT: int = 6
const EXTRAS: Dictionary[StringName, Array] = {
	&"hollow_warden":
	[
		[&"wisp_echo", 3],
		[&"hollowsilk_bag", 2],
		[&"dawnkeeper", 1],
		[&"mountainfall", 1],
		[&"sunforged_helm", 1],
		[&"sunforged_plate", 1],
		[&"skysplinter", 2],
		[&"galewoven_jerkin", 1],
		[&"galewing_cloak", 1],
		[&"skyglass_staff", 1],
		[&"first_light_quill", 1],
		[&"starbrim_hat", 1],
		[&"quiet_stars_robe", 1],
		[&"hushfang", 1],
		[&"thornkiss", 1],
		[&"nameless_cowl", 1],
		[&"nightweave_leathers", 1],
		[&"choirbound_rod", 2],
		[&"lanternhorn_circlet", 1],
		[&"many_voices_vestment", 1],
		[&"eldest_root", 2],
		[&"eldertide_crown", 1],
		[&"heartgrove_robe", 1],
		[&"windwhistle", 1],
		[&"final_word", 1],
		[&"whisperlatch", 1],
		[&"soulthread_wand", 1],
		[&"springwake", 1],
	],
}
