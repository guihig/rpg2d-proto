extends RefCounted
## More weapons and shields for tools/build_content.gd: every weapon kind has
## something to find at each rarity, and every class at least two legendaries.
## Icons: assets/_source/art/weapons.txt (rows ICON_ROW+, in this order).
##
## Balance (main stat before affixes): common 1-2, uncommon 3, rare 4-5, epic
## 6-8, legendary 8-10 plus a power. A lower main stat buys crit, mana, HP or
## defense. Legendaries only drop; they are never sold or forged.

const AmberItems = preload("res://tools/content/amber_items.gd")
const MarchesItems = preload("res://tools/content/marches_items.gd")
const TideItems = preload("res://tools/content/tide_items.gd")
const BrassItems = preload("res://tools/content/brass_items.gd")
const SkyItems = preload("res://tools/content/sky_items.gd")

const ICON_ROW: int = 50
const ICON_COLUMNS: int = 16
## id -> [name, type, rarity, [[stat, flat, percent?], ...], description] and for
## legendaries: class, specials (see TalentData), what they do.
const DEFS: Dictionary[StringName, Array] = {
	&"militia_blade":
	[
		"Militia Blade",
		&"sword",
		"COMMON",
		[[&"attack", 1], [&"defense", 1]],
		"Issued by the dozen."
	],
	&"riverguard_sabre":
	[
		"Riverguard Sabre",
		&"sword",
		"UNCOMMON",
		[[&"attack", 2], [&"crit_chance", 0.04]],
		"Curved like the bend it guarded."
	],
	&"duskforged_blade":
	[
		"Duskforged Blade",
		&"sword",
		"RARE",
		[[&"attack", 5], [&"crit_chance", 0.03]],
		"Quenched at nightfall, never quite cooled."
	],
	&"cinderbrand":
	[
		"Cinderbrand",
		&"sword",
		"EPIC",
		[[&"attack", 7], [&"crit_chance", 0.06]],
		"The edge is a flame that agreed to hold still."
	],
	&"dawnkeeper":
	[
		"Dawnkeeper",
		&"sword",
		"LEGENDARY",
		[[&"attack", 9], [&"crit_chance", 0.06], [&"defense", 3]],
		"No night has outlasted it.",
		&"warrior",
		{&"charged_power": 0.25, &"cut_radius": 0.4},
		"Charged attacks hit 25% harder. Swings cut bullets from afar."
	],
	&"woodcutters_axe":
	[
		"Woodcutter's Axe",
		&"axe",
		"COMMON",
		[[&"attack", 2], [&"move_speed", 0, -0.03]],
		"It has met trees. Now it meets boars."
	],
	&"raiders_axe":
	[
		"Raider's Axe",
		&"axe",
		"UNCOMMON",
		[[&"attack", 4], [&"move_speed", 0, -0.04]],
		"Notched once per bad idea."
	],
	&"ashsplitter":
	[
		"Ashsplitter",
		&"axe",
		"EPIC",
		[[&"attack", 8], [&"crit_multiplier", 0.2], [&"move_speed", 0, -0.05]],
		"Two edges, both hungry."
	],
	&"masons_maul":
	[
		"Mason's Maul",
		&"hammer",
		"COMMON",
		[[&"attack", 2], [&"move_speed", 0, -0.03]],
		"Built half of Haven."
	],
	&"iron_maul":
	[
		"Iron Maul",
		&"hammer",
		"UNCOMMON",
		[[&"attack", 3], [&"crit_multiplier", 0.1]],
		"Subtle as a dropped anvil."
	],
	&"bell_hammer":
	[
		"Bell Hammer",
		&"hammer",
		"RARE",
		[[&"attack", 5], [&"crit_multiplier", 0.2]],
		"Rings once per customer."
	],
	&"mountainfall":
	[
		"Mountainfall",
		&"hammer",
		"LEGENDARY",
		[[&"attack", 10], [&"crit_multiplier", 0.4], [&"move_speed", 0, -0.05]],
		"A piece of the Ridge that wanted to travel.",
		&"warrior",
		{&"spin_double": 1.0},
		"Your charged spin strikes twice."
	],
	&"bone_shiv":
	[
		"Bone Shiv",
		&"dagger",
		"COMMON",
		[[&"attack", 1], [&"crit_multiplier", 0.1]],
		"Someone's rib, someone's plan."
	],
	&"fishers_knife":
	[
		"Fisher's Knife",
		&"dagger",
		"UNCOMMON",
		[[&"attack", 3], [&"crit_chance", 0.03]],
		"Smells like Mirestead."
	],
	&"fenviper":
	[
		"Fenviper",
		&"dagger",
		"RARE",
		[[&"attack", 4], [&"crit_chance", 0.05]],
		"The green comes back however you clean it."
	],
	&"umbral_talon":
	[
		"Umbral Talon",
		&"dagger",
		"EPIC",
		[[&"attack", 5], [&"crit_chance", 0.1], [&"crit_multiplier", 0.3]],
		"Shades leave them where they were afraid."
	],
	&"hushfang":
	[
		"Hushfang",
		&"dagger",
		"LEGENDARY",
		[[&"attack", 6], [&"crit_chance", 0.1], [&"crit_multiplier", 0.2]],
		"The scream arrives a moment later.",
		&"rogue",
		{&"attack_speed": 0.1, &"dash_guard": 0.3},
		"Melee attacks are 10% faster. Shadowstep shields you longer."
	],
	&"thornkiss":
	[
		"Thornkiss",
		&"dagger",
		"LEGENDARY",
		[[&"attack", 7], [&"crit_chance", 0.08], [&"max_hp", 6]],
		"It drinks, and it shares.",
		&"rogue",
		{&"heal_on_kill": 0.04},
		"Kills heal 4% of your health."
	],
	&"boar_spear":
	[
		"Boar Spear",
		&"spear",
		"COMMON",
		[[&"attack", 1], [&"max_hp", 3]],
		"The crossbar is there for a reason."
	],
	&"reedpike":
	["Reedpike", &"spear", "UNCOMMON", [[&"attack", 3]], "Bends in the wind, not in the fight."],
	&"stormpoint":
	[
		"Stormpoint",
		&"spear",
		"RARE",
		[[&"attack", 5], [&"crit_chance", 0.03]],
		"Do not carry it on hilltops."
	],
	&"cinderlance":
	[
		"Cinderlance",
		&"spear",
		"EPIC",
		[[&"attack", 6], [&"crit_chance", 0.08]],
		"Thrown once, it lit the whole Ridge."
	],
	&"skysplinter":
	[
		"Skysplinter",
		&"spear",
		"LEGENDARY",
		[[&"attack", 8], [&"crit_chance", 0.08], [&"move_speed", 0, 0.03]],
		"The sky has a chip missing. This is it.",
		&"ranger",
		{&"extra_shots": 1.0},
		"Basic attacks shoot one more arrow."
	],
	&"copper_wand":
	["Copper Wand", &"wand", "UNCOMMON", [[&"shot", 2], [&"max_mp", 3]], "Tingles before rain."],
	&"moonpetal_wand":
	["Moonpetal Wand", &"wand", "RARE", [[&"shot", 3], [&"max_mp", 6]], "Opens only after dark."],
	&"falling_embers":
	["Wand of Falling Embers", &"wand", "EPIC", [[&"shot", 4], [&"max_mp", 8]], "Wave gently."],
	&"first_light_quill":
	[
		"Quill of First Light",
		&"wand",
		"LEGENDARY",
		[[&"shot", 5], [&"max_mp", 10]],
		"It wrote the word for morning.",
		&"mage",
		{&"extra_shots": 1.0},
		"Basic attacks fire one more bolt."
	],
	&"walking_staff":
	["Walking Staff", &"staff", "COMMON", [[&"magic", 1], [&"max_hp", 4]], "More walk than staff."],
	&"marshlight_staff":
	[
		"Marshlight Staff",
		&"staff",
		"RARE",
		[[&"magic", 4], [&"max_mp", 8], [&"max_hp", 4]],
		"Follow it only if you know the way."
	],
	&"obsidian_spire":
	[
		"Obsidian Spire",
		&"staff",
		"EPIC",
		[[&"magic", 7], [&"max_hp", 8], [&"crit_chance", 0.04]],
		"One ember, held very tightly."
	],
	&"skyglass_staff":
	[
		"Skyglass Staff",
		&"staff",
		"LEGENDARY",
		[[&"magic", 10], [&"max_mp", 8], [&"crit_chance", 0.05]],
		"Look through it and it is always noon.",
		&"mage",
		{&"skill_cooldown": -0.15},
		"Skills are ready 15% sooner."
	],
	&"antler_rod":
	["Antler Rod", &"rod", "UNCOMMON", [[&"magic", 3], [&"max_mp", 3]], "Spirits perch on it."],
	&"hollowsong_rod":
	[
		"Hollowsong Rod",
		&"rod",
		"EPIC",
		[[&"magic", 6], [&"max_mp", 14]],
		"Hums the tune the Hollow forgot."
	],
	&"choirbound_rod":
	[
		"Choirbound Rod",
		&"rod",
		"LEGENDARY",
		[[&"magic", 8], [&"max_mp", 16]],
		"They sing better together.",
		&"summoner",
		{&"extra_minions": 1.0},
		"You can hold one more spirit."
	],
	&"owl_totem":
	[
		"Owl Totem",
		&"totem",
		"UNCOMMON",
		[[&"magic", 3], [&"crit_chance", 0.02]],
		"It blinks when you don't look."
	],
	&"bogstone_totem":
	[
		"Bogstone Totem",
		&"totem",
		"RARE",
		[[&"magic", 3], [&"defense", 4], [&"max_hp", 6]],
		"Sank twice. Came back twice."
	],
	&"cinderheart_totem":
	[
		"Cinderheart Totem",
		&"totem",
		"EPIC",
		[[&"magic", 6], [&"defense", 3], [&"max_hp", 8]],
		"Burnt wood that never finished burning."
	],
	&"eldest_root":
	[
		"Eldest Root",
		&"totem",
		"LEGENDARY",
		[[&"magic", 8], [&"defense", 4], [&"max_hp", 12]],
		"Every tree in the wood is its grandchild.",
		&"druid",
		{&"bloom_heal": 0.5, &"mana_regen": 0.25},
		"Bloom heals 50% more and mana comes back 25% faster."
	],
	&"plank_shield":
	["Plank Shield", &"shield", "COMMON", [[&"defense", 2]], "Was a door. Still opens sometimes."],
	&"tower_shield":
	[
		"Tower Shield",
		&"shield",
		"RARE",
		[[&"defense", 6], [&"max_hp", 4]],
		"A small wall with a handle."
	],
	&"obsidian_aegis":
	[
		"Obsidian Aegis",
		&"shield",
		"EPIC",
		[[&"defense", 8], [&"max_hp", 8]],
		"The ember in it watches back."
	],
}
## Sold by Brannoc.
const SHOP: Array[StringName] = [
	&"plank_shield",
	&"woodcutters_axe",
	&"raiders_axe",
	&"iron_maul",
	&"reedpike",
	&"copper_wand",
	&"antler_rod",
	&"owl_totem",
]
## Tovin's forge: [output, smithing level, gold, xp, {material: count}].
const RECIPES: Array[Array] = [
	[&"plank_shield", 1, 5, 30, {&"iron_bar": 1, &"spider_silk": 1}],
	[&"copper_wand", 1, 10, 40, {&"iron_bar": 2, &"spider_silk": 2}],
	[&"duskforged_blade", 3, 40, 90, {&"steel_bar": 3, &"shade_essence": 3}],
	[&"bell_hammer", 3, 40, 90, {&"steel_bar": 3, &"shade_essence": 2}],
	[&"moonpetal_wand", 3, 40, 90, {&"spider_silk": 4, &"moonpetal": 2, &"shade_essence": 2}],
	[&"tower_shield", 4, 60, 120, {&"steel_bar": 5, &"shade_essence": 3}],
	[&"cinderbrand", 6, 200, 220, {&"obsidian_bar": 4, &"emberroot": 6, &"spirit_shard": 3}],
	[&"umbral_talon", 6, 200, 220, {&"obsidian_bar": 3, &"shade_essence": 10, &"spirit_shard": 3}],
	[&"cinderlance", 6, 200, 220, {&"obsidian_bar": 3, &"emberroot": 6, &"spirit_shard": 3}],
	[&"obsidian_spire", 6, 200, 220, {&"obsidian_bar": 3, &"emberroot": 6, &"spirit_shard": 3}],
	[&"hollowsong_rod", 6, 200, 220, {&"spider_silk": 10, &"shade_essence": 8, &"spirit_shard": 3}],
	[&"cinderheart_totem", 6, 200, 220, {&"spider_silk": 8, &"emberroot": 6, &"spirit_shard": 3}],
]
## Chance of each rarity in a gear drop, per 1000 (common to legendary), by table.
## Epic and legendary together are about 2.5% of gear drops: under 1% a kill, even for
## elites (user, 2026-12-27: "it should be below 1%"). Bosses keep their own lists.
const GEAR_TABLES: Dictionary[String, Array] = {
	# Hearthmeadow, Whisperwood, the caves.
	"gear": [600, 300, 80, 17, 3],
	# Mirefen, Ashen Ridge and the Hollow's shades (level 5 and up).
	"gear_fine": [420, 360, 195, 22, 3],
}
## The same for the tiers after the first: uncommon, rare, epic and (older) legendaries.
const TIER_TABLE: Array[int] = [600, 375, 22, 3]

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


func build_items(affixes: AffixPool, items: Dictionary[StringName, ItemData]) -> void:
	var index: int = 0
	for id: StringName in DEFS:
		var def: Array = DEFS[id]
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
		if def.size() > 5:
			values["power"] = def.slice(5)
		items[id] = _builder.call(
			&"_save", _builder.call(&"_item", values), "res://data/items/%s.tres" % id
		)
		index += 1


## One table per rarity (half weapons, half armor, however many there are of
## each) and the gear tables that pick between them.
func build_gear_tables(items: Dictionary[StringName, ItemData]) -> void:
	var by_rarity: Array[LootTable] = []
	for rarity: int in ItemData.Rarity.values():
		by_rarity.append(_rarity_table(items, rarity))
	for name: String in GEAR_TABLES:
		var table: LootTable = LootTable.new()
		for rarity: int in by_rarity.size():
			table.entries.append(
				_builder.call(&"_sub", by_rarity[rarity], GEAR_TABLES[name][rarity])
			)
		_builder.call(&"_save", table, "res://data/loot_tables/%s.tres" % name)
	var legendary: LootTable = by_rarity[ItemData.Rarity.LEGENDARY]
	_build_tier(items, "gear_amber", AmberItems.TIER, TIER_TABLE, legendary)
	_build_tier(items, "gear_marches", MarchesItems.TIER, TIER_TABLE, legendary)
	_build_tier(items, "gear_tide", TideItems.TIER, TIER_TABLE, legendary)
	_build_tier(items, "gear_brass", BrassItems.TIER, TIER_TABLE, legendary)
	_build_tier(items, "gear_sky", SkyItems.TIER, TIER_TABLE, legendary)


## The drops of a later tier: uncommon to epic of its own, and the first tier's legendaries.
func _build_tier(
	items: Dictionary[StringName, ItemData],
	id: String,
	tier: int,
	weights: Array[int],
	legendary: LootTable
) -> void:
	var table: LootTable = LootTable.new()
	for rarity: int in [ItemData.Rarity.UNCOMMON, ItemData.Rarity.RARE, ItemData.Rarity.EPIC]:
		var part: LootTable = _rarity_table(items, rarity, tier)
		table.entries.append(_builder.call(&"_sub", part, weights[rarity - 1]))
	table.entries.append(_builder.call(&"_sub", legendary, weights[3]))
	_builder.call(&"_save", table, "res://data/loot_tables/%s.tres" % id)


func _rarity_table(
	items: Dictionary[StringName, ItemData], rarity: int, tier: int = 1
) -> LootTable:
	var weapons: Array[StringName] = []
	var armor: Array[StringName] = []
	for id: StringName in items:
		var gear: EquipmentData = items[id] as EquipmentData
		if gear == null or gear is EchoData or gear.is_boss_only():
			continue
		if gear.rarity == rarity and gear.tier == tier:
			(armor if gear.is_armor() else weapons).append(id)
	var table: LootTable = LootTable.new()
	for id: StringName in weapons:
		table.entries.append(_builder.call(&"_entry", id, armor.size()))
	for id: StringName in armor:
		table.entries.append(_builder.call(&"_entry", id, weapons.size()))
	var label: String = String(ItemData.RARITY_NAMES[rarity]).to_lower()
	if tier > 1:
		label += "_%d" % tier
	return _builder.call(&"_save", table, "res://data/loot_tables/gear_%s.tres" % label)
