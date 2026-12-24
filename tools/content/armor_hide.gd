extends RefCounted
## The leatherworker's armor for tools/content/armor_content.gd: one entry per look in
## GearLooksHide (same id), five sets of six, made at a workbench (leather_content.gd).
##
## Balance: worth as much as the smith's metal of the same rarity (armor_loot.gd,
## amber_items.gd), but it leans to attack, crits and speed where metal leans to
## defense. Lurkerskin is the one for staying alive. Rare: Duskfang (level 4),
## Lurkerskin (6), Palmcat (10); epic: Ashscale (7), Skittershell (12).

## Sets of the Amberlands (EquipmentData.tier 2).
const TIER_2: Array[StringName] = [&"palmcat", &"skittershell"]
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description]
const DEFS: Dictionary[StringName, Array] = {
	&"duskfang_hood":
	[
		"Duskfang Hood",
		"HEAD",
		"RARE",
		[[&"attack", 1], [&"crit_chance", 0.03]],
		"The ears still turn toward noises."
	],
	&"duskfang_mantle":
	["Duskfang Mantle", "SHOULDERS", "RARE", [[&"attack", 2]], "A mane, second-hand."],
	&"duskfang_jerkin":
	[
		"Duskfang Jerkin",
		"CHEST",
		"RARE",
		[[&"defense", 2], [&"attack", 2], [&"crit_chance", 0.02]],
		"Smells of wet leaves and trouble."
	],
	&"duskfang_cloak":
	[
		"Duskfang Cloak",
		"CLOAK",
		"RARE",
		[[&"crit_chance", 0.03], [&"move_speed", 0, 0.02]],
		"The same grey as the hour it hunts in."
	],
	&"duskfang_leggings":
	[
		"Duskfang Leggings",
		"LEGS",
		"RARE",
		[[&"defense", 1], [&"attack", 1], [&"move_speed", 0, 0.02]],
		"Made for the last hundred steps."
	],
	&"duskfang_boots":
	[
		"Duskfang Boots",
		"FEET",
		"RARE",
		[[&"attack", 1], [&"move_speed", 0, 0.03]],
		"Pads on the soles. Nobody will hear."
	],
	&"lurkerskin_hood":
	[
		"Lurkerskin Hood",
		"HEAD",
		"RARE",
		[[&"max_hp", 6], [&"defense", 1]],
		"Something is watching over you. From up there."
	],
	&"lurkerskin_mantle":
	["Lurkerskin Mantle", "SHOULDERS", "RARE", [[&"max_hp", 8]], "Rain runs off it, gladly."],
	&"lurkerskin_jerkin":
	[
		"Lurkerskin Jerkin",
		"CHEST",
		"RARE",
		[[&"max_hp", 12], [&"defense", 3]],
		"Two layers, with mud between them."
	],
	&"lurkerskin_cloak":
	[
		"Lurkerskin Cloak",
		"CLOAK",
		"RARE",
		[[&"max_hp", 5], [&"max_mp", 4]],
		"Lie down in it and you are a puddle."
	],
	&"lurkerskin_leggings":
	[
		"Lurkerskin Leggings",
		"LEGS",
		"RARE",
		[[&"max_hp", 6], [&"defense", 1]],
		"They squeak, but only when dry."
	],
	&"lurkerskin_boots":
	[
		"Lurkerskin Boots",
		"FEET",
		"RARE",
		[[&"max_hp", 5], [&"move_speed", 0, 0.02]],
		"Knee-deep is nothing."
	],
	&"ashscale_hood":
	[
		"Ashscale Hood",
		"HEAD",
		"EPIC",
		[[&"attack", 2], [&"defense", 1], [&"crit_chance", 0.03]],
		"The crest goes up when you are angry."
	],
	&"ashscale_mantle":
	[
		"Ashscale Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"attack", 3], [&"defense", 2]],
		"Plates of ash, held by embers."
	],
	&"ashscale_jerkin":
	[
		"Ashscale Jerkin",
		"CHEST",
		"EPIC",
		[[&"attack", 3], [&"defense", 4], [&"crit_chance", 0.03]],
		"Warm on the outside, too."
	],
	&"ashscale_cloak":
	[
		"Ashscale Cloak",
		"CLOAK",
		"EPIC",
		[[&"attack", 2], [&"crit_chance", 0.05]],
		"Sparks jump off it when you run."
	],
	&"ashscale_leggings":
	[
		"Ashscale Leggings",
		"LEGS",
		"EPIC",
		[[&"attack", 2], [&"defense", 2], [&"move_speed", 0, 0.02]],
		"Lava is only a floor with opinions."
	],
	&"ashscale_boots":
	[
		"Ashscale Boots",
		"FEET",
		"EPIC",
		[[&"attack", 2], [&"move_speed", 0, 0.05]],
		"The soles never cool down."
	],
	&"palmcat_hood":
	[
		"Palmcat Hood",
		"HEAD",
		"RARE",
		[[&"attack", 2], [&"crit_chance", 0.04]],
		"Round ears, sharp ideas."
	],
	&"palmcat_mantle":
	[
		"Palmcat Mantle",
		"SHOULDERS",
		"RARE",
		[[&"attack", 3], [&"defense", 1]],
		"Spots, so you can stand in the shade and be the shade."
	],
	&"palmcat_jerkin":
	[
		"Palmcat Jerkin",
		"CHEST",
		"RARE",
		[[&"attack", 3], [&"defense", 4], [&"crit_chance", 0.04]],
		"It purrs when the wind is right."
	],
	&"palmcat_cloak":
	[
		"Palmcat Cloak",
		"CLOAK",
		"RARE",
		[[&"attack", 2], [&"crit_multiplier", 0.1]],
		"Hangs like something about to jump."
	],
	&"palmcat_leggings":
	[
		"Palmcat Leggings",
		"LEGS",
		"RARE",
		[[&"attack", 2], [&"defense", 2], [&"move_speed", 0, 0.02]],
		"For crouching. And for what comes after."
	],
	&"palmcat_boots":
	[
		"Palmcat Boots",
		"FEET",
		"RARE",
		[[&"attack", 1], [&"move_speed", 0, 0.05]],
		"You always land on them."
	],
	&"skittershell_helm":
	[
		"Skittershell Helm",
		"HEAD",
		"EPIC",
		[[&"attack", 3], [&"defense", 4], [&"crit_chance", 0.03]],
		"The claws don't move. Probably."
	],
	&"skittershell_pauldrons":
	[
		"Skittershell Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"attack", 4], [&"defense", 3]],
		"Knock on them. Nobody is home."
	],
	&"skittershell_cuirass":
	[
		"Skittershell Cuirass",
		"CHEST",
		"EPIC",
		[[&"attack", 4], [&"defense", 7], [&"crit_chance", 0.05]],
		"Folds like a tail, and holds like a wall."
	],
	&"skittershell_cloak":
	[
		"Skittershell Cloak",
		"CLOAK",
		"EPIC",
		[[&"attack", 3], [&"crit_multiplier", 0.15]],
		"The dunes hide whoever it hides."
	],
	&"skittershell_leggings":
	[
		"Skittershell Leggings",
		"LEGS",
		"EPIC",
		[[&"attack", 3], [&"defense", 4], [&"move_speed", 0, 0.03]],
		"Eight legs gave up their plates for two."
	],
	&"skittershell_boots":
	[
		"Skittershell Boots",
		"FEET",
		"EPIC",
		[[&"attack", 2], [&"defense", 2], [&"move_speed", 0, 0.06]],
		"They barely touch the sand."
	],
}


## The tier of armor `id` (0 = it isn't here).
static func tier(id: StringName) -> int:
	if not DEFS.has(id):
		return 0
	return 2 if StringName(id.get_slice("_", 0)) in TIER_2 else 1
