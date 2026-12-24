extends RefCounted
## The gear of the Skerrows (levels 1-9) for tools/build_content.gd: 24 weapons and 22
## pieces of armor, uncommon and rare, of EquipmentData.tier 1. They join the common pool
## of the first lands, so a hero who starts in either finds both kinds. Icons:
## assets/_source/art/skerry.txt (rows ICON_ROW+, in this order); looks: GearLooksSkerry.
##
## Balance: as weapon_content.gd and armor_loot.gd: uncommon main stat 3, rare 4-5,
## ranged weapons 2 and 3 damage per shot; armor about 2 and 3 defense per piece, or 1
## and 2 power. What makes them worth picking is the second stat: the Skerrows lean to
## HP and mana where Haven leans to crit.

const RangedContent = preload("res://tools/content/ranged_content.gd")

const ICON_ROW: int = 141
const ICON_COLUMNS: int = 16
const SHOT: StringName = RangedContent.SHOT
## id -> [name, type, rarity, [[stat, flat, percent?], ...], description]
const WEAPONS: Dictionary[StringName, Array] = {
	&"wharfblade":
	["Wharfblade", &"sword", "UNCOMMON", [[&"attack", 3]], "Cuts rope, bread and arguments."],
	&"gullwing_sabre":
	[
		"Gullwing Sabre",
		&"sword",
		"RARE",
		[[&"attack", 5], [&"max_hp", 5]],
		"The curve is for the wind. The edge is for you."
	],
	&"kindling_hatchet":
	[
		"Kindling Hatchet",
		&"axe",
		"UNCOMMON",
		[[&"attack", 3], [&"max_hp", 3]],
		"It has kept a whole street warm."
	],
	&"keelsplitter":
	[
		"Keelsplitter",
		&"axe",
		"RARE",
		[[&"attack", 6], [&"move_speed", 0, -0.04]],
		"Shipwrights cross the lane when they see it."
	],
	&"ballast_maul":
	[
		"Ballast Maul",
		&"hammer",
		"UNCOMMON",
		[[&"attack", 3], [&"defense", 1]],
		"A stone that used to keep a boat honest."
	],
	&"foghammer":
	[
		"Foghammer",
		&"hammer",
		"RARE",
		[[&"attack", 5], [&"max_hp", 6]],
		"Strike once for fog. Strike twice for everything else."
	],
	&"gutting_knife":
	["Gutting Knife", &"dagger", "UNCOMMON", [[&"attack", 3], [&"max_hp", 2]], "Don't ask it."],
	&"razorshell":
	[
		"Razorshell",
		&"dagger",
		"RARE",
		[[&"attack", 4], [&"crit_multiplier", 0.2]],
		"The sea sharpened it for forty years."
	],
	&"eel_spear":
	[
		"Eel Spear",
		&"spear",
		"UNCOMMON",
		[[&"attack", 3], [&"max_hp", 2]],
		"Three points, because eels don't wait."
	],
	&"narwhal_lance":
	[
		"Narwhal Lance",
		&"spear",
		"RARE",
		[[&"attack", 5], [&"max_mp", 5]],
		"Found on a beach, pointing home."
	],
	&"rowan_staff":
	[
		"Rowan Staff",
		&"staff",
		"UNCOMMON",
		[[&"magic", 3], [&"max_mp", 3]],
		"Berries every autumn, even now."
	],
	&"beaconwood_staff":
	[
		"Beaconwood Staff",
		&"staff",
		"RARE",
		[[&"magic", 5], [&"max_hp", 5]],
		"Sailors turn toward it without knowing why."
	],
	&"floatglass_rod":
	[
		"Floatglass Rod",
		&"rod",
		"UNCOMMON",
		[[&"magic", 3], [&"max_mp", 4]],
		"Somebody's breath is still inside the ball."
	],
	&"tollers_rod":
	[
		"Toller's Rod",
		&"rod",
		"RARE",
		[[&"magic", 5], [&"max_mp", 8]],
		"Ring it and something under the water counts along."
	],
	&"whaletooth_totem":
	[
		"Whaletooth Totem",
		&"totem",
		"UNCOMMON",
		[[&"magic", 3], [&"max_hp", 4]],
		"Carved on a long, dull watch."
	],
	&"little_menhir":
	[
		"Little Menhir",
		&"totem",
		"RARE",
		[[&"magic", 4], [&"defense", 3], [&"max_hp", 5]],
		"It stood in a ring once. It misses the others."
	],
	&"wicker_shield":
	["Wicker Shield", &"shield", "UNCOMMON", [[&"defense", 4]], "Half a lobster pot, all heart."],
	&"chalkface_targe":
	[
		"Chalkface Targe",
		&"shield",
		"RARE",
		[[&"defense", 5], [&"max_hp", 7]],
		"White as the cliff, and about as polite."
	],
	&"wherry_bow":
	[
		"Wherry Bow",
		&"bow",
		"UNCOMMON",
		[[SHOT, 2], [&"max_hp", 3]],
		"Bent from an oar that lost its boat."
	],
	&"windharp":
	[
		"Windharp",
		&"bow",
		"RARE",
		[[SHOT, 3], [&"max_mp", 5]],
		"It hums a note just before the arrow does."
	],
	&"line_thrower":
	[
		"Line Thrower",
		&"crossbow",
		"UNCOMMON",
		[[SHOT, 2], [&"max_hp", 3]],
		"Made to save sailors. It isn't fussy."
	],
	&"gannet_arbalest":
	[
		"Gannet Arbalest",
		&"crossbow",
		"RARE",
		[[SHOT, 3], [&"max_hp", 6]],
		"Folds its wings, then falls on you."
	],
	&"seaglass_wand":
	[
		"Seaglass Wand",
		&"wand",
		"UNCOMMON",
		[[SHOT, 2], [&"max_hp", 3]],
		"A broken bottle, forgiven by the tide."
	],
	&"foglight_wand":
	[
		"Foglight Wand",
		&"wand",
		"RARE",
		[[SHOT, 3], [&"max_hp", 5]],
		"The light goes a little way in and waits for you."
	],
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description]
const ARMOR: Dictionary[StringName, Array] = {
	&"oilskin_hat":
	["Oilskin Hat", "HEAD", "UNCOMMON", [[&"max_hp", 4]], "Rain goes down the back. Mostly."],
	&"oilskin_shoulders":
	["Oilskin Shoulders", "SHOULDERS", "UNCOMMON", [[&"max_hp", 4]], "Smells of tar and tea."],
	&"oilskin_coat":
	[
		"Oilskin Coat",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 2], [&"max_hp", 4]],
		"Yellow, so they can find you."
	],
	&"oilskin_trousers":
	["Oilskin Trousers", "LEGS", "UNCOMMON", [[&"defense", 2]], "They stand up without you."],
	&"oilskin_boots":
	[
		"Oilskin Boots",
		"FEET",
		"UNCOMMON",
		[[&"defense", 1], [&"max_hp", 2]],
		"Dry on the inside, on good days."
	],
	&"saltwool_hood":
	["Saltwool Hood", "HEAD", "UNCOMMON", [[&"max_mp", 5]], "Knitted by an aunt. Everyone's aunt."],
	&"saltwool_shawl":
	[
		"Saltwool Shawl",
		"SHOULDERS",
		"UNCOMMON",
		[[&"magic", 1], [&"max_hp", 2]],
		"Each town has its own stitch."
	],
	&"saltwool_robe":
	[
		"Saltwool Robe",
		"CHEST",
		"UNCOMMON",
		[[&"magic", 1], [&"max_hp", 5]],
		"Ylva knows which sheep it was."
	],
	&"saltwool_leggings":
	["Saltwool Leggings", "LEGS", "UNCOMMON", [[&"max_mp", 5]], "Itchy, warm, loyal."],
	&"saltwool_socks":
	["Saltwool Socks", "FEET", "UNCOMMON", [[&"max_mp", 3], [&"move_speed", 0, 0.02]], "No shoes?"],
	&"bellwright_helm":
	[
		"Bellwright Helm",
		"HEAD",
		"RARE",
		[[&"defense", 3], [&"max_hp", 5]],
		"Don't let anyone hit it. Really."
	],
	&"bellwright_pauldrons":
	[
		"Bellwright Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 3], [&"max_hp", 3]],
		"A pair, tuned a third apart."
	],
	&"bellwright_plate":
	[
		"Bellwright Plate",
		"CHEST",
		"RARE",
		[[&"defense", 5], [&"max_hp", 6]],
		"Poured in one go on a night without wind."
	],
	&"bellwright_greaves":
	["Bellwright Greaves", "LEGS", "RARE", [[&"defense", 3], [&"max_hp", 4]], "Ding. Ding. Ding."],
	&"bellwright_sabatons":
	["Bellwright Sabatons", "FEET", "RARE", [[&"defense", 2], [&"max_hp", 5]], "Dong."],
	&"tidesinger_hat":
	[
		"Tidesinger Hat",
		"HEAD",
		"RARE",
		[[&"magic", 2], [&"max_hp", 4]],
		"Always a little wet at the brim."
	],
	&"tidesinger_mantle":
	[
		"Tidesinger Mantle",
		"SHOULDERS",
		"RARE",
		[[&"magic", 1], [&"max_mp", 6]],
		"Foam that forgot to go out."
	],
	&"tidesinger_robe":
	["Tidesinger Robe", "CHEST", "RARE", [[&"magic", 3], [&"max_hp", 6]], "It rises twice a day."],
	&"tidesinger_leggings":
	[
		"Tidesinger Leggings",
		"LEGS",
		"RARE",
		[[&"magic", 1], [&"max_hp", 5]],
		"Hemmed with the smallest shells."
	],
	&"tidesinger_slippers":
	[
		"Tidesinger Slippers",
		"FEET",
		"RARE",
		[[&"max_mp", 5], [&"move_speed", 0, 0.03]],
		"They leave a wet print, then don't."
	],
	&"gannet_cloak":
	["Gannet Cloak", "CLOAK", "UNCOMMON", [[&"max_hp", 5]], "White wings, black mood."],
	&"fogbank_cloak":
	[
		"Fogbank Cloak",
		"CLOAK",
		"RARE",
		[[&"defense", 1], [&"max_hp", 6]],
		"People keep asking where you went."
	],
}
## Sold by Marit in Driftholm, after her potions, arrows and plain weapons.
const SHOP: Array[StringName] = [
	&"wharfblade",
	&"gutting_knife",
	&"eel_spear",
	&"rowan_staff",
	&"floatglass_rod",
	&"whaletooth_totem",
	&"wicker_shield",
	&"wherry_bow",
	&"seaglass_wand",
	&"oilskin_hat",
	&"oilskin_coat",
	&"saltwool_hood",
	&"saltwool_robe",
]
## Dagny's own recipes: [output, smithing level, gold, xp, {material: count}].
const RECIPES: Array[Array] = [
	[&"wicker_shield", 1, 8, 35, {&"iron_bar": 1, &"spider_silk": 2}],
	[&"ballast_maul", 2, 20, 60, {&"iron_bar": 4}],
	[&"line_thrower", 2, 20, 60, {&"iron_bar": 2, &"spider_silk": 3}],
	[&"gullwing_sabre", 3, 40, 90, {&"steel_bar": 3, &"shade_essence": 3}],
	[&"foghammer", 3, 40, 90, {&"steel_bar": 3, &"shade_essence": 3}],
	[&"razorshell", 3, 40, 90, {&"steel_bar": 2, &"shade_essence": 4}],
	[&"narwhal_lance", 3, 40, 90, {&"steel_bar": 2, &"shade_essence": 3}],
	[&"beaconwood_staff", 3, 40, 90, {&"steel_bar": 1, &"bellheather": 3, &"shade_essence": 3}],
	[&"tollers_rod", 3, 40, 90, {&"steel_bar": 1, &"bellheather": 3, &"shade_essence": 3}],
	[&"little_menhir", 3, 40, 90, {&"steel_bar": 1, &"bellheather": 3, &"shade_essence": 3}],
	[&"bellwright_helm", 4, 60, 110, {&"steel_bar": 3, &"shade_essence": 1}],
	[&"bellwright_plate", 4, 80, 130, {&"steel_bar": 5, &"shade_essence": 2}],
	[&"tidesinger_robe", 4, 80, 130, {&"spider_silk": 10, &"moorcotton": 6, &"shade_essence": 2}],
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
			"mods": def[3],
			"affixes": affixes,
			"text": def[4],
		}
		items[id] = builder.call(
			&"_save", builder.call(&"_item", values), "res://data/items/%s.tres" % id
		)
		index += 1
