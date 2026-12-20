extends SceneTree
## Generates the placeholder content in data/ (stats, items, loot, patterns, enemies).
##   godot --headless -s tools/build_content.gd
## Run once to bootstrap. After that the .tres files are the source of truth:
## tune them in the Inspector. Re-running OVERWRITES them.

const SHEET: String = "res://assets/tilesets/kenney_tiny_dungeon.png"

var _texture: Texture2D
var _items: Dictionary[StringName, ItemData] = {}


func _init() -> void:
	_texture = load(SHEET)
	_build_player_stats()
	_build_items()
	var potions: LootTable = _build_loot_tables()
	_build_enemies(potions)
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


func _stats(
	hp: int, attack: int, defense: int, speed: float, crit: float = 0.0, crit_mult: float = 1.5
) -> StatBlock:
	var stats: StatBlock = StatBlock.new()
	stats.max_hp = hp
	stats.attack = attack
	stats.defense = defense
	stats.move_speed = speed
	stats.crit_chance = crit
	stats.crit_multiplier = crit_mult
	return stats


func _build_player_stats() -> void:
	var warrior: StatBlock = _stats(30, 3, 4, 95.0, 0.1, 1.75)
	warrior.max_mp = 10
	_save(warrior, "res://data/classes/warrior_stats.tres")


func _build_items() -> void:
	var rarity: Dictionary = ItemData.Rarity
	# id, name, icon x, icon y, rarity, stack, value, description
	var defs: Array = [
		[&"health_potion", "Health Potion", 7, 9, rarity.COMMON, 10, 5, "Restores health."],
		[&"mana_potion", "Mana Potion", 8, 9, rarity.COMMON, 10, 5, "Restores mana."],
		[&"antidote", "Antidote", 6, 9, rarity.UNCOMMON, 10, 8, "Cures poison."],
		[&"rusty_dagger", "Rusty Dagger", 7, 8, rarity.COMMON, 1, 3, "Better than nothing."],
		[&"iron_sword", "Iron Sword", 8, 8, rarity.UNCOMMON, 1, 20, "A soldier's blade."],
		[&"round_shield", "Round Shield", 6, 8, rarity.UNCOMMON, 1, 15, "Dented but sturdy."],
		[&"battle_axe", "Battle Axe", 10, 9, rarity.RARE, 1, 60, "Heavy and mean."],
		[&"spirit_shard", "Spirit Shard", 5, 8, rarity.EPIC, 99, 120, "Hums with a bound echo."],
	]
	for d: Array in defs:
		var item: ItemData = ItemData.new()
		item.id = d[0]
		item.display_name = d[1]
		item.icon = _icon(d[2], d[3])
		item.rarity = d[4]
		item.stack_size = d[5]
		item.value = d[6]
		item.description = d[7]
		_items[item.id] = _save(item, "res://data/items/%s.tres" % item.id)


func _entry(item_id: StringName, weight: int, min_count: int = 1, max_count: int = 1) -> LootEntry:
	var entry: LootEntry = LootEntry.new()
	entry.item = _items[item_id]
	entry.weight = weight
	entry.min_count = min_count
	entry.max_count = max_count
	return entry


func _sub(table: LootTable, weight: int) -> LootEntry:
	var entry: LootEntry = LootEntry.new()
	entry.sub_table = table
	entry.weight = weight
	return entry


func _build_loot_tables() -> LootTable:
	var potions: LootTable = LootTable.new()
	potions.entries = [
		_entry(&"health_potion", 6), _entry(&"mana_potion", 3), _entry(&"antidote", 1)
	]
	potions = _save(potions, "res://data/loot_tables/potions.tres")

	var spider: LootTable = LootTable.new()
	spider.nothing_weight = 4
	spider.entries = [_sub(potions, 4), _entry(&"rusty_dagger", 2), _entry(&"round_shield", 1)]
	_save(spider, "res://data/loot_tables/cave_spider.tres")

	var wisp: LootTable = LootTable.new()
	wisp.rolls = 2
	wisp.nothing_weight = 3
	wisp.entries = [
		_sub(potions, 4),
		_entry(&"mana_potion", 2, 1, 2),
		_entry(&"iron_sword", 1),
		_entry(&"battle_axe", 1),
		_entry(&"spirit_shard", 1),
	]
	_save(wisp, "res://data/loot_tables/wisp.tres")
	return potions


func _pattern(
	count: int,
	spread: float,
	speed: float,
	waves: int,
	delay: float,
	rotation: float,
	windup: float
) -> BulletPattern:
	var pattern: BulletPattern = BulletPattern.new()
	pattern.count = count
	pattern.spread_degrees = spread
	pattern.speed = speed
	pattern.damage = 3
	pattern.waves = waves
	pattern.wave_delay = delay
	pattern.rotation_per_wave_degrees = rotation
	pattern.windup = windup
	return pattern


func _build_enemies(_potions: LootTable) -> void:
	var spread: BulletPattern = _pattern(3, 36.0, 85.0, 3, 0.18, 0.0, 0.4)
	spread = _save(spread, "res://data/patterns/wisp_spread.tres")
	var ring: BulletPattern = _pattern(10, 360.0, 55.0, 2, 0.35, 18.0, 0.55)
	ring = _save(ring, "res://data/patterns/wisp_ring.tres")

	var spider: EnemyData = EnemyData.new()
	spider.id = &"cave_spider"
	spider.display_name = "Cave Spider"
	spider.stats = _stats(8, 1, 0, 65.0)
	spider.xp = 3
	spider.loot_table = load("res://data/loot_tables/cave_spider.tres")
	spider.aggro_range = 110.0
	spider.leash_range = 200.0
	spider.attack_range = 34.0
	spider.attack_cooldown = 1.0
	_save(spider, "res://data/enemies/cave_spider.tres")

	var wisp: EnemyData = EnemyData.new()
	wisp.id = &"wisp"
	wisp.display_name = "Wisp"
	wisp.stats = _stats(14, 0, 2, 40.0)
	wisp.xp = 6
	wisp.loot_table = load("res://data/loot_tables/wisp.tres")
	wisp.aggro_range = 140.0
	wisp.leash_range = 230.0
	wisp.attack_range = 130.0
	wisp.attack_cooldown = 1.4
	wisp.preferred_distance = 80.0
	wisp.patterns = [spread, ring]
	_save(wisp, "res://data/enemies/wisp.tres")
