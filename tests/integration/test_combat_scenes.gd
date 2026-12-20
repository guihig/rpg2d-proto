extends GutTest
## Loads the real player/enemy scenes and runs physics frames to check that the
## pieces work together: attacks land, enemies die and drop loot, bullets hit.

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")
const SPIDER: PackedScene = preload("res://src/entities/enemies/cave_spider.tscn")
const WISP: PackedScene = preload("res://src/entities/enemies/wisp.tscn")
const POOL_SCRIPT: GDScript = preload("res://src/combat/projectiles/projectile_pool.gd")

var level: Node2D
var player: Player


func before_each() -> void:
	Engine.time_scale = 1.0
	GameState.reseed(1234)
	GameState.inventory.clear()
	level = Node2D.new()
	add_child_autofree(level)
	player = PLAYER.instantiate()
	player.position = Vector2(100, 100)
	level.add_child(player)


func after_each() -> void:
	Engine.time_scale = 1.0


func _spawn(scene: PackedScene, pos: Vector2) -> Enemy:
	var enemy: Enemy = scene.instantiate()
	enemy.position = pos
	level.add_child(enemy)
	return enemy


func test_scenes_wire_up() -> void:
	var spider: Enemy = _spawn(SPIDER, Vector2(300, 300))
	await wait_physics_frames(2)
	assert_eq(player.health.max_health, 30, "player max HP from warrior_stats.tres")
	assert_eq(spider.health.max_health, 8, "spider max HP from its EnemyData")
	assert_eq(player.state_machine.get_current_name(), &"Idle")


func test_slash_damages_enemy_in_front() -> void:
	var spider: Enemy = _spawn(SPIDER, player.position + Vector2(14, 0))
	await wait_physics_frames(2)
	player.facing = Vector2.RIGHT
	player.state_machine.transition_to(&"Attack", {"charged": false})
	await wait_physics_frames(10)
	assert_lt(spider.health.current, spider.health.max_health)


func test_slash_misses_enemy_behind() -> void:
	var spider: Enemy = _spawn(SPIDER, player.position + Vector2(-20, 0))
	await wait_physics_frames(2)
	player.facing = Vector2.RIGHT
	player.state_machine.transition_to(&"Attack", {"charged": false})
	await wait_physics_frames(6)
	assert_eq(spider.health.current, spider.health.max_health)


func test_spin_hits_all_around() -> void:
	var left: Enemy = _spawn(SPIDER, player.position + Vector2(-16, 0))
	var right: Enemy = _spawn(SPIDER, player.position + Vector2(16, 0))
	await wait_physics_frames(2)
	player.state_machine.transition_to(&"Attack", {"charged": true})
	await wait_physics_frames(6)
	assert_lt(left.health.current, left.health.max_health)
	assert_lt(right.health.current, right.health.max_health)


func test_kill_drops_loot_that_can_be_picked_up() -> void:
	var spider: Enemy = _spawn(SPIDER, player.position + Vector2(14, 0))
	# Force a guaranteed drop for the test.
	var table: LootTable = LootTable.new()
	var entry: LootEntry = LootEntry.new()
	entry.item = load("res://data/items/health_potion.tres")
	table.guaranteed = [entry]
	spider.get_node(^"LootDrop").loot_table = table
	await wait_physics_frames(2)
	spider.health.take_damage(999)
	await wait_physics_frames(3)
	var pickups: Array[Node] = level.get_children().filter(
		func(n: Node) -> bool: return n is ItemPickup
	)
	assert_eq(pickups.size(), 1, "one pickup spawned")
	assert_eq(GameState.inventory.count_of(&"health_potion"), 0, "not picked up instantly")
	# The player stands next to it, so the magnet pulls it in after the delay.
	await wait_seconds(0.8)
	assert_eq(GameState.inventory.count_of(&"health_potion"), 1)
	assert_false(is_instance_valid(pickups[0]), "pickup removed from the world")


func test_dodge_grants_iframes() -> void:
	player.state_machine.transition_to(&"Dodge")
	assert_true(player.hurtbox.is_invulnerable())
	assert_false(player.hurtbox.receive(DamageInfo.create(5, &"enemy")))
	await wait_seconds(0.3)
	assert_false(player.hurtbox.invulnerable)


func test_wisp_bullets_hit_player() -> void:
	var pool: ProjectilePool = POOL_SCRIPT.new()
	pool.size = 50
	level.add_child(pool)
	var wisp: Enemy = _spawn(WISP, player.position + Vector2(60, 0))
	await wait_physics_frames(2)
	var emitter: PatternEmitter = wisp.get_node(^"Emitter")
	emitter.fire(wisp.data.patterns[0], wisp.direction_to_target())
	await wait_seconds(1.2)
	assert_lt(player.health.current, player.health.max_health, "a bullet landed")
	assert_lt(pool.free_count(), 50, "bullets in flight are taken from the pool")
	pool.clear()
	assert_eq(pool.free_count(), 50, "every bullet returned exactly once")


func test_player_death_reaches_dead_state() -> void:
	player.health.take_damage(999)
	await wait_physics_frames(1)
	assert_eq(player.state_machine.get_current_name(), &"Dead")
