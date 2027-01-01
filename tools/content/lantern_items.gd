extends RefCounted
## What the four bosses of the Last Lantern drop (dungeon_gear.gd reads this): three sets
## of five, a cloak and eleven weapons, all epic and tier 4. The Last Flame also holds the
## legendary gear of the Duskmere: armor (at the end of ARMOR) and weapons (LEGENDS), four
## things for each class, with small weights.
##
## Balance: the raid of tier 4, so its epics are a step over Noonfall's (the Long Winter's
## numbers x1.6). A legendary is on par with them, plus its power, a little stronger than
## the north's.

const TIER: int = 4
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 456)
## The same for RANGED and LEGENDS.
const RANGED_ICONS: Vector2i = Vector2i(8, 456)
const LEGEND_ICONS: Vector2i = Vector2i(0, 457)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"the_shutter": "the Shutter",
	&"night_watch": "the Night Watch",
	&"the_unlit": "the Unlit",
	&"last_flame": "the Last Flame",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"beaconguard_helm":
	[
		"Beaconguard Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 29], [&"max_hp", 35]],
		"A brass lamp-cage for a head. The light inside is yours; keep it lit.",
		&"the_unlit",
	],
	&"beaconguard_pauldrons":
	[
		"Beaconguard Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 26], [&"attack", 8], [&"max_hp", 24]],
		"Riveted where the storm cover used to hang. They still rattle in a wind.",
		&"last_flame",
	],
	&"beaconguard_plate":
	[
		"Beaconguard Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 51], [&"attack", 11], [&"max_hp", 50]],
		"Polished every night so the light could see itself. It has not been polished since.",
		&"last_flame",
	],
	&"beaconguard_greaves":
	[
		"Beaconguard Greaves",
		"LEGS",
		"EPIC",
		[[&"defense", 29], [&"max_hp", 34]],
		"For climbing four hundred steps with a can of oil in each hand.",
		&"night_watch",
	],
	&"beaconguard_sabatons":
	[
		"Beaconguard Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 26], [&"attack", 3], [&"max_hp", 29]],
		"Iron toes. The stair is narrow and the oil cans are heavy.",
		&"the_shutter",
	],
	&"lampblack_hood":
	[
		"Lampblack Hood",
		"HEAD",
		"EPIC",
		[[&"defense", 16], [&"attack", 10], [&"crit_chance", 0.05]],
		"Dyed in soot from the great lamp. It is the darkest thing in the Duskmere.",
		&"the_unlit",
	],
	&"lampblack_spaulders":
	[
		"Lampblack Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 16], [&"attack", 10], [&"crit_multiplier", 0.14]],
		"Leather off the old bellows, still smelling of the flame they fed.",
		&"last_flame",
	],
	&"lampblack_jerkin":
	[
		"Lampblack Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 35], [&"attack", 14], [&"max_hp", 35]],
		"The keepers who trimmed the wick wore black, so the light would not notice them.",
		&"last_flame",
	],
	&"lampblack_leggings":
	[
		"Lampblack Leggings",
		"LEGS",
		"EPIC",
		[[&"defense", 19], [&"attack", 8], [&"crit_chance", 0.04]],
		"Patched with candle wax at the knees. Keepers kneel a great deal.",
		&"night_watch",
	],
	&"lampblack_boots":
	[
		"Lampblack Boots",
		"FEET",
		"EPIC",
		[[&"defense", 16], [&"attack", 8], [&"move_speed", 0, 0.06]],
		"Soft soles, for walking past the lamp while it sleeps.",
		&"the_shutter",
	],
	&"wickweave_cowl":
	[
		"Wickweave Cowl",
		"HEAD",
		"EPIC",
		[[&"magic", 13], [&"defense", 8], [&"max_mp", 32]],
		"Woven from wick, and soaked in oil, and nobody has been brave enough to light it.",
		&"the_unlit",
	],
	&"wickweave_mantle":
	[
		"Wickweave Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 11], [&"defense", 11], [&"max_hp", 26]],
		"A collar of plaited wick. It smells, faintly and forever, of an evening.",
		&"last_flame",
	],
	&"wickweave_robe":
	[
		"Wickweave Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 21], [&"defense", 29], [&"max_hp", 40]],
		"Every keeper's child learns to plait wick. This took all of them a winter.",
		&"last_flame",
	],
	&"wickweave_leggings":
	[
		"Wickweave Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 11], [&"defense", 14], [&"max_mp", 29]],
		"Warm. Very warm. Do not stand near the stove in them.",
		&"night_watch",
	],
	&"wickweave_slippers":
	[
		"Wickweave Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 8], [&"defense", 13], [&"move_speed", 0, 0.05]],
		"For the night shift. They make no sound on the stair at all.",
		&"the_shutter",
	],
	&"keepers_oilcloth":
	[
		"The Keeper's Oilcloth",
		"CLOAK",
		"EPIC",
		[[&"defense", 21], [&"max_hp", 40], [&"crit_chance", 0.03]],
		"Rain off the sea, oil off the lamp, and the cold off whoever is under it.",
		&"last_flame",
	],
	# Legendary. After the boss: class, specials, what they do.
	&"dawnless_helm":
	[
		"Dawnless Helm",
		"HEAD",
		"LEGENDARY",
		[[&"defense", 29], [&"attack", 10], [&"max_hp", 29]],
		"Made for a sunrise that was not coming. It waits with you, all the same.",
		&"last_flame",
		&"warrior",
		{&"charge_time": -0.18},
		"Charged attacks are ready 18% sooner.",
	],
	&"dawnless_plate":
	[
		"Dawnless Plate",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 51], [&"attack", 11], [&"max_hp", 50]],
		"Whoever wears it stands between the light and the dark, on purpose.",
		&"last_flame",
		&"warrior",
		{&"damage_taken": -0.1, &"low_hp_defense": 28.0},
		"You take 10% less damage. Below half health: +28 defense.",
	],
	&"farsight_jerkin":
	[
		"Farsight Jerkin",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 32], [&"attack", 16], [&"move_speed", 0, 0.05]],
		"The lookout's coat. From the gallery you can see a ship a day before it sees you.",
		&"last_flame",
		&"ranger",
		{&"far_foes": 0.17},
		"You deal 17% more damage to far foes.",
	],
	&"beamcatcher_cloak":
	[
		"Beamcatcher Cloak",
		"CLOAK",
		"LEGENDARY",
		[[&"defense", 18], [&"attack", 11], [&"crit_chance", 0.05]],
		"Lined with the old lens-cloth. The light runs off it like water.",
		&"last_flame",
		&"ranger",
		{&"moving_power": 0.15},
		"You deal 15% more damage while you move.",
	],
	&"lamplit_hat":
	[
		"Lamplit Hat",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 16], [&"max_mp", 38]],
		"A small flame sits on the brim and reads over your shoulder.",
		&"last_flame",
		&"mage",
		{&"high_mana_power": 0.15},
		"Above 80% mana: +15% magic.",
	],
	&"lamplit_robe":
	[
		"Lamplit Robe",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 24], [&"defense", 24], [&"max_mp", 42]],
		"Embroidered with every star the keepers could remember. They argued about some.",
		&"last_flame",
		&"mage",
		{&"skill_cooldown": -0.15, &"mana_regen": 0.18},
		"Skills are ready 15% sooner and mana comes back 18% faster.",
	],
	&"snuffer_cowl":
	[
		"Snuffer Cowl",
		"HEAD",
		"LEGENDARY",
		[[&"attack", 13], [&"crit_multiplier", 0.22], [&"defense", 13]],
		"Shaped like the brass cap that puts a wick out. It does the same to people.",
		&"last_flame",
		&"rogue",
		{&"crit_hits": 0.15},
		"Critical hits deal 15% more damage.",
	],
	&"snuffer_leathers":
	[
		"Snuffer Leathers",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 30], [&"attack", 14], [&"crit_chance", 0.07]],
		"Black on black. The dark lets you walk through it as if you were family.",
		&"last_flame",
		&"rogue",
		{&"dodge_cooldown": -0.24, &"close_foes": 0.1},
		"Dodges are ready 24% sooner and you deal 10% more damage to foes beside you.",
	],
	&"logbook_circlet":
	[
		"Logbook Circlet",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 16], [&"max_mp", 38]],
		"Every keeper's name, scratched round the inside. There is room for yours.",
		&"last_flame",
		&"summoner",
		{&"minion_haste": 0.22},
		"Spirits attack 22% faster.",
	],
	&"logbook_vestment":
	[
		"Logbook Vestment",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 22], [&"defense", 24], [&"max_mp", 40]],
		"The watch log, three hundred years of it, sewn into one coat. Ships, storms, ghosts.",
		&"last_flame",
		&"summoner",
		{&"extra_minions": 1.0},
		"You can keep one more spirit.",
	],
	&"ember_crown":
	[
		"Ember Crown",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 14], [&"defense", 14], [&"max_hp", 29]],
		"A ring of coals that never go out and never burn. The keepers' children made it.",
		&"last_flame",
		&"druid",
		{&"bloom_heal": 0.42},
		"Bloom heals 42% more.",
	],
	&"ember_robe":
	[
		"Ember Robe",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 22], [&"defense", 29], [&"max_hp", 42]],
		"Under the soot, it is the warm red of the last evening. It always was.",
		&"last_flame",
		&"druid",
		{&"heal_power": 0.22, &"mana_regen": 0.18},
		"Your heals are 22% stronger and mana comes back 18% faster.",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"keepers_blade":
	[
		"Keeper's Blade",
		&"sword",
		"EPIC",
		[[&"attack", 45], [&"crit_chance", 0.06], [&"max_hp", 32]],
		"For trimming wicks. Long wicks. The keepers did not say what else.",
		&"night_watch",
	],
	&"shutter_axe":
	[
		"Shutter Axe",
		&"axe",
		"EPIC",
		[[&"attack", 45], [&"crit_multiplier", 0.27]],
		"Kept by the storm cover, for the night the shutter would not open.",
		&"the_unlit",
	],
	&"lamphook":
	[
		"Lamphook",
		&"spear",
		"EPIC",
		[[&"attack", 43], [&"crit_chance", 0.05], [&"max_hp", 26]],
		"Lowers the lamps on the long stair. Lifts other things, if they are close.",
		&"the_unlit",
	],
	&"snuffing_knife":
	[
		"Snuffing Knife",
		&"dagger",
		"EPIC",
		[[&"attack", 42], [&"crit_chance", 0.1], [&"crit_multiplier", 0.2]],
		"A brass blade with a little cup on the back. You know what the cup is for.",
		&"the_shutter",
	],
	&"lightkeeper_rod":
	[
		"Lightkeeper's Rod",
		&"rod",
		"EPIC",
		[[&"magic", 43], [&"max_mp", 35], [&"max_hp", 29]],
		"Points the beam. Spirits follow beams; they always have.",
		&"night_watch",
	],
	&"watch_staff":
	[
		"Watch Staff",
		&"staff",
		"EPIC",
		[[&"magic", 45], [&"max_mp", 35], [&"crit_chance", 0.05]],
		"A keeper's staff with a lamp on top. Tap twice on the stair to say you are coming.",
		&"the_unlit",
	],
	&"dark_totem":
	[
		"Dark Totem",
		&"totem",
		"EPIC",
		[[&"magic", 42], [&"defense", 18], [&"max_hp", 37]],
		"Carved from what came in under the door. It is warm when you hold it, oddly.",
		&"last_flame",
	],
	&"foghorn_maul":
	[
		"Foghorn Maul",
		&"hammer",
		"EPIC",
		[[&"attack", 45], [&"max_hp", 50], [&"defense", 11]],
		"Rung the fog bell twice an hour for a hundred years. It does not want to stop.",
		&"the_shutter",
	],
}
const RANGED: Dictionary[StringName, Array] = {
	&"beacon_bow":
	[
		"Beacon Bow",
		&"bow",
		"EPIC",
		[[&"shot", 24], [&"crit_chance", 0.08], [&"crit_multiplier", 0.2]],
		"Strung with lamp-wick. Arrows leave a little smoke all the way there.",
		&"the_unlit",
	],
	&"shutter_crossbow":
	[
		"Shutter Crossbow",
		&"crossbow",
		"EPIC",
		[[&"shot", 24], [&"crit_multiplier", 0.35], [&"crit_chance", 0.04]],
		"Built from the shutter's winch. It closes on its target very firmly.",
		&"night_watch",
	],
	&"watch_wand":
	[
		"Watch Wand",
		&"wand",
		"EPIC",
		[[&"shot", 24], [&"max_mp", 42], [&"crit_chance", 0.05]],
		"A taper that burns blue, then white, then whatever it is pointed at.",
		&"last_flame",
	],
}
## The legendary weapons, a main and a ranged one per class: after the boss come the
## class, the specials and what they do.
const LEGENDS: Dictionary[StringName, Array] = {
	&"last_word":
	[
		"The Last Word",
		&"sword",
		"LEGENDARY",
		[[&"attack", 45], [&"max_hp", 38], [&"crit_multiplier", 0.2]],
		"When the light goes out somebody has to say it. This is what they say.",
		&"last_flame",
		&"warrior",
		{&"charged_power": 0.3},
		"Charged attacks hit 30% harder.",
	],
	&"bright_line":
	[
		"Bright Line",
		&"spear",
		"LEGENDARY",
		[[&"attack", 43], [&"crit_chance", 0.06], [&"move_speed", 0, 0.03]],
		"The beam, laid down on the sea, from the tower to the edge of the world.",
		&"last_flame",
		&"ranger",
		{&"far_foes": 0.15, &"extra_charged_shots": 1.0},
		"You deal 15% more damage to far foes, and charged volleys fire one more shot.",
	],
	&"pharos":
	[
		"Pharos",
		&"staff",
		"LEGENDARY",
		[[&"magic", 45], [&"max_mp", 42], [&"crit_chance", 0.05]],
		"The first light anybody ever lit to say: here is the shore. This way, and careful.",
		&"last_flame",
		&"mage",
		{&"extra_shots": 1.0},
		"Your bolts come with one more.",
	],
	&"lights_out":
	[
		"Lights Out",
		&"dagger",
		"LEGENDARY",
		[[&"attack", 42], [&"crit_chance", 0.12], [&"crit_multiplier", 0.25]],
		"The keepers' children hear it every night. Then they listen to the dark.",
		&"last_flame",
		&"rogue",
		{&"unhurt_foes": 0.3},
		"You deal 30% more damage to foes at full health.",
	],
	&"vigil":
	[
		"Vigil",
		&"rod",
		"LEGENDARY",
		[[&"magic", 43], [&"max_mp", 38], [&"max_hp", 32]],
		"Somebody has to stay awake. The spirits take turns.",
		&"last_flame",
		&"summoner",
		{&"minion_power": 0.18, &"minion_duration": 0.36},
		"Spirits deal 18% more damage and stay 36% longer.",
	],
	&"ember_heart":
	[
		"Ember Heart",
		&"totem",
		"LEGENDARY",
		[[&"magic", 43], [&"defense", 18], [&"max_hp", 40]],
		"A coal from the last evening, carried down the stair in a keeper's mouth.",
		&"last_flame",
		&"druid",
		{&"bloom_heal": 0.48, &"heal_power": 0.12},
		"Bloom heals 48% more and all your heals 12%.",
	],
	&"closing_time":
	[
		"Closing Time",
		&"crossbow",
		"LEGENDARY",
		[[&"shot", 26], [&"crit_multiplier", 0.35], [&"max_hp", 32]],
		"The shutter comes down. Whatever is on the far side of it stays there.",
		&"last_flame",
		&"warrior",
		{&"boss_foes": 0.17},
		"You deal 17% more damage to bosses.",
	],
	&"lodestar":
	[
		"Lodestar",
		&"bow",
		"LEGENDARY",
		[[&"shot", 26], [&"crit_chance", 0.09], [&"move_speed", 0, 0.03]],
		"Ships steered by it for a hundred years. Your arrows do the same.",
		&"last_flame",
		&"ranger",
		{&"extra_shots": 1.0},
		"You loose one more arrow.",
	],
	&"lamp_black":
	[
		"Lamp Black",
		&"wand",
		"LEGENDARY",
		[[&"shot", 26], [&"max_mp", 42], [&"crit_chance", 0.05]],
		"Soot from the inside of the great glass. Written with, it says things very clearly.",
		&"last_flame",
		&"mage",
		{&"bullet_reach": 0.3, &"crit_hits": 0.12},
		"Your bolts fly 30% farther and critical hits deal 12% more damage.",
	],
	&"blind_spot":
	[
		"Blind Spot",
		&"crossbow",
		"LEGENDARY",
		[[&"shot", 26], [&"crit_chance", 0.1], [&"crit_multiplier", 0.2]],
		"Where the beam never quite falls. You would be amazed what lives there.",
		&"last_flame",
		&"rogue",
		{&"unhurt_foes": 0.22},
		"You deal 22% more damage to foes at full health.",
	],
	&"night_shift":
	[
		"Night Shift",
		&"wand",
		"LEGENDARY",
		[[&"shot", 26], [&"max_mp", 42], [&"max_hp", 22]],
		"The roll of the keepers on watch. They still answer when they are called.",
		&"last_flame",
		&"summoner",
		{&"minion_power": 0.17},
		"Spirits deal 17% more damage.",
	],
	&"first_light":
	[
		"First Light",
		&"wand",
		"LEGENDARY",
		[[&"shot", 26], [&"max_mp", 32], [&"max_hp", 29]],
		"Nobody here has seen it. Everybody here believes in it.",
		&"last_flame",
		&"druid",
		{&"mana_regen": 0.36, &"bloom_heal": 0.24},
		"Mana comes back 36% faster and Bloom heals 24% more.",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"beaconguard":
	[
		"Beaconguard",
		&"",
		[
			&"beaconguard_helm",
			&"beaconguard_pauldrons",
			&"beaconguard_plate",
			&"beaconguard_greaves",
			&"beaconguard_sabatons"
		],
		[
			[2, [[&"max_hp", 74], [&"defense", 19]]],
			[
				4,
				[[&"attack", 0, 0.1]],
				{&"damage_taken": -0.15, &"heal_on_kill": 0.04},
				"You take 15% less damage and kills heal 4% of your health.",
			],
		],
	],
	&"lampblack":
	[
		"Lampblack",
		&"",
		[
			&"lampblack_hood",
			&"lampblack_spaulders",
			&"lampblack_jerkin",
			&"lampblack_leggings",
			&"lampblack_boots"
		],
		[
			[2, [[&"crit_chance", 0.08], [&"max_hp", 42]]],
			[
				4,
				[[&"crit_multiplier", 0.38]],
				{&"attack_speed": 0.12, &"dodge_cooldown": -0.18},
				"Melee attacks are 12% faster and dodges are ready 18% sooner.",
			],
		],
	],
	&"wickweave":
	[
		"Wickweave",
		&"",
		[
			&"wickweave_cowl",
			&"wickweave_mantle",
			&"wickweave_robe",
			&"wickweave_leggings",
			&"wickweave_slippers"
		],
		[
			[2, [[&"max_mp", 58], [&"power", 0, 0.06]]],
			[
				4,
				[[&"max_hp", 34]],
				{&"skill_cooldown": -0.18, &"charged_power": 0.18},
				"Skills are ready 18% sooner and charged attacks hit 18% harder.",
			],
		],
	],
}
