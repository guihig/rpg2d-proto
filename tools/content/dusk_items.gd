extends RefCounted
## The gear of the Duskmere (levels 22-33) for tools/build_content.gd, all of tier 4: 36
## weapons (each kind uncommon, rare and epic) and 43 pieces of armor. They join the
## Undertide's drop table (gear_tide), as strong as tide_items.gd's tier 4. The legendary
## pieces wait for the raid. Icons: assets/_source/art/duskmere.txt (rows ICON_ROW+, in
## this order); looks: GearLooksDusk.

const RangedContent = preload("res://tools/content/ranged_content.gd")

const TIER: int = 4
const ICON_ROW: int = 404
const ICON_COLUMNS: int = 16
const SHOT: StringName = RangedContent.SHOT
## Weights in the tier 4 drop table: uncommon, rare, epic, and the (older) legendaries.
const TABLE: Array[int] = [520, 340, 130, 10]
## id -> [name, type, rarity, [[stat, flat, percent?], ...], description]
const WEAPONS: Dictionary[StringName, Array] = {
	&"nightwatch_sword":
	[
		"Nightwatch Sword",
		&"sword",
		"UNCOMMON",
		[[&"attack", 24]],
		"It is called that because you do."
	],
	&"hearth_axe":
	[
		"Hearth Axe",
		&"axe",
		"UNCOMMON",
		[[&"attack", 26], [&"move_speed", 0, -0.02]],
		"Chops exactly what the next hour needs."
	],
	&"door_knocker":
	[
		"Door Knocker",
		&"hammer",
		"UNCOMMON",
		[[&"attack", 24], [&"max_hp", 16]],
		"Somebody is in. They have their reasons for not answering."
	],
	&"wick_trimmer":
	[
		"Wick Trimmer",
		&"dagger",
		"UNCOMMON",
		[[&"attack", 22], [&"crit_chance", 0.03]],
		"A quarter inch, every evening. It is always evening."
	],
	&"lamplighters_pole":
	[
		"Lamplighter's Pole",
		&"spear",
		"UNCOMMON",
		[[&"attack", 24]],
		"Eleven feet with the hook. Every lamp in town has met it."
	],
	&"tall_candle":
	[
		"Tall Candle",
		&"staff",
		"UNCOMMON",
		[[&"magic", 24]],
		"It has burned for six years and is not noticeably shorter."
	],
	&"long_match":
	[
		"Long Match",
		&"rod",
		"UNCOMMON",
		[[&"magic", 24], [&"max_mp", 12]],
		"Good for one use. So far it has had nine thousand."
	],
	&"night_light":
	[
		"Night Light",
		&"totem",
		"UNCOMMON",
		[[&"magic", 24], [&"defense", 5]],
		"For people who are not afraid of the dark, only of what is in it."
	],
	&"shutter":
	["Shutter", &"shield", "UNCOMMON", [[&"defense", 19]], "Closed. Come back when it is light."],
	&"washing_line":
	[
		"Washing Line",
		&"bow",
		"UNCOMMON",
		[[SHOT, 13], [&"crit_chance", 0.02]],
		"Nothing dries here. The line may as well do something."
	],
	&"lamp_bracket":
	[
		"Lamp Bracket",
		&"crossbow",
		"UNCOMMON",
		[[SHOT, 13], [&"max_hp", 12]],
		"Made to hold things up. It holds up travelers."
	],
	&"taper":
	[
		"Taper",
		&"wand",
		"UNCOMMON",
		[[SHOT, 13], [&"max_mp", 12]],
		"For lighting the next one, and the next one, and whoever is standing there."
	],
	&"long_evening":
	[
		"The Long Evening",
		&"sword",
		"RARE",
		[[&"attack", 30], [&"crit_chance", 0.04]],
		"Forty years, so far."
	],
	&"moth_eaten_axe":
	[
		"Moth-Eaten Axe",
		&"axe",
		"RARE",
		[[&"attack", 32], [&"max_hp", 19]],
		"It is mostly holes. They are very sharp holes."
	],
	&"stopped_clock":
	[
		"Stopped Clock",
		&"hammer",
		"RARE",
		[[&"attack", 30], [&"defense", 8]],
		"Right twice a day. Twice is usually enough."
	],
	&"seam_ripper":
	[
		"Seam Ripper",
		&"dagger",
		"RARE",
		[[&"attack", 28], [&"crit_chance", 0.06]],
		"What the moths make, this unmakes."
	],
	&"hatpin":
	[
		"Hatpin",
		&"spear",
		"RARE",
		[[&"attack", 30], [&"crit_multiplier", 0.2]],
		"From a very large hat. Nobody has come back for it."
	],
	&"silk_distaff":
	[
		"Silk Distaff",
		&"staff",
		"RARE",
		[[&"magic", 30], [&"crit_multiplier", 0.2]],
		"It winds in whatever stands too near."
	],
	&"moth_duster":
	[
		"Moth Duster",
		&"rod",
		"RARE",
		[[&"magic", 30], [&"max_hp", 22]],
		"It makes more dust than it takes. That is the idea."
	],
	&"lampshade":
	[
		"Lampshade",
		&"totem",
		"RARE",
		[[&"magic", 28], [&"defense", 10], [&"max_hp", 16]],
		"There is a face on it. It wasn't put there."
	],
	&"looking_glass":
	[
		"Looking Glass",
		&"shield",
		"RARE",
		[[&"defense", 26], [&"max_hp", 22]],
		"It hits back exactly as hard. It is only being polite."
	],
	&"cobweb_bow":
	[
		"Cobweb Bow",
		&"bow",
		"RARE",
		[[SHOT, 16], [&"crit_chance", 0.05]],
		"The previous owner is still on it, somewhere. Eight legs."
	],
	&"slammed_door":
	["The Slammed Door", &"crossbow", "RARE", [[SHOT, 16], [&"defense", 8]], "And another thing!"],
	&"candlesnuffer":
	[
		"Candlesnuffer",
		&"wand",
		"RARE",
		[[SHOT, 16], [&"crit_chance", 0.04]],
		"Good night. No, it wasn't a wish."
	],
	&"piece_of_noon":
	[
		"A Piece of Noon",
		&"sword",
		"EPIC",
		[[&"attack", 37], [&"crit_chance", 0.06], [&"max_hp", 22]],
		"It came down with the sky. Along the edge it is always twelve."
	],
	&"skysplitter":
	[
		"Skysplitter",
		&"axe",
		"EPIC",
		[[&"attack", 39], [&"crit_multiplier", 0.25]],
		"So that is what did it."
	],
	&"sixth_bell":
	[
		"The Sixth Bell",
		&"hammer",
		"EPIC",
		[[&"attack", 37], [&"max_hp", 37], [&"defense", 8]],
		"Nobody has ever heard the seventh."
	],
	&"its_own_shadow":
	[
		"Its Own Shadow",
		&"dagger",
		"EPIC",
		[[&"attack", 35], [&"crit_chance", 0.08], [&"crit_multiplier", 0.2]],
		"It lands a little before the hand does."
	],
	&"last_ray":
	[
		"Last Ray",
		&"spear",
		"EPIC",
		[[&"attack", 37], [&"move_speed", 0, 0.03], [&"crit_chance", 0.04]],
		"The sun let go of everything else."
	],
	&"dawn_postponed":
	[
		"Dawn, Postponed",
		&"staff",
		"EPIC",
		[[&"magic", 37], [&"max_mp", 31], [&"crit_chance", 0.04]],
		"It has been in there for forty years, and it is very cross."
	],
	&"shh":
	[
		"Shh",
		&"rod",
		"EPIC",
		[[&"magic", 37], [&"max_hp", 28], [&"max_mp", 22]],
		"Say it softly. It isn't."
	],
	&"pocket_sunrise":
	[
		"Pocket Sunrise",
		&"totem",
		"EPIC",
		[[&"magic", 35], [&"defense", 15], [&"max_hp", 28]],
		"Open it a crack. A crack is plenty."
	],
	&"eclipse":
	[
		"Eclipse",
		&"shield",
		"EPIC",
		[[&"defense", 34], [&"max_hp", 43]],
		"Something stands in front of you. It has done it before, to bigger things."
	],
	&"horizon":
	[
		"Horizon",
		&"bow",
		"EPIC",
		[[SHOT, 19], [&"crit_chance", 0.06], [&"crit_multiplier", 0.2]],
		"You can aim at it all your life."
	],
	&"closing_time":
	[
		"Closing Time",
		&"crossbow",
		"EPIC",
		[[SHOT, 19], [&"crit_multiplier", 0.35]],
		"Last orders were some time ago."
	],
	&"afterglow":
	[
		"Afterglow",
		&"wand",
		"EPIC",
		[[SHOT, 19], [&"max_mp", 31], [&"crit_chance", 0.05]],
		"It is still there when you shut your eyes. When they shut theirs, too."
	],
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description]
const ARMOR: Dictionary[StringName, Array] = {
	&"waxplate_helm":
	[
		"Waxplate Helm",
		"HEAD",
		"UNCOMMON",
		[[&"defense", 13]],
		"Dipped eleven times. The twelfth was an accident, and an improvement."
	],
	&"waxplate_pauldrons":
	[
		"Waxplate Pauldrons",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 11]],
		"They drip a little when you are cross."
	],
	&"waxplate_coat":
	[
		"Waxplate Coat",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 23], [&"max_hp", 12]],
		"Water runs off it. So do most remarks."
	],
	&"waxplate_greaves":
	["Waxplate Greaves", "LEGS", "UNCOMMON", [[&"defense", 13]], "Do not stand near the stove."],
	&"waxplate_boots":
	[
		"Waxplate Boots",
		"FEET",
		"UNCOMMON",
		[[&"defense", 11]],
		"You can always see where you have been."
	],
	&"lamplighter_cap":
	[
		"Lamplighter's Cap",
		"HEAD",
		"UNCOMMON",
		[[&"defense", 6], [&"attack", 3], [&"crit_chance", 0.02]],
		"The badge says you may be out after dark. It is always after dark."
	],
	&"lamplighter_mantle":
	[
		"Lamplighter's Mantle",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 6], [&"attack", 3], [&"max_hp", 8]],
		"Smells of oil and other people's suppers."
	],
	&"lamplighter_vest":
	[
		"Lamplighter's Vest",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 13], [&"attack", 5], [&"max_hp", 12]],
		"Wicks left, matches right, sandwich inside."
	],
	&"lamplighter_trousers":
	[
		"Lamplighter's Trousers",
		"LEGS",
		"UNCOMMON",
		[[&"defense", 8], [&"attack", 3], [&"max_hp", 9]],
		"Two hundred ladders have gone into those knees."
	],
	&"lamplighter_boots":
	[
		"Lamplighter's Boots",
		"FEET",
		"UNCOMMON",
		[[&"defense", 6], [&"attack", 2], [&"move_speed", 0, 0.02]],
		"They know the round. You may close your eyes."
	],
	&"blackout_cloak":
	[
		"Blackout Cloak",
		"CLOAK",
		"UNCOMMON",
		[[&"defense", 5], [&"max_hp", 12]],
		"Used to be a curtain. It has seen the inside of every quarrel in Wickwater."
	],
	&"candleguard_helm":
	[
		"Candleguard Helm",
		"HEAD",
		"RARE",
		[[&"defense", 16], [&"max_hp", 16]],
		"Three candles. If one goes out, you turn around. If two go out, you run."
	],
	&"candleguard_pauldrons":
	[
		"Candleguard Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 15], [&"attack", 3]],
		"There are scorch marks. You were told not to turn your head so fast."
	],
	&"candleguard_plate":
	[
		"Candleguard Plate",
		"CHEST",
		"RARE",
		[[&"defense", 29], [&"attack", 5], [&"max_hp", 22]],
		"Polished, so that a small light goes a long way."
	],
	&"candleguard_greaves":
	[
		"Candleguard Greaves",
		"LEGS",
		"RARE",
		[[&"defense", 18], [&"max_hp", 16]],
		"They have stood in the same doorway for thirty years."
	],
	&"candleguard_sabatons":
	[
		"Candleguard Sabatons",
		"FEET",
		"RARE",
		[[&"defense", 15], [&"max_hp", 12]],
		"Their clank means that somebody is still up."
	],
	&"mothwing_hood":
	[
		"Mothwing Hood",
		"HEAD",
		"RARE",
		[[&"defense", 10], [&"attack", 5], [&"crit_chance", 0.04]],
		"You will find yourself drawn to lamps. Resist, or at least knock."
	],
	&"mothwing_mantle":
	[
		"Mothwing Mantle",
		"SHOULDERS",
		"RARE",
		[[&"defense", 10], [&"attack", 6], [&"crit_chance", 0.02]],
		"The eyes on it blink when you do."
	],
	&"mothwing_leathers":
	[
		"Mothwing Leathers",
		"CHEST",
		"RARE",
		[[&"defense", 21], [&"attack", 8], [&"max_hp", 16]],
		"The dust gets on everything. It is meant to."
	],
	&"mothwing_leggings":
	[
		"Mothwing Leggings",
		"LEGS",
		"RARE",
		[[&"defense", 13], [&"attack", 5], [&"crit_chance", 0.02]],
		"No sound at all. A very slight breeze."
	],
	&"mothwing_boots":
	[
		"Mothwing Boots",
		"FEET",
		"RARE",
		[[&"defense", 10], [&"attack", 3], [&"move_speed", 0, 0.04]],
		"You land on things, now."
	],
	&"stargazer_hat":
	[
		"Stargazer's Hat",
		"HEAD",
		"RARE",
		[[&"magic", 5], [&"max_mp", 16]],
		"Tall, so as to be nearer. It is a matter of feet, but still."
	],
	&"stargazer_mantle":
	[
		"Stargazer's Mantle",
		"SHOULDERS",
		"RARE",
		[[&"magic", 5], [&"defense", 8]],
		"Every star on it is where a star used to be."
	],
	&"stargazer_robe":
	[
		"Stargazer's Robe",
		"CHEST",
		"RARE",
		[[&"magic", 10], [&"defense", 16], [&"max_hp", 19]],
		"The lining is a map of the sky, as last seen."
	],
	&"stargazer_hose":
	[
		"Stargazer's Hose",
		"LEGS",
		"RARE",
		[[&"magic", 5], [&"defense", 10], [&"max_hp", 9]],
		"For sitting on cold roofs."
	],
	&"stargazer_shoes":
	[
		"Stargazer's Shoes",
		"FEET",
		"RARE",
		[[&"magic", 3], [&"defense", 5], [&"move_speed", 0, 0.03]],
		"Worn at the heel, from looking up while walking."
	],
	&"evening_cape":
	[
		"Evening Cape",
		"CLOAK",
		"RARE",
		[[&"defense", 10], [&"max_hp", 19]],
		"The color of the last thing anyone saw properly."
	],
	&"eclipsed_helm":
	[
		"Eclipsed Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 21], [&"max_hp", 28]],
		"Do not look straight at it. Do let them."
	],
	&"eclipsed_pauldrons":
	[
		"Eclipsed Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 19], [&"attack", 6], [&"max_hp", 16]],
		"There is a rim of light around everything you shrug off."
	],
	&"eclipsed_plate":
	[
		"Eclipsed Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 40], [&"attack", 8], [&"max_hp", 37]],
		"Black in the middle. It is only bright where it ends."
	],
	&"eclipsed_legplates":
	[
		"Eclipsed Legplates",
		"LEGS",
		"EPIC",
		[[&"defense", 24], [&"max_hp", 28]],
		"They come between things."
	],
	&"eclipsed_sabatons":
	[
		"Eclipsed Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 19], [&"max_hp", 25]],
		"Slowly, and then all at once, it goes dark where you step."
	],
	&"longshadow_hood":
	[
		"Longshadow Hood",
		"HEAD",
		"EPIC",
		[[&"defense", 13], [&"attack", 6], [&"crit_chance", 0.05]],
		"It goes on for a good while behind you."
	],
	&"longshadow_spaulders":
	[
		"Longshadow Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 13], [&"attack", 8], [&"crit_chance", 0.02]],
		"They arrive in the room before you do. It helps."
	],
	&"longshadow_jerkin":
	[
		"Longshadow Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 28], [&"attack", 11], [&"max_hp", 28]],
		"Cut from somebody who stood in front of a lamp too long."
	],
	&"longshadow_leggings":
	[
		"Longshadow Leggings",
		"LEGS",
		"EPIC",
		[[&"defense", 18], [&"attack", 6], [&"crit_chance", 0.03]],
		"Eleven feet at sunset, they say. Imagine now."
	],
	&"longshadow_boots":
	[
		"Longshadow Boots",
		"FEET",
		"EPIC",
		[[&"defense", 13], [&"attack", 5], [&"move_speed", 0, 0.05]],
		"They don't leave prints. They leave the print of a print."
	],
	&"daybreak_halo":
	[
		"Daybreak Halo",
		"HEAD",
		"EPIC",
		[[&"magic", 8], [&"defense", 6], [&"crit_chance", 0.03]],
		"Birds start up when you walk in. They are so relieved."
	],
	&"daybreak_mantle":
	[
		"Daybreak Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 8], [&"defense", 8], [&"max_mp", 25]],
		"Warm on one side. It is the east side."
	],
	&"daybreak_robe":
	[
		"Daybreak Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 14], [&"defense", 23], [&"max_hp", 31]],
		"Everybody over fifty who sees it has to sit down for a moment."
	],
	&"daybreak_leggings":
	[
		"Daybreak Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 8], [&"defense", 13], [&"max_hp", 16]],
		"Dew on the hems, every time. Nobody can explain it."
	],
	&"daybreak_slippers":
	[
		"Daybreak Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 5], [&"defense", 10], [&"move_speed", 0, 0.04]],
		"Early, and quiet about it."
	],
	&"duskfall_cape":
	[
		"Duskfall Cape",
		"CLOAK",
		"EPIC",
		[[&"defense", 15], [&"max_hp", 28], [&"crit_chance", 0.02]],
		"It fell on a Tuesday, somebody thinks."
	],
}
## Sold by Isolde in Wickwater, after her potions and arrows.
const SHOP: Array[StringName] = [
	&"nightwatch_sword",
	&"wick_trimmer",
	&"lamplighters_pole",
	&"tall_candle",
	&"night_light",
	&"washing_line",
	&"taper",
	&"waxplate_helm",
	&"lamplighter_vest",
	&"blackout_cloak",
]
const LAMP: Dictionary = {&"gloamiron_bar": 2, &"wicklily": 3}
const WOOD: Dictionary = {&"gloamiron_bar": 4, &"mothmallow": 4, &"tideiron_bar": 1}
const SKY: Dictionary = {&"daysilver_bar": 4, &"noonmint": 5, &"dusk_opal": 1}
## Garrick's own recipes: [output, smithing level, gold, xp, {material: count}].
const RECIPES: Array[Array] = [
	[&"hearth_axe", 23, 1000, 1500, LAMP],
	[&"door_knocker", 23, 1000, 1500, LAMP],
	[&"long_match", 23, 1000, 1500, LAMP],
	[&"shutter", 23, 1000, 1500, LAMP],
	[&"lamp_bracket", 23, 1000, 1500, LAMP],
	[&"waxplate_helm", 23, 1000, 1500, LAMP],
	[&"waxplate_pauldrons", 23, 1000, 1500, LAMP],
	[&"waxplate_coat", 23, 1000, 1500, LAMP],
	[&"waxplate_greaves", 23, 1000, 1500, LAMP],
	[&"waxplate_boots", 23, 1000, 1500, LAMP],
	[&"long_evening", 25, 1700, 2300, WOOD],
	[&"moth_eaten_axe", 25, 1700, 2300, WOOD],
	[&"stopped_clock", 25, 1700, 2300, WOOD],
	[&"seam_ripper", 25, 1700, 2300, WOOD],
	[&"hatpin", 25, 1700, 2300, WOOD],
	[&"silk_distaff", 25, 1700, 2300, WOOD],
	[&"moth_duster", 25, 1700, 2300, WOOD],
	[&"lampshade", 25, 1700, 2300, WOOD],
	[&"looking_glass", 25, 1700, 2300, WOOD],
	[&"cobweb_bow", 25, 1700, 2300, WOOD],
	[&"slammed_door", 25, 1700, 2300, WOOD],
	[&"candlesnuffer", 25, 1700, 2300, WOOD],
	[&"candleguard_helm", 25, 1700, 2300, WOOD],
	[&"candleguard_pauldrons", 25, 1700, 2300, WOOD],
	[&"candleguard_plate", 25, 1700, 2300, WOOD],
	[&"candleguard_greaves", 25, 1700, 2300, WOOD],
	[&"candleguard_sabatons", 25, 1700, 2300, WOOD],
	[&"piece_of_noon", 29, 3600, 3800, SKY],
	[&"skysplitter", 29, 3600, 3800, SKY],
	[&"sixth_bell", 29, 3600, 3800, SKY],
	[&"its_own_shadow", 29, 3600, 3800, SKY],
	[&"last_ray", 29, 3600, 3800, SKY],
	[&"dawn_postponed", 29, 3600, 3800, SKY],
	[&"shh", 29, 3600, 3800, SKY],
	[&"pocket_sunrise", 29, 3600, 3800, SKY],
	[&"eclipse", 29, 3600, 3800, SKY],
	[&"horizon", 29, 3600, 3800, SKY],
	[&"closing_time", 29, 3600, 3800, SKY],
	[&"afterglow", 29, 3600, 3800, SKY],
	[&"eclipsed_helm", 29, 3600, 3800, SKY],
	[&"eclipsed_pauldrons", 29, 3600, 3800, SKY],
	[&"eclipsed_plate", 30, 4600, 4600, {&"daysilver_bar": 7, &"noonmint": 8, &"dusk_opal": 2}],
	[&"eclipsed_legplates", 29, 3600, 3800, SKY],
	[&"eclipsed_sabatons", 29, 3600, 3800, SKY],
]


## Saves the weapons (the armor comes with every other look: armor_content.gd).
static func build_weapons(
	builder: Object, affixes: AffixPool, items: Dictionary[StringName, ItemData]
) -> void:
	var index: int = 0
	for id: StringName in WEAPONS:
		var def: Array = WEAPONS[id]
		var shield: bool = def[1] == &"shield"
		var values: Dictionary = {
			"id": id,
			"name": def[0],
			"icon": Vector2i(index % ICON_COLUMNS, ICON_ROW + index / ICON_COLUMNS),
			"rarity": ItemData.Rarity[def[2]],
			"slot": EquipmentData.Slot.OFFHAND if shield else EquipmentData.Slot.WEAPON,
			"type": def[1],
			"tier": TIER,
			"mods": def[3],
			"affixes": affixes,
			"text": def[4],
		}
		items[id] = builder.call(
			&"_save", builder.call(&"_item", values), "res://data/items/%s.tres" % id
		)
		index += 1
