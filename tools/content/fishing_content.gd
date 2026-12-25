extends RefCounted
## Fishing for tools/build_content.gd: the fish, the rods, the waters they are caught
## in (FishingData in data/gathering/fish_*.tres) and the quests. Where each water is:
## FISHING in the layouts.
##
## Balance: a catch takes about 6 seconds with the old rod (a cast, 2-6 seconds of
## waiting, the hook) and the next one is right there, so it pays two thirds of the XP of
## a vein of its level. One bite in eight is a big one:
## three fish and twice the XP, if the line holds. Eels, cinderfins and carp always fight.

const ROW: int = 144
## [id, name, rarity, value, text], in the order of the icons.
const FISH: Array[Array] = [
	[&"meadow_dace", "Meadow Dace", 0, 4, "Small, quick, and curious to a fault."],
	[&"strand_herring", "Strand Herring", 0, 5, "Where there is one, there were a thousand."],
	[&"moon_eel", "Moon Eel", 2, 20, "It holds a little of last night's light."],
	[&"mudwhisker", "Mudwhisker", 1, 10, "Tastes the whole marsh before it bites."],
	[&"cinderfin", "Cinderfin", 2, 30, "Hot to the touch. Hold it by the tail."],
	[&"salt_snapper", "Salt Snapper", 1, 20, "Red with temper."],
	[&"sweetwater_perch", "Sweetwater Perch", 1, 24, "Striped like the shade it lives in."],
	[&"blind_carp", "Blind Carp", 2, 50, "It has never seen the sun. It asks for no pity."],
]
## The Skerrows' own; their icons stand behind the rods'.
const SKERRY_FISH: Array[Array] = [
	[&"peat_trout", "Peat Trout", 0, 7, "Brown water, brown fish, bright mood."],
	[&"storm_cod", "Storm Cod", 1, 18, "It bites best when you should be at home."],
]
## [id, name, rarity, value, speed, chance of one more, other finds, stands lava, text]
const RODS: Array[Array] = [
	[&"old_rod", "Old Rod", 0, 1, 1.0, 0.0, 1.0, false, "A stick, a string and some hope."],
	[&"ringed_rod", "Ringed Rod", 1, 22, 1.2, 0.0, 1.5, false, "Iron rings. The line runs free."],
	[
		&"steel_rod",
		"Steel Rod",
		2,
		65,
		1.35,
		0.1,
		2.0,
		false,
		"It bends, and it always comes back."
	],
	[&"obsidian_rod", "Obsidian Rod", 3, 150, 1.5, 0.2, 3.0, true, "Made to be held over a fire."],
	[
		&"red_gold_rod",
		"Red Gold Rod",
		3,
		400,
		1.65,
		0.3,
		4.0,
		true,
		"Fish come up just to look at it."
	],
]
## For the forges: [output, blacksmithing level, gold, xp, {material: count}].
const HAVEN_RODS: Array[Array] = [
	[&"ringed_rod", 1, 10, 40, {&"iron_bar": 1, &"spider_silk": 4}],
	[&"steel_rod", 4, 40, 100, {&"steel_bar": 2, &"spider_silk": 6}],
	[&"obsidian_rod", 6, 130, 200, {&"obsidian_bar": 2, &"spider_silk": 8, &"garnet": 1}],
]
const PORT_RODS: Array[Array] = [
	[&"red_gold_rod", 11, 360, 500, {&"red_gold_bar": 2, &"spider_silk": 12, &"opal": 1}],
]
const BIG_CHANCE: float = 0.12
const HOME: Vector2i = Vector2i(4, 14)
const AMBER: Vector2i = Vector2i(25, 70)
## [id, fish, fishing level, xp, chance of a fight, strength, gem, gold, bag, light]
const WATERS: Array[Array] = [
	[&"fish_dace", &"meadow_dace", 1, 10, BIG_CHANCE, 1.0, &"garnet", HOME, &"linen_pouch"],
	[&"fish_herring", &"strand_herring", 2, 13, BIG_CHANCE, 1.0, &"garnet", HOME, &"linen_pouch"],
	[&"fish_moon_eel", &"moon_eel", 4, 34, 1.0, 1.3, &"garnet", HOME, &"linen_pouch"],
	[&"fish_trout", &"peat_trout", 4, 22, BIG_CHANCE, 1.1, &"garnet", HOME, &"linen_pouch"],
	[&"fish_mudwhisker", &"mudwhisker", 5, 32, BIG_CHANCE, 1.2, &"garnet", HOME, &"linen_pouch"],
	[&"fish_cinderfin", &"cinderfin", 7, 66, 1.0, 1.6, &"garnet", HOME, &"travelers_satchel"],
	[&"fish_cod", &"storm_cod", 7, 55, 0.2, 1.5, &"garnet", HOME, &"travelers_satchel"],
	[
		&"fish_snapper",
		&"salt_snapper",
		8,
		55,
		BIG_CHANCE,
		1.4,
		&"opal",
		AMBER,
		&"travelers_satchel"
	],
	[
		&"fish_perch",
		&"sweetwater_perch",
		10,
		70,
		BIG_CHANCE,
		1.4,
		&"opal",
		AMBER,
		&"travelers_satchel"
	],
	[&"fish_carp", &"blind_carp", 11, 120, 1.0, 1.9, &"opal", AMBER, &"delvers_pack"],
]
## A soft light where it is dark: water -> color.
const GLOW: Dictionary[StringName, Color] = {
	&"fish_moon_eel": Color(0.6, 0.8, 1.0, 0.7), &"fish_carp": Color(0.6, 0.9, 1.0, 0.5)
}
const NIGHT_ONLY: Array[StringName] = [&"fish_moon_eel"]
const HOT: Array[StringName] = [&"fish_cinderfin"]
const COLLECT: int = QuestObjective.Kind.COLLECT
const CRAFT: int = QuestObjective.Kind.CRAFT
const ANGLER: String = "Old Tarn"
## Same form as MiningContent.QUESTS.
const QUESTS: Dictionary[StringName, Array] = {
	&"angler_1_dace":
	[
		"Something for the Pan",
		ANGLER,
		[],
		[[COLLECT, &"meadow_dace", 4, "Meadow dace"]],
		[
			"Forty years I fished that pond. Now my knees say no.",
			"You have a rod, don't you? Cast where the water makes rings. West of town.",
			"When the float goes under, pull. Not before. Four dace, if you'd be so kind."
		],
		["Four dace. The pond is west, past the gate. Wait for the float to go under."],
		["Oh, look at them. Still angry. Here, my good rod. It should be out there, not here."],
		15,
		40,
		-1,
		1,
		{&"ringed_rod": 1}
	],
	&"angler_2_eel":
	[
		"The Moonpool at Night",
		ANGLER,
		[&"angler_1_dace"],
		[[COLLECT, &"moon_eel", 2, "Moon eels"]],
		[
			"There's a pool in Whisperwood that keeps the moon. I hooked an eel there, once.",
			"It fought me till dawn and won. They only come up at night.",
			"Pull when it's quiet. When it bolts, let go, or it takes your line. Two of them!"
		],
		["Two moon eels, from the Moonpool, at night. Fishing 4, or they'll laugh at you."],
		["Two. Two! I'll tell everyone I taught you. I did, didn't I?"],
		60,
		100,
		ItemData.Rarity.RARE,
		1,
		{&"garnet": 1}
	],
	&"torvi_3_trout":
	[
		"One for the Netters",
		"Peatwarden Torvi",
		[&"torvi_1_nets"],
		[[COLLECT, &"peat_trout", 4, "Peat trout"]],
		[
			"The netters left their nets and forgot what they were for. Fish, that was it.",
			"Catch me four peat trout from the moor pools. With a rod, like decent people."
		],
		["Four peat trout. Look for rings on the brown pools. Fishing 4."],
		["That's what the moor should smell of. Smoke and trout. Sit down, eat something."],
		45,
		90,
		ItemData.Rarity.UNCOMMON,
		1,
		{&"garnet": 1}
	],
	&"ilse_1_snapper":
	[
		"The Harbor's Supper",
		"Harbormaster Ilse",
		[&"elder_across"],
		[[COLLECT, &"salt_snapper", 5, "Salt snappers"]],
		[
			"The boats stay in while the wreckers are out, and Port Amber eats fish or nothing.",
			"Five salt snappers. The whole coast has them, if your Fishing is 8."
		],
		["Five salt snappers. Cast from the quay, if you like the company."],
		["Supper for the night watch. Take this. The boats won't miss it."],
		160,
		700,
		-1,
		2,
		{&"opal": 1}
	],
	&"ishka_1_carp":
	[
		"What Lives Below",
		"Wellwarden Ishka",
		[],
		[[COLLECT, &"blind_carp", 2, "Blind carp"]],
		[
			"If the carp are well, the water is well. That is the whole of my trade.",
			"Bring me two, alive if you can. They pull like a bucket full of stones."
		],
		["Two blind carp, from any pool down here. Fishing 11."],
		["Fat and rude. The water is good, then. Drink something, you look dreadful."],
		220,
		900,
		ItemData.Rarity.RARE,
		2,
		{}
	],
}

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Adds the fish and the rods to `items` (saved to data/items/).
func build_items(items: Dictionary[StringName, ItemData]) -> void:
	var cell: int = 0
	for def: Array in FISH:
		_build_fish(items, def, cell)
		cell += 1
	for def: Array in RODS:
		var rod: ToolData = _fill(ToolData.new(), def, cell)
		rod.kind = &"rod"
		rod.speed = def[4]
		rod.bonus_yield = def[5]
		rod.luck = def[6]
		rod.heatproof = def[7]
		rod.description = def[8]
		items[rod.id] = _save(rod, "res://data/items/%s.tres" % rod.id)
		cell += 1
	for def: Array in SKERRY_FISH:
		_build_fish(items, def, cell)
		cell += 1


func build_waters(items: Dictionary[StringName, ItemData]) -> void:
	for def: Array in WATERS:
		var water: FishingData = FishingData.new()
		water.id = def[0]
		water.item = items[def[1]]
		water.display_name = water.item.display_name
		water.verb = "Fish"
		water.skill = &"fishing"
		water.tool = &"rod"
		water.skill_level = def[2]
		water.xp = def[3]
		water.max_yield = 1
		water.fight_chance = def[4]
		water.big_yield = 1 if def[4] >= 1.0 else 3
		water.strength = def[5]
		water.gem = items[def[6]]
		water.gold = def[7]
		water.bag = items[def[8]]
		water.night_only = water.id in NIGHT_ONLY
		water.hot = water.id in HOT
		water.glint = GLOW.get(water.id, Color(0, 0, 0, 0))
		_save(water, "res://data/gathering/%s.tres" % water.id)


func _build_fish(items: Dictionary[StringName, ItemData], def: Array, cell: int) -> void:
	var fish: ItemData = _fill(ItemData.new(), def, cell)
	fish.stack_size = 99
	fish.description = def[4]
	items[fish.id] = _save(fish, "res://data/items/%s.tres" % fish.id)


func _fill(item: ItemData, def: Array, cell: int) -> ItemData:
	item.id = def[0]
	item.display_name = def[1]
	item.icon = _builder.call(&"_icon", cell, ROW)
	item.rarity = def[2]
	item.value = def[3]
	return item


func _save(resource: Resource, path: String) -> Resource:
	return _builder.call(&"_save", resource, path)
