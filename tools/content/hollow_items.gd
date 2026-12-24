extends RefCounted
## What the four bosses of the Hollow drop (docs/GDD.md, Dungeons): three
## five-piece armor sets, six weapons and the Regent's cloak. Nothing else in the
## game gives them (EquipmentData.dropped_by), and each boss drops exactly one
## thing of its list per run (LootTable.personal).
##
## Balance: the three lieutenants drop rare pieces, the Pale Regent epic ones,
## each on par with other gear of its rarity (see armor_loot.gd). A set's worth
## is in its bonuses: at two pieces, and at four of the five.

## Icons of the weapons: assets/_source/art/hollow.txt, this row, in DEFS order.
const WEAPON_ROW: int = 54
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"threadmother": "the Threadmother",
	&"lantern_eater": "the Lantern Eater",
	&"drowned_bellringer": "the Drowned Bellringer",
	&"pale_regent": "the Pale Regent",
}

## Same as ArmorLoot.DEFS, then the boss that drops it.
const ARMOR: Dictionary[StringName, Array] = {
	# Bellwarden: takes the hit
	&"bellwarden_helm":
	[
		"Bellwarden Helm",
		"HEAD",
		"RARE",
		[[&"defense", 3], [&"max_hp", 4]],
		"Every blow on it is the hour.",
		&"lantern_eater"
	],
	&"bellwarden_pauldrons":
	[
		"Bellwarden Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 4], [&"max_hp", 6]],
		"Cast from the bells that never rang the warning.",
		&"pale_regent"
	],
	&"bellwarden_plate":
	[
		"Bellwarden Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 7], [&"max_hp", 8]],
		"Green with forty years of water.",
		&"pale_regent"
	],
	&"bellwarden_greaves":
	[
		"Bellwarden Greaves",
		"LEGS",
		"RARE",
		[[&"defense", 3], [&"max_hp", 3]],
		"They toll when you run.",
		&"drowned_bellringer"
	],
	&"bellwarden_sabatons":
	[
		"Bellwarden Sabatons",
		"FEET",
		"RARE",
		[[&"defense", 3], [&"max_hp", 2]],
		"Someone wrapped them in silk to keep them quiet.",
		&"threadmother"
	],
	# Threadstalker: strikes first
	&"threadstalker_hood":
	[
		"Threadstalker Hood",
		"HEAD",
		"RARE",
		[[&"crit_chance", 0.03], [&"crit_multiplier", 0.1]],
		"Eight little eyes are stitched inside.",
		&"lantern_eater"
	],
	&"threadstalker_spaulders":
	[
		"Threadstalker Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 2], [&"crit_chance", 0.04]],
		"The silk remembers how to hold on.",
		&"pale_regent"
	],
	&"threadstalker_jerkin":
	[
		"Threadstalker Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 4], [&"attack", 2], [&"crit_chance", 0.04]],
		"One red thread. Pull it and see.",
		&"pale_regent"
	],
	&"threadstalker_leggings":
	[
		"Threadstalker Leggings",
		"LEGS",
		"RARE",
		[[&"defense", 1], [&"crit_chance", 0.02], [&"move_speed", 0, 0.02]],
		"Dried out twice. Still a little damp.",
		&"drowned_bellringer"
	],
	&"threadstalker_boots":
	[
		"Threadstalker Boots",
		"FEET",
		"RARE",
		[[&"move_speed", 0, 0.05]],
		"They stick to nothing, which is the trick.",
		&"threadmother"
	],
	# Lampwright: keeps the light, and casts by it
	&"lampwright_hat":
	[
		"Lampwright's Hat",
		"HEAD",
		"RARE",
		[[&"magic", 2], [&"max_mp", 5]],
		"The wick on top has never needed a match.",
		&"lantern_eater"
	],
	&"lampwright_mantle":
	[
		"Lampwright's Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 3], [&"max_mp", 6]],
		"Its clasp was the first lamp of the town.",
		&"pale_regent"
	],
	&"lampwright_robe":
	[
		"Lampwright's Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 5], [&"max_mp", 8]],
		"The Regent kept it folded. He never said why.",
		&"pale_regent"
	],
	&"lampwright_leggings":
	[
		"Lampwright's Leggings",
		"LEGS",
		"RARE",
		[[&"magic", 1], [&"max_mp", 6]],
		"Oil stains, and the sea.",
		&"drowned_bellringer"
	],
	&"lampwright_slippers":
	[
		"Lampwright's Slippers",
		"FEET",
		"RARE",
		[[&"magic", 1], [&"max_mp", 5]],
		"Found empty, side by side, in a web.",
		&"threadmother"
	],
	# In no set
	&"regents_pall":
	[
		"The Regent's Pall",
		"CLOAK",
		"EPIC",
		[[&"max_hp", 10], [&"defense", 3]],
		"He wore it to every funeral, and there were many.",
		&"pale_regent"
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"tollbreaker":
	[
		"Tollbreaker",
		&"hammer",
		"RARE",
		[[&"attack", 5], [&"defense", 2], [&"crit_multiplier", 0.15]],
		"A bell on a stick. It works.",
		&"drowned_bellringer"
	],
	&"threadneedle":
	[
		"Threadneedle",
		&"dagger",
		"RARE",
		[[&"attack", 4], [&"crit_chance", 0.07]],
		"She sewed the whole hall with it.",
		&"threadmother"
	],
	&"spinneret_pike":
	[
		"Spinneret Pike",
		&"spear",
		"RARE",
		[[&"attack", 5], [&"move_speed", 0, 0.03]],
		"Leaves a line behind it, thin as breath.",
		&"threadmother"
	],
	&"wickflame_wand":
	[
		"Wickflame Wand",
		&"wand",
		"RARE",
		[[&"magic", 5], [&"crit_chance", 0.04]],
		"It ate a hundred lamps. This is what they left.",
		&"lantern_eater"
	],
	&"lantern_rod":
	[
		"Lantern Rod",
		&"rod",
		"RARE",
		[[&"magic", 4], [&"max_mp", 12]],
		"Spirits come to it like moths.",
		&"lantern_eater"
	],
	&"drowned_idol":
	[
		"Drowned Idol",
		&"totem",
		"RARE",
		[[&"magic", 4], [&"defense", 3], [&"max_hp", 5]],
		"The town prayed to it for dry weather.",
		&"drowned_bellringer"
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"bellwarden":
	[
		"Bellwarden",
		&"",
		[
			&"bellwarden_helm",
			&"bellwarden_pauldrons",
			&"bellwarden_plate",
			&"bellwarden_greaves",
			&"bellwarden_sabatons"
		],
		[
			[2, [[&"max_hp", 10], [&"defense", 3]]],
			[
				4,
				[],
				{&"damage_taken": -0.1, &"charged_power": 0.12},
				"You take 10% less damage and charged attacks hit 12% harder."
			],
		]
	],
	&"threadstalker":
	[
		"Threadstalker",
		&"",
		[
			&"threadstalker_hood",
			&"threadstalker_spaulders",
			&"threadstalker_jerkin",
			&"threadstalker_leggings",
			&"threadstalker_boots"
		],
		[
			[2, [[&"crit_chance", 0.05], [&"move_speed", 0, 0.03]]],
			[
				4,
				[[&"crit_multiplier", 0.3]],
				{&"dodge_cooldown": -0.2},
				"You can dodge 20% sooner."
			],
		]
	],
	&"lampwright":
	[
		"Lampwright",
		&"",
		[
			&"lampwright_hat",
			&"lampwright_mantle",
			&"lampwright_robe",
			&"lampwright_leggings",
			&"lampwright_slippers"
		],
		[
			[2, [[&"max_mp", 12], [&"power", 0, 0.05]]],
			[
				4,
				[],
				{&"skill_cooldown": -0.12, &"mana_regen": 0.25},
				"Skills are ready 12% sooner and mana comes back 25% faster."
			],
		]
	],
}


## The items on a boss's list, armor first.
static func drops_of(boss: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in ARMOR:
		if ARMOR[id][5] == boss:
			out.append(id)
	for id: StringName in WEAPONS:
		if WEAPONS[id][5] == boss:
			out.append(id)
	return out


## Saves the weapons (the armor comes with every other look: armor_content.gd).
static func build_weapons(
	builder: Object, affixes: AffixPool, items: Dictionary[StringName, ItemData]
) -> void:
	var column: int = 0
	for id: StringName in WEAPONS:
		var def: Array = WEAPONS[id]
		var values: Dictionary = {
			"id": id,
			"name": def[0],
			"icon": Vector2i(column, WEAPON_ROW),
			"rarity": ItemData.Rarity[def[2]],
			"slot": EquipmentData.Slot.WEAPON,
			"type": def[1],
			"mods": def[3],
			"affixes": affixes,
			"text": def[4],
			"dropped_by": BOSSES[def[5]],
		}
		items[id] = builder.call(
			&"_save", builder.call(&"_item", values), "res://data/items/%s.tres" % id
		)
		column += 1
