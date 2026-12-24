extends SceneTree
## Generates the placeholder content in data/: classes, items, equipment, affixes,
## loot tables, bullet patterns, enemies, shops, quests and crafting recipes.
##   godot --headless -s tools/build_content.gd
## Run once to bootstrap. After that the .tres files are the source of truth:
## tune them in the Inspector. Re-running OVERWRITES them.

const TalentContent = preload("res://tools/content/talent_content.gd")
const WheelLayout = preload("res://tools/content/talent_wheel_layout.gd")
const ClassContent = preload("res://tools/content/class_content.gd")
const SkillContent = preload("res://tools/content/skill_content.gd")
const CraftContent = preload("res://tools/content/craft_content.gd")
const AlchemyContent = preload("res://tools/content/alchemy_content.gd")
const WeaponContent = preload("res://tools/content/weapon_content.gd")
const ArmorContent = preload("res://tools/content/armor_content.gd")
const SetContent = preload("res://tools/content/set_content.gd")
const HollowItems = preload("res://tools/content/hollow_items.gd")
const HollowContent = preload("res://tools/content/hollow_content.gd")
const WorldContent = preload("res://tools/content/world_content.gd")
const SHEET: String = "res://assets/tilesets/world_atlas.png"

var _texture: Texture2D
var _items: Dictionary[StringName, ItemData] = {}
var _extra: TalentContent
var _more_classes: ClassContent
var _skills: SkillContent
var _crafting: CraftContent
var _weapons: WeaponContent
var _armor: ArmorContent


func _init() -> void:
	_texture = load(SHEET)
	_extra = TalentContent.new(self)
	_skills = SkillContent.new(self)
	_more_classes = ClassContent.new(self)
	_crafting = CraftContent.new(self)
	_weapons = WeaponContent.new(self)
	_armor = ArmorContent.new(self)
	var affixes: AffixPool = _build_affixes()
	_build_items(affixes)
	_more_classes.build_items(affixes, _items)
	_weapons.build_items(affixes, _items)
	HollowItems.build_weapons(self, affixes, _items)
	_more_classes.build_bags(_items)
	_items[&"wisp_echo"] = _extra.build_echoes()
	_crafting.build_materials(_items)
	var alchemy: AlchemyContent = AlchemyContent.new(self)
	alchemy.build_items(_items)
	_armor.build_items(_build_armor_affixes(), _items)
	SetContent.new(self).build_sets(_items)
	_build_classes()
	_save(WheelLayout.new().build(_extra), TalentWheel.PATH)
	_build_loot_tables()
	_build_enemies()
	var world: WorldContent = WorldContent.new(self)
	world.build_enemies()
	world.apply_levels()
	var hollow: HollowContent = HollowContent.new(self)
	hollow.build_enemies()
	hollow.build_bosses()
	_build_shops()
	hollow.build_shop(_items)
	_crafting.build_recipes(_items)
	alchemy.build_rest(_items)
	_build_quests()
	world.build_quests(_items)
	hollow.build_quests()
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


## Portrait (first frame) of hero sheet row `row` (FrameAnimator.HERO_SIZE), the
## class's default body, and its starter outfit added to `starting_items`
## (the class's own items are appended after).
func _hero(data: ClassData, row: int) -> void:
	var portrait: AtlasTexture = AtlasTexture.new()
	portrait.atlas = load("res://assets/sprites/characters.png")
	var size: Vector2i = FrameAnimator.HERO_SIZE
	portrait.region = Rect2(0, row * size.y, size.x, size.y)
	data.sprite = portrait
	data.sheet_row = row
	data.default_appearance = _armor.default_appearance(String(data.id))
	var items: Array[ItemData] = data.starting_items.duplicate()
	items.append_array(_armor.outfit(String(data.id), _items))
	data.starting_items = items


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


## Six pieces of armor add up, so these are smaller, and mostly about lasting.
func _build_armor_affixes() -> AffixPool:
	var pool: AffixPool = AffixPool.new()
	pool.affixes = [
		_affix(&"sturdy", "Sturdy", true, &"defense", Vector2(1, 2)),
		_affix(&"flowing", "Flowing", true, &"max_mp", Vector2(2, 5)),
		_affix(&"keen", "Keen", true, &"crit_chance", Vector2(0.01, 0.03), false, 6),
		_affix(&"vigor", "of Vigor", false, &"max_hp", Vector2(2, 5)),
		_affix(&"swiftness", "of Swiftness", false, &"move_speed", Vector2(0.01, 0.03), true, 6),
		_affix(&"ruin", "of Ruin", false, &"crit_multiplier", Vector2(0.04, 0.1), false, 4),
	]
	return _save(pool, "res://data/affixes/armor_pool.tres")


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
		gear.dropped_by = def.get("dropped_by", "")
		var mods: Array[StatModifier] = []
		for m: Array in def.mods:
			mods.append(StatModifier.create(m[0], m[1], m[2] if m.size() > 2 else 0.0))
		gear.modifiers = mods
		if def.has("power"):
			gear.made_for = def.power[0]
			gear.specials.assign(def.power[1])
			gear.power_text = def.power[2]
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
		{
			"id": &"iron_ore",
			"name": "Iron Ore",
			"icon": Vector2i(0, 11),
			"rarity": r.COMMON,
			"stack": 99,
			"value": 3,
			"text": "Raw ore. Tovin smelts it at his forge."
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
			"icon": Vector2i(3, 11),
			"rarity": r.COMMON,
			"slot": weapon,
			"type": &"spear",
			"mods": [[&"attack", 1]],
			"text": "Light enough to throw all day."
		},
		{
			"id": &"war_pike",
			"name": "War Pike",
			"icon": Vector2i(4, 11),
			"rarity": r.RARE,
			"slot": weapon,
			"type": &"spear",
			"mods": [[&"attack", 4], [&"crit_chance", 0.05]],
			"text": "Long reach, longer memory."
		},
		{
			"id": &"ash_spear",
			"name": "Ash Spear",
			"icon": Vector2i(11, 10),
			"rarity": r.UNCOMMON,
			"slot": weapon,
			"type": &"spear",
			"mods": [[&"attack", 2], [&"crit_chance", 0.03]],
			"text": "Springy wood, iron tip."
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
			"id": &"apprentice_staff",
			"name": "Apprentice Staff",
			"icon": Vector2i(10, 10),
			"rarity": r.UNCOMMON,
			"slot": weapon,
			"type": &"staff",
			"mods": [[&"magic", 3]],
			"text": "Notches mark every spell its owner failed."
		},
		{
			"id": &"crystal_staff",
			"name": "Crystal Staff",
			"icon": Vector2i(9, 11),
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
	_hero(warrior, 0)
	warrior.base_stats = _stats(
		{
			&"max_hp": 34,
			&"max_mp": 5,
			&"attack": 3,
			&"defense": 4,
			&"move_speed": 96.0,
			&"crit_chance": 0.08,
			&"crit_multiplier": 1.75,
		}
	)
	warrior.growth = _stats({&"max_hp": 5, &"attack": 1, &"defense": 2})
	warrior.attack_speed = 1.15
	warrior.attack_style = ClassData.AttackStyle.MELEE
	warrior.attack_stat = &"attack"
	warrior.main_skill = &"melee"
	warrior.allowed_weapon_types = [&"sword", &"axe", &"hammer", &"dagger", &"shield"]
	warrior.starting_items.append_array([_items[&"training_sword"], _items[&"health_potion"]])
	warrior.skills = _skills.for_class(&"warrior")
	_save(warrior, "res://data/classes/warrior.tres")

	var ranger: ClassData = ClassData.new()
	ranger.id = &"ranger"
	ranger.display_name = "Ranger"
	ranger.description = "Fast and fragile, fights from range. Hold attack for a piercing volley."
	_hero(ranger, 1)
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
	ranger.starting_items.append_array([_items[&"hunting_spear"], _items[&"health_potion"]])
	ranger.skills = _skills.for_class(&"ranger")
	_save(ranger, "res://data/classes/ranger.tres")

	var mage: ClassData = ClassData.new()
	mage.id = &"mage"
	mage.display_name = "Mage"
	mage.description = "Glass cannon with magic bolts. Hold attack for a close-range nova."
	_hero(mage, 2)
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
	mage.starting_items.append_array([_items[&"oak_wand"], _items[&"health_potion"]])
	mage.skills = _skills.for_class(&"mage")
	_save(mage, "res://data/classes/mage.tres")
	_more_classes.build_classes(_items)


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

	_weapons.build_gear_tables(_items)
	var gear: LootTable = load("res://data/loot_tables/gear.tres")
	var gear_fine: LootTable = load("res://data/loot_tables/gear_fine.tres")

	# Bags: rare finds, mostly small ones.
	var bags: LootTable = LootTable.new()
	bags.entries = [
		_entry(&"linen_pouch", 6), _entry(&"travelers_satchel", 3), _entry(&"delvers_pack", 1)
	]
	bags = _save(bags, "res://data/loot_tables/bags.tres")

	# Drops are rare on purpose (~1 in 4 kills for small fry, gear ~1 in 25):
	# loot should feel like an event, not litter.
	var spider: LootTable = LootTable.new()
	spider.nothing_weight = 21
	spider.entries = [
		_sub(potions, 3),
		_sub(gear, 1),
		_entry(&"iron_ore", 3, 1, 2),
		_entry(&"spider_silk", 4, 1, 2),
		_sub(bags, 1),
	]
	_save(spider, "res://data/loot_tables/cave_spider.tres")

	var bat: LootTable = LootTable.new()
	bat.nothing_weight = 28
	bat.entries = [_sub(potions, 2), _sub(gear, 1), _entry(&"iron_ore", 3)]
	_save(bat, "res://data/loot_tables/cave_bat.tres")

	var shade: LootTable = LootTable.new()
	shade.nothing_weight = 12
	shade.entries = [
		_sub(potions, 2),
		_sub(gear_fine, 2),
		_entry(&"spirit_shard", 2),
		_entry(&"shade_essence", 3, 1, 2),
		_sub(bags, 1),
	]
	_save(shade, "res://data/loot_tables/hollow_shade.tres")

	var wisp: LootTable = LootTable.new()
	wisp.nothing_weight = 10
	wisp.entries = [
		_sub(potions, 2),
		_sub(gear, 1),
		_entry(&"spirit_shard", 2),
		_entry(&"shade_essence", 2),
		_sub(bags, 1),
	]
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
	spider.gold_min = 2
	spider.gold_max = 4
	spider.gold_chance = 0.35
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
	wisp.gold_min = 3
	wisp.gold_max = 6
	wisp.gold_chance = 0.45
	wisp.loot_table = load("res://data/loot_tables/wisp.tres")
	wisp.aggro_range = 140.0
	wisp.leash_range = 230.0
	wisp.attack_range = 130.0
	wisp.attack_cooldown = 1.4
	wisp.preferred_distance = 80.0
	wisp.patterns = [spread, ring]
	_save(wisp, "res://data/enemies/wisp.tres")

	var bat: EnemyData = EnemyData.new()
	bat.id = &"cave_bat"
	bat.display_name = "Cave Bat"
	bat.stats = _stats({&"max_hp": 5, &"attack": 1, &"move_speed": 90.0, &"crit_multiplier": 1.5})
	bat.xp = 2
	bat.gold_min = 1
	bat.gold_max = 3
	bat.gold_chance = 0.25
	bat.loot_table = load("res://data/loot_tables/cave_bat.tres")
	bat.aggro_range = 120.0
	bat.leash_range = 220.0
	bat.attack_range = 30.0
	bat.attack_cooldown = 0.7
	_save(bat, "res://data/enemies/cave_bat.tres")

	var spiral: BulletPattern = _save(
		_pattern(
			{
				"count": 3,
				"spread_degrees": 360.0,
				"speed": 60.0,
				"damage": 4,
				"waves": 8,
				"wave_delay": 0.12,
				"rotation_per_wave_degrees": 20.0,
				"windup": 0.5,
			}
		),
		"res://data/patterns/shade_spiral.tres"
	)
	var burst: BulletPattern = _save(
		_pattern(
			{
				"count": 5,
				"spread_degrees": 50.0,
				"speed": 100.0,
				"damage": 3,
				"windup": 0.45,
			}
		),
		"res://data/patterns/shade_burst.tres"
	)
	var shade: EnemyData = EnemyData.new()
	shade.id = &"hollow_shade"
	shade.display_name = "Hollow Shade"
	shade.stats = _stats(
		{&"max_hp": 22, &"attack": 1, &"defense": 3, &"move_speed": 35.0, &"crit_multiplier": 1.5}
	)
	shade.xp = 10
	shade.gold_min = 4
	shade.gold_max = 8
	shade.gold_chance = 0.5
	shade.loot_table = load("res://data/loot_tables/hollow_shade.tres")
	shade.aggro_range = 150.0
	shade.leash_range = 240.0
	shade.attack_range = 140.0
	shade.attack_cooldown = 1.6
	shade.preferred_distance = 90.0
	shade.patterns = [spiral, burst]
	_save(shade, "res://data/enemies/hollow_shade.tres")
	_build_boss()


# --- Boss -----------------------------------------------------------------


func _build_boss() -> void:
	var gear: LootTable = LootTable.new()
	gear.entries = [
		_sub(load("res://data/loot_tables/gear_uncommon.tres"), 20),
		_sub(load("res://data/loot_tables/gear_rare.tres"), 40),
		_sub(load("res://data/loot_tables/gear_epic.tres"), 23),
		_sub(load("res://data/loot_tables/gear_legendary.tres"), 8),
		# The Warden is the one random source of Echoes.
		_entry(&"wisp_echo", 2),
		_entry(&"delvers_pack", 4),
		_entry(&"hollowsilk_bag", 3),
	]
	var loot: LootTable = LootTable.new()
	loot.rolls = 2
	loot.entries = [_sub(gear, 1)]
	loot.guaranteed = [_entry(&"spirit_shard", 1), _entry(&"greater_potion", 1, 2, 2)]
	loot = _save(loot, "res://data/loot_tables/hollow_warden.tres")

	var boss: BossData = BossData.new()
	boss.id = &"hollow_warden"
	boss.display_name = "The Hollow Warden"
	boss.title = "The Hollow Warden"
	boss.lockout_id = &"warden_heart"
	boss.stats = _stats(
		{
			&"max_hp": 450,
			&"attack": 2,
			&"defense": 5,
			&"move_speed": 34.0,
			&"crit_multiplier": 1.5,
		}
	)
	boss.xp = 150
	boss.gold_min = 40
	boss.gold_max = 80
	boss.loot_table = loot
	boss.aggro_range = 120.0
	boss.leash_range = 9999.0
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "ring", "fan"]),
		PackedStringArray(["summon", "spiral", "slam", "fan", "ring"]),
		PackedStringArray(["charge", "spiral", "charge", "ring", "slam", "fan"]),
	]
	boss.phase_cooldowns = [1.4, 1.1, 0.8]
	boss.phase_speed_bonus = [0.0, 0.0, 0.6]
	boss.fan_pattern = _save(
		_pattern(
			{
				"count": 7,
				"spread_degrees": 70.0,
				"speed": 95.0,
				"damage": 4,
				"waves": 2,
				"wave_delay": 0.3,
				"windup": 0.0,
			}
		),
		"res://data/patterns/warden_fan.tres"
	)
	boss.ring_pattern = _save(
		_pattern(
			{
				"count": 16,
				"spread_degrees": 360.0,
				"speed": 60.0,
				"damage": 4,
				"waves": 3,
				"wave_delay": 0.4,
				"rotation_per_wave_degrees": 11.25,
				"windup": 0.0,
			}
		),
		"res://data/patterns/warden_ring.tres"
	)
	boss.spiral_pattern = _save(
		_pattern(
			{
				"count": 4,
				"spread_degrees": 360.0,
				"speed": 70.0,
				"damage": 4,
				"waves": 14,
				"wave_delay": 0.1,
				"rotation_per_wave_degrees": 14.0,
				"windup": 0.0,
			}
		),
		"res://data/patterns/warden_spiral.tres"
	)
	boss.slam_radius = 42.0
	boss.slam_damage = 6
	boss.slam_windup = 0.8
	boss.charge_speed = 230.0
	boss.charge_windup = 0.6
	boss.charge_time = 0.45
	boss.charge_damage = 5
	boss.summon_scene = "res://src/entities/enemies/cave_bat.tscn"
	boss.summon_count = 2
	boss.max_adds = 3
	_save(boss, "res://data/enemies/hollow_warden.tres")


# --- Shops ----------------------------------------------------------------


func _build_shops() -> void:
	var merchant: ShopData = ShopData.new()
	merchant.id = &"haven_merchant"
	merchant.display_name = "Brannoc's Supplies"
	merchant.greeting = "Coin for steel, steel for coin. Bring me what the caves spit out."
	for item_id: StringName in (
		[
			&"health_potion",
			&"greater_potion",
			&"iron_ore",
			&"linen_pouch",
			&"rusty_dagger",
			&"iron_sword",
			&"round_shield",
			&"war_pike",
			&"crystal_staff",
		]
		+ WeaponContent.SHOP
		+ ArmorContent.SHOP
		+ ArmorContent.ArmorLoot.SHOP
	):
		merchant.stock.append(_items[item_id])
	_save(merchant, "res://data/shops/haven_merchant.tres")


# --- Quests ---------------------------------------------------------------


func _objective(
	kind: QuestObjective.Kind, target: StringName, count: int, label: String
) -> QuestObjective:
	var objective: QuestObjective = QuestObjective.new()
	objective.kind = kind
	objective.target = target
	objective.count = count
	objective.label = label
	return objective


func _build_quests() -> void:
	var kill: QuestObjective.Kind = QuestObjective.Kind.KILL
	var collect: QuestObjective.Kind = QuestObjective.Kind.COLLECT

	var brood: QuestData = QuestData.new()
	brood.id = &"elder_1_brood"
	brood.title = "Thin the Brood"
	brood.giver = "Elder Maribel"
	brood.objectives = [_objective(kill, &"cave_spider", 6, "Cave spiders slain")]
	brood.offer_lines = [
		"Ah, another one the caves called to.\nYou'll find Haven safe, at least.",
		(
			"The spiders in the Burrows breed faster than we can burn them.\n"
			+ "Kill six of them, and the miners might go back to work."
		),
	]
	brood.reminder_lines = ["Six spiders. The Burrows are out the south gate, to the east."]
	brood.complete_lines = [
		"You smell like web and victory.\nHere, you've earned this.",
		"If you fall down there, you'll wake up here.\nThe caves always give us back... so far.",
	]
	brood.reward_gold = 25
	brood.reward_xp = 30
	brood.reward_items = [_items[&"greater_potion"], _items[&"travelers_satchel"]]
	_save(brood, "res://data/quests/elder_1_brood.tres")

	var lights: QuestData = QuestData.new()
	lights.id = &"elder_2_lights"
	lights.title = "Lights in the Hollow"
	lights.giver = "Elder Maribel"
	lights.requires = [&"elder_1_brood"]
	lights.objectives = [
		_objective(kill, &"wisp", 4, "Wisps dispersed"),
		_objective(kill, &"hollow_shade", 2, "Shades put to rest"),
	]
	lights.offer_lines = [
		"Below the Burrows lies the Hollow, where the lights drift.",
		"Wisps, and shades: echoes of those the caves kept.\nPut four wisps and two shades to rest.",
	]
	lights.reminder_lines = [
		"Go deeper than the Burrows, or find the Hollow's mouth in Whisperwood."
	]
	lights.complete_lines = [
		"So they can be put down after all.\nTake this. It served someone well, once.",
	]
	lights.reward_gold = 60
	lights.reward_xp = 80
	lights.reward_gear_rarity = ItemData.Rarity.RARE
	_save(lights, "res://data/quests/elder_2_lights.tres")

	var heart: QuestData = QuestData.new()
	heart.id = &"elder_3_heart"
	heart.title = "The Warden's Heart"
	heart.giver = "Elder Maribel"
	heart.requires = [&"elder_2_lights"]
	heart.objectives = [_objective(kill, &"hollow_warden", 1, "The Hollow Warden")]
	heart.offer_lines = [
		"The lights you scattered were drawn to something. A warden, the old songs say.",
		(
			"It sleeps in the Heart, far beneath Ashen Ridge, past the marsh.\n"
			+ "Go through the Obsidian Gate, and end it."
		),
		"Don't go before you're seasoned: level eight, at least. It roars when it's hurt.",
	]
	heart.reminder_lines = [
		"The Warden still breathes. The Obsidian Gate is on Ashen Ridge, north of Mirefen."
	]
	heart.complete_lines = [
		"It's quiet. For the first time in years, the Hollow is quiet.",
		"Haven owes you more than this, but take it anyway.",
	]
	heart.reward_gold = 150
	heart.reward_xp = 200
	heart.reward_gear_rarity = ItemData.Rarity.EPIC
	heart.reward_items = [_items[&"hollowsilk_bag"]]
	_save(heart, "res://data/quests/elder_3_heart.tres")

	var ore: QuestData = QuestData.new()
	ore.id = &"smith_1_ore"
	ore.title = "Ore for the Forge"
	ore.giver = "Tovin the Smith"
	ore.objectives = [_objective(collect, &"iron_ore", 5, "Iron ore")]
	ore.offer_lines = [
		"Forge is cold. Ore's stuck behind those cave spiders.",
		"Bring me five chunks of iron ore and I'll make it worth your while.",
	]
	ore.reminder_lines = ["Five iron ore. The spiders and bats drag it into their nests."]
	ore.complete_lines = ["Good, heavy ore. Here, take this. Fresh off the anvil."]
	ore.reward_gold = 40
	ore.reward_xp = 30
	ore.reward_gear_rarity = ItemData.Rarity.UNCOMMON
	ore.reward_items = [_items[&"linen_pouch"]]
	_save(ore, "res://data/quests/smith_1_ore.tres")

	var shards: QuestData = QuestData.new()
	shards.id = &"smith_2_shards"
	shards.title = "Bound in Shards"
	shards.giver = "Tovin the Smith"
	shards.requires = [&"smith_1_ore"]
	shards.objectives = [_objective(collect, &"spirit_shard", 3, "Spirit shards")]
	shards.offer_lines = [
		"Those shards the wisps drop... they hum when I set them on the anvil.",
		"Bring me three. I think I can bind what's inside them to you.",
	]
	shards.reminder_lines = ["Three spirit shards. Wisps and shades carry them."]
	shards.complete_lines = [
		"Hold still. There. Feel that? It's yours now.",
		"Equip it in your Echo slot and press R (RB) to let it loose. It drinks mana.",
	]
	shards.reward_gold = 20
	shards.reward_xp = 60
	shards.reward_items = [_items[&"wisp_echo"]]
	_save(shards, "res://data/quests/smith_2_shards.tres")
