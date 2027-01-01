extends RefCounted
## What the four bosses of the Beating Dark drop (dungeon_gear.gd reads this): three sets of
## five, a cloak and eleven weapons, all epic and tier 5. The Stowaway also holds the
## legendary gear of Giantsfall: armor (at the end of ARMOR) and weapons (LEGENDS), four
## things for each class, with small weights.
##
## Balance: the raid of tier 5, so its epics are a step over Behind the Eye's (the Last
## Lantern's numbers x1.68). A legendary is on par with them, plus its power, a notch over
## the Duskmere's (x1.15).

const TIER: int = 5
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 367)
## The same for RANGED and LEGENDS.
const RANGED_ICONS: Vector2i = Vector2i(0, 406)
const LEGEND_ICONS: Vector2i = Vector2i(3, 406)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"the_valve": "the Valve",
	&"the_murmur": "the Murmur",
	&"clot_king": "the Clot King",
	&"the_stowaway": "the Stowaway",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"valveplate_helm":
	[
		"Valveplate Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 49], [&"max_hp", 59]],
		"Gristle as hard as iron, grown in flaps that close over the face when something comes.",
		&"clot_king",
	],
	&"valveplate_pauldrons":
	[
		"Valveplate Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 44], [&"attack", 13], [&"max_hp", 40]],
		"They open and shut with your breathing. You stop noticing after a day.",
		&"the_stowaway",
	],
	&"valveplate_plate":
	[
		"Valveplate Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 86], [&"attack", 18], [&"max_hp", 84]],
		"Cut from the old valve's leaf. It has stopped a river of blood; it can stop a blow.",
		&"the_stowaway",
	],
	&"valveplate_greaves":
	[
		"Valveplate Greaves",
		"LEGS",
		"EPIC",
		[[&"defense", 49], [&"max_hp", 57]],
		"For standing in the current between the chambers without being carried off.",
		&"the_murmur",
	],
	&"valveplate_sabatons":
	[
		"Valveplate Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 44], [&"attack", 5], [&"max_hp", 49]],
		"Heavy toes. The floor here moves, and you would rather not.",
		&"the_valve",
	],
	&"pulsehide_hood":
	[
		"Pulsehide Hood",
		"HEAD",
		"EPIC",
		[[&"defense", 27], [&"attack", 17], [&"crit_chance", 0.05]],
		"Dark leather that throbs very faintly against your ears. In time, of course.",
		&"clot_king",
	],
	&"pulsehide_spaulders":
	[
		"Pulsehide Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 27], [&"attack", 17], [&"crit_multiplier", 0.14]],
		"Stitched in the Pulsehold, where everybody sews to the beat.",
		&"the_stowaway",
	],
	&"pulsehide_jerkin":
	[
		"Pulsehide Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 59], [&"attack", 24], [&"max_hp", 59]],
		"Red-black, like everything down here. Blood doesn't show on it. That's the idea.",
		&"the_stowaway",
	],
	&"pulsehide_leggings":
	[
		"Pulsehide Leggings",
		"LEGS",
		"EPIC",
		[[&"defense", 32], [&"attack", 13], [&"crit_chance", 0.04]],
		"Soft at the knee for crouching in the veins. Tough everywhere else.",
		&"the_murmur",
	],
	&"pulsehide_boots":
	[
		"Pulsehide Boots",
		"FEET",
		"EPIC",
		[[&"defense", 27], [&"attack", 13], [&"move_speed", 0, 0.06]],
		"Quiet on a floor that is alive. The heart does not like being stamped on.",
		&"the_valve",
	],
	&"heartstring_cowl":
	[
		"Heartstring Cowl",
		"HEAD",
		"EPIC",
		[[&"magic", 22], [&"defense", 13], [&"max_mp", 54]],
		"Woven from the strings that hold the valves. They hum when you think hard.",
		&"clot_king",
	],
	&"heartstring_mantle":
	[
		"Heartstring Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 18], [&"defense", 18], [&"max_hp", 44]],
		"Tight pale cords over the shoulders. Pluck one and the whole heart answers.",
		&"the_stowaway",
	],
	&"heartstring_robe":
	[
		"Heartstring Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 35], [&"defense", 49], [&"max_hp", 67]],
		"Every thread of it is under strain. That is what makes it strong.",
		&"the_stowaway",
	],
	&"heartstring_leggings":
	[
		"Heartstring Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 18], [&"defense", 24], [&"max_mp", 49]],
		"Corded and close, so nothing snags on the way through the chambers.",
		&"the_murmur",
	],
	&"heartstring_slippers":
	[
		"Heartstring Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 13], [&"defense", 22], [&"move_speed", 0, 0.05]],
		"You can feel the beat through them. Pulsekeepers wear nothing else.",
		&"the_valve",
	],
	&"pericardium_cloak":
	[
		"Pericardium Cloak",
		"CLOAK",
		"EPIC",
		[[&"defense", 35], [&"max_hp", 67], [&"crit_chance", 0.03]],
		"A cut of the bag the heart sits in. Whatever it wraps, it keeps.",
		&"the_stowaway",
	],
	# Legendary. After the boss: class, specials, what they do.
	&"lastbeat_helm":
	[
		"Last Beat Helm",
		"HEAD",
		"LEGENDARY",
		[[&"defense", 49], [&"attack", 17], [&"max_hp", 49]],
		"Shaped like a heart at rest. It is the only thing down here that is.",
		&"the_stowaway",
		&"warrior",
		{&"charge_time": -0.21},
		"Charged attacks are ready 21% sooner.",
	],
	&"lastbeat_plate":
	[
		"Last Beat Plate",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 86], [&"attack", 18], [&"max_hp", 84]],
		"Whoever wears it is what the heart is beating for. It tries very hard.",
		&"the_stowaway",
		&"warrior",
		{&"damage_taken": -0.11, &"low_hp_defense": 32.0},
		"You take 11% less damage. Below half health: +32 defense.",
	],
	&"skyfall_jerkin":
	[
		"Skyfall Jerkin",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 54], [&"attack", 27], [&"move_speed", 0, 0.05]],
		"Cut from what the Stowaway wore, or was. It is lighter than air and wants to go up.",
		&"the_stowaway",
		&"ranger",
		{&"far_foes": 0.2},
		"You deal 20% more damage to far foes.",
	],
	&"starlit_cloak":
	[
		"Starlit Cloak",
		"CLOAK",
		"LEGENDARY",
		[[&"defense", 30], [&"attack", 18], [&"crit_chance", 0.05]],
		"There are stars in the lining. Not painted: real ones, very far away.",
		&"the_stowaway",
		&"ranger",
		{&"moving_power": 0.17},
		"You deal 17% more damage while you move.",
	],
	&"fevered_hat":
	[
		"Fevered Hat",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 27], [&"max_mp", 64]],
		"Warm as a brow in a fever. Its thoughts come quick and burn bright.",
		&"the_stowaway",
		&"mage",
		{&"high_mana_power": 0.17},
		"Above 80% mana: +17% magic.",
	],
	&"fevered_robe":
	[
		"Fevered Robe",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 40], [&"defense", 40], [&"max_mp", 71]],
		"Hot to the touch, and the magic in you runs hot to match.",
		&"the_stowaway",
		&"mage",
		{&"skill_cooldown": -0.17, &"mana_regen": 0.21},
		"Skills are ready 17% sooner and mana comes back 21% faster.",
	],
	&"skipped_cowl":
	[
		"Skipped Beat Cowl",
		"HEAD",
		"LEGENDARY",
		[[&"attack", 22], [&"crit_multiplier", 0.22], [&"defense", 22]],
		"You are there, and then for one beat you are not.",
		&"the_stowaway",
		&"rogue",
		{&"crit_hits": 0.17},
		"Critical hits deal 17% more damage.",
	],
	&"skipped_leathers":
	[
		"Skipped Beat Leathers",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 50], [&"attack", 24], [&"crit_chance", 0.07]],
		"Black as the gap between two beats. Nobody sees what happens in it.",
		&"the_stowaway",
		&"rogue",
		{&"dodge_cooldown": -0.28, &"close_foes": 0.11},
		"Dodges are ready 28% sooner and you deal 11% more damage to foes beside you.",
	],
	&"passengers_circlet":
	[
		"Passenger's Circlet",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 27], [&"max_mp", 64]],
		"The Stowaway's crown, or its ticket home. The spirits read it and come along.",
		&"the_stowaway",
		&"summoner",
		{&"minion_haste": 0.25},
		"Spirits attack 25% faster.",
	],
	&"passengers_vestment":
	[
		"Passenger's Vestment",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 37], [&"defense", 40], [&"max_mp", 67]],
		"Robes for a long way home. The spirits keep you company on it.",
		&"the_stowaway",
		&"summoner",
		{&"extra_minions": 1.0},
		"You can keep one more spirit.",
	],
	&"heartroot_crown":
	[
		"Heartroot Crown",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 24], [&"defense", 24], [&"max_hp", 49]],
		"Roots that grew into the heart from the moor, wound in a ring. They still beat.",
		&"the_stowaway",
		&"druid",
		{&"bloom_heal": 0.48},
		"Bloom heals 48% more.",
	],
	&"heartroot_robe":
	[
		"Heartroot Robe",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 37], [&"defense", 49], [&"max_hp", 71]],
		"Grown, not woven, by the roots that drink the giant's blood.",
		&"the_stowaway",
		&"druid",
		{&"heal_power": 0.25, &"mana_regen": 0.21},
		"Your heals are 25% stronger and mana comes back 21% faster.",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"pulse_blade":
	[
		"Pulse Blade",
		&"sword",
		"EPIC",
		[[&"attack", 76], [&"crit_chance", 0.06], [&"max_hp", 54]],
		"It throbs in the hand. Every swing lands on the beat.",
		&"the_murmur",
	],
	&"valve_cleaver":
	[
		"Valve Cleaver",
		&"axe",
		"EPIC",
		[[&"attack", 76], [&"crit_multiplier", 0.27]],
		"For the gristle down here, which is tougher than any wood.",
		&"clot_king",
	],
	&"artery_pike":
	[
		"Artery Pike",
		&"spear",
		"EPIC",
		[[&"attack", 72], [&"crit_chance", 0.05], [&"max_hp", 44]],
		"Long, red and very direct. It goes where the blood goes.",
		&"clot_king",
	],
	&"the_lancet":
	[
		"The Lancet",
		&"dagger",
		"EPIC",
		[[&"attack", 71], [&"crit_chance", 0.1], [&"crit_multiplier", 0.2]],
		"For letting blood. The Pulsehold used it on the veins; it works on anything.",
		&"the_valve",
	],
	&"stent_rod":
	[
		"Stent Rod",
		&"rod",
		"EPIC",
		[[&"magic", 72], [&"max_mp", 59], [&"max_hp", 49]],
		"It holds a vein open. It holds a spell open too, a little longer.",
		&"the_murmur",
	],
	&"pulsekeeper_staff":
	[
		"Pulsekeeper's Staff",
		&"staff",
		"EPIC",
		[[&"magic", 76], [&"max_mp", 59], [&"crit_chance", 0.05]],
		"Thump it once a beat. Thump something else with it in between.",
		&"clot_king",
	],
	&"drum_totem":
	[
		"Drum Totem",
		&"totem",
		"EPIC",
		[[&"magic", 71], [&"defense", 30], [&"max_hp", 62]],
		"Skin over bone. The spirits come to its beat like dancers.",
		&"the_stowaway",
	],
	&"heartbeat_maul":
	[
		"Heartbeat Maul",
		&"hammer",
		"EPIC",
		[[&"attack", 76], [&"max_hp", 84], [&"defense", 18]],
		"Two blows, one heavy, one heavier. Ba-dum.",
		&"the_valve",
	],
}
const RANGED: Dictionary[StringName, Array] = {
	&"sinew_bow":
	[
		"Sinew Bow",
		&"bow",
		"EPIC",
		[[&"shot", 40], [&"crit_chance", 0.08], [&"crit_multiplier", 0.2]],
		"Strung with a heartstring. It thrums when it shoots, like a plucked chord.",
		&"clot_king",
	],
	&"leaflet_crossbow":
	[
		"Leaflet Crossbow",
		&"crossbow",
		"EPIC",
		[[&"shot", 40], [&"crit_multiplier", 0.35], [&"crit_chance", 0.04]],
		"Its latch is a leaf of valve. It opens, and the bolt goes through.",
		&"the_murmur",
	],
	&"clot_wand":
	[
		"Clot Wand",
		&"wand",
		"EPIC",
		[[&"shot", 40], [&"max_mp", 71], [&"crit_chance", 0.05]],
		"A red bead on a stick of bone. Point it and the blood in a thing goes thick.",
		&"the_stowaway",
	],
}
## The legendary weapons, a main and a ranged one per class: after the boss come the
## class, the specials and what they do.
const LEGENDS: Dictionary[StringName, Array] = {
	&"heartstopper":
	[
		"Heartstopper",
		&"sword",
		"LEGENDARY",
		[[&"attack", 76], [&"max_hp", 64], [&"crit_multiplier", 0.2]],
		"One blow and the beat stops for a moment. Yours starts again. Theirs might not.",
		&"the_stowaway",
		&"warrior",
		{&"charged_power": 0.34},
		"Charged attacks hit 34% harder.",
	],
	&"falling_star":
	[
		"Falling Star",
		&"spear",
		"LEGENDARY",
		[[&"attack", 72], [&"crit_chance", 0.06], [&"move_speed", 0, 0.03]],
		"It came down with the giant, point first. It has never lost the habit.",
		&"the_stowaway",
		&"ranger",
		{&"far_foes": 0.17, &"extra_charged_shots": 1.0},
		"You deal 17% more damage to far foes, and charged volleys fire one more shot.",
	],
	&"fever_pitch":
	[
		"Fever Pitch",
		&"staff",
		"LEGENDARY",
		[[&"magic", 76], [&"max_mp", 71], [&"crit_chance", 0.05]],
		"A staff that runs hot. The hotter it gets, the brighter the spell.",
		&"the_stowaway",
		&"mage",
		{&"extra_shots": 1.0},
		"Your bolts come with one more.",
	],
	&"skipped_beat":
	[
		"Skipped Beat",
		&"dagger",
		"LEGENDARY",
		[[&"attack", 71], [&"crit_chance", 0.12], [&"crit_multiplier", 0.25]],
		"Between one beat and the next there is time for one cut.",
		&"the_stowaway",
		&"rogue",
		{&"unhurt_foes": 0.34},
		"You deal 34% more damage to foes at full health.",
	],
	&"homeward":
	[
		"Homeward",
		&"rod",
		"LEGENDARY",
		[[&"magic", 72], [&"max_mp", 64], [&"max_hp", 54]],
		"It points up, always, at where the Stowaway came from. The spirits want to see.",
		&"the_stowaway",
		&"summoner",
		{&"minion_power": 0.21, &"minion_duration": 0.41},
		"Spirits deal 21% more damage and stay 41% longer.",
	],
	&"heartroot_totem":
	[
		"Heartroot",
		&"totem",
		"LEGENDARY",
		[[&"magic", 72], [&"defense", 30], [&"max_hp", 67]],
		"A root that grew into the heart and learned to beat. It still does, in your hand.",
		&"the_stowaway",
		&"druid",
		{&"bloom_heal": 0.55, &"heal_power": 0.14},
		"Bloom heals 55% more and all your heals 14%.",
	],
	&"flatline":
	[
		"Flatline",
		&"crossbow",
		"LEGENDARY",
		[[&"shot", 44], [&"crit_multiplier", 0.35], [&"max_hp", 54]],
		"It goes very quiet, and then it goes off.",
		&"the_stowaway",
		&"warrior",
		{&"boss_foes": 0.2},
		"You deal 20% more damage to bosses.",
	],
	&"skys_edge":
	[
		"The Sky's Edge",
		&"bow",
		"LEGENDARY",
		[[&"shot", 44], [&"crit_chance", 0.09], [&"move_speed", 0, 0.03]],
		"Strung from the top of the sky, where the Stowaway fell from. Arrows know the way.",
		&"the_stowaway",
		&"ranger",
		{&"extra_shots": 1.0},
		"You loose one more arrow.",
	],
	&"spark_of_life":
	[
		"Spark of Life",
		&"wand",
		"LEGENDARY",
		[[&"shot", 44], [&"max_mp", 71], [&"crit_chance", 0.05]],
		"The spark that set the heart going, kept in a glass. It wants to start something.",
		&"the_stowaway",
		&"mage",
		{&"bullet_reach": 0.34, &"crit_hits": 0.14},
		"Your bolts fly 34% farther and critical hits deal 14% more damage.",
	],
	&"arrhythmia":
	[
		"Arrhythmia",
		&"crossbow",
		"LEGENDARY",
		[[&"shot", 44], [&"crit_chance", 0.1], [&"crit_multiplier", 0.2]],
		"No two shots on the same beat. Nobody can tell when the next one comes.",
		&"the_stowaway",
		&"rogue",
		{&"unhurt_foes": 0.25},
		"You deal 25% more damage to foes at full health.",
	],
	&"ticket_home":
	[
		"Ticket Home",
		&"wand",
		"LEGENDARY",
		[[&"shot", 44], [&"max_mp", 71], [&"max_hp", 37]],
		"What the Stowaway held on to. It was waiting for its stop. The spirits wait too.",
		&"the_stowaway",
		&"summoner",
		{&"minion_power": 0.2},
		"Spirits deal 20% more damage.",
	],
	&"first_beat":
	[
		"First Beat",
		&"wand",
		"LEGENDARY",
		[[&"shot", 44], [&"max_mp", 54], [&"max_hp", 49]],
		"Before the giant fell, before anything, there was one beat. This is a splinter of it.",
		&"the_stowaway",
		&"druid",
		{&"mana_regen": 0.41, &"bloom_heal": 0.28},
		"Mana comes back 41% faster and Bloom heals 28% more.",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"valveplate":
	[
		"Valveplate",
		&"",
		[
			&"valveplate_helm",
			&"valveplate_pauldrons",
			&"valveplate_plate",
			&"valveplate_greaves",
			&"valveplate_sabatons"
		],
		[
			[2, [[&"max_hp", 124], [&"defense", 32]]],
			[
				4,
				[[&"attack", 0, 0.1]],
				{&"damage_taken": -0.17, &"heal_on_kill": 0.05},
				"You take 17% less damage and kills heal 5% of your health.",
			],
		],
	],
	&"pulsehide":
	[
		"Pulsehide",
		&"",
		[
			&"pulsehide_hood",
			&"pulsehide_spaulders",
			&"pulsehide_jerkin",
			&"pulsehide_leggings",
			&"pulsehide_boots"
		],
		[
			[2, [[&"crit_chance", 0.08], [&"max_hp", 71]]],
			[
				4,
				[[&"crit_multiplier", 0.38]],
				{&"attack_speed": 0.14, &"dodge_cooldown": -0.21},
				"Melee attacks are 14% faster and dodges are ready 21% sooner.",
			],
		],
	],
	&"heartstring":
	[
		"Heartstring",
		&"",
		[
			&"heartstring_cowl",
			&"heartstring_mantle",
			&"heartstring_robe",
			&"heartstring_leggings",
			&"heartstring_slippers"
		],
		[
			[2, [[&"max_mp", 97], [&"power", 0, 0.06]]],
			[
				4,
				[[&"max_hp", 57]],
				{&"skill_cooldown": -0.21, &"charged_power": 0.21},
				"Skills are ready 21% sooner and charged attacks hit 21% harder.",
			],
		],
	],
}
