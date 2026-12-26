extends RefCounted
## What the four bosses of the Rootvault drop (dungeon_gear.gd reads this): three
## four-piece sets, a cape and thirteen weapons, all epic and tier 2.
##
## Balance: on par with the Hourglass Tombs' epics (tombs_items.gd), a step stronger
## where the Taproot drops it. Three pieces of a set give its full bonus.

const TIER: int = 2
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 235)
## The same for RANGED.
const RANGED_ICONS: Vector2i = Vector2i(9, 235)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"lockkeeper": "the Lockkeeper",
	&"mother_static": "Mother Static",
	&"twice_struck": "Ashlar the Twice-Struck",
	&"taproot": "the Taproot",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"copperbound_helm":
	[
		"Copperbound Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 9], [&"max_hp", 10]],
		"There is a slot to look out of, and a slot to put a key in.",
		&"taproot",
	],
	&"copperbound_pauldrons":
	[
		"Copperbound Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 7], [&"max_hp", 8]],
		"They ring if you shrug.",
		&"mother_static",
	],
	&"copperbound_plate":
	[
		"Copperbound Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 15], [&"attack", 2], [&"max_hp", 16]],
		"Nobody has the combination. Good.",
		&"taproot",
	],
	&"copperbound_boots":
	[
		"Copperbound Boots",
		"FEET",
		"EPIC",
		[[&"defense", 7], [&"max_hp", 9]],
		"Eighty years on guard, and only three steps worn into the floor.",
		&"lockkeeper",
	],
	&"livewire_mask":
	[
		"Livewire Mask",
		"HEAD",
		"EPIC",
		[[&"crit_chance", 0.06], [&"crit_multiplier", 0.16], [&"defense", 2]],
		"You can taste tomorrow's weather.",
		&"twice_struck",
	],
	&"livewire_spaulders":
	[
		"Livewire Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 5], [&"crit_chance", 0.05]],
		"Your hair will never lie flat again.",
		&"lockkeeper",
	],
	&"livewire_jerkin":
	[
		"Livewire Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 8], [&"attack", 4], [&"crit_chance", 0.05]],
		"Wool under leather under trouble.",
		&"taproot",
	],
	&"livewire_boots":
	[
		"Livewire Boots",
		"FEET",
		"EPIC",
		[[&"defense", 4], [&"move_speed", 0, 0.07]],
		"You arrive, and then comes the noise.",
		&"mother_static",
	],
	&"deepsap_crown":
	[
		"Deepsap Crown",
		"HEAD",
		"EPIC",
		[[&"magic", 5], [&"max_mp", 14]],
		"It is still growing. Mind the doorways.",
		&"taproot",
	],
	&"deepsap_mantle":
	[
		"Deepsap Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 4], [&"max_hp", 8]],
		"The bark remembers which way is down.",
		&"mother_static",
	],
	&"deepsap_robe":
	[
		"Deepsap Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 7], [&"defense", 6], [&"max_hp", 13]],
		"Stand still in the sun for an hour and you will not need lunch.",
		&"taproot",
	],
	&"deepsap_slippers":
	[
		"Deepsap Slippers",
		"FEET",
		"EPIC",
		[[&"max_mp", 13], [&"move_speed", 0, 0.05]],
		"Rooted whenever you wish, and never when you don't.",
		&"twice_struck",
	],
	&"canopy_cape":
	[
		"Canopy Cape",
		"CLOAK",
		"EPIC",
		[[&"defense", 6], [&"max_hp", 15], [&"max_mp", 6]],
		"It never saw the canopy. It was told about it.",
		&"taproot",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"master_key":
	[
		"The Master Key",
		&"axe",
		"EPIC",
		[[&"attack", 12], [&"max_hp", 14]],
		"Opens anything, though not always at the hinge.",
		&"lockkeeper",
	],
	&"tumbler":
	[
		"Tumbler",
		&"sword",
		"EPIC",
		[[&"attack", 12], [&"crit_chance", 0.04], [&"defense", 3]],
		"You hear a click just before it goes in.",
		&"lockkeeper",
	],
	&"toadtongue":
	[
		"Toadtongue",
		&"dagger",
		"EPIC",
		[[&"attack", 10], [&"crit_chance", 0.09], [&"crit_multiplier", 0.1]],
		"Longer than it looks. Quicker, too.",
		&"mother_static",
	],
	&"croakstone":
	[
		"Croakstone",
		&"totem",
		"EPIC",
		[[&"magic", 11], [&"defense", 4], [&"max_hp", 16]],
		"It says one word, and the word is weather.",
		&"mother_static",
	],
	&"fork_of_heaven":
	[
		"Fork of Heaven",
		&"spear",
		"EPIC",
		[[&"attack", 11], [&"crit_chance", 0.06], [&"max_hp", 6]],
		"He was only going to hold it up for a moment.",
		&"twice_struck",
	],
	&"second_strike":
	[
		"Second Strike",
		&"rod",
		"EPIC",
		[[&"magic", 11], [&"max_mp", 20]],
		"They say it never happens.",
		&"twice_struck",
	],
	&"groundfall":
	[
		"Groundfall",
		&"sword",
		"EPIC",
		[[&"attack", 13], [&"crit_multiplier", 0.15], [&"max_hp", 10]],
		"All lightning wants is to lie down.",
		&"taproot",
	],
	&"thousandth_strike":
	[
		"The Thousandth Strike",
		&"staff",
		"EPIC",
		[[&"magic", 12], [&"max_mp", 14], [&"crit_chance", 0.03]],
		"It counted. It was looking forward to this one.",
		&"taproot",
	],
	&"quickspark":
	[
		"Quickspark",
		&"dagger",
		"EPIC",
		[[&"attack", 11], [&"crit_chance", 0.1]],
		"Gone before you see it. Then so are they.",
		&"taproot",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"coilbow":
	[
		"Coilbow",
		&"bow",
		"EPIC",
		[[&"shot", 7], [&"crit_chance", 0.08]],
		"Wound four hundred times by a man with time.",
		&"twice_struck",
	],
	&"gatebreaker":
	[
		"Gatebreaker",
		&"crossbow",
		"EPIC",
		[[&"shot", 7], [&"crit_multiplier", 0.2], [&"max_hp", 10]],
		"He kept it for people who forgot their key.",
		&"lockkeeper",
	],
	&"branchlight":
	[
		"Branchlight",
		&"bow",
		"EPIC",
		[[&"shot", 8], [&"crit_chance", 0.06], [&"move_speed", 0, 0.02]],
		"Every arrow forks a little on the way.",
		&"taproot",
	],
	&"skyroot_wand":
	[
		"Skyroot Wand",
		&"wand",
		"EPIC",
		[[&"shot", 8], [&"max_mp", 14]],
		"One end in the ground, one end in the storm, you in the middle.",
		&"taproot",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"copperbound":
	[
		"Copperbound",
		&"",
		[&"copperbound_helm", &"copperbound_pauldrons", &"copperbound_plate", &"copperbound_boots"],
		[
			[2, [[&"max_hp", 20], [&"defense", 6]]],
			[
				3,
				[[&"attack", 0, 0.08]],
				{&"damage_taken": -0.1, &"boss_foes": 0.08},
				"You take 10% less damage and deal 8% more to bosses.",
			],
		],
	],
	&"livewire":
	[
		"Livewire",
		&"",
		[&"livewire_mask", &"livewire_spaulders", &"livewire_jerkin", &"livewire_boots"],
		[
			[2, [[&"crit_chance", 0.06], [&"move_speed", 0, 0.03]]],
			[
				3,
				[[&"crit_multiplier", 0.25]],
				{&"attack_speed": 0.08, &"dodge_cooldown": -0.15},
				"Melee attacks are 8% faster and dodges are ready 15% sooner.",
			],
		],
	],
	&"deepsap":
	[
		"Deepsap",
		&"",
		[&"deepsap_crown", &"deepsap_mantle", &"deepsap_robe", &"deepsap_slippers"],
		[
			[2, [[&"max_mp", 18], [&"max_hp", 14]]],
			[
				3,
				[[&"power", 0, 0.08]],
				{&"skill_cooldown": -0.12, &"mana_regen": 0.2},
				"Skills are ready 12% sooner and mana comes back 20% faster.",
			],
		],
	],
}
