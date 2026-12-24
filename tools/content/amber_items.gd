extends RefCounted
## The gear of the Amberlands (levels 9-15) for tools/build_content.gd: 35 weapons
## and 32 pieces of armor, uncommon to epic, all of EquipmentData.tier 2. They come
## from the land's own drops (table "gear_amber"), quests, shop and forge, and never
## turn up in the Hearthlands. Icons: assets/_source/art/amber.txt (rows ICON_ROW+,
## in this order); looks: GearLooksAmber.
##
## Balance: the main stat goes on where the first land stops (epic 6-8): uncommon 6,
## rare 8, epic 11, so its first finds are on par with an old epic. Ranged weapons
## 5, 6 and 7 damage per shot. Armor per piece (a chest counts double): uncommon
## about 4 defense, rare 5-6, epic 7-8, or 2-4 power. Legendaries wait for the
## land's dungeons.

const RangedContent = preload("res://tools/content/ranged_content.gd")

const TIER: int = 2
const ICON_ROW: int = 95
const ICON_COLUMNS: int = 16
const SHOT: StringName = RangedContent.SHOT
## id -> [name, type, rarity, [[stat, flat, percent?], ...], description]
const WEAPONS: Dictionary[StringName, Array] = {
	&"harbor_cutlass":
	["Harbor Cutlass", &"sword", "UNCOMMON", [[&"attack", 6]], "Smells of rope and lemons."],
	&"tidehook_blade":
	[
		"Tidehook Blade",
		&"sword",
		"RARE",
		[[&"attack", 8], [&"crit_chance", 0.04]],
		"The notch is for pulling sails, and shields."
	],
	&"sunshard":
	[
		"Sunshard",
		&"sword",
		"EPIC",
		[[&"attack", 11], [&"crit_chance", 0.06]],
		"Amber, folded nine times. Warm in the hand at midnight."
	],
	&"shipwrights_axe":
	[
		"Shipwright's Axe",
		&"axe",
		"UNCOMMON",
		[[&"attack", 7], [&"move_speed", 0, -0.02]],
		"Built half the harbor. Could unbuild it."
	],
	&"copperhorn_axe":
	[
		"Copperhorn Axe",
		&"axe",
		"RARE",
		[[&"attack", 9], [&"move_speed", 0, -0.02]],
		"Rings like a goat bell when it lands."
	],
	&"noonsplitter":
	[
		"Noonsplitter",
		&"axe",
		"EPIC",
		[[&"attack", 12], [&"crit_multiplier", 0.2], [&"move_speed", 0, -0.02]],
		"Casts no shadow. Neither does what it hits."
	],
	&"brickbreaker":
	[
		"Brickbreaker",
		&"hammer",
		"UNCOMMON",
		[[&"attack", 6], [&"max_hp", 6]],
		"The masons of Port Amber were glad to be rid of it."
	],
	&"kilnmaul":
	[
		"Kilnmaul",
		&"hammer",
		"EPIC",
		[[&"attack", 11], [&"max_hp", 14], [&"defense", 2]],
		"Open the little door on its side and it breathes at you."
	],
	&"gull_knife":
	["Gull Knife", &"dagger", "UNCOMMON", [[&"attack", 6]], "Steals its lunch, like its namesake."],
	&"skitterfang":
	[
		"Skitterfang",
		&"dagger",
		"RARE",
		[[&"attack", 7], [&"crit_chance", 0.06]],
		"Still twitches when it rains, so almost never."
	],
	&"mirage_edge":
	[
		"Mirage Edge",
		&"dagger",
		"EPIC",
		[[&"attack", 10], [&"crit_chance", 0.08], [&"crit_multiplier", 0.15]],
		"Always a hand's width from where they look."
	],
	&"palm_pike":
	["Palm Pike", &"spear", "UNCOMMON", [[&"attack", 6]], "Also good for getting dates down."],
	&"harpooners_spear":
	[
		"Harpooner's Spear",
		&"spear",
		"RARE",
		[[&"attack", 8], [&"max_hp", 6]],
		"The barb faces back. Think about that."
	],
	&"dunepiercer":
	[
		"Dunepiercer",
		&"spear",
		"EPIC",
		[[&"attack", 11], [&"crit_chance", 0.05]],
		"Push it into the sand and it finds water, or something that drank it."
	],
	&"driftwood_staff":
	[
		"Driftwood Staff",
		&"staff",
		"UNCOMMON",
		[[&"magic", 6], [&"max_mp", 4]],
		"It has already been everywhere you are going."
	],
	&"palmheart_staff":
	[
		"Palmheart Staff",
		&"staff",
		"RARE",
		[[&"magic", 8], [&"max_hp", 8]],
		"Water it on days you feel generous."
	],
	&"highnoon_staff":
	[
		"High Noon",
		&"staff",
		"EPIC",
		[[&"magic", 11], [&"crit_chance", 0.05], [&"max_mp", 6]],
		"Point it up and the roosters get confused."
	],
	&"shellsong_rod":
	[
		"Shellsong Rod",
		&"rod",
		"UNCOMMON",
		[[&"magic", 6], [&"max_mp", 6]],
		"Hold it to your ear. Something says hello."
	],
	&"wellkeepers_rod":
	[
		"Wellkeeper's Rod",
		&"rod",
		"RARE",
		[[&"magic", 8], [&"max_mp", 10]],
		"It dips toward water, and toward ghosts."
	],
	&"hourglass_rod":
	[
		"Hourglass Rod",
		&"rod",
		"EPIC",
		[[&"magic", 10], [&"max_mp", 20]],
		"The sand runs up when nobody is looking."
	],
	&"cactus_totem":
	[
		"Cactus Totem",
		&"totem",
		"UNCOMMON",
		[[&"magic", 6], [&"defense", 2]],
		"Hug it at your own risk."
	],
	&"sandstone_totem":
	[
		"Sandstone Totem",
		&"totem",
		"RARE",
		[[&"magic", 7], [&"defense", 4], [&"max_hp", 8]],
		"It was a cat once, or meant to be one."
	],
	&"amber_idol":
	[
		"Amber Idol",
		&"totem",
		"EPIC",
		[[&"magic", 10], [&"defense", 4], [&"max_hp", 14]],
		"Its smile has outlasted three kingdoms."
	],
	&"harbor_buckler":
	[
		"Harbor Buckler",
		&"shield",
		"UNCOMMON",
		[[&"defense", 7]],
		"Painted twice a year, like the boats."
	],
	&"crabshell_shield":
	[
		"Crabshell Shield",
		&"shield",
		"RARE",
		[[&"defense", 9], [&"max_hp", 8]],
		"The crab was finished with it. Mostly."
	],
	&"sunwall":
	[
		"Sunwall",
		&"shield",
		"EPIC",
		[[&"defense", 12], [&"max_hp", 16]],
		"Hung over a city gate once. The gate is gone."
	],
	&"reedwater_bow":
	[
		"Reedwater Bow",
		&"bow",
		"UNCOMMON",
		[[SHOT, 5], [&"crit_chance", 0.02]],
		"Bends like the reeds at Greenwell."
	],
	&"acacia_longbow":
	[
		"Acacia Longbow",
		&"bow",
		"RARE",
		[[SHOT, 6], [&"crit_chance", 0.04]],
		"A thorn from every tree is sewn into the grip."
	],
	&"sunstring":
	[
		"Sunstring",
		&"bow",
		"EPIC",
		[[SHOT, 7], [&"crit_chance", 0.06], [&"crit_multiplier", 0.1]],
		"Strung with the first light through a window."
	],
	&"wreckers_crossbow":
	[
		"Wrecker's Crossbow",
		&"crossbow",
		"UNCOMMON",
		[[SHOT, 5], [&"max_hp", 5]],
		"Made to stop ships. Slightly smaller ones, now."
	],
	&"brassbolt_arbalest":
	[
		"Brassbolt Arbalest",
		&"crossbow",
		"RARE",
		[[SHOT, 6], [&"defense", 3]],
		"Orrin signs every one, where it can bruise."
	],
	&"duneglass_arbalest":
	[
		"Duneglass Arbalest",
		&"crossbow",
		"EPIC",
		[[SHOT, 7], [&"crit_multiplier", 0.25]],
		"Lightning made the arms. A patient hand made the rest."
	],
	&"coral_wand":
	[
		"Coral Wand",
		&"wand",
		"UNCOMMON",
		[[SHOT, 5], [&"max_mp", 5]],
		"It is still growing, slowly."
	],
	&"sandglass_wand":
	[
		"Sandglass Wand",
		&"wand",
		"RARE",
		[[SHOT, 6], [&"crit_chance", 0.04]],
		"The petals are so thin that the wind hums in them."
	],
	&"amberlight_wand":
	[
		"Amberlight Wand",
		&"wand",
		"EPIC",
		[[SHOT, 7], [&"max_mp", 12], [&"crit_chance", 0.04]],
		"Something small has been asleep in it for a very long time."
	],
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description]
const ARMOR: Dictionary[StringName, Array] = {
	&"dunewalker_wrap":
	["Dunewalker Wrap", "HEAD", "UNCOMMON", [[&"crit_chance", 0.03]], "Sand gets in anyway."],
	&"dunewalker_mantle":
	[
		"Dunewalker Mantle",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 2], [&"crit_chance", 0.02]],
		"Doubles as a tent for one foot."
	],
	&"dunewalker_tunic":
	[
		"Dunewalker Tunic",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 4], [&"crit_chance", 0.03]],
		"White, until the first storm."
	],
	&"dunewalker_trousers":
	[
		"Dunewalker Trousers",
		"LEGS",
		"UNCOMMON",
		[[&"defense", 2], [&"max_hp", 5]],
		"Eleven pockets, all of them full of sand."
	],
	&"dunewalker_boots":
	[
		"Dunewalker Boots",
		"FEET",
		"UNCOMMON",
		[[&"move_speed", 0, 0.05]],
		"Wide soles, light steps."
	],
	&"harborguard_helm":
	["Harborguard Helm", "HEAD", "UNCOMMON", [[&"defense", 4]], "The crest says who to blame."],
	&"harborguard_pauldrons":
	[
		"Harborguard Pauldrons",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 4]],
		"Gulls love to sit on them."
	],
	&"harborguard_mail":
	[
		"Harborguard Mail",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 7], [&"max_hp", 5]],
		"Bronze doesn't rust. The guards do."
	],
	&"harborguard_greaves":
	[
		"Harborguard Greaves",
		"LEGS",
		"UNCOMMON",
		[[&"defense", 4]],
		"Blue enough to be seen from a ship."
	],
	&"harborguard_sabatons":
	["Harborguard Sabatons", "FEET", "UNCOMMON", [[&"defense", 4]], "Loud on planks, by design."],
	&"palmweave_hat":
	[
		"Palmweave Hat",
		"HEAD",
		"RARE",
		[[&"magic", 2], [&"max_mp", 8]],
		"Its own patch of shade, wherever you go."
	],
	&"palmweave_mantle":
	["Palmweave Mantle", "SHOULDERS", "RARE", [[&"magic", 2], [&"max_hp", 6]], "Smells of rain."],
	&"palmweave_robe":
	[
		"Palmweave Robe",
		"CHEST",
		"RARE",
		[[&"magic", 4], [&"defense", 3], [&"max_mp", 8]],
		"Every shepherd in Greenwell wove one row of it."
	],
	&"palmweave_leggings":
	["Palmweave Leggings", "LEGS", "RARE", [[&"magic", 2], [&"defense", 2]], "They rustle."],
	&"palmweave_sandals":
	[
		"Palmweave Sandals",
		"FEET",
		"RARE",
		[[&"max_mp", 8], [&"move_speed", 0, 0.04]],
		"Last one summer. It is always summer."
	],
	&"caravaneer_helm":
	[
		"Caravaneer Helm",
		"HEAD",
		"RARE",
		[[&"defense", 5], [&"max_hp", 5]],
		"The lamp on the brow is for the road home."
	],
	&"caravaneer_spaulders":
	[
		"Caravaneer Spaulders",
		"SHOULDERS",
		"RARE",
		[[&"defense", 3], [&"attack", 1], [&"max_hp", 4]],
		"Worn smooth by a thousand straps."
	],
	&"caravaneer_brigandine":
	[
		"Caravaneer Brigandine",
		"CHEST",
		"RARE",
		[[&"defense", 8], [&"attack", 2], [&"max_hp", 6]],
		"The plates are sewn in, and so is the money."
	],
	&"caravaneer_chaps":
	["Caravaneer Chaps", "LEGS", "RARE", [[&"defense", 5], [&"max_hp", 5]], "Camel-proof."],
	&"caravaneer_boots":
	[
		"Caravaneer Boots",
		"FEET",
		"RARE",
		[[&"defense", 4], [&"move_speed", 0, 0.03]],
		"They know the way."
	],
	&"sunplate_helm":
	[
		"Sunplate Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 7], [&"max_hp", 10]],
		"From far off, a second sunrise."
	],
	&"sunplate_pauldrons":
	[
		"Sunplate Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 6], [&"attack", 2], [&"max_hp", 6]],
		"Too hot to touch until evening."
	],
	&"sunplate_cuirass":
	[
		"Sunplate Cuirass",
		"CHEST",
		"EPIC",
		[[&"defense", 13], [&"attack", 2], [&"max_hp", 14]],
		"The acolytes polish it with prayer and lemon."
	],
	&"sunplate_legguards":
	[
		"Sunplate Legguards",
		"LEGS",
		"EPIC",
		[[&"defense", 7], [&"max_hp", 9]],
		"Made to stand, not kneel."
	],
	&"sunplate_sabatons":
	[
		"Sunplate Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 6], [&"max_hp", 9]],
		"They leave little scorched commas in the sand."
	],
	&"noonsilk_veil":
	[
		"Noonsilk Veil",
		"HEAD",
		"EPIC",
		[[&"magic", 4], [&"crit_chance", 0.04]],
		"You can see out. The light can't see in."
	],
	&"noonsilk_mantle":
	[
		"Noonsilk Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 3], [&"max_mp", 12]],
		"Spun by something that only works at midday."
	],
	&"noonsilk_robe":
	[
		"Noonsilk Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 6], [&"defense", 5], [&"max_hp", 12]],
		"Lighter than the air it hangs in."
	],
	&"noonsilk_leggings":
	[
		"Noonsilk Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 3], [&"defense", 3], [&"max_hp", 6]],
		"The dye costs more than a boat."
	],
	&"noonsilk_slippers":
	[
		"Noonsilk Slippers",
		"FEET",
		"EPIC",
		[[&"crit_chance", 0.04], [&"move_speed", 0, 0.05]],
		"Made for marble. They forgive the sand."
	],
	&"saltwind_cloak":
	[
		"Saltwind Cloak",
		"CLOAK",
		"RARE",
		[[&"defense", 4], [&"move_speed", 0, 0.03]],
		"Cut from a sail that made it back."
	],
	&"goldthread_cape":
	[
		"Goldthread Cape",
		"CLOAK",
		"EPIC",
		[[&"defense", 5], [&"max_hp", 10], [&"crit_chance", 0.02]],
		"Every thread is a debt somebody paid."
	],
}
## Chance of uncommon, rare and epic in a drop, per 1000; the rest is one of the
## legendaries of the first land.
const TABLE: Array[int] = [500, 330, 155, 15]
## Sold by Sabeth in Port Amber, after her potions and arrows.
const SHOP: Array[StringName] = [
	&"harbor_cutlass",
	&"shipwrights_axe",
	&"brickbreaker",
	&"gull_knife",
	&"palm_pike",
	&"driftwood_staff",
	&"shellsong_rod",
	&"cactus_totem",
	&"harbor_buckler",
	&"reedwater_bow",
	&"wreckers_crossbow",
	&"coral_wand",
	&"dunewalker_wrap",
	&"dunewalker_mantle",
	&"dunewalker_tunic",
	&"dunewalker_trousers",
	&"dunewalker_boots",
	&"harborguard_helm",
	&"harborguard_mail",
]
const AMBER_R: Dictionary[StringName, int] = {&"raw_amber": 5, &"iron_bar": 4}
const AMBER_E: Dictionary[StringName, int] = {
	&"red_gold_bar": 4, &"rustroot": 4, &"spirit_shard": 3
}
## Orrin's forge: [output, smithing level, gold, xp, {material: count}, how many].
## One recipe of each rarity for every class's weapons, and the plate.
const RECIPES: Array[Array] = [
	[&"barbed_arrow", 2, 3, 14, {&"iron_ore": 2, &"raw_amber": 1}, 40],
	[&"ember_arrow", 4, 12, 30, {&"iron_ore": 2, &"raw_amber": 2}, 40],
	[&"tidehook_blade", 7, 150, 260, AMBER_R],
	[&"copperhorn_axe", 7, 150, 260, AMBER_R],
	[&"skitterfang", 7, 150, 260, AMBER_R],
	[&"harpooners_spear", 7, 150, 260, AMBER_R],
	[&"palmheart_staff", 7, 150, 260, {&"raw_amber": 5, &"palmheart": 4}],
	[&"wellkeepers_rod", 7, 150, 260, {&"raw_amber": 5, &"brinebell": 4}],
	[&"sandstone_totem", 7, 150, 260, {&"raw_amber": 5, &"sunspine": 4}],
	[&"crabshell_shield", 7, 150, 260, AMBER_R],
	[&"acacia_longbow", 7, 150, 260, {&"raw_amber": 4, &"palmheart": 3, &"spider_silk": 6}],
	[&"brassbolt_arbalest", 7, 150, 260, AMBER_R],
	[&"sandglass_wand", 7, 150, 260, {&"raw_amber": 5, &"sunspine": 3}],
	[&"caravaneer_helm", 7, 120, 220, AMBER_R],
	[&"caravaneer_brigandine", 8, 220, 320, {&"raw_amber": 8, &"iron_bar": 6}],
	[&"palmweave_robe", 8, 220, 320, {&"raw_amber": 6, &"palmheart": 6, &"spider_silk": 8}],
	[&"sunshard", 10, 500, 600, AMBER_E],
	[&"noonsplitter", 10, 500, 600, AMBER_E],
	[&"mirage_edge", 10, 500, 600, AMBER_E],
	[&"dunepiercer", 10, 500, 600, AMBER_E],
	[&"highnoon_staff", 10, 500, 600, AMBER_E],
	[&"hourglass_rod", 10, 500, 600, AMBER_E],
	[&"amber_idol", 10, 500, 600, AMBER_E],
	[&"sunplate_cuirass", 11, 700, 700, {&"red_gold_bar": 6, &"rustroot": 6, &"iron_bar": 6}],
	[&"noonsilk_robe", 11, 700, 700, {&"raw_amber": 12, &"rustroot": 6, &"spider_silk": 20}],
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
			"tier": TIER,
		}
		items[id] = builder.call(
			&"_save", builder.call(&"_item", values), "res://data/items/%s.tres" % id
		)
		index += 1
