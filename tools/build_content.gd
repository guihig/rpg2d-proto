extends SceneTree
## Generates the placeholder content in data/: classes, items, equipment, affixes,
## loot tables, bullet patterns and enemies.
##   godot --headless -s tools/build_content.gd
## Run once to bootstrap. After that the .tres files are the source of truth:
## tune them in the Inspector. Re-running OVERWRITES them.

const SHEET: String = "res://assets/tilesets/kenney_tiny_dungeon.png"

var _texture: Texture2D
var _items: Dictionary[StringName, ItemData] = {}


func _init() -> void:
	_texture = load(SHEET)
	var affixes: AffixPool = _build_affixes()
	_build_items(affixes)
	_build_classes()
	_build_loot_tables()
	_build_enemies()
	_build_shops()
	print("Content built.")
	quit(0)


## Saves and returns the resource reloaded from disk, so later resources
## reference it as an external file instead of embedding a copy.
func _save(resource: Resource, path: String) -> Resource:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var err: Error = ResourceSaver.save(resource, path)
	if err != OK:
		push_error("Saving %s failed: %s" % [path, error_string(err)])
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE)


func _icon(x: int, y: int) -> AtlasTexture:
	var icon: AtlasTexture = AtlasTexture.new()
	icon.atlas = _texture
	icon.region = Rect2(x * 16, y * 16, 16, 16)
	return icon


func _stats(values: Dictionary) -> StatBlock:
	var stats: StatBlock = StatBlock.zero()
	for stat: StringName in values:
		stats.set(stat, values[stat])
	return stats


func _pattern(values: Dictionary) -> BulletPattern:
	var pattern: BulletPattern = BulletPattern.new()
	for key: String in values:
		pattern.set(key, values[key])
	return pattern


# --- Affixes --------------------------------------------------------------


func _affix(
	id: StringName,
	label: String,
	prefix: bool,
	stat: StringName,
	range_values: Vector2,
	percent: bool = false,
	weight: int = 10
) -> AffixData:
	var affix: AffixData = AffixData.new()
	affix.id = id
	affix.label = label
	affix.is_prefix = prefix
	affix.stat = stat
	affix.min_value = range_values.x
	affix.max_value = range_values.y
	affix.percent = percent
	affix.weight = weight
	return affix


func _build_affixes() -> AffixPool:
	var pool: AffixPool = AffixPool.new()
	pool.affixes = [
		_affix(&"sharp", "Sharp", true, &"attack", Vector2(1, 3)),
		_affix(&"brutal", "Brutal", true, &"attack", Vector2(0.08, 0.18), true, 5),
		_affix(&"arcane", "Arcane", true, &"magic", Vector2(1, 3)),
		_affix(&"sturdy", "Sturdy", true, &"defense", Vector2(1, 3)),
		_affix(&"keen", "Keen", true, &"crit_chance", Vector2(0.03, 0.08)),
		_affix(&"vigor", "of Vigor", false, &"max_hp", Vector2(3, 8)),
		_affix(&"swiftness", "of Swiftness", false, &"move_speed", Vector2(0.04, 0.08), true),
		_affix(&"ruin", "of Ruin", false, &"crit_multiplier", Vector2(0.15, 0.35), false, 5),
		_affix(&"warding", "of Warding", false, &"defense", Vector2(2, 4)),
	]
	return _save(pool, "res://data/affixes/basic_pool.tres")


# --- Items ----------------------------------------------------------------


func _item(def: Dictionary) -> ItemData:
	var item: ItemData = EquipmentData.new() if def.has("slot") else ItemData.new()
	item.id = def.id
	item.display_name = def.name
	item.icon = _icon(def.icon.x, def.icon.y)
	item.rarity = def.rarity
	item.description = def.get("text", "")
	item.heal_amount = def.get("heal", 0)
	item.stack_size = def.get("stack", 10)
	item.value = def.get("value", 5)
	if item is EquipmentData:
		var gear: EquipmentData = item
		gear.stack_size = 1
		gear.value = [5, 20, 60, 150, 400][gear.rarity]
		gear.slot = def.slot
		gear.weapon_type = def.type
		gear.affix_pool = def.affixes
		var mods: Array[StatModifier] = []
		for m: Array in def.mods:
			mods.append(StatModifier.create(m[0], m[1], m[2] if m.size() > 2 else 0.0))
		gear.modifiers = mods
	return item


func _build_items(affixes: AffixPool) -> void:
	var r: Dictionary = ItemData.Rarity
	var weapon: EquipmentData.Slot = EquipmentData.Slot.WEAPON
	var offhand: EquipmentData.Slot = EquipmentData.Slot.OFFHAND
	var defs: Array[Dictionary] = [
		# Consumables & materials
		{
			"id": &"health_potion",
			"name": "Health Potion",
			"icon": Vector2i(7, 9),
			"rarity": r.COMMON,
			"heal": 15,
			"text": "Restores 15 HP."
		},
		{
			"id": &"greater_potion",
			"name": "Greater Potion",
			"icon": Vector2i(6, 9),
			"rarity": r.UNCOMMON,
			"heal": 35,
			"value": 15,
			"text": "Restores 35 HP."
		},
		{
			"id": &"mana_potion",
			"name": "Mana Potion",
			"icon": Vector2i(8, 9),
			"rarity": r.COMMON,
			"text": "Restores mana (no spell uses it yet)."
		},
		{
			"id": &"spirit_shard",
			"name": "Spirit Shard",
			"icon": Vector2i(5, 8),
			"rarity": r.EPIC,
			"stack": 99,
			"value": 120,
			"text": "Hums with a bound echo."
		},
		# Warrior
		{
			"id": &"training_sword",
			"name": "Training Sword",
			"icon": Vector2i(11, 8),
			"rarity": r.COMMON,
			"slot": weapon,
			"type": &"sword",
			"mods": [[&"attack", 1]],
			"text": "Blunted, but it still hurts."
		},
		{
			"id": &"iron_sword",
			"name": "Iron Sword",
			"icon": Vector2i(8, 8),
			"rarity": r.UNCOMMON,
			"slot": weapon,
			"type": &"sword",
			"mods": [[&"attack", 3]],
			"text": "A soldier's blade."
		},
		{
			"id": &"battle_axe",
			"name": "Battle Axe",
			"icon": Vector2i(10, 9),
			"rarity": r.RARE,
			"slot": weapon,
			"type": &"axe",
			"mods": [[&"attack", 5], [&"move_speed", 0, -0.05]],
			"text": "Heavy and mean."
		},
		{
			"id": &"war_hammer",
			"name": "War Hammer",
			"icon": Vector2i(9, 9),
			"rarity": r.EPIC,
			"slot": weapon,
			"type": &"hammer",
			"mods": [[&"attack", 7], [&"crit_multiplier", 0.25]],
			"text": "Crushes armor and spirits alike."
		},
		{
			"id": &"round_shield",
			"name": "Round Shield",
			"icon": Vector2i(6, 8),
			"rarity": r.UNCOMMON,
			"slot": offhand,
			"type": &"shield",
			"mods": [[&"defense", 4]],
			"text": "Dented but sturdy."
		},
		# Shared light weapon (Warrior + Ranger)
		{
			"id": &"rusty_dagger",
			"name": "Rusty Dagger",
			"icon": Vector2i(7, 8),
			"rarity": r.COMMON,
			"slot": weapon,
			"type": &"dagger",
			"mods": [[&"attack", 1], [&"crit_chance", 0.05]],
			"text": "Better than nothing."
		},
		# Ranger
		{
			"id": &"hunting_spear",
			"name": "Hunting Spear",
			"icon": Vector2i(11, 10),
			"rarity": r.COMMON,
			"slot": weapon,
			"type": &"spear",
			"mods": [[&"attack", 1]],
			"text": "Light enough to throw all day."
		},
		{
			"id": &"war_pike",
			"name": "War Pike",
			"icon": Vector2i(11, 10),
			"rarity": r.RARE,
			"slot": weapon,
			"type": &"spear",
			"mods": [[&"attack", 4], [&"crit_chance", 0.05]],
			"text": "Long reach, longer memory."
		},
		# Mage
		{
			"id": &"oak_wand",
			"name": "Oak Wand",
			"icon": Vector2i(9, 10),
			"rarity": r.COMMON,
			"slot": weapon,
			"type": &"wand",
			"mods": [[&"magic", 2]],
			"text": "Smells faintly of ozone."
		},
		{
			"id": &"crystal_staff",
			"name": "Crystal Staff",
			"icon": Vector2i(10, 10),
			"rarity": r.RARE,
			"slot": weapon,
			"type": &"staff",
			"mods": [[&"magic", 5], [&"max_hp", 5]],
			"text": "The crystal sings when you're hurt."
		},
	]
	for def: Dictionary in defs:
		if def.has("slot"):
			def["affixes"] = affixes
		var item: ItemData = _item(def)
		_items[item.id] = _save(item, "res://data/items/%s.tres" % item.id)


# --- Classes --------------------------------------------------------------


func _build_classes() -> void:
	var warrior: ClassData = ClassData.new()
	warrior.id = &"warrior"
	warrior.display_name = "Warrior"
	warrior.description = "Sturdy melee fighter. Hold attack for a spinning sweep."
	warrior.sprite = _icon(0, 8)
	warrior.base_stats = _stats(
		{
			&"max_hp": 34,
			&"max_mp": 5,
			&"attack": 3,
			&"defense": 4,
			&"move_speed": 92.0,
			&"crit_chance": 0.08,
			&"crit_multiplier": 1.75,
		}
	)
	warrior.growth = _stats({&"max_hp": 4, &"attack": 1, &"defense": 1})
	warrior.attack_style = ClassData.AttackStyle.MELEE
	warrior.attack_stat = &"attack"
	warrior.main_skill = &"melee"
	warrior.allowed_weapon_types = [&"sword", &"axe", &"hammer", &"dagger", &"shield"]
	warrior.starting_items = [_items[&"training_sword"], _items[&"health_potion"]]
	_save(warrior, "res://data/classes/warrior.tres")

	var ranger: ClassData = ClassData.new()
	ranger.id = &"ranger"
	ranger.display_name = "Ranger"
	ranger.description = "Fast and fragile, fights from range. Hold attack for a piercing volley."
	ranger.sprite = _icon(4, 9)
	ranger.base_stats = _stats(
		{
			&"max_hp": 26,
			&"max_mp": 8,
			&"attack": 3,
			&"defense": 2,
			&"move_speed": 104.0,
			&"crit_chance": 0.12,
			&"crit_multiplier": 2.0,
		}
	)
	ranger.growth = _stats({&"max_hp": 3, &"attack": 1})
	ranger.attack_style = ClassData.AttackStyle.RANGED
	ranger.attack_stat = &"attack"
	ranger.main_skill = &"ranged"
	ranger.basic_pattern = _save(
		_pattern({"count": 1, "speed": 230.0, "damage": 1, "lifetime": 0.55, "windup": 0.0}),
		"res://data/patterns/ranger_shot.tres"
	)
	ranger.charged_pattern = _save(
		_pattern(
			{
				"count": 3,
				"spread_degrees": 20.0,
				"speed": 260.0,
				"damage": 2,
				"lifetime": 0.6,
				"pierce": 2,
				"windup": 0.0,
			}
		),
		"res://data/patterns/ranger_volley.tres"
	)
	ranger.allowed_weapon_types = [&"spear", &"dagger"]
	ranger.starting_items = [_items[&"hunting_spear"], _items[&"health_potion"]]
	_save(ranger, "res://data/classes/ranger.tres")

	var mage: ClassData = ClassData.new()
	mage.id = &"mage"
	mage.display_name = "Mage"
	mage.description = "Glass cannon with magic bolts. Hold attack for a close-range nova."
	mage.sprite = _icon(0, 7)
	mage.base_stats = _stats(
		{
			&"max_hp": 22,
			&"max_mp": 20,
			&"attack": 1,
			&"defense": 1,
			&"magic": 4,
			&"move_speed": 88.0,
			&"crit_chance": 0.06,
			&"crit_multiplier": 1.75,
		}
	)
	mage.growth = _stats({&"max_hp": 2, &"max_mp": 2, &"magic": 1})
	mage.attack_style = ClassData.AttackStyle.RANGED
	mage.attack_stat = &"magic"
	mage.main_skill = &"magic"
	mage.basic_pattern = _save(
		_pattern({"count": 1, "speed": 160.0, "damage": 2, "lifetime": 0.8, "windup": 0.0}),
		"res://data/patterns/mage_bolt.tres"
	)
	mage.charged_pattern = _save(
		_pattern(
			{
				"count": 12,
				"spread_degrees": 360.0,
				"speed": 130.0,
				"damage": 3,
				"lifetime": 0.45,
				"waves": 2,
				"wave_delay": 0.12,
				"rotation_per_wave_degrees": 15.0,
				"windup": 0.0,
			}
		),
		"res://data/patterns/mage_nova.tres"
	)
	mage.allowed_weapon_types = [&"wand", &"staff"]
	mage.starting_items = [_items[&"oak_wand"], _items[&"health_potion"]]
	_save(mage, "res://data/classes/mage.tres")


# --- Loot -----------------------------------------------------------------


func _entry(item_id: StringName, weight: int, lo: int = 1, hi: int = 1) -> LootEntry:
	var entry: LootEntry = LootEntry.new()
	entry.item = _items[item_id]
	entry.weight = weight
	entry.min_count = lo
	entry.max_count = hi
	return entry


func _sub(table: LootTable, weight: int) -> LootEntry:
	var entry: LootEntry = LootEntry.new()
	entry.sub_table = table
	entry.weight = weight
	return entry


func _build_loot_tables() -> void:
	var potions: LootTable = LootTable.new()
	potions.entries = [
		_entry(&"health_potion", 7), _entry(&"greater_potion", 2), _entry(&"mana_potion", 2)
	]
	potions = _save(potions, "res://data/loot_tables/potions.tres")

	# Gear weighted by rarity: common 10, uncommon 5, rare 2, epic 1.
	var gear: LootTable = LootTable.new()
	var weights: Array[int] = [10, 5, 2, 1, 1]
	for item: ItemData in _items.values():
		if item is EquipmentData:
			gear.entries.append(_entry(item.id, weights[item.rarity]))
	gear = _save(gear, "res://data/loot_tables/gear.tres")

	var spider: LootTable = LootTable.new()
	spider.nothing_weight = 5
	spider.entries = [_sub(potions, 4), _sub(gear, 2)]
	_save(spider, "res://data/loot_tables/cave_spider.tres")

	var wisp: LootTable = LootTable.new()
	wisp.rolls = 2
	wisp.nothing_weight = 4
	wisp.entries = [_sub(potions, 3), _sub(gear, 3), _entry(&"spirit_shard", 1)]
	_save(wisp, "res://data/loot_tables/wisp.tres")


# --- Enemies --------------------------------------------------------------


func _build_enemies() -> void:
	var spread: BulletPattern = _save(
		_pattern(
			{
				"count": 3,
				"spread_degrees": 36.0,
				"speed": 85.0,
				"damage": 3,
				"waves": 3,
				"wave_delay": 0.18,
				"windup": 0.4,
			}
		),
		"res://data/patterns/wisp_spread.tres"
	)
	var ring: BulletPattern = _save(
		_pattern(
			{
				"count": 10,
				"spread_degrees": 360.0,
				"speed": 55.0,
				"damage": 3,
				"waves": 2,
				"wave_delay": 0.35,
				"rotation_per_wave_degrees": 18.0,
				"windup": 0.55,
			}
		),
		"res://data/patterns/wisp_ring.tres"
	)

	var spider: EnemyData = EnemyData.new()
	spider.id = &"cave_spider"
	spider.display_name = "Cave Spider"
	spider.stats = _stats(
		{&"max_hp": 8, &"attack": 1, &"move_speed": 65.0, &"crit_multiplier": 1.5}
	)
	spider.xp = 3
	spider.gold_min = 1
	spider.gold_max = 3
	spider.loot_table = load("res://data/loot_tables/cave_spider.tres")
	spider.aggro_range = 110.0
	spider.leash_range = 200.0
	spider.attack_range = 34.0
	spider.attack_cooldown = 1.0
	_save(spider, "res://data/enemies/cave_spider.tres")

	var wisp: EnemyData = EnemyData.new()
	wisp.id = &"wisp"
	wisp.display_name = "Wisp"
	wisp.stats = _stats(
		{&"max_hp": 14, &"defense": 2, &"move_speed": 40.0, &"crit_multiplier": 1.5}
	)
	wisp.xp = 6
	wisp.gold_min = 2
	wisp.gold_max = 5
	wisp.loot_table = load("res://data/loot_tables/wisp.tres")
	wisp.aggro_range = 140.0
	wisp.leash_range = 230.0
	wisp.attack_range = 130.0
	wisp.attack_cooldown = 1.4
	wisp.preferred_distance = 80.0
	wisp.patterns = [spread, ring]
	_save(wisp, "res://data/enemies/wisp.tres")


# --- Shops ----------------------------------------------------------------


func _build_shops() -> void:
	var merchant: ShopData = ShopData.new()
	merchant.id = &"haven_merchant"
	merchant.display_name = "Brannoc's Supplies"
	merchant.greeting = "Coin for steel, steel for coin. Bring me what the caves spit out."
	for item_id: StringName in [
		&"health_potion",
		&"greater_potion",
		&"rusty_dagger",
		&"iron_sword",
		&"round_shield",
		&"war_pike",
		&"crystal_staff",
	]:
		merchant.stock.append(_items[item_id])
	_save(merchant, "res://data/shops/haven_merchant.tres")
