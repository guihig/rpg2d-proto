extends RefCounted
## Camping for tools/build_content.gd: firewood, the tent kit and the camp kit, the
## branches that lie by stumps and dead trees (data/gathering/deadwood.tres, placed at
## runtime by Deadwood) and the quests. The kits' recipes stand with the other needlework:
## leather_content.gd and skerry_content.gd.
##
## Balance: a pile gives 1-2 firewood and grows back after two minutes, so a walk through
## any wood pays for several nights. A rest is only possible after six in-game hours awake
## (WorldClock), which is what limits regrown veins and raid days, not the wood.

const ROW: int = 172
## [id, name, rarity, value, size, picture on the sheet, feet of the picture, ground around
## the fire, text], in the order of the icons.
const KITS: Array[Array] = [
	[
		&"firewood",
		"Firewood",
		0,
		3,
		CampKitData.Size.FIRE,
		Rect2(112, 464, 16, 16),
		Vector2(0, 2),
		Rect2(-18, -10, 44, 24),
		"Dry on the inside. Mostly."
	],
	[
		&"tent_kit",
		"Tent Kit",
		1,
		40,
		CampKitData.Size.TENT,
		Rect2(0, 2784, 48, 48),
		Vector2(0, -14),
		Rect2(-26, -28, 52, 44),
		"Home, folded eleven times."
	],
	[
		&"camp_kit",
		"Camp Kit",
		2,
		190,
		CampKitData.Size.FULL,
		Rect2(48, 2784, 64, 48),
		Vector2(0, -14),
		Rect2(-44, -30, 88, 46),
		"There is a chest in here somewhere. And a rack. And possibly a cousin."
	],
]
const SHOPS: Array[StringName] = [
	&"haven_merchant",
	&"skerry_merchant",
	&"midwater_chandlery",
	&"amber_merchant",
	&"maw_merchant",
	&"marches_merchant",
	&"rime_merchant",
	&"tide_merchant",
	&"dusk_merchant",
	&"brass_merchant",
	&"giant_merchant",
	&"sky_merchant",
]
const BRANCHES: Vector2i = Vector2i(7, ROW)
const TWIGS: Vector2i = Vector2i(8, ROW)
const REGROW: float = 120.0
const CRAFT: int = QuestObjective.Kind.CRAFT
const EXPLORE: int = QuestObjective.Kind.EXPLORE
const COLLECT: int = QuestObjective.Kind.COLLECT
## Same form as MiningContent.QUESTS. Putting up a kit "reaches" the place own_<kit>.
const QUESTS: Dictionary[StringName, Array] = {
	&"camp_1_tent":
	[
		"A Roof of Hides",
		"Ansel the Tanner",
		[&"tanner_1_hides"],
		[
			[CRAFT, &"tent_kit", 1, "Tent kit made"],
			[EXPLORE, &"own_tent_kit", 1, "Tent put up outdoors"]
		],
		[
			"You sleep at other people's fires. That's no way to live.",
			"Three hides, some silk, some wood: that's a tent. Leatherworking 2, at my bench.",
			"Then find flat ground, away from the road and from anything with teeth."
		],
		["Sew the tent, then use it outdoors. The outline turns green where it fits."],
		["You slept in it? And it stood till morning? Then it's a tent. Take some wood."],
		30,
		70,
		-1,
		1,
		{&"firewood": 6}
	],
	&"camp_2_full":
	[
		"Dry Feet",
		"Bogwarden Hale",
		[&"mire_1_lurkers"],
		[[COLLECT, &"firewood", 8, "Firewood"], [EXPLORE, &"own_camp_kit", 1, "Full camp put up"]],
		[
			"Nobody sleeps well out here. Everything you own gets wet, and then it gets eaten.",
			"Lurker skin keeps the marsh out. Ansel can show you: a chest, a rack, a proper camp.",
			"Put one up, anywhere. And bring me eight logs. Mine are swimming."
		],
		["A full camp, and eight firewood. The camp kit takes Leatherworking 5."],
		["Dry wood. Do you know how long it's been? Here. You'll cook better than I do."],
		90,
		260,
		ItemData.Rarity.RARE,
		1,
		{&"spices": 4, &"salt": 4}
	],
	&"ylva_camp":
	[
		"Out With the Flock",
		"Shepherd Ylva",
		[&"ylva_cook_hotpot"],
		[[EXPLORE, &"own_tent_kit", 1, "Tent put up outdoors"]],
		[
			"The sheep sleep outside. The shepherd sleeps outside. And you? In a bed?",
			"Inga sews tents. Fleece, moor cotton, a bit of wood. Put one up under the sky."
		],
		["A tent, out on open ground. Inga's bench, Leatherworking 2."],
		["And? Did you hear them breathing? No? You will."],
		45,
		90,
		-1,
		1,
		{&"firewood": 4, &"egg": 3}
	],
}

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Adds firewood and the kits to `items`, and the branches. Runs before the recipes.
func build_items(items: Dictionary[StringName, ItemData]) -> void:
	for i: int in KITS.size():
		var def: Array = KITS[i]
		var kit: CampKitData = CampKitData.new()
		kit.id = def[0]
		kit.display_name = def[1]
		kit.icon = _builder.call(&"_icon", i, ROW)
		kit.rarity = def[2]
		kit.value = def[3]
		kit.size = def[4]
		kit.stack_size = 99 if kit.size == CampKitData.Size.FIRE else 1
		var picture: AtlasTexture = AtlasTexture.new()
		picture.atlas = kit.icon.get(&"atlas")
		picture.region = def[5]
		kit.picture = picture
		kit.picture_at = def[6]
		kit.ground = def[7]
		kit.description = def[8]
		items[kit.id] = _save(kit, "res://data/items/%s.tres" % kit.id)
	var wood: GatherData = GatherData.new()
	wood.id = &"deadwood"
	wood.display_name = "Fallen Branches"
	wood.verb = "Gather"
	wood.item = items[&"firewood"]
	wood.skill = &""
	wood.xp = 0
	wood.respawn_time = REGROW
	wood.region = Rect2(BRANCHES * 16, Vector2(16, 16))
	wood.spent_region = Rect2(TWIGS * 16, Vector2(16, 16))
	_save(wood, "res://data/gathering/deadwood.tres")


## A few logs on the shelf in every town, after the shops are built.
func build_shops(items: Dictionary[StringName, ItemData]) -> void:
	for id: StringName in SHOPS:
		var path: String = "res://data/shops/%s.tres" % id
		var shop: ShopData = load(path)
		shop.stock.append(items[&"firewood"])
		_save(shop, path)


func _save(resource: Resource, path: String) -> Resource:
	return _builder.call(&"_save", resource, path)
