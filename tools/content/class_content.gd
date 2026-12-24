extends RefCounted
## Rogue, Summoner and Druid for tools/build_content.gd: their weapons and
## class data; also the bags (build_bags). Calls back into the
## builder for _item/_stats/_pattern/_save/_icon.

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


func build_items(affixes: AffixPool, items: Dictionary) -> void:
	var r: Dictionary = {
		"COMMON": ItemData.Rarity.COMMON,
		"UNCOMMON": ItemData.Rarity.UNCOMMON,
		"RARE": ItemData.Rarity.RARE,
	}
	var weapon: EquipmentData.Slot = EquipmentData.Slot.WEAPON
	var defs: Array[Dictionary] = [
		# Rogue (daggers; the Rusty Dagger is the starter)
		{
			"id": &"twin_fang",
			"name": "Twin Fang",
			"icon": Vector2i(5, 11),
			"rarity": r.UNCOMMON,
			"type": &"dagger",
			"mods": [[&"attack", 2], [&"crit_chance", 0.06]],
			"text": "Two points, one purpose.",
		},
		{
			"id": &"nightglass_kris",
			"name": "Nightglass Kris",
			"icon": Vector2i(6, 11),
			"rarity": r.RARE,
			"type": &"dagger",
			"mods": [[&"attack", 3], [&"crit_chance", 0.08], [&"crit_multiplier", 0.25]],
			"text": "The wavy blade drinks the lamplight.",
		},
		# Summoner (rods)
		{
			"id": &"bone_rod",
			"name": "Bone Rod",
			"icon": Vector2i(5, 10),
			"rarity": r.COMMON,
			"type": &"rod",
			"mods": [[&"magic", 1], [&"max_mp", 4]],
			"text": "Carved from something that used to walk.",
		},
		{
			"id": &"binders_rod",
			"name": "Binder's Rod",
			"icon": Vector2i(6, 10),
			"rarity": r.UNCOMMON,
			"type": &"rod",
			"mods": [[&"magic", 2], [&"max_mp", 6]],
			"text": "Faint voices argue inside the glass.",
		},
		{
			"id": &"rod_of_many",
			"name": "Rod of Many",
			"icon": Vector2i(8, 10),
			"rarity": r.RARE,
			"type": &"rod",
			"mods": [[&"magic", 4], [&"max_mp", 10]],
			"text": "Every spirit it ever held left a little behind.",
		},
		# Druid (totems)
		{
			"id": &"sapling_totem",
			"name": "Sapling Totem",
			"icon": Vector2i(7, 11),
			"rarity": r.COMMON,
			"type": &"totem",
			"mods": [[&"magic", 1], [&"max_hp", 3]],
			"text": "Still growing. Water occasionally.",
		},
		{
			"id": &"mossbound_totem",
			"name": "Mossbound Totem",
			"icon": Vector2i(7, 10),
			"rarity": r.UNCOMMON,
			"type": &"totem",
			"mods": [[&"magic", 2], [&"defense", 1], [&"max_hp", 4]],
			"text": "Damp, green and stubborn.",
		},
		{
			"id": &"heartwood_totem",
			"name": "Heartwood Totem",
			"icon": Vector2i(8, 11),
			"rarity": r.RARE,
			"type": &"totem",
			"mods": [[&"magic", 4], [&"defense", 2], [&"max_hp", 6]],
			"text": "Cut from the core of a tree older than Haven.",
		},
	]
	for def: Dictionary in defs:
		def["slot"] = weapon
		def["affixes"] = affixes
		var item: ItemData = _builder._item(def)
		items[item.id] = _builder._save(item, "res://data/items/%s.tres" % item.id)


## Four bags, one per rarity: Linen Pouch 4, Traveler's Satchel 6,
## Delver's Pack 8, Hollowsilk Bag 10 slots.
func build_bags(items: Dictionary) -> void:
	var defs: Array = [
		[
			&"linen_pouch",
			"Linen Pouch",
			ItemData.Rarity.COMMON,
			4,
			Vector2i(5, 7),
			30,
			"Rough cloth, one good drawstring."
		],
		[
			&"travelers_satchel",
			"Traveler's Satchel",
			ItemData.Rarity.UNCOMMON,
			6,
			Vector2i(6, 7),
			80,
			"Worn smooth where it rode a hip for years."
		],
		[
			&"delvers_pack",
			"Delver's Pack",
			ItemData.Rarity.RARE,
			8,
			Vector2i(7, 7),
			200,
			"Stitched for long nights below ground."
		],
		[
			&"hollowsilk_bag",
			"Hollowsilk Bag",
			ItemData.Rarity.EPIC,
			10,
			Vector2i(10, 11),
			500,
			"Spun from the threads in the Warden's lair. Weighs nothing."
		],
	]
	for def: Array in defs:
		var bag: BagData = BagData.new()
		bag.id = def[0]
		bag.display_name = def[1]
		bag.rarity = def[2]
		bag.slots = def[3]
		bag.icon = _builder._icon(def[4].x, def[4].y)
		bag.value = def[5]
		bag.stack_size = 1
		bag.description = def[6]
		items[bag.id] = _builder._save(bag, "res://data/items/%s.tres" % bag.id)


func build_classes(items: Dictionary) -> void:
	_rogue(items)
	_summoner(items)
	_druid(items)


func _rogue(items: Dictionary) -> void:
	var rogue: ClassData = ClassData.new()
	rogue.id = &"rogue"
	rogue.display_name = "Rogue"
	rogue.description = "Quick stabs, deadly crits. Hold attack to shadowstep; C shoots."
	_builder._hero(rogue, 3)
	rogue.base_stats = (
		_builder
		. _stats(
			{
				&"max_hp": 26,
				&"max_mp": 6,
				&"attack": 3,
				&"defense": 2,
				&"move_speed": 108.0,
				&"crit_chance": 0.2,
				&"crit_multiplier": 2.0,
			}
		)
	)
	rogue.growth = _builder._stats({&"max_hp": 4, &"attack": 1, &"defense": 1})
	rogue.attack_style = ClassData.AttackStyle.MELEE
	rogue.attack_stat = &"attack"
	rogue.main_skill = &"melee"
	rogue.charged_action = &"shadowstep"
	rogue.attack_speed = 1.4
	rogue.allowed_weapon_types = [&"dagger", &"bow", &"crossbow"]
	rogue.shot_time = 0.38
	rogue.basic_pattern = _builder._save(
		_builder._pattern(
			{"speed": 240.0, "damage": 0, "power": 0.9, "lifetime": 0.55, "windup": 0.0}
		),
		"res://data/patterns/rogue_shot.tres"
	)
	(
		rogue
		. starting_items
		. append_array(
			[
				items[&"rusty_dagger"],
				items[&"short_bow"],
				items[&"plain_arrow"],
				items[&"plain_arrow"],
				items[&"health_potion"],
			]
		)
	)
	rogue.skills = _builder._skills.for_class(&"rogue")
	rogue.interrupt = _builder._skills.interrupt_for(&"rogue")
	_builder._save(rogue, "res://data/classes/rogue.tres")


func _summoner(items: Dictionary) -> void:
	var summoner: ClassData = ClassData.new()
	summoner.id = &"summoner"
	summoner.display_name = "Summoner"
	summoner.description = "Weak bolts, loyal spirits. Hold attack to bind a spirit (mana)."
	_builder._hero(summoner, 4)
	summoner.base_stats = (
		_builder
		. _stats(
			{
				&"max_hp": 24,
				&"max_mp": 24,
				&"attack": 1,
				&"defense": 1,
				&"magic": 3,
				&"move_speed": 90.0,
				&"crit_chance": 0.05,
				&"crit_multiplier": 1.75,
			}
		)
	)
	summoner.growth = _builder._stats({&"max_hp": 2, &"max_mp": 2, &"magic": 1})
	summoner.attack_style = ClassData.AttackStyle.RANGED
	summoner.attack_stat = &"magic"
	summoner.main_skill = &"magic"
	summoner.basic_pattern = _builder._save(
		_builder._pattern(
			{"count": 1, "speed": 170.0, "damage": 0, "lifetime": 0.7, "windup": 0.0}
		),
		"res://data/patterns/summoner_bolt.tres"
	)
	summoner.charged_action = &"summon"
	summoner.charged_mana_cost = 8
	var spirit: AtlasTexture = _builder._icon(8, 16)
	spirit.region.size.x = 32  # two frames: minion_0, minion_1
	summoner.minion_texture = spirit
	summoner.minion_pattern = _builder._save(
		_builder._pattern(
			{"count": 1, "speed": 190.0, "damage": 2, "lifetime": 0.7, "windup": 0.0}
		),
		"res://data/patterns/spirit_bolt.tres"
	)
	summoner.max_minions = 2
	summoner.minion_lifetime = 15.0
	summoner.allowed_weapon_types = [&"rod", &"wand"]
	summoner.starting_items.append_array(
		[items[&"bone_rod"], items[&"oak_wand"], items[&"health_potion"]]
	)
	summoner.skills = _builder._skills.for_class(&"summoner")
	summoner.interrupt = _builder._skills.interrupt_for(&"summoner")
	_builder._save(summoner, "res://data/classes/summoner.tres")


func _druid(items: Dictionary) -> void:
	var druid: ClassData = ClassData.new()
	druid.id = &"druid"
	druid.display_name = "Druid"
	druid.description = "Sturdy caster with thorn spreads. Hold attack to bloom: heal + thorns."
	_builder._hero(druid, 5)
	druid.base_stats = (
		_builder
		. _stats(
			{
				&"max_hp": 30,
				&"max_mp": 14,
				&"attack": 1,
				&"defense": 3,
				&"magic": 3,
				&"move_speed": 92.0,
				&"crit_chance": 0.06,
				&"crit_multiplier": 1.75,
			}
		)
	)
	druid.growth = _builder._stats({&"max_hp": 3, &"max_mp": 1, &"magic": 1})
	druid.attack_style = ClassData.AttackStyle.RANGED
	druid.attack_stat = &"magic"
	druid.main_skill = &"magic"
	druid.basic_pattern = (
		_builder
		. _save(
			(
				_builder
				. _pattern(
					{
						"count": 2,
						"spread_degrees": 14.0,
						"speed": 170.0,
						"damage": 0,
						"lifetime": 0.45,
						"windup": 0.0,
					}
				)
			),
			"res://data/patterns/druid_thorns.tres"
		)
	)
	druid.charged_pattern = (
		_builder
		. _save(
			(
				_builder
				. _pattern(
					{
						"count": 10,
						"spread_degrees": 360.0,
						"speed": 120.0,
						"damage": 2,
						"lifetime": 0.5,
						"pierce": 1,
						"windup": 0.0,
					}
				)
			),
			"res://data/patterns/druid_bloom.tres"
		)
	)
	druid.charged_action = &"bloom"
	druid.charged_mana_cost = 6
	druid.bloom_heal = 5
	druid.allowed_weapon_types = [&"totem", &"staff", &"wand"]
	druid.starting_items.append_array(
		[items[&"sapling_totem"], items[&"oak_wand"], items[&"health_potion"]]
	)
	druid.skills = _builder._skills.for_class(&"druid")
	druid.interrupt = _builder._skills.interrupt_for(&"druid")
	_builder._save(druid, "res://data/classes/druid.tres")
