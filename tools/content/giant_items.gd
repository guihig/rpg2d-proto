extends RefCounted
## The gear of Giantsfall (levels 28-40) for tools/build_content.gd: tier 5, like the Brass
## Reach's, and a step above it: 24 weapons (each kind rare and epic) and 32 pieces of armor
## (rare: ribplate, fleecewalker, moorweaver and a cape; epic: skyforged, browstalker,
## dreamweave and a cape). Icons: assets/_source/art/giant.txt (weapons, rows 516-517);
## armor icons and looks: GearLooksGiant. Written by .tmp/gf2/items.py.
##
## Balance: the Reach's rare and epic numbers, rare x1.085 (main stat 51) and epic x1.07 (62);
## the Firebox's epics stay a little above (64).

const TIER: int = 5
const ICON_ROW: int = 516
const ICON_COLUMNS: int = 12
## id -> [name, type, rarity, [[stat, flat, percent?], ...], description].
const WEAPONS: Dictionary[StringName, Array] = {
	&"ribcutter":
	[
		"Ribcutter",
		&"sword",
		"RARE",
		[[&"attack", 51], [&"crit_chance", 0.054]],
		"Long and pale and a little curved, like what it was cut from."
	],
	&"pickers_cleaver":
	[
		"Picker's Cleaver",
		&"axe",
		"RARE",
		[[&"attack", 55], [&"max_hp", 33]],
		"Taken off a bonepicker. It was cutting the giant. Now it cuts for you."
	],
	&"knucklebone_maul":
	[
		"Knucklebone Maul",
		&"hammer",
		"RARE",
		[[&"attack", 51], [&"defense", 14]],
		"A knuckle on a shinbone. It hits like a fist, because it was one."
	],
	&"splinter":
	[
		"Splinter",
		&"dagger",
		"RARE",
		[[&"attack", 48], [&"crit_chance", 0.081]],
		"A sliver of the giant, sharpened. The giant did not notice. You will."
	],
	&"ribspear":
	[
		"Ribspear",
		&"spear",
		"RARE",
		[[&"attack", 51], [&"crit_multiplier", 0.271]],
		"A thin rib, straightened by a week in the bay and a day on the anvil."
	],
	&"marrow_staff":
	[
		"Marrow Staff",
		&"staff",
		"RARE",
		[[&"magic", 51], [&"crit_multiplier", 0.271]],
		"Hollow bone with marrow at the top. It glows when it is pleased."
	],
	&"bellstem_rod":
	[
		"Bellstem Rod",
		&"rod",
		"RARE",
		[[&"magic", 51], [&"max_hp", 38]],
		"A bonebell grew on the end of it and never fell off. It rings for spells."
	],
	&"knuckle_idol":
	[
		"Knuckle Idol",
		&"totem",
		"RARE",
		[[&"magic", 48], [&"defense", 17], [&"max_hp", 27]],
		"A little giant carved out of a big one's bone. It looks worried."
	],
	&"kneecap_shield":
	[
		"Kneecap Shield",
		&"shield",
		"RARE",
		[[&"defense", 44], [&"max_hp", 38]],
		"Round, white and very hard. Somewhere a giant is missing it."
	],
	&"tendon_bow":
	[
		"Tendon Bow",
		&"bow",
		"RARE",
		[[&"shot", 27], [&"crit_chance", 0.067]],
		"Strung with something the moor folk will not name. It sings when drawn."
	],
	&"jawbone_crossbow":
	[
		"Jawbone Crossbow",
		&"crossbow",
		"RARE",
		[[&"shot", 27], [&"defense", 14]],
		"It bites the bolt, then lets go of it very fast."
	],
	&"dreamwick":
	[
		"Dreamwick",
		&"wand",
		"RARE",
		[[&"shot", 27], [&"crit_chance", 0.054]],
		"A wand of willow from the moor. It shows you what you want to hit."
	],
	&"skyfall":
	[
		"Skyfall",
		&"sword",
		"EPIC",
		[[&"attack", 62], [&"crit_chance", 0.08], [&"max_hp", 37]],
		"Forged of skyiron. Swing it and it tries to finish falling."
	],
	&"starsplitter":
	[
		"Starsplitter",
		&"axe",
		"EPIC",
		[[&"attack", 66], [&"crit_multiplier", 0.334]],
		"The skyiron in it came from very high. It remembers the way down."
	],
	&"heavens_anvil":
	[
		"Heaven's Anvil",
		&"hammer",
		"EPIC",
		[[&"attack", 62], [&"max_hp", 62], [&"defense", 14]],
		"As light as a cloud on the upswing. Not on the way down."
	],
	&"last_light":
	[
		"Last Light",
		&"dagger",
		"EPIC",
		[[&"attack", 59], [&"crit_chance", 0.107], [&"crit_multiplier", 0.268]],
		"A blade of skyiron so thin it is almost not there. Then it is."
	],
	&"comet_lance":
	[
		"Comet Lance",
		&"spear",
		"EPIC",
		[[&"attack", 62], [&"move_speed", 0, 0.037], [&"crit_chance", 0.054]],
		"It trails a little blue as it goes. So does what it hits."
	],
	&"heartbeat_staff":
	[
		"Heartbeat Staff",
		&"staff",
		"EPIC",
		[[&"magic", 62], [&"max_mp", 52], [&"crit_chance", 0.054]],
		"It beats in your hand. Not in time with you. With something bigger."
	],
	&"cold_star":
	[
		"Cold Star",
		&"rod",
		"EPIC",
		[[&"magic", 62], [&"max_hp", 47], [&"max_mp", 37]],
		"A bit of the sky the giant brought with it. It is very cold and very bright."
	],
	&"the_pulse":
	[
		"The Pulse",
		&"totem",
		"EPIC",
		[[&"magic", 59], [&"defense", 26], [&"max_hp", 47]],
		"A clot of the giant's blood gone hard and red. It keeps time."
	],
	&"skyiron_aegis":
	[
		"Skyiron Aegis",
		&"shield",
		"EPIC",
		[[&"defense", 58], [&"max_hp", 73]],
		"Light enough to lift with a finger. Hard enough to stop a falling giant."
	],
	&"meteor_bow":
	[
		"Meteor Bow",
		&"bow",
		"EPIC",
		[[&"shot", 32], [&"crit_chance", 0.08], [&"crit_multiplier", 0.268]],
		"Skyiron limbs. The arrows come down like stars, mostly where you meant."
	],
	&"red_sinew":
	[
		"Red Sinew",
		&"crossbow",
		"EPIC",
		[[&"shot", 32], [&"crit_multiplier", 0.469]],
		"Strung with a red sinew from the pit. It is still warm."
	],
	&"last_thought":
	[
		"Last Thought",
		&"wand",
		"EPIC",
		[[&"shot", 32], [&"max_mp", 52], [&"crit_chance", 0.066]],
		"Cut from the brow. Point it and think of nothing. That is enough."
	],
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description]
const ARMOR: Dictionary[StringName, Array] = {
	&"ribplate_helm":
	[
		"Ribplate Helm",
		"HEAD",
		"RARE",
		[[&"defense", 27], [&"max_hp", 27]],
		"Bone over the brow, turf in the cracks."
	],
	&"ribplate_pauldrons":
	[
		"Ribplate Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 25], [&"attack", 5]],
		"Two ribs curved over the shoulders, the way they curved over something else once."
	],
	&"ribplate_cuirass":
	[
		"Ribplate Cuirass",
		"CHEST",
		"RARE",
		[[&"defense", 49], [&"attack", 9], [&"max_hp", 37]],
		"A cage of ribs with you inside it. It is meant to keep things out this time."
	],
	&"ribplate_greaves":
	[
		"Ribplate Greaves",
		"LEGS",
		"RARE",
		[[&"defense", 30], [&"max_hp", 27]],
		"Shinbone, split and bound. They knock when you walk."
	],
	&"ribplate_sabatons":
	[
		"Ribplate Sabatons",
		"FEET",
		"RARE",
		[[&"defense", 25], [&"max_hp", 21]],
		"Toe bones on your toes. There is a joke in there somewhere."
	],
	&"fleecewalker_hood":
	[
		"Fleecewalker Hood",
		"HEAD",
		"RARE",
		[[&"defense", 17], [&"attack", 9], [&"crit_chance", 0.054]],
		"Ram fleece, white as the brow. The wind gives up halfway through."
	],
	&"fleecewalker_mantle":
	[
		"Fleecewalker Mantle",
		"SHOULDERS",
		"RARE",
		[[&"defense", 17], [&"attack", 10], [&"crit_chance", 0.027]],
		"A fleece over the shoulders. It smells of ram, but warm ram."
	],
	&"fleecewalker_jerkin":
	[
		"Fleecewalker Jerkin",
		"CHEST",
		"RARE",
		[[&"defense", 36], [&"attack", 13], [&"max_hp", 27]],
		"Gristlehound hide outside, fleece inside, you in the middle."
	],
	&"fleecewalker_leggings":
	[
		"Fleecewalker Leggings",
		"LEGS",
		"RARE",
		[[&"defense", 22], [&"attack", 9], [&"crit_chance", 0.027]],
		"Soft as the moor and quieter."
	],
	&"fleecewalker_boots":
	[
		"Fleecewalker Boots",
		"FEET",
		"RARE",
		[[&"defense", 17], [&"attack", 5], [&"move_speed", 0, 0.05]],
		"For walking on a giant without waking it."
	],
	&"moorweaver_hat":
	[
		"Moorweaver Hat",
		"HEAD",
		"RARE",
		[[&"magic", 9], [&"max_mp", 27]],
		"Woven of moor grass by the dreamwatchers. You dream better under it."
	],
	&"moorweaver_mantle":
	[
		"Moorweaver Mantle",
		"SHOULDERS",
		"RARE",
		[[&"magic", 9], [&"defense", 13]],
		"Pink as marrowcap, and it glows a little at the hem."
	],
	&"moorweaver_robe":
	[
		"Moorweaver Robe",
		"CHEST",
		"RARE",
		[[&"magic", 17], [&"defense", 27], [&"max_hp", 31]],
		"The sleepers wear these. It is hard to stay awake in it, but worth it."
	],
	&"moorweaver_hose":
	[
		"Moorweaver Hose",
		"LEGS",
		"RARE",
		[[&"magic", 9], [&"defense", 17], [&"max_hp", 15]],
		"Damp at the ankles. Everything on the moor is."
	],
	&"moorweaver_shoes":
	[
		"Moorweaver Shoes",
		"FEET",
		"RARE",
		[[&"magic", 5], [&"defense", 9], [&"move_speed", 0, 0.037]],
		"Soft soles for walking among sleepers."
	],
	&"bonebell_cape":
	[
		"Bonebell Cape",
		"CLOAK",
		"RARE",
		[[&"defense", 17], [&"max_hp", 31]],
		"Little white bells sewn all over. They ring when you are hit, twice."
	],
	&"skyforged_helm":
	[
		"Skyforged Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 35], [&"max_hp", 46]],
		"Skyiron, blue and light. It wants to go back up, and takes your chin with it."
	],
	&"skyforged_pauldrons":
	[
		"Skyforged Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 31], [&"attack", 10], [&"max_hp", 27]],
		"Each one hums a little, like a star a long way off."
	],
	&"skyforged_plate":
	[
		"Skyforged Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 66], [&"attack", 13], [&"max_hp", 61]],
		"Gerda waited forty years to make this. Wear it like you know that."
	],
	&"skyforged_legplates":
	[
		"Skyforged Legplates",
		"LEGS",
		"EPIC",
		[[&"defense", 40], [&"max_hp", 46]],
		"Lighter than leather. Harder than anything on the ground."
	],
	&"skyforged_sabatons":
	[
		"Skyforged Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 31], [&"max_hp", 42]],
		"Every step lands a little softer than it should."
	],
	&"browstalker_hood":
	[
		"Browstalker Hood",
		"HEAD",
		"EPIC",
		[[&"defense", 21], [&"attack", 10], [&"crit_chance", 0.066]],
		"Grey as the brow, with a crow's feather for luck."
	],
	&"browstalker_spaulders":
	[
		"Browstalker Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 21], [&"attack", 13], [&"crit_chance", 0.027]],
		"Fleece and bone, stitched with sinew."
	],
	&"browstalker_jerkin":
	[
		"Browstalker Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 46], [&"attack", 18], [&"max_hp", 46]],
		"The thoughtkeepers' own. It keeps a thought from being thought."
	],
	&"browstalker_leggings":
	[
		"Browstalker Leggings",
		"LEGS",
		"EPIC",
		[[&"defense", 30], [&"attack", 10], [&"crit_chance", 0.04]],
		"For climbing to the Eye and not falling in."
	],
	&"browstalker_boots":
	[
		"Browstalker Boots",
		"FEET",
		"EPIC",
		[[&"defense", 21], [&"attack", 9], [&"move_speed", 0, 0.062]],
		"Rams' hooves for soles. Do not butt anyone."
	],
	&"dreamweave_hood":
	[
		"Dreamweave Hood",
		"HEAD",
		"EPIC",
		[[&"magic", 13], [&"defense", 10], [&"crit_chance", 0.04]],
		"Woven from loose dreams. You see a little more than is there."
	],
	&"dreamweave_mantle":
	[
		"Dreamweave Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 13], [&"defense", 13], [&"max_mp", 42]],
		"It drifts a little behind you, like a dream does."
	],
	&"dreamweave_robe":
	[
		"Dreamweave Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 24], [&"defense", 39], [&"max_hp", 51]],
		"Blue as a dreamwisp. Things look softer through it. Not you."
	],
	&"dreamweave_leggings":
	[
		"Dreamweave Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 13], [&"defense", 21], [&"max_hp", 27]],
		"You walk in them as if half asleep, and miss nothing."
	],
	&"dreamweave_slippers":
	[
		"Dreamweave Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 9], [&"defense", 17], [&"move_speed", 0, 0.05]],
		"Your feet never quite touch the giant."
	],
	&"heartbeat_cape":
	[
		"Heartbeat Cape",
		"CLOAK",
		"EPIC",
		[[&"defense", 25], [&"max_hp", 46], [&"crit_chance", 0.027]],
		"Red and warm. It moves on its own, about once a breath."
	],
}
## Sold by Hilde Knap in Knucklebay, after the potions and arrows.
const SHOP: Array[StringName] = [
	&"ribcutter",
	&"splinter",
	&"marrow_staff",
	&"tendon_bow",
	&"ribplate_helm",
	&"moorweaver_robe",
	&"bonebell_cape",
]
const BONE: Dictionary = {&"obdurite_bar": 3, &"giant_bone": 6, &"skyiron_bar": 1}
const SKY: Dictionary = {&"skyiron_bar": 4, &"giant_marrow": 2, &"spinel": 1}
## Gerda's own recipes: [output, smithing level, gold, xp, {material: count}].
const RECIPES: Array[Array] = [
	[&"ribcutter", 35, 3000, 3600, BONE],
	[&"pickers_cleaver", 35, 3000, 3600, BONE],
	[&"knucklebone_maul", 35, 3000, 3600, BONE],
	[&"splinter", 35, 3000, 3600, BONE],
	[&"ribspear", 35, 3000, 3600, BONE],
	[&"marrow_staff", 35, 3000, 3600, BONE],
	[&"bellstem_rod", 35, 3000, 3600, BONE],
	[&"knuckle_idol", 35, 3000, 3600, BONE],
	[&"kneecap_shield", 35, 3000, 3600, BONE],
	[&"tendon_bow", 35, 3000, 3600, BONE],
	[&"jawbone_crossbow", 35, 3000, 3600, BONE],
	[&"dreamwick", 35, 3000, 3600, BONE],
	[&"ribplate_helm", 35, 3000, 3600, BONE],
	[&"ribplate_pauldrons", 35, 3000, 3600, BONE],
	[&"ribplate_cuirass", 35, 3000, 3600, BONE],
	[&"ribplate_greaves", 35, 3000, 3600, BONE],
	[&"ribplate_sabatons", 35, 3000, 3600, BONE],
	[&"skyfall", 38, 5200, 5200, SKY],
	[&"starsplitter", 38, 5200, 5200, SKY],
	[&"heavens_anvil", 38, 5200, 5200, SKY],
	[&"last_light", 38, 5200, 5200, SKY],
	[&"comet_lance", 38, 5200, 5200, SKY],
	[&"skyiron_aegis", 38, 5200, 5200, SKY],
	[&"meteor_bow", 38, 5200, 5200, SKY],
	[&"red_sinew", 38, 5200, 5200, SKY],
	[&"skyforged_helm", 38, 5200, 5200, SKY],
	[&"skyforged_pauldrons", 38, 5200, 5200, SKY],
	[&"skyforged_plate", 38, 5200, 5200, SKY],
	[&"skyforged_legplates", 38, 5200, 5200, SKY],
	[&"skyforged_sabatons", 38, 5200, 5200, SKY],
]
const HIDE: Dictionary = {&"gristle_hide": 4, &"ram_fleece": 2, &"giant_bone": 3}
const FLEECE: Dictionary = {&"ram_fleece": 5, &"giant_marrow": 1, &"skyiron_bar": 1}
## Rook's: the light armor.
const BENCH: Array[Array] = [
	[&"fleecewalker_hood", 33, 3000, 3600, HIDE],
	[&"fleecewalker_mantle", 33, 3000, 3600, HIDE],
	[&"fleecewalker_jerkin", 33, 3000, 3600, HIDE],
	[&"fleecewalker_leggings", 33, 3000, 3600, HIDE],
	[&"fleecewalker_boots", 33, 3000, 3600, HIDE],
	[&"browstalker_hood", 37, 5200, 5200, FLEECE],
	[&"browstalker_spaulders", 37, 5200, 5200, FLEECE],
	[&"browstalker_jerkin", 37, 5200, 5200, FLEECE],
	[&"browstalker_leggings", 37, 5200, 5200, FLEECE],
	[&"browstalker_boots", 37, 5200, 5200, FLEECE],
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
