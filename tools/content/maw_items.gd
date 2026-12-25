extends RefCounted
## The gear of the Greenmaw (levels 4-16) for tools/build_content.gd: 24 weapons and 22
## pieces of armor. The land spans two tiers, so each kind of weapon comes twice: TIER_1
## (uncommon and rare, for Fernreach and Blossomdeep) and TIER_2 (rare and epic, for
## Drumhollow and Thunderroot). Icons: assets/_source/art/maw.txt (rows ICON_ROW+, in
## this order); looks: GearLooksMaw.
##
## Balance: the numbers of skerry_items.gd and amber_items.gd. The second stat is what
## makes them worth picking: the Greenmaw leans to speed and crit damage.

const RangedContent = preload("res://tools/content/ranged_content.gd")

const ICON_ROW: int = 212
const ICON_COLUMNS: int = 16
const SHOT: StringName = RangedContent.SHOT
## id -> [name, type, rarity, [[stat, flat, percent?], ...], description]
const TIER_1: Dictionary[StringName, Array] = {
	&"vinecutter":
	["Vinecutter", &"sword", "UNCOMMON", [[&"attack", 3]], "Every house here has nine of them."],
	&"rootbiter":
	[
		"Rootbiter",
		&"axe",
		"RARE",
		[[&"attack", 5], [&"crit_multiplier", 0.15]],
		"The jungle grows back. So does the edge."
	],
	&"stairbreaker":
	[
		"Stairbreaker",
		&"hammer",
		"RARE",
		[[&"attack", 5], [&"defense", 2]],
		"Somebody tried to take the Green Stair home."
	],
	&"thornpick":
	[
		"Thornpick",
		&"dagger",
		"UNCOMMON",
		[[&"attack", 3], [&"move_speed", 0, 0.02]],
		"Grown, not made."
	],
	&"frogsticker":
	[
		"Frogsticker",
		&"spear",
		"UNCOMMON",
		[[&"attack", 3], [&"crit_multiplier", 0.1]],
		"The dartlings find the name tasteless."
	],
	&"fiddlehead_staff":
	[
		"Fiddlehead Staff",
		&"staff",
		"UNCOMMON",
		[[&"magic", 3], [&"max_mp", 3]],
		"It uncurls a little when you cast."
	],
	&"nectar_rod":
	[
		"Nectar Rod",
		&"rod",
		"RARE",
		[[&"magic", 5], [&"max_mp", 7]],
		"Spirits come for the smell and stay for the work."
	],
	&"mossface_totem":
	["Mossface", &"totem", "UNCOMMON", [[&"magic", 3], [&"max_hp", 4]], "Nobody carved the smile."],
	&"lilypad_shield":
	[
		"Lilypad Shield",
		&"shield",
		"RARE",
		[[&"defense", 5], [&"move_speed", 0, 0.02]],
		"It floats. You don't."
	],
	&"lianabow":
	[
		"Lianabow",
		&"bow",
		"UNCOMMON",
		[[SHOT, 2], [&"crit_multiplier", 0.1]],
		"Water it on Sundays."
	],
	&"stinger_crossbow":
	[
		"Stinger Crossbow",
		&"crossbow",
		"RARE",
		[[SHOT, 3], [&"crit_multiplier", 0.15]],
		"The honeyguard didn't need it anymore."
	],
	&"petal_wand":
	[
		"Petal Wand",
		&"wand",
		"UNCOMMON",
		[[SHOT, 2], [&"max_mp", 4]],
		"Loves you. Loves you not. Loves you."
	],
}
const TIER_2: Dictionary[StringName, Array] = {
	&"mantis_shear":
	[
		"Mantis Shear",
		&"sword",
		"EPIC",
		[[&"attack", 11], [&"crit_multiplier", 0.25]],
		"It folds away like an arm. It was one."
	],
	&"drumsplitter":
	[
		"Drumsplitter",
		&"axe",
		"RARE",
		[[&"attack", 9], [&"max_hp", 6]],
		"One very loud note, then silence."
	],
	&"idolfist":
	[
		"Idolfist",
		&"hammer",
		"EPIC",
		[[&"attack", 11], [&"defense", 4]],
		"The rest of the idol is still looking for it."
	],
	&"quillfang":
	[
		"Quillfang",
		&"dagger",
		"EPIC",
		[[&"attack", 10], [&"move_speed", 0, 0.03], [&"crit_chance", 0.04]],
		"Lighter than air, by a feather."
	],
	&"masked_spear":
	[
		"Masked Spear",
		&"spear",
		"RARE",
		[[&"attack", 8], [&"crit_multiplier", 0.2]],
		"It has a face so you know which end is polite."
	],
	&"stormroot_staff":
	[
		"Stormroot Staff",
		&"staff",
		"EPIC",
		[[&"magic", 11], [&"crit_multiplier", 0.25]],
		"Hold it below the shiny part."
	],
	&"hushwood_rod":
	[
		"Hushwood Rod",
		&"rod",
		"RARE",
		[[&"magic", 8], [&"max_hp", 9]],
		"What it calls comes without a sound."
	],
	&"struck_totem":
	[
		"Splinter of the Giant",
		&"totem",
		"EPIC",
		[[&"magic", 10], [&"defense", 4], [&"max_mp", 10]],
		"Struck a thousand times. It has opinions about it."
	],
	&"rootwarden_bulwark":
	[
		"Rootwarden Bulwark",
		&"shield",
		"EPIC",
		[[&"defense", 12], [&"max_hp", 14]],
		"Plant your feet. It will plant the rest."
	],
	&"thunderbough":
	[
		"Thunderbough",
		&"bow",
		"EPIC",
		[[SHOT, 7], [&"crit_multiplier", 0.3]],
		"The flash is yours. The thunder is their problem."
	],
	&"drumbolt":
	[
		"Drumbolt",
		&"crossbow",
		"RARE",
		[[SHOT, 6], [&"max_hp", 8]],
		"Boom goes the skin, and off goes the bolt."
	],
	&"toadstone_wand":
	[
		"Toadstone Wand",
		&"wand",
		"RARE",
		[[SHOT, 6], [&"max_mp", 8]],
		"Croaks when it rains. Sings when it storms."
	],
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description]
const ARMOR: Dictionary[StringName, Array] = {
	&"fernweave_hood":
	["Fernweave Hood", "HEAD", "UNCOMMON", [[&"max_mp", 5]], "The curl on top is still growing."],
	&"fernweave_mantle":
	[
		"Fernweave Mantle",
		"SHOULDERS",
		"UNCOMMON",
		[[&"magic", 1], [&"max_mp", 2]],
		"Folds itself up at night."
	],
	&"fernweave_robe":
	[
		"Fernweave Robe",
		"CHEST",
		"UNCOMMON",
		[[&"magic", 1], [&"max_hp", 5]],
		"Woven green. Stays green."
	],
	&"fernweave_leggings":
	["Fernweave Leggings", "LEGS", "UNCOMMON", [[&"max_hp", 5]], "They whisper when you run."],
	&"fernweave_sandals":
	[
		"Fernweave Sandals",
		"FEET",
		"UNCOMMON",
		[[&"max_hp", 2], [&"move_speed", 0, 0.02]],
		"No two leaves alike."
	],
	&"barkmail_helm":
	[
		"Barkmail Helm",
		"HEAD",
		"RARE",
		[[&"defense", 3], [&"max_hp", 5]],
		"A sprig on top, to show it's alive."
	],
	&"barkmail_pauldrons":
	[
		"Barkmail Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 3], [&"max_hp", 3]],
		"Mushrooms on the north side."
	],
	&"barkmail_cuirass":
	[
		"Barkmail Cuirass",
		"CHEST",
		"RARE",
		[[&"defense", 5], [&"max_hp", 6]],
		"One ring for every year it stood."
	],
	&"barkmail_greaves":
	["Barkmail Greaves", "LEGS", "RARE", [[&"defense", 4], [&"max_hp", 2]], "Knock on them."],
	&"barkmail_boots":
	[
		"Barkmail Boots",
		"FEET",
		"RARE",
		[[&"defense", 2], [&"max_hp", 5]],
		"Don't stand still too long."
	],
	&"drumhide_mask":
	[
		"Drumhide Mask",
		"HEAD",
		"RARE",
		[[&"defense", 4], [&"attack", 1], [&"max_hp", 4]],
		"It smiles so you don't have to."
	],
	&"drumhide_spaulders":
	[
		"Drumhide Spaulders",
		"SHOULDERS",
		"RARE",
		[[&"defense", 3], [&"attack", 1], [&"max_hp", 4]],
		"Two small drums. Every blow is a beat."
	],
	&"drumhide_vest":
	[
		"Drumhide Vest",
		"CHEST",
		"RARE",
		[[&"defense", 8], [&"attack", 2], [&"max_hp", 6]],
		"Tuned to a heartbeat. Now it's yours."
	],
	&"drumhide_kilt":
	[
		"Drumhide Kilt",
		"LEGS",
		"RARE",
		[[&"defense", 5], [&"max_hp", 5]],
		"Stripes for every dance survived."
	],
	&"drumhide_boots":
	[
		"Drumhide Boots",
		"FEET",
		"RARE",
		[[&"defense", 4], [&"move_speed", 0, 0.03]],
		"Boom, boom, softly."
	],
	&"stormroot_crown":
	[
		"Stormroot Crown",
		"HEAD",
		"EPIC",
		[[&"magic", 4], [&"crit_multiplier", 0.15]],
		"Don't wear it on a hill."
	],
	&"stormroot_mantle":
	[
		"Stormroot Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 3], [&"max_mp", 12]],
		"It crackles when you shrug."
	],
	&"stormroot_robe":
	[
		"Stormroot Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 6], [&"defense", 5], [&"max_hp", 12]],
		"The sky, the moment after."
	],
	&"stormroot_leggings":
	[
		"Stormroot Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 3], [&"defense", 3], [&"max_hp", 6]],
		"The seams glow in the dark."
	],
	&"stormroot_boots":
	[
		"Stormroot Boots",
		"FEET",
		"EPIC",
		[[&"magic", 2], [&"defense", 3], [&"move_speed", 0, 0.04]],
		"Every step gives you a little push."
	],
	&"petalfall_cloak":
	[
		"Petalfall Cloak",
		"CLOAK",
		"RARE",
		[[&"max_hp", 5], [&"move_speed", 0, 0.02]],
		"It sheds all year and is never bare."
	],
	&"thunderhide_cape":
	[
		"Thunderhide Cape",
		"CLOAK",
		"EPIC",
		[[&"defense", 4], [&"max_hp", 9], [&"crit_multiplier", 0.15]],
		"Still jumps when somebody claps."
	],
}
## The armor of the second tier; the rest is of the first.
const HIGH_ARMOR: Array[String] = ["drumhide_", "stormroot_", "thunderhide_"]
## Sold by Tansy in Vinewharf, after her potions and arrows.
const SHOP: Array[StringName] = [
	&"vinecutter",
	&"thornpick",
	&"frogsticker",
	&"fiddlehead_staff",
	&"mossface_totem",
	&"lianabow",
	&"petal_wand",
	&"fernweave_hood",
	&"fernweave_robe",
	&"fernweave_sandals",
]
const BARK: Dictionary = {&"steel_bar": 3, &"fiddlehead": 4, &"nectarcup": 2}
const DRUM: Dictionary = {&"raw_amber": 5, &"hushcap": 3, &"steel_bar": 2}
const STORM: Dictionary = {&"red_gold_bar": 3, &"stormroot": 5, &"spirit_shard": 4}
## Korrin's own recipes: [output, smithing level, gold, xp, {material: count}].
const RECIPES: Array[Array] = [
	[&"rootbiter", 3, 40, 90, {&"steel_bar": 3, &"fiddlehead": 3}],
	[&"stairbreaker", 3, 40, 90, {&"steel_bar": 4, &"coal": 2}],
	[&"nectar_rod", 4, 50, 100, {&"steel_bar": 1, &"nectarcup": 4, &"shade_essence": 2}],
	[&"lilypad_shield", 3, 40, 90, {&"steel_bar": 2, &"fiddlehead": 4}],
	[&"stinger_crossbow", 4, 50, 100, {&"steel_bar": 2, &"nectarcup": 2, &"spider_silk": 4}],
	[&"barkmail_helm", 4, 60, 110, BARK],
	[&"barkmail_pauldrons", 4, 60, 110, BARK],
	[&"barkmail_cuirass", 5, 80, 130, {&"steel_bar": 5, &"fiddlehead": 6, &"nectarcup": 3}],
	[&"barkmail_greaves", 4, 60, 110, BARK],
	[&"barkmail_boots", 4, 60, 110, BARK],
	[&"drumsplitter", 7, 150, 260, DRUM],
	[&"masked_spear", 7, 150, 260, DRUM],
	[&"hushwood_rod", 7, 150, 260, DRUM],
	[&"drumbolt", 7, 150, 260, DRUM],
	[&"toadstone_wand", 7, 150, 260, DRUM],
	[&"mantis_shear", 11, 520, 620, STORM],
	[&"idolfist", 11, 520, 620, STORM],
	[&"stormroot_staff", 11, 520, 620, STORM],
	[&"struck_totem", 11, 520, 620, STORM],
	[&"rootwarden_bulwark", 11, 520, 620, STORM],
	[&"thunderbough", 11, 520, 620, STORM],
	[&"stormroot_crown", 12, 600, 660, STORM],
	[&"stormroot_robe", 12, 750, 720, {&"red_gold_bar": 5, &"stormroot": 8, &"spider_silk": 16}],
]


static func armor_tier(id: StringName) -> int:
	var high: Callable = func(suit: String) -> bool: return String(id).begins_with(suit)
	return 2 if HIGH_ARMOR.any(high) else 1


## Saves the weapons (the armor comes with every other look: armor_content.gd).
static func build_weapons(
	builder: Object, affixes: AffixPool, items: Dictionary[StringName, ItemData]
) -> void:
	var index: int = 0
	for tier: int in [1, 2]:
		var weapons: Dictionary[StringName, Array] = TIER_1 if tier == 1 else TIER_2
		for id: StringName in weapons:
			var def: Array = weapons[id]
			var shield: bool = def[1] == &"shield"
			var values: Dictionary = {
				"id": id,
				"name": def[0],
				"icon": Vector2i(index % ICON_COLUMNS, ICON_ROW + index / ICON_COLUMNS),
				"rarity": ItemData.Rarity[def[2]],
				"slot": EquipmentData.Slot.OFFHAND if shield else EquipmentData.Slot.WEAPON,
				"type": def[1],
				"tier": tier,
				"mods": def[3],
				"affixes": affixes,
				"text": def[4],
			}
			items[id] = builder.call(
				&"_save", builder.call(&"_item", values), "res://data/items/%s.tres" % id
			)
			index += 1
