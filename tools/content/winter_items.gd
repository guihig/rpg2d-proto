extends RefCounted
## What the four bosses of the Long Winter drop (dungeon_gear.gd reads this): three sets
## of five, a cloak and eleven weapons, all epic and tier 3. The Guest also holds the
## legendary gear of the north: armor (at the end of ARMOR) and weapons (LEGENDS), four
## things for each class, with small weights.
##
## Balance: the raid of tier 3, so its epics are a step over the Crownless Hall's. A
## legendary is on par with them, plus its power.

const TIER: int = 3
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 338)
## The same for RANGED and LEGENDS.
const RANGED_ICONS: Vector2i = Vector2i(8, 338)
const LEGEND_ICONS: Vector2i = Vector2i(0, 339)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"white_hound": "Heel, the White Hound",
	&"kind_host": "the Kind Host",
	&"quarter_to_spring": "Quarter to Spring",
	&"winter_guest": "Winter, the Guest",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"overwinter_helm":
	[
		"Overwinter Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 18], [&"max_hp", 22]],
		"There is a knocker on it. People do, and then they run.",
		&"quarter_to_spring",
	],
	&"overwinter_pauldrons":
	[
		"Overwinter Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 16], [&"attack", 5], [&"max_hp", 15]],
		"Snow settles on them and is not asked to leave.",
		&"winter_guest",
	],
	&"overwinter_plate":
	[
		"Overwinter Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 32], [&"attack", 7], [&"max_hp", 31]],
		"Bolted at the front, for forty years, from habit.",
		&"winter_guest",
	],
	&"overwinter_greaves":
	[
		"Overwinter Greaves",
		"LEGS",
		"EPIC",
		[[&"defense", 18], [&"max_hp", 21]],
		"They have stood in a doorway longer than most doors.",
		&"kind_host",
	],
	&"overwinter_sabatons":
	[
		"Overwinter Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 16], [&"attack", 2], [&"max_hp", 18]],
		"Wipe them. Honestly, wipe them.",
		&"white_hound",
	],
	&"frostfern_hood":
	[
		"Frostfern Hood",
		"HEAD",
		"EPIC",
		[[&"defense", 10], [&"attack", 6], [&"crit_chance", 0.05]],
		"It grew on the window overnight. By morning it had your measurements.",
		&"quarter_to_spring",
	],
	&"frostfern_spaulders":
	[
		"Frostfern Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 10], [&"attack", 6], [&"crit_multiplier", 0.14]],
		"Breathe on them and they change their pattern.",
		&"winter_guest",
	],
	&"frostfern_jerkin":
	[
		"Frostfern Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 22], [&"attack", 9], [&"max_hp", 22]],
		"No two alike. The other one is looking for you.",
		&"winter_guest",
	],
	&"frostfern_leggings":
	[
		"Frostfern Leggings",
		"LEGS",
		"EPIC",
		[[&"defense", 12], [&"attack", 5], [&"crit_chance", 0.04]],
		"Quiet as a pane of glass, right up until.",
		&"kind_host",
	],
	&"frostfern_boots":
	[
		"Frostfern Boots",
		"FEET",
		"EPIC",
		[[&"defense", 10], [&"attack", 5], [&"move_speed", 0, 0.06]],
		"They leave small white flowers, and no tracks.",
		&"white_hound",
	],
	&"hearthlight_cowl":
	[
		"Hearthlight Cowl",
		"HEAD",
		"EPIC",
		[[&"magic", 8], [&"defense", 5], [&"max_mp", 20]],
		"Somebody left a candle on for you.",
		&"quarter_to_spring",
	],
	&"hearthlight_mantle":
	[
		"Hearthlight Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 7], [&"defense", 7], [&"max_hp", 16]],
		"Warm where a hand would be.",
		&"winter_guest",
	],
	&"hearthlight_robe":
	[
		"Hearthlight Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 13], [&"defense", 18], [&"max_hp", 25]],
		"The whole kitchen had a hand in it. You can smell the onions.",
		&"winter_guest",
	],
	&"hearthlight_leggings":
	[
		"Hearthlight Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 7], [&"defense", 9], [&"max_mp", 18]],
		"Dried on the stove rail, every night since.",
		&"kind_host",
	],
	&"hearthlight_slippers":
	[
		"Hearthlight Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 5], [&"defense", 8], [&"move_speed", 0, 0.05]],
		"The dog brought them. It has never brought them to him.",
		&"white_hound",
	],
	&"good_blanket":
	[
		"The Good Blanket",
		"CLOAK",
		"EPIC",
		[[&"defense", 13], [&"max_hp", 25], [&"crit_chance", 0.03]],
		"For guests only. They'll make an exception.",
		&"winter_guest",
	],
	# Legendary. After the boss: class, specials, what they do.
	&"thawbreaker_helm":
	[
		"Thawbreaker Helm",
		"HEAD",
		"LEGENDARY",
		[[&"defense", 18], [&"attack", 6], [&"max_hp", 18]],
		"First the drip. Then the crack. Then the whole river, at once.",
		&"winter_guest",
		&"warrior",
		{&"charge_time": -0.15},
		"Charged attacks are ready 15% sooner.",
	],
	&"thawbreaker_plate":
	[
		"Thawbreaker Plate",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 32], [&"attack", 7], [&"max_hp", 31]],
		"The ice held all winter. It was very proud of that.",
		&"winter_guest",
		&"warrior",
		{&"damage_taken": -0.08, &"low_hp_defense": 20.0},
		"You take 8% less damage. Below half health: +20 defense.",
	],
	&"snowline_jerkin":
	[
		"Snowline Jerkin",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 20], [&"attack", 10], [&"move_speed", 0, 0.05]],
		"Above it nothing grows. Below it nothing sees you coming.",
		&"winter_guest",
		&"ranger",
		{&"far_foes": 0.14},
		"You deal 14% more damage to far foes.",
	],
	&"goosewing_cloak":
	[
		"Goosewing Cloak",
		"CLOAK",
		"LEGENDARY",
		[[&"defense", 11], [&"attack", 7], [&"crit_chance", 0.05]],
		"They always know the way back. Nobody has asked how.",
		&"winter_guest",
		&"ranger",
		{&"moving_power": 0.12},
		"You deal 12% more damage while you move.",
	],
	&"stillpoint_hat":
	[
		"Stillpoint Hat",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 10], [&"max_mp", 24]],
		"The snow falls all around it, and stops, and looks.",
		&"winter_guest",
		&"mage",
		{&"high_mana_power": 0.12},
		"Above 80% mana: +12% magic.",
	],
	&"stillpoint_robe":
	[
		"Stillpoint Robe",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 15], [&"defense", 15], [&"max_mp", 26]],
		"In the middle of the storm there is a small, tidy silence.",
		&"winter_guest",
		&"mage",
		{&"skill_cooldown": -0.12, &"mana_regen": 0.15},
		"Skills are ready 12% sooner and mana comes back 15% faster.",
	],
	&"lastlight_cowl":
	[
		"Lastlight Cowl",
		"HEAD",
		"LEGENDARY",
		[[&"attack", 8], [&"crit_multiplier", 0.22], [&"defense", 8]],
		"Four in the afternoon, in the north, in December. Your hour.",
		&"winter_guest",
		&"rogue",
		{&"crit_hits": 0.12},
		"Critical hits deal 12% more damage.",
	],
	&"lastlight_leathers":
	[
		"Lastlight Leathers",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 19], [&"attack", 9], [&"crit_chance", 0.07]],
		"The sun goes down behind you, whichever way you face.",
		&"winter_guest",
		&"rogue",
		{&"dodge_cooldown": -0.2, &"close_foes": 0.08},
		"Dodges are ready 20% sooner and you deal 8% more damage to foes beside you.",
	],
	&"namesake_circlet":
	[
		"Namesake Circlet",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 10], [&"max_mp", 24]],
		"A little card at every place. They will all come.",
		&"winter_guest",
		&"summoner",
		{&"minion_haste": 0.18},
		"Spirits attack 18% faster.",
	],
	&"namesake_vestment":
	[
		"Namesake Vestment",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 14], [&"defense", 15], [&"max_mp", 25]],
		"Everybody in it is called the same as you. It saves time.",
		&"winter_guest",
		&"summoner",
		{&"extra_minions": 1.0},
		"You can keep one more spirit.",
	],
	&"snowdrop_crown":
	[
		"Snowdrop Crown",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 9], [&"defense", 9], [&"max_hp", 18]],
		"The first thing up. It never looks surprised.",
		&"winter_guest",
		&"druid",
		{&"bloom_heal": 0.35},
		"Bloom heals 35% more.",
	],
	&"snowdrop_robe":
	[
		"Snowdrop Robe",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 14], [&"defense", 18], [&"max_hp", 26]],
		"Under the snow it was green the whole time.",
		&"winter_guest",
		&"druid",
		{&"heal_power": 0.18, &"mana_regen": 0.15},
		"Your heals are 18% stronger and mana comes back 15% faster.",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"good_manners":
	[
		"Good Manners",
		&"sword",
		"EPIC",
		[[&"attack", 28], [&"crit_chance", 0.06], [&"max_hp", 20]],
		"It bows first. That's the whole trick.",
		&"kind_host",
	],
	&"heavy_luggage":
	[
		"Heavy Luggage",
		&"hammer",
		"EPIC",
		[[&"attack", 28], [&"max_hp", 31], [&"defense", 7]],
		"He said he was only staying the night. Lift this.",
		&"white_hound",
	],
	&"window_breaker":
	[
		"Window Breaker",
		&"axe",
		"EPIC",
		[[&"attack", 28], [&"crit_multiplier", 0.27]],
		"Somebody has to let some air in.",
		&"quarter_to_spring",
	],
	&"hounds_tooth":
	[
		"Hound's Tooth",
		&"dagger",
		"EPIC",
		[[&"attack", 26], [&"crit_chance", 0.1], [&"crit_multiplier", 0.2]],
		"It came out in your boot. The dog doesn't seem to mind.",
		&"white_hound",
	],
	&"hour_hand":
	[
		"The Hour Hand",
		&"spear",
		"EPIC",
		[[&"attack", 27], [&"crit_chance", 0.05], [&"max_hp", 16]],
		"It points at you. It has been about to for forty years.",
		&"quarter_to_spring",
	],
	&"whiteout":
	[
		"Whiteout",
		&"staff",
		"EPIC",
		[[&"magic", 28], [&"max_mp", 22], [&"crit_chance", 0.05]],
		"Shake it, and wait for everybody to stop talking.",
		&"quarter_to_spring",
	],
	&"silver_teapot":
	[
		"The Silver Teapot",
		&"rod",
		"EPIC",
		[[&"magic", 27], [&"max_mp", 22], [&"max_hp", 18]],
		"One more cup. It's always one more cup.",
		&"kind_host",
	],
	&"good_chair":
	[
		"The Good Chair",
		&"totem",
		"EPIC",
		[[&"magic", 26], [&"defense", 11], [&"max_hp", 23]],
		"A small one. It walks behind you, in case you're tired.",
		&"winter_guest",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"frosted_bow":
	[
		"Frosted Bow",
		&"bow",
		"EPIC",
		[[&"shot", 15], [&"crit_chance", 0.08], [&"crit_multiplier", 0.2]],
		"The string sings one note, and icicles answer it.",
		&"quarter_to_spring",
	],
	&"door_chain":
	[
		"Door Chain",
		&"crossbow",
		"EPIC",
		[[&"shot", 15], [&"crit_multiplier", 0.35], [&"crit_chance", 0.04]],
		"Open it a crack and see who it is. Then decide.",
		&"kind_host",
	],
	&"blue_candle":
	[
		"The Blue Candle",
		&"wand",
		"EPIC",
		[[&"shot", 15], [&"max_mp", 26], [&"crit_chance", 0.05]],
		"It burns cold, and it's the only thing in the house that minds.",
		&"winter_guest",
	],
}
## The legendary weapons, a main and a ranged one per class: after the boss come the
## class, the specials and what they do.
const LEGENDS: Dictionary[StringName, Array] = {
	&"first_thaw":
	[
		"First Thaw",
		&"sword",
		"LEGENDARY",
		[[&"attack", 28], [&"max_hp", 24], [&"crit_multiplier", 0.2]],
		"One drop falls off the end of it, and somewhere a road opens.",
		&"winter_guest",
		&"warrior",
		{&"charged_power": 0.25},
		"Charged attacks hit 25% harder.",
	],
	&"north_of_north":
	[
		"North of North",
		&"spear",
		"LEGENDARY",
		[[&"attack", 27], [&"crit_chance", 0.06], [&"move_speed", 0, 0.03]],
		"The needle spins. You go that way.",
		&"winter_guest",
		&"ranger",
		{&"far_foes": 0.12, &"extra_charged_shots": 1.0},
		"You deal 12% more damage to far foes, and charged volleys fire one more shot.",
	],
	&"six_sided_silence":
	[
		"Six-Sided Silence",
		&"staff",
		"LEGENDARY",
		[[&"magic", 28], [&"max_mp", 26], [&"crit_chance", 0.05]],
		"No two have ever been the same. This is the one they all copied.",
		&"winter_guest",
		&"mage",
		{&"extra_shots": 1.0},
		"Your bolts come with one more.",
	],
	&"cold_shoulder":
	[
		"The Cold Shoulder",
		&"dagger",
		"LEGENDARY",
		[[&"attack", 26], [&"crit_chance", 0.12], [&"crit_multiplier", 0.25]],
		"Turn it on somebody. They'll feel it for days.",
		&"winter_guest",
		&"rogue",
		{&"unhurt_foes": 0.25},
		"You deal 25% more damage to foes at full health.",
	],
	&"full_house":
	[
		"Full House",
		&"rod",
		"LEGENDARY",
		[[&"magic", 27], [&"max_mp", 24], [&"max_hp", 20]],
		"There's always room for one more. There is always one more.",
		&"winter_guest",
		&"summoner",
		{&"minion_power": 0.15, &"minion_duration": 0.3},
		"Spirits deal 15% more damage and stay 30% longer.",
	],
	&"green_under_it":
	[
		"Green Under It",
		&"totem",
		"LEGENDARY",
		[[&"magic", 27], [&"defense", 11], [&"max_hp", 25]],
		"Brush the snow off anything, and look.",
		&"winter_guest",
		&"druid",
		{&"bloom_heal": 0.4, &"heal_power": 0.1},
		"Bloom heals 40% more and all your heals 10%.",
	],
	&"door_slam":
	[
		"Door Slam",
		&"crossbow",
		"LEGENDARY",
		[[&"shot", 16], [&"crit_multiplier", 0.35], [&"max_hp", 20]],
		"The end of a very long conversation.",
		&"winter_guest",
		&"warrior",
		{&"boss_foes": 0.14},
		"You deal 14% more damage to bosses.",
	],
	&"wild_geese":
	[
		"Wild Geese",
		&"bow",
		"LEGENDARY",
		[[&"shot", 16], [&"crit_chance", 0.09], [&"move_speed", 0, 0.03]],
		"They go over at night. You hear them, and you think of somebody.",
		&"winter_guest",
		&"ranger",
		{&"extra_shots": 1.0},
		"You loose one more arrow.",
	],
	&"crystal_clear":
	[
		"Crystal Clear",
		&"wand",
		"LEGENDARY",
		[[&"shot", 16], [&"max_mp", 26], [&"crit_chance", 0.05]],
		"Is that understood?",
		&"winter_guest",
		&"mage",
		{&"bullet_reach": 0.25, &"crit_hits": 0.1},
		"Your bolts fly 25% farther and critical hits deal 10% more damage.",
	],
	&"black_ice":
	[
		"Black Ice",
		&"crossbow",
		"LEGENDARY",
		[[&"shot", 16], [&"crit_chance", 0.1], [&"crit_multiplier", 0.2]],
		"By the time they see it they are already sitting down.",
		&"winter_guest",
		&"rogue",
		{&"unhurt_foes": 0.18},
		"You deal 18% more damage to foes at full health.",
	],
	&"guest_list":
	[
		"The Guest List",
		&"wand",
		"LEGENDARY",
		[[&"shot", 16], [&"max_mp", 26], [&"max_hp", 14]],
		"Every name on it turns up. Some of them have been late for years.",
		&"winter_guest",
		&"summoner",
		{&"minion_power": 0.14},
		"Spirits deal 14% more damage.",
	],
	&"april":
	[
		"April",
		&"wand",
		"LEGENDARY",
		[[&"shot", 16], [&"max_mp", 20], [&"max_hp", 18]],
		"Say it quietly. Say it again.",
		&"winter_guest",
		&"druid",
		{&"mana_regen": 0.3, &"bloom_heal": 0.2},
		"Mana comes back 30% faster and Bloom heals 20% more.",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"overwinter":
	[
		"Overwinter",
		&"",
		[
			&"overwinter_helm",
			&"overwinter_pauldrons",
			&"overwinter_plate",
			&"overwinter_greaves",
			&"overwinter_sabatons"
		],
		[
			[2, [[&"max_hp", 46], [&"defense", 12]]],
			[
				4,
				[[&"attack", 0, 0.1]],
				{&"damage_taken": -0.12, &"heal_on_kill": 0.03},
				"You take 12% less damage and kills heal 3% of your health.",
			],
		],
	],
	&"frostfern":
	[
		"Frostfern",
		&"",
		[
			&"frostfern_hood",
			&"frostfern_spaulders",
			&"frostfern_jerkin",
			&"frostfern_leggings",
			&"frostfern_boots"
		],
		[
			[2, [[&"crit_chance", 0.07], [&"max_hp", 26]]],
			[
				4,
				[[&"crit_multiplier", 0.38]],
				{&"attack_speed": 0.1, &"dodge_cooldown": -0.15},
				"Melee attacks are 10% faster and dodges are ready 15% sooner.",
			],
		],
	],
	&"hearthlight":
	[
		"Hearthlight",
		&"",
		[
			&"hearthlight_cowl",
			&"hearthlight_mantle",
			&"hearthlight_robe",
			&"hearthlight_leggings",
			&"hearthlight_slippers"
		],
		[
			[2, [[&"max_mp", 36], [&"power", 0, 0.06]]],
			[
				4,
				[[&"max_hp", 34]],
				{&"skill_cooldown": -0.15, &"charged_power": 0.15},
				"Skills are ready 15% sooner and charged attacks hit 15% harder.",
			],
		],
	],
}
