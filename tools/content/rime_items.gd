extends RefCounted
## The gear of the Rimelands (levels 14-25) for tools/build_content.gd: tier 3 like the
## Russet Marches', and dropped from the same table (gear_marches). 36 weapons (each kind
## uncommon, rare and epic) and 43 pieces of armor. It has no legendary pieces yet: those
## wait for its raid. Icons: assets/_source/art/rimelands.txt (rows ICON_ROW+, in this
## order); looks: GearLooksRime.
##
## Balance: as strong as marches_items.gd piece for piece; only names, looks and where
## the materials grow differ.

const RangedContent = preload("res://tools/content/ranged_content.gd")

const TIER: int = 3
const ICON_ROW: int = 317
const ICON_COLUMNS: int = 16
const SHOT: StringName = RangedContent.SHOT
## id -> [name, type, rarity, [[stat, flat, percent?], ...], description]
const WEAPONS: Dictionary[StringName, Array] = {
	&"sawtooth":
	[
		"Sawtooth",
		&"sword",
		"UNCOMMON",
		[[&"attack", 14]],
		"It used to be half of a two-man saw. Ask about the other man."
	],
	&"kindling_axe":
	[
		"Kindling Axe",
		&"axe",
		"UNCOMMON",
		[[&"attack", 15], [&"move_speed", 0, -0.02]],
		"Small wood, small fire, small hope. It adds up."
	],
	&"post_mallet":
	[
		"Post Mallet",
		&"hammer",
		"UNCOMMON",
		[[&"attack", 14], [&"max_hp", 10]],
		"For driving posts into ground that said no."
	],
	&"ice_pick":
	[
		"Ice Pick",
		&"dagger",
		"UNCOMMON",
		[[&"attack", 13], [&"crit_chance", 0.03]],
		"One neat hole, then lunch."
	],
	&"pike_pole":
	["Pike Pole", &"spear", "UNCOMMON", [[&"attack", 14]], "Steers logs. Steers most things."],
	&"pinebough_staff":
	[
		"Pinebough Staff",
		&"staff",
		"UNCOMMON",
		[[&"magic", 14]],
		"Shake it and it snows on somebody."
	],
	&"pinecone_rod":
	[
		"Pinecone Rod",
		&"rod",
		"UNCOMMON",
		[[&"magic", 14], [&"max_mp", 8]],
		"It opens when the weather turns. It has never opened."
	],
	&"small_snowman":
	[
		"Small Snowman",
		&"totem",
		"UNCOMMON",
		[[&"magic", 14], [&"defense", 3]],
		"He says you worry too much."
	],
	&"sled_shield":
	["Sled Shield", &"shield", "UNCOMMON", [[&"defense", 12]], "Downhill it is the other thing."],
	&"stovewood_bow":
	[
		"Stovewood Bow",
		&"bow",
		"UNCOMMON",
		[[SHOT, 8], [&"crit_chance", 0.02]],
		"Will be firewood one day. Shoots as if it knew."
	],
	&"trappers_crossbow":
	[
		"Trapper's Crossbow",
		&"crossbow",
		"UNCOMMON",
		[[SHOT, 8], [&"max_hp", 8]],
		"Patient. Leaves a bill."
	],
	&"icicle_wand":
	[
		"Icicle Wand",
		&"wand",
		"UNCOMMON",
		[[SHOT, 8], [&"max_mp", 8]],
		"Broken off the eaves of the inn. The inn has more."
	],
	&"thin_ice":
	[
		"Thin Ice",
		&"sword",
		"RARE",
		[[&"attack", 18], [&"crit_chance", 0.04]],
		"You can see through it. They can too, for a moment."
	],
	&"augers_edge":
	[
		"Auger's Edge",
		&"axe",
		"RARE",
		[[&"attack", 19], [&"max_hp", 12]],
		"Cuts a round hole in anything that stands still."
	],
	&"stair_bell_hammer":
	[
		"Stair Bell",
		&"hammer",
		"RARE",
		[[&"attack", 18], [&"defense", 5]],
		"One, says the hammer. That is the time."
	],
	&"barbed_tusk":
	[
		"Barbed Tusk",
		&"dagger",
		"RARE",
		[[&"attack", 17], [&"crit_chance", 0.06]],
		"Goes in politely. Does not leave politely."
	],
	&"long_harpoon":
	[
		"Long Harpoon",
		&"spear",
		"RARE",
		[[&"attack", 18], [&"crit_multiplier", 0.2]],
		"The rope is for getting things back. Or for company."
	],
	&"widows_lamp":
	[
		"Widow's Lamp",
		&"staff",
		"RARE",
		[[&"magic", 18], [&"crit_multiplier", 0.2]],
		"Leave it burning. Somebody may still be on the way."
	],
	&"fishermans_rod":
	[
		"Rod of Patience",
		&"rod",
		"RARE",
		[[&"magic", 18], [&"max_hp", 14]],
		"Sit. Wait. Something is always biting, further down."
	],
	&"hush_totem":
	[
		"Hush",
		&"totem",
		"RARE",
		[[&"magic", 17], [&"defense", 6], [&"max_hp", 10]],
		"It turned its head just now. Nobody heard it."
	],
	&"lakelid_shield":
	[
		"Lid of the Lake",
		&"shield",
		"RARE",
		[[&"defense", 16], [&"max_hp", 14]],
		"Whatever knocks on the other side, do not knock back."
	],
	&"hushfeather_bow":
	[
		"Hushfeather Bow",
		&"bow",
		"RARE",
		[[SHOT, 10], [&"crit_chance", 0.05]],
		"The string makes no sound. The other end does."
	],
	&"rescue_crossbow":
	[
		"Rescue Line",
		&"crossbow",
		"RARE",
		[[SHOT, 10], [&"defense", 5]],
		"Made for ropes and rescues. It has had to retrain."
	],
	&"handbell_wand":
	[
		"Handbell Wand",
		&"wand",
		"RARE",
		[[SHOT, 10], [&"crit_chance", 0.04]],
		"Ring for service. Service arrives at some speed."
	],
	&"longest_night":
	[
		"The Longest Night",
		&"sword",
		"EPIC",
		[[&"attack", 23], [&"crit_chance", 0.06], [&"max_hp", 14]],
		"Every winter has one. This winter has only one, and it goes on."
	],
	&"cleaving_cold":
	[
		"Cleaving Cold",
		&"axe",
		"EPIC",
		[[&"attack", 24], [&"crit_multiplier", 0.25]],
		"First you feel nothing. That is all of it."
	],
	&"avalanche_maul":
	[
		"Avalanche",
		&"hammer",
		"EPIC",
		[[&"attack", 23], [&"max_hp", 24], [&"defense", 5]],
		"Somebody up there coughed."
	],
	&"whitemaw_fang":
	[
		"Whitemaw Fang",
		&"dagger",
		"EPIC",
		[[&"attack", 22], [&"crit_chance", 0.08], [&"crit_multiplier", 0.2]],
		"The bear has others."
	],
	&"frozen_lightning":
	[
		"Frozen Lightning",
		&"spear",
		"EPIC",
		[[&"attack", 23], [&"move_speed", 0, 0.03], [&"crit_chance", 0.04]],
		"It struck the summit in the year the summer stopped, and stayed there."
	],
	&"northlight_staff":
	[
		"Northlight Staff",
		&"staff",
		"EPIC",
		[[&"magic", 23], [&"max_mp", 20], [&"crit_chance", 0.04]],
		"Bright enough to read by, if the sky would hold still."
	],
	&"skyshuttle":
	[
		"Skyshuttle",
		&"rod",
		"EPIC",
		[[&"magic", 23], [&"max_hp", 18], [&"max_mp", 14]],
		"Back and forth, back and forth, and there: weather."
	],
	&"guest_of_honor":
	[
		"The Guest of Honor",
		&"totem",
		"EPIC",
		[[&"magic", 22], [&"defense", 9], [&"max_hp", 18]],
		"Always gets the good chair. Never says for how long."
	],
	&"winters_door":
	[
		"Winter's Door",
		&"shield",
		"EPIC",
		[[&"defense", 21], [&"max_hp", 28]],
		"You were asked to close it behind you."
	],
	&"skybow":
	[
		"Bow of Many Colors",
		&"bow",
		"EPIC",
		[[SHOT, 12], [&"crit_chance", 0.06], [&"crit_multiplier", 0.2]],
		"Aim at the green part."
	],
	&"last_breath":
	[
		"Last Warm Breath",
		&"crossbow",
		"EPIC",
		[[SHOT, 12], [&"crit_multiplier", 0.35]],
		"You can see it leave."
	],
	&"snowflake_wand":
	[
		"The First Snowflake",
		&"wand",
		"EPIC",
		[[SHOT, 12], [&"max_mp", 20], [&"crit_chance", 0.05]],
		"It said it would only stay a minute."
	],
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description]
const ARMOR: Dictionary[StringName, Array] = {
	&"stovewood_cap":
	[
		"Stovewood Cap",
		"HEAD",
		"UNCOMMON",
		[[&"defense", 4], [&"attack", 2], [&"crit_chance", 0.02]],
		"Flaps down means do not talk to me."
	],
	&"stovewood_mantle":
	[
		"Stovewood Mantle",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 4], [&"attack", 2], [&"max_hp", 5]],
		"Smells of resin and soup."
	],
	&"stovewood_coat":
	[
		"Stovewood Coat",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 8], [&"attack", 3], [&"max_hp", 8]],
		"Red, so they can find you."
	],
	&"stovewood_trousers":
	[
		"Stovewood Trousers",
		"LEGS",
		"UNCOMMON",
		[[&"defense", 5], [&"attack", 2], [&"max_hp", 6]],
		"Two pairs, sewn together. Then a third."
	],
	&"stovewood_boots":
	[
		"Stovewood Boots",
		"FEET",
		"UNCOMMON",
		[[&"defense", 4], [&"attack", 1], [&"move_speed", 0, 0.02]],
		"Stuffed with last summer's hay. Very old hay."
	],
	&"icebreaker_helm":
	["Icebreaker Helm", "HEAD", "UNCOMMON", [[&"defense", 8]], "The wedge goes first."],
	&"icebreaker_pauldrons":
	[
		"Icebreaker Pauldrons",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 7]],
		"For leaning on a stuck ship."
	],
	&"icebreaker_coat":
	[
		"Icebreaker Coat",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 14], [&"max_hp", 8]],
		"Iron scales over wool over wool over you."
	],
	&"icebreaker_greaves":
	[
		"Icebreaker Greaves",
		"LEGS",
		"UNCOMMON",
		[[&"defense", 8]],
		"Knee deep is where the day begins."
	],
	&"icebreaker_boots":
	[
		"Icebreaker Boots",
		"FEET",
		"UNCOMMON",
		[[&"defense", 7]],
		"Nails on the soles. Mind the captain's floor."
	],
	&"snowdrift_cloak":
	[
		"Snowdrift Cloak",
		"CLOAK",
		"UNCOMMON",
		[[&"defense", 3], [&"max_hp", 8]],
		"Lie down and nobody will ever find you. Do not lie down."
	],
	&"lakewarden_helm":
	[
		"Lakewarden Helm",
		"HEAD",
		"RARE",
		[[&"defense", 10], [&"max_hp", 10]],
		"The glass is ice. It has been told not to melt."
	],
	&"lakewarden_pauldrons":
	[
		"Lakewarden Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 9], [&"attack", 2]],
		"They ring a little when the ice moves."
	],
	&"lakewarden_plate":
	[
		"Lakewarden Plate",
		"CHEST",
		"RARE",
		[[&"defense", 18], [&"attack", 3], [&"max_hp", 14]],
		"Too heavy for the lake. The lake has agreed to wait."
	],
	&"lakewarden_greaves":
	[
		"Lakewarden Greaves",
		"LEGS",
		"RARE",
		[[&"defense", 11], [&"max_hp", 10]],
		"Walk flat. Do not stop in the middle."
	],
	&"lakewarden_sabatons":
	[
		"Lakewarden Sabatons",
		"FEET",
		"RARE",
		[[&"defense", 9], [&"max_hp", 8]],
		"You hear each step twice. Once from below."
	],
	&"hushfeather_hood":
	[
		"Hushfeather Hood",
		"HEAD",
		"RARE",
		[[&"defense", 6], [&"attack", 3], [&"crit_chance", 0.04]],
		"It blinks when you do not."
	],
	&"hushfeather_mantle":
	[
		"Hushfeather Mantle",
		"SHOULDERS",
		"RARE",
		[[&"defense", 6], [&"attack", 4], [&"crit_chance", 0.02]],
		"Shrug, and it settles without a sound."
	],
	&"hushfeather_vest":
	[
		"Hushfeather Vest",
		"CHEST",
		"RARE",
		[[&"defense", 13], [&"attack", 5], [&"max_hp", 10]],
		"White on white on white."
	],
	&"hushfeather_leggings":
	[
		"Hushfeather Leggings",
		"LEGS",
		"RARE",
		[[&"defense", 8], [&"attack", 3], [&"crit_chance", 0.02]],
		"Sit very still on a very high thing."
	],
	&"hushfeather_boots":
	[
		"Hushfeather Boots",
		"FEET",
		"RARE",
		[[&"defense", 6], [&"attack", 2], [&"move_speed", 0, 0.04]],
		"Your footprints start somewhere behind you."
	],
	&"pilgrim_hat":
	[
		"Pilgrim Hat",
		"HEAD",
		"RARE",
		[[&"magic", 3], [&"max_mp", 10]],
		"The bell is so they can find you after the snow."
	],
	&"pilgrim_mantle":
	[
		"Pilgrim Mantle",
		"SHOULDERS",
		"RARE",
		[[&"magic", 3], [&"defense", 5]],
		"Given at the first step, returned at the last."
	],
	&"pilgrim_robe":
	[
		"Pilgrim Robe",
		"CHEST",
		"RARE",
		[[&"magic", 6], [&"defense", 10], [&"max_hp", 12]],
		"Nine thousand steps, and one good robe."
	],
	&"pilgrim_hose":
	[
		"Pilgrim Hose",
		"LEGS",
		"RARE",
		[[&"magic", 3], [&"defense", 6], [&"max_hp", 6]],
		"The knees are somebody else's prayers."
	],
	&"pilgrim_sandals":
	[
		"Pilgrim Sandals",
		"FEET",
		"RARE",
		[[&"magic", 2], [&"defense", 3], [&"move_speed", 0, 0.03]],
		"Yes, sandals. It is a matter of principle."
	],
	&"sealskin_cape":
	[
		"Sealskin Cape",
		"CLOAK",
		"RARE",
		[[&"defense", 6], [&"max_hp", 12]],
		"Water runs off it. So do most conversations."
	],
	&"wintersteel_helm":
	[
		"Wintersteel Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 13], [&"max_hp", 18]],
		"The crown grew by itself."
	],
	&"wintersteel_pauldrons":
	[
		"Wintersteel Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 12], [&"attack", 4], [&"max_hp", 10]],
		"Never quite thawed, never quite yours."
	],
	&"wintersteel_plate":
	[
		"Wintersteel Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 25], [&"attack", 5], [&"max_hp", 24]],
		"Quenched once, forty years ago. Still quenching."
	],
	&"wintersteel_legplates":
	[
		"Wintersteel Legplates",
		"LEGS",
		"EPIC",
		[[&"defense", 15], [&"max_hp", 18]],
		"They stood at a door for a very long time."
	],
	&"wintersteel_sabatons":
	[
		"Wintersteel Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 12], [&"max_hp", 16]],
		"Grass would die where you walk, if there were grass."
	],
	&"whitemaw_hood":
	[
		"Whitemaw Hood",
		"HEAD",
		"EPIC",
		[[&"defense", 8], [&"attack", 4], [&"crit_chance", 0.05]],
		"You look out through the teeth."
	],
	&"whitemaw_spaulders":
	[
		"Whitemaw Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 8], [&"attack", 5], [&"crit_chance", 0.02]],
		"Still shrugs like a bear."
	],
	&"whitemaw_jerkin":
	[
		"Whitemaw Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 17], [&"attack", 7], [&"max_hp", 18]],
		"Warm. So warm. You want to sleep until spring."
	],
	&"whitemaw_leggings":
	[
		"Whitemaw Leggings",
		"LEGS",
		"EPIC",
		[[&"defense", 11], [&"attack", 4], [&"crit_chance", 0.03]],
		"For standing up slowly, to great effect."
	],
	&"whitemaw_boots":
	[
		"Whitemaw Boots",
		"FEET",
		"EPIC",
		[[&"defense", 8], [&"attack", 3], [&"move_speed", 0, 0.05]],
		"Claws included. Mind the rug."
	],
	&"skyweave_circlet":
	[
		"Skyweave Circlet",
		"HEAD",
		"EPIC",
		[[&"magic", 5], [&"defense", 4], [&"crit_chance", 0.03]],
		"It hums, just above hearing, when the sky is out."
	],
	&"skyweave_mantle":
	[
		"Skyweave Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 5], [&"defense", 5], [&"max_mp", 16]],
		"One evening, folded twice."
	],
	&"skyweave_robe":
	[
		"Skyweave Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 9], [&"defense", 14], [&"max_hp", 20]],
		"It is a different color whenever you describe it."
	],
	&"skyweave_leggings":
	[
		"Skyweave Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 5], [&"defense", 8], [&"max_hp", 10]],
		"Woven on a loom with no one at it."
	],
	&"skyweave_slippers":
	[
		"Skyweave Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 3], [&"defense", 6], [&"move_speed", 0, 0.04]],
		"You do not leave tracks. You leave a glow."
	],
	&"aurora_cape":
	[
		"Aurora Cape",
		"CLOAK",
		"EPIC",
		[[&"defense", 9], [&"max_hp", 18], [&"crit_chance", 0.02]],
		"Moves when there is no wind. There is no wind indoors."
	],
}
## Sold by Bodil in Thawmouth, after her potions and arrows.
const SHOP: Array[StringName] = [
	&"sawtooth",
	&"ice_pick",
	&"pike_pole",
	&"pinebough_staff",
	&"small_snowman",
	&"stovewood_bow",
	&"icicle_wand",
	&"icebreaker_helm",
	&"stovewood_coat",
	&"snowdrift_cloak",
]
const LUMBER: Dictionary = {&"wolfram_bar": 2, &"frostberry": 3}
const LAKE: Dictionary = {&"wolfram_bar": 4, &"glasswort": 4, &"red_gold_bar": 1}
const STORM: Dictionary = {&"kingsilver_bar": 4, &"skybloom": 5, &"jacinth": 1}
## Runa's own recipes: [output, smithing level, gold, xp, {material: count}].
const RECIPES: Array[Array] = [
	[&"kindling_axe", 13, 320, 420, LUMBER],
	[&"post_mallet", 13, 320, 420, LUMBER],
	[&"pinecone_rod", 13, 320, 420, LUMBER],
	[&"sled_shield", 13, 320, 420, LUMBER],
	[&"trappers_crossbow", 13, 320, 420, LUMBER],
	[&"icebreaker_helm", 13, 320, 420, LUMBER],
	[&"icebreaker_pauldrons", 13, 320, 420, LUMBER],
	[&"icebreaker_coat", 13, 320, 420, LUMBER],
	[&"icebreaker_greaves", 13, 320, 420, LUMBER],
	[&"icebreaker_boots", 13, 320, 420, LUMBER],
	[&"thin_ice", 15, 560, 680, LAKE],
	[&"augers_edge", 15, 560, 680, LAKE],
	[&"stair_bell_hammer", 15, 560, 680, LAKE],
	[&"barbed_tusk", 15, 560, 680, LAKE],
	[&"long_harpoon", 15, 560, 680, LAKE],
	[&"widows_lamp", 15, 560, 680, LAKE],
	[&"fishermans_rod", 15, 560, 680, LAKE],
	[&"hush_totem", 15, 560, 680, LAKE],
	[&"lakelid_shield", 15, 560, 680, LAKE],
	[&"hushfeather_bow", 15, 560, 680, LAKE],
	[&"rescue_crossbow", 15, 560, 680, LAKE],
	[&"handbell_wand", 15, 560, 680, LAKE],
	[&"lakewarden_helm", 15, 560, 680, LAKE],
	[&"lakewarden_pauldrons", 15, 560, 680, LAKE],
	[&"lakewarden_plate", 15, 560, 680, LAKE],
	[&"lakewarden_greaves", 15, 560, 680, LAKE],
	[&"lakewarden_sabatons", 15, 560, 680, LAKE],
	[&"longest_night", 19, 1300, 1200, STORM],
	[&"cleaving_cold", 19, 1300, 1200, STORM],
	[&"avalanche_maul", 19, 1300, 1200, STORM],
	[&"whitemaw_fang", 19, 1300, 1200, STORM],
	[&"frozen_lightning", 19, 1300, 1200, STORM],
	[&"northlight_staff", 19, 1300, 1200, STORM],
	[&"skyshuttle", 19, 1300, 1200, STORM],
	[&"guest_of_honor", 19, 1300, 1200, STORM],
	[&"winters_door", 19, 1300, 1200, STORM],
	[&"skybow", 19, 1300, 1200, STORM],
	[&"last_breath", 19, 1300, 1200, STORM],
	[&"snowflake_wand", 19, 1300, 1200, STORM],
	[&"wintersteel_helm", 19, 1300, 1200, STORM],
	[&"wintersteel_pauldrons", 19, 1300, 1200, STORM],
	[&"wintersteel_plate", 20, 1700, 1500, {&"kingsilver_bar": 7, &"skybloom": 8, &"jacinth": 2}],
	[&"wintersteel_legplates", 19, 1300, 1200, STORM],
	[&"wintersteel_sabatons", 19, 1300, 1200, STORM],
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
