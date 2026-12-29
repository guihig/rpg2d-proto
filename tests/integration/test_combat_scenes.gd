extends GutTest
## Loads the real player/enemy scenes and runs physics frames to check that the
## pieces work together: attacks land, enemies die and drop loot, bullets hit.

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")
const SPIDER: PackedScene = preload("res://src/entities/enemies/cave_spider.tscn")
const WISP: PackedScene = preload("res://src/entities/enemies/wisp.tscn")
const POOL_SCRIPT: GDScript = preload("res://src/combat/projectiles/projectile_pool.gd")
const POTION: ItemData = preload("res://data/items/health_potion.tres")
const ARROW: AmmoData = preload("res://data/items/plain_arrow.tres")

var level: Node2D
var player: Player
var _old_save_dir: String


func before_each() -> void:
	Engine.time_scale = 1.0
	GameState.reseed(1234)
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_integration/"
	GameState.new_character(_class_id())
	GameState.inventory.clear()
	GameState.inventory.add(ARROW, 20)
	level = Node2D.new()
	add_child_autofree(level)
	player = PLAYER.instantiate()
	player.position = Vector2(100, 100)
	level.add_child(player)


func after_each() -> void:
	Engine.time_scale = 1.0
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir


## Class for the next test's character (tests can override by name prefix).
func _class_id() -> StringName:
	var test_name: String = gut.get_current_test_object().name
	if test_name.begins_with("test_ranger"):
		return &"ranger"
	if test_name.begins_with("test_mage"):
		return &"mage"
	return &"warrior"


func _add_pool(size: int = 50) -> ProjectilePool:
	var pool: ProjectilePool = POOL_SCRIPT.new()
	pool.size = size
	level.add_child(pool)
	return pool


func _spawn(scene: PackedScene, pos: Vector2) -> Enemy:
	var enemy: Enemy = scene.instantiate()
	enemy.position = pos
	level.add_child(enemy)
	return enemy


func test_scenes_wire_up() -> void:
	var spider: Enemy = _spawn(SPIDER, Vector2(300, 300))
	await wait_physics_frames(2)
	var warrior: ClassData = GameState.get_class_data(&"warrior")
	assert_eq(player.health.max_health, warrior.base_stats.max_hp, "max HP from warrior.tres")
	assert_eq(
		spider.health.max_health, spider.data.stats.max_hp, "spider max HP from its EnemyData"
	)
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
	entry.item = POTION
	table.guaranteed = [entry]
	spider.get_node(^"LootDrop").loot_table = table
	await wait_physics_frames(2)
	spider.health.take_damage(999)
	await wait_physics_frames(3)
	var pickups: Array[Node] = level.get_children().filter(
		func(n: Node) -> bool: return n is ItemPickup and n.stack != null
	)
	assert_eq(pickups.size(), 1, "one item pickup spawned")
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
	var pool: ProjectilePool = _add_pool()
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


func test_ranger_shot_damages_enemy_and_trains_ranged() -> void:
	_add_pool()
	var spider: Enemy = _spawn(SPIDER, player.position + Vector2(50, 0))
	await wait_physics_frames(2)
	player.facing = Vector2.RIGHT
	player.state_machine.transition_to(&"Attack", {"charged": false})
	await wait_seconds(0.4)
	assert_lt(spider.health.current, spider.health.max_health, "the shot landed")
	assert_gt(player.character.skill_xp[&"ranged"], 0, "ranged skill XP")
	assert_eq(player.character.skill_xp[&"melee"], 0)


func test_ranger_volley_pierces() -> void:
	_add_pool()
	var near: Enemy = _spawn(SPIDER, player.position + Vector2(30, 0))
	var far: Enemy = _spawn(SPIDER, player.position + Vector2(60, 0))
	await wait_physics_frames(1)
	player.facing = Vector2.RIGHT
	player.state_machine.transition_to(&"Attack", {"charged": true})
	await wait_seconds(0.3)
	assert_lt(near.health.current, near.health.max_health)
	assert_lt(far.health.current, far.health.max_health, "bullet went through")


func test_mage_bolt_uses_magic_stat() -> void:
	_add_pool()
	await wait_physics_frames(2)
	assert_gt(player.stats.get_stat(&"magic"), player.stats.get_stat(&"attack"))
	var wisp: Enemy = _spawn(WISP, player.position + Vector2(40, 0))
	watch_signals(EventBus)
	await wait_physics_frames(2)
	player.facing = Vector2.RIGHT
	player.state_machine.transition_to(&"Attack", {"charged": false})
	await wait_seconds(0.5)
	assert_signal_emitted(EventBus, "enemy_damaged", "the bolt landed")
	var info: DamageInfo = get_signal_parameters(EventBus, "enemy_damaged")[0]
	assert_gt(info.amount, 3, "bolt damage includes the magic stat")
	assert_true(not is_instance_valid(wisp) or wisp.health.current < wisp.health.max_health)
	assert_gt(player.character.skill_xp[&"magic"], 0, "magic skill XP")


func test_melee_hit_trains_melee() -> void:
	_spawn(SPIDER, player.position + Vector2(14, 0))
	await wait_physics_frames(2)
	player.facing = Vector2.RIGHT
	player.state_machine.transition_to(&"Attack", {"charged": false})
	await wait_physics_frames(10)
	assert_gt(player.character.skill_xp[&"melee"], 0)


func test_kills_give_xp_and_level_up_heals() -> void:
	await wait_physics_frames(2)
	player.health.take_damage(10)
	var spider: Enemy = _spawn(SPIDER, player.position + Vector2(80, 0))
	await wait_physics_frames(2)
	player.character.xp = player.character.xp_to_next() - 1
	spider.health.take_damage(999)
	await wait_physics_frames(2)
	assert_eq(player.character.level, 2)
	assert_eq(player.health.current, player.health.max_health, "level up heals")
	assert_gt(player.health.max_health, GameState.get_class_data(&"warrior").base_stats.max_hp)
	assert_true(SaveManager.has_save(), "autosaved on level up")


func test_quick_potion_heals_and_consumes() -> void:
	await wait_physics_frames(2)
	GameState.inventory.add(POTION, 2)
	player.health.take_damage(20)
	var before: int = player.health.current
	assert_true(player.drink_potion())
	assert_gt(player.health.current, before)
	assert_eq(GameState.inventory.count_of(&"health_potion"), 1)


func test_potions_wait_between_drinks() -> void:
	await wait_physics_frames(2)
	GameState.inventory.add(POTION, 2)
	var stock: int = GameState.inventory.count_of(&"health_potion")
	player.health.take_damage(player.health.max_health - 1)
	assert_true(player.drink_potion())
	assert_false(player.drink_potion(), "the second waits")
	assert_eq(GameState.inventory.count_of(&"health_potion"), stock - 1)
	player.potions.tick(PotionCooldown.SECONDS)
	assert_true(player.drink_potion())


func test_equipping_updates_player_stats() -> void:
	await wait_physics_frames(2)
	var defense: float = player.stats.get_stat(&"defense")
	GameState.inventory.add_stack(ItemStack.new(load("res://data/items/round_shield.tres")))
	player.character.equip_from_inventory(GameState.inventory.find(&"round_shield"))
	assert_eq(player.stats.get_stat(&"defense"), defense + 4.0)


func test_enemies_drop_gold_that_goes_to_the_purse() -> void:
	var spider: Enemy = _spawn(SPIDER, player.position + Vector2(14, 0))
	spider.get_node(^"LootDrop").loot_table = null
	await wait_physics_frames(2)
	assert_gt(spider.data.gold_max, 0)
	spider.health.take_damage(999)
	await wait_physics_frames(3)
	var coins: Array[Node] = level.get_children().filter(
		func(n: Node) -> bool: return n is ItemPickup and n.gold > 0
	)
	assert_eq(coins.size(), 1, "a coin pile dropped")
	await wait_seconds(0.8)
	assert_gt(player.character.gold, 0, "collected by the magnet")


func test_interact_uses_closest_interactable() -> void:
	var near: Interactable = Interactable.new()
	var far: Interactable = Interactable.new()
	near.position = player.position + Vector2(10, 0)
	far.position = player.position + Vector2(18, 0)
	level.add_child(near)
	level.add_child(far)
	watch_signals(near)
	watch_signals(far)
	await wait_physics_frames(2)
	assert_eq(player.focused_interactable, near)
	assert_true(near.focused)
	var press: InputEventAction = InputEventAction.new()
	press.action = &"interact"
	press.pressed = true
	player.handle_action_input(player.state_machine.current, press)
	assert_signal_emitted(near, "interacted")
	assert_signal_not_emitted(far, "interacted")
	near.enabled = false
	await wait_physics_frames(2)
	assert_eq(player.focused_interactable, far, "disabled ones are skipped")
	far.position = player.position + Vector2(200, 0)
	await wait_physics_frames(2)
	assert_null(player.focused_interactable, "out of range")
