extends RefCounted
## What the four bosses of the Eye of the Storm drop (dungeon_gear.gd reads this): three sets of
## five, a cloak and eleven weapons, all epic and tier 6. The Long Wind also holds the legendary
## gear of the Skyfold: armor (at the end of ARMOR) and weapons (LEGENDS), four things for each
## class, with small weights. Everything in here was carried off from somewhere.
##
## Balance: the raid of tier 6, at the level cap: the Beating Dark's flat stats x1.37 (x1.04 a
## level, and a step over the Hundred Nights'), its percents x1.2 (x1.45 on
## weapons) and its powers x1.12.

const TIER: int = 6
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(16, 229)
## The same for RANGED and LEGENDS.
const RANGED_ICONS: Vector2i = Vector2i(24, 229)
const LEGEND_ICONS: Vector2i = Vector2i(16, 230)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"number_nine": "Number Nine",
	&"the_thunderhead": "the Thunderhead",
	&"runaway_kite": "the Runaway Kite",
	&"the_long_wind": "the Long Wind",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"anchorhold_helm":
	[
		"Anchorhold Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 67], [&"max_hp", 81]],
		"Cast from a ship's anchor that was let go in a field. It did not hold. This has.",
		&"runaway_kite",
	],
	&"anchorhold_pauldrons":
	[
		"Anchorhold Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 60], [&"attack", 18], [&"max_hp", 55]],
		"The flukes of it, one to a shoulder. You lean a little less than other people now.",
		&"the_long_wind",
	],
	&"anchorhold_plate":
	[
		"Anchorhold Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 118], [&"attack", 25], [&"max_hp", 115]],
		"It was made so that one person could stand in the street and not be taken. It works.",
		&"the_long_wind",
	],
	&"anchorhold_greaves":
	[
		"Anchorhold Greaves",
		"LEGS",
		"EPIC",
		[[&"defense", 67], [&"max_hp", 78]],
		"Heavy where it counts. The wind has a go at them every few minutes, out of habit.",
		&"the_thunderhead",
	],
	&"anchorhold_sabatons":
	[
		"Anchorhold Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 60], [&"attack", 7], [&"max_hp", 67]],
		"Nailed through the sole, from the inside. Take them off slowly.",
		&"number_nine",
	],
	&"galerunner_hood":
	[
		"Galerunner Hood",
		"HEAD",
		"EPIC",
		[[&"defense", 37], [&"attack", 23], [&"crit_chance", 0.06]],
		"Sewn tight at the chin. The first one wasn't, and it is still out there somewhere.",
		&"runaway_kite",
	],
	&"galerunner_spaulders":
	[
		"Galerunner Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 37], [&"attack", 23], [&"crit_multiplier", 0.168]],
		"Cut like a wing's leading edge, by somebody who had plenty of time to watch wings.",
		&"the_long_wind",
	],
	&"galerunner_jerkin":
	[
		"Galerunner Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 81], [&"attack", 33], [&"max_hp", 81]],
		"Runners of the Lull wear it to fetch things back from the outer arms. Nothing flaps.",
		&"the_long_wind",
	],
	&"galerunner_leggings":
	[
		"Galerunner Leggings",
		"LEGS",
		"EPIC",
		[[&"defense", 44], [&"attack", 18], [&"crit_chance", 0.048]],
		"For running with the wind, across it and, once you know how, straight up it.",
		&"the_thunderhead",
	],
	&"galerunner_boots":
	[
		"Galerunner Boots",
		"FEET",
		"EPIC",
		[[&"defense", 37], [&"attack", 18], [&"move_speed", 0, 0.066]],
		"They only touch the ground to be polite.",
		&"number_nine",
	],
	&"weatherwise_cowl":
	[
		"Weatherwise Cowl",
		"HEAD",
		"EPIC",
		[[&"magic", 30], [&"defense", 18], [&"max_mp", 74]],
		"Your ears pop a minute before it rains. You will be insufferable at picnics.",
		&"runaway_kite",
	],
	&"weatherwise_mantle":
	[
		"Weatherwise Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 25], [&"defense", 25], [&"max_hp", 60]],
		"There is a small front moving over the left shoulder. It should clear by evening.",
		&"the_long_wind",
	],
	&"weatherwise_robe":
	[
		"Weatherwise Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 48], [&"defense", 67], [&"max_hp", 92]],
		"Dyed with the sky of one particular Tuesday. Nobody who saw it has ever agreed on it.",
		&"the_long_wind",
	],
	&"weatherwise_leggings":
	[
		"Weatherwise Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 25], [&"defense", 33], [&"max_mp", 67]],
		"Lined with pages of an almanac. The predictions are poor, but it is a warm almanac.",
		&"the_thunderhead",
	],
	&"weatherwise_slippers":
	[
		"Weatherwise Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 18], [&"defense", 30], [&"move_speed", 0, 0.055]],
		"Left by a door on a wet night, a long way from here, and never stepped back into.",
		&"number_nine",
	],
	&"unclaimed_cloak":
	[
		"Unclaimed Cloak",
		"CLOAK",
		"EPIC",
		[[&"defense", 48], [&"max_hp", 92], [&"crit_chance", 0.036]],
		"It went round with the wind for forty years and nobody came for it. So: yours.",
		&"the_long_wind",
	],
	# Legendary. After the boss: class, specials, what they do.
	&"eyewall_helm":
	[
		"Eyewall Helm",
		"HEAD",
		"LEGENDARY",
		[[&"defense", 67], [&"attack", 23], [&"max_hp", 67]],
		"All round the quiet stands the worst of it. This is a piece of the worst of it, to wear.",
		&"the_long_wind",
		&"warrior",
		{&"charge_time": -0.24},
		"Charged attacks are ready 24% sooner.",
	],
	&"eyewall_plate":
	[
		"Eyewall Plate",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 118], [&"attack", 25], [&"max_hp", 115]],
		"Things blow up to it and stop, and think about it, and go round.",
		&"the_long_wind",
		&"warrior",
		{&"damage_taken": -0.12, &"low_hp_defense": 44.0},
		"You take 12% less damage. Below half health: +44 defense.",
	],
	&"headwind_jerkin":
	[
		"Headwind Jerkin",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 74], [&"attack", 37], [&"move_speed", 0, 0.055]],
		"Everybody else is walking into it. You have the one coat that it blows out of.",
		&"the_long_wind",
		&"ranger",
		{&"far_foes": 0.22},
		"You deal 22% more damage to far foes.",
	],
	&"longwind_cloak":
	[
		"Long Wind's Cloak",
		"CLOAK",
		"LEGENDARY",
		[[&"defense", 41], [&"attack", 25], [&"crit_chance", 0.06]],
		"A corner of its coat. It still moves when the air does not, and it is always cold.",
		&"the_long_wind",
		&"ranger",
		{&"moving_power": 0.19},
		"You deal 19% more damage while you move.",
	],
	&"stormcellar_hat":
	[
		"Stormcellar Hat",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 37], [&"max_mp", 88]],
		"It rains inside, very slightly. The thinking you get done in there is remarkable.",
		&"the_long_wind",
		&"mage",
		{&"high_mana_power": 0.19},
		"Above 80% mana: +19% magic.",
	],
	&"stormcellar_robe":
	[
		"Stormcellar Robe",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 55], [&"defense", 55], [&"max_mp", 97]],
		"Forty feet of cloud, folded small. Keep it away from kites.",
		&"the_long_wind",
		&"mage",
		{&"skill_cooldown": -0.19, &"mana_regen": 0.24},
		"Skills are ready 19% sooner and mana comes back 24% faster.",
	],
	&"downdraft_cowl":
	[
		"Downdraft Cowl",
		"HEAD",
		"LEGENDARY",
		[[&"attack", 30], [&"crit_multiplier", 0.264], [&"defense", 30]],
		"Cold air falling makes no sound at all until it gets there.",
		&"the_long_wind",
		&"rogue",
		{&"crit_hits": 0.19},
		"Critical hits deal 19% more damage.",
	],
	&"downdraft_leathers":
	[
		"Downdraft Leathers",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 68], [&"attack", 33], [&"crit_chance", 0.084]],
		"The candle goes out and someone says: what was that? It was a draught. It was you.",
		&"the_long_wind",
		&"rogue",
		{&"dodge_cooldown": -0.31, &"close_foes": 0.12},
		"Dodges are ready 31% sooner and you deal 12% more damage to foes beside you.",
	],
	&"kitecaller_circlet":
	[
		"Kitecaller's Circlet",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 37], [&"max_mp", 88]],
		"A hoop from the biggest kite there ever was. What was tied to it still comes when called.",
		&"the_long_wind",
		&"summoner",
		{&"minion_haste": 0.28},
		"Spirits attack 28% faster.",
	],
	&"kitecaller_vestment":
	[
		"Kitecaller's Vestment",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 51], [&"defense", 55], [&"max_mp", 92]],
		"All ribbons. Every spirit gets one to hold, so that nobody is carried off again.",
		&"the_long_wind",
		&"summoner",
		{&"extra_minions": 1.0},
		"You can keep one more spirit.",
	],
	&"rainbearer_crown":
	[
		"Rainbearer Crown",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 33], [&"defense", 33], [&"max_hp", 67]],
		"It sprouted in the wind's hat. Water it with anything; it brings its own.",
		&"the_long_wind",
		&"druid",
		{&"bloom_heal": 0.54},
		"Bloom heals 54% more.",
	],
	&"rainbearer_robe":
	[
		"Rainbearer Robe",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 51], [&"defense", 67], [&"max_hp", 97]],
		"Every dry field the wind ever crossed was hoping it had this with it.",
		&"the_long_wind",
		&"druid",
		{&"heal_power": 0.28, &"mana_regen": 0.24},
		"Your heals are 28% stronger and mana comes back 24% faster.",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"vane_blade":
	[
		"Vane Blade",
		&"sword",
		"EPIC",
		[[&"attack", 104], [&"crit_chance", 0.087], [&"max_hp", 74]],
		"The arrow off a weathervane. It turns in your hand to whoever is the nearest trouble.",
		&"the_thunderhead",
	],
	&"shingle_axe":
	[
		"Shingle Axe",
		&"axe",
		"EPIC",
		[[&"attack", 104], [&"crit_multiplier", 0.392]],
		"A roofer went up with it on a fair morning. The axe came down here. He got home, they say.",
		&"runaway_kite",
	],
	&"flagpole_pike":
	[
		"Flagpole Pike",
		&"spear",
		"EPIC",
		[[&"attack", 99], [&"crit_chance", 0.072], [&"max_hp", 60]],
		"Nobody in the Lull can say whose flag it is. They salute it anyway, for the company.",
		&"runaway_kite",
	],
	&"letter_knife":
	[
		"Letter Knife",
		&"dagger",
		"EPIC",
		[[&"attack", 97], [&"crit_chance", 0.145], [&"crit_multiplier", 0.29]],
		"For all the post that never came. It opens anything that is sealed.",
		&"number_nine",
	],
	&"mercury_rod":
	[
		"Mercury Rod",
		&"rod",
		"EPIC",
		[[&"magic", 99], [&"max_mp", 81], [&"max_hp", 67]],
		"The glass is falling. Point it at somebody, and it falls on them.",
		&"the_thunderhead",
	],
	&"forecasters_staff":
	[
		"Forecaster's Staff",
		&"staff",
		"EPIC",
		[[&"magic", 104], [&"max_mp", 81], [&"crit_chance", 0.072]],
		"Stormy, says the dial. It has never said anything else, and it has never been wrong.",
		&"runaway_kite",
	],
	&"chimney_totem":
	[
		"Chimney Totem",
		&"totem",
		"EPIC",
		[[&"magic", 97], [&"defense", 41], [&"max_hp", 85]],
		"The fire below it went out long ago. The spirits keep it warm. They like a hearth.",
		&"the_long_wind",
	],
	&"doorstop_maul":
	[
		"Doorstop Maul",
		&"hammer",
		"EPIC",
		[[&"attack", 104], [&"max_hp", 115], [&"defense", 25]],
		"It held one door open all through the night of the great wind. The house is gone.",
		&"number_nine",
	],
}
const RANGED: Dictionary[StringName, Array] = {
	&"clothesline_bow":
	[
		"Clothesline Bow",
		&"bow",
		"EPIC",
		[[&"shot", 55], [&"crit_chance", 0.116], [&"crit_multiplier", 0.29]],
		"Strung with the line, and the pegs are still on. So is somebody's good shirt.",
		&"runaway_kite",
	],
	&"latch_crossbow":
	[
		"Latch Crossbow",
		&"crossbow",
		"EPIC",
		[[&"shot", 55], [&"crit_multiplier", 0.507], [&"crit_chance", 0.058]],
		"A garden gate's latch. It used to bang all night. Now it bangs when you want it to.",
		&"the_thunderhead",
	],
	&"hail_wand":
	[
		"Hail Wand",
		&"wand",
		"EPIC",
		[[&"shot", 55], [&"max_mp", 97], [&"crit_chance", 0.072]],
		"The size of an egg, people always say. This one was weighed. It is the size of a fist.",
		&"the_long_wind",
	],
}
## The legendary weapons, a main and a ranged one per class: after the boss come the
## class, the specials and what they do.
const LEGENDS: Dictionary[StringName, Array] = {
	&"landfall":
	[
		"Landfall",
		&"sword",
		"LEGENDARY",
		[[&"attack", 104], [&"max_hp", 88], [&"crit_multiplier", 0.29]],
		"A storm is only a story until it reaches the coast. This is the part with the coast in it.",
		&"the_long_wind",
		&"warrior",
		{&"charged_power": 0.38},
		"Charged attacks hit 38% harder.",
	],
	&"jetstream":
	[
		"Jetstream",
		&"spear",
		"LEGENDARY",
		[[&"attack", 99], [&"crit_chance", 0.087], [&"move_speed", 0, 0.033]],
		"Six miles up there is a river with no water in it. Somebody dipped a spear.",
		&"the_long_wind",
		&"ranger",
		{&"far_foes": 0.19, &"extra_charged_shots": 1.0},
		"You deal 19% more damage to far foes, and charged volleys fire one more shot.",
	],
	&"cloudburst":
	[
		"Cloudburst",
		&"staff",
		"LEGENDARY",
		[[&"magic", 104], [&"max_mp", 97], [&"crit_chance", 0.072]],
		"It holds off, and holds off, and holds off.",
		&"the_long_wind",
		&"mage",
		{&"extra_shots": 1.0},
		"Your bolts come with one more.",
	],
	&"ill_wind":
	[
		"Ill Wind",
		&"dagger",
		"LEGENDARY",
		[[&"attack", 97], [&"crit_chance", 0.174], [&"crit_multiplier", 0.362]],
		"It blows nobody any good. Well: somebody.",
		&"the_long_wind",
		&"rogue",
		{&"unhurt_foes": 0.38},
		"You deal 38% more damage to foes at full health.",
	],
	&"homecoming":
	[
		"Homecoming",
		&"rod",
		"LEGENDARY",
		[[&"magic", 99], [&"max_mp", 88], [&"max_hp", 74]],
		"A very small house on a stick, with a light on. They follow it from anywhere.",
		&"the_long_wind",
		&"summoner",
		{&"minion_power": 0.24, &"minion_duration": 0.46},
		"Spirits deal 24% more damage and stay 46% longer.",
	],
	&"petrichor":
	[
		"Petrichor",
		&"totem",
		"LEGENDARY",
		[[&"magic", 99], [&"defense", 41], [&"max_hp", 92]],
		"The smell of the first rain on a dry road. There is no better medicine, and no other word.",
		&"the_long_wind",
		&"druid",
		{&"bloom_heal": 0.62, &"heal_power": 0.16},
		"Bloom heals 62% more and all your heals 16%.",
	],
	&"dead_calm":
	[
		"Dead Calm",
		&"crossbow",
		"LEGENDARY",
		[[&"shot", 60], [&"crit_multiplier", 0.507], [&"max_hp", 74]],
		"Every leaf stops. Sailors dread it. So will they.",
		&"the_long_wind",
		&"warrior",
		{&"boss_foes": 0.22},
		"You deal 22% more damage to bosses.",
	],
	&"prevailing_wind":
	[
		"The Prevailing Wind",
		&"bow",
		"LEGENDARY",
		[[&"shot", 60], [&"crit_chance", 0.131], [&"move_speed", 0, 0.033]],
		"Shoot any way you like. It had already decided, and it agrees with you.",
		&"the_long_wind",
		&"ranger",
		{&"extra_shots": 1.0},
		"You loose one more arrow.",
	],
	&"first_drop":
	[
		"First Drop",
		&"wand",
		"LEGENDARY",
		[[&"shot", 60], [&"max_mp", 97], [&"crit_chance", 0.072]],
		"Everybody looks up, and holds out a hand. It falls a very long way, and never misses.",
		&"the_long_wind",
		&"mage",
		{&"bullet_reach": 0.38, &"crit_hits": 0.16},
		"Your bolts fly 38% farther and critical hits deal 16% more damage.",
	],
	&"sudden_squall":
	[
		"Sudden Squall",
		&"crossbow",
		"LEGENDARY",
		[[&"shot", 60], [&"crit_chance", 0.145], [&"crit_multiplier", 0.29]],
		"Blue sky, blue sky, blue sky.",
		&"the_long_wind",
		&"rogue",
		{&"unhurt_foes": 0.28},
		"You deal 28% more damage to foes at full health.",
	],
	&"loose_string":
	[
		"Loose String",
		&"wand",
		"LEGENDARY",
		[[&"shot", 60], [&"max_mp", 97], [&"max_hp", 51]],
		"The other end of the Runaway Kite's. Give it a tug and see who you get.",
		&"the_long_wind",
		&"summoner",
		{&"minion_power": 0.22},
		"Spirits deal 22% more damage.",
	],
	&"soft_rain":
	[
		"Soft Rain",
		&"wand",
		"LEGENDARY",
		[[&"shot", 60], [&"max_mp", 74], [&"max_hp", 67]],
		"The kind that you only notice on the window. In the morning everything has grown.",
		&"the_long_wind",
		&"druid",
		{&"mana_regen": 0.46, &"bloom_heal": 0.31},
		"Mana comes back 46% faster and Bloom heals 31% more.",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"anchorhold":
	[
		"Anchorhold",
		&"",
		[
			&"anchorhold_helm",
			&"anchorhold_pauldrons",
			&"anchorhold_plate",
			&"anchorhold_greaves",
			&"anchorhold_sabatons"
		],
		[
			[2, [[&"max_hp", 170], [&"defense", 44]]],
			[
				4,
				[[&"attack", 0, 0.12]],
				{&"damage_taken": -0.18, &"charged_power": 0.2},
				"You take 18% less damage and charged attacks hit 20% harder.",
			],
		],
	],
	&"galerunner":
	[
		"Galerunner",
		&"",
		[
			&"galerunner_hood",
			&"galerunner_spaulders",
			&"galerunner_jerkin",
			&"galerunner_leggings",
			&"galerunner_boots"
		],
		[
			[2, [[&"crit_chance", 0.09], [&"max_hp", 97]]],
			[
				4,
				[[&"crit_multiplier", 0.44]],
				{&"moving_power": 0.16, &"dodge_cooldown": -0.24},
				"You deal 16% more damage while you move and dodges are ready 24% sooner.",
			],
		],
	],
	&"weatherwise":
	[
		"Weatherwise",
		&"",
		[
			&"weatherwise_cowl",
			&"weatherwise_mantle",
			&"weatherwise_robe",
			&"weatherwise_leggings",
			&"weatherwise_slippers"
		],
		[
			[2, [[&"max_mp", 133], [&"power", 0, 0.08]]],
			[
				4,
				[[&"max_hp", 78]],
				{&"skill_cooldown": -0.22, &"mana_regen": 0.3},
				"Skills are ready 22% sooner and mana comes back 30% faster.",
			],
		],
	],
}
