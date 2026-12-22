extends GutTest
## Class skills on a real Player (keys 1–3): every kind of skill, its cost,
## cooldown, level lock, and the HUD-facing helpers.

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")
const SPIDER: PackedScene = preload("res://src/entities/enemies/cave_spider.tscn")
const POOL_SCRIPT: GDScript = preload("res://src/combat/projectiles/projectile_pool.gd")

var level: Node2D
var player: Player
var pool: ProjectilePool
var _old_save_dir: String


func before_each() -> void:
	GameState.reseed(77)
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_skills/"


func after_each() -> void:
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir


## A `class_id` hero at `at_level` in an empty level, facing right.
func _make(class_id: StringName, at_level: int = 5) -> void:
	GameState.new_character(class_id)
	GameState.character.level = at_level
	level = Node2D.new()
	add_child_autofree(level)
	pool = POOL_SCRIPT.new()
	pool.size = 80
	level.add_child(pool)
	player = PLAYER.instantiate()
	player.position = Vector2(100, 100)
	level.add_child(player)
	await wait_physics_frames(2)
	player.mana = player.max_mana()
	player.update_facing(Vector2.RIGHT)


func _spawn_spider(pos: Vector2) -> Enemy:
	var enemy: Enemy = SPIDER.instantiate()
	enemy.position = pos
	level.add_child(enemy)
	return enemy


func test_locked_skill_waits_for_its_level() -> void:
	await _make(&"warrior", 1)
	assert_true(player.skills.is_unlocked(0))
	assert_false(player.skills.is_unlocked(1))
	assert_eq(player.skills.block_reason(2), "Unlocks at level 5")
	assert_false(player.skills.use(1))
	assert_eq(player.skills.cooldown_left(1), 0.0)


func test_level_up_announces_the_new_skill() -> void:
	await _make(&"warrior", 2)
	watch_signals(EventBus)
	player.character.add_xp(player.character.xp_to_next())
	assert_eq(player.character.level, 3)
	assert_signal_emitted_with_parameters(EventBus, "skill_unlocked", [player.skills.skill(1)])
	assert_true(player.skills.is_unlocked(1))


func test_burst_costs_mana_starts_cooldown_and_fires() -> void:
	await _make(&"mage")
	var bolt: SkillData = player.skills.skill(0)
	var free_before: int = pool.free_count()
	watch_signals(EventBus)
	assert_true(player.skills.use(0))
	assert_signal_emitted(EventBus, "skill_used")
	assert_almost_eq(player.mana, float(player.max_mana() - bolt.mana_cost), 0.5)
	assert_almost_eq(player.skills.cooldown_left(0), bolt.cooldown, 0.01)
	assert_almost_eq(player.skills.cooldown_ratio(0), 1.0, 0.01)
	assert_false(player.skills.use(0), "on cooldown")
	await wait_physics_frames(2)
	assert_lt(pool.free_count(), free_before, "bolt in the air")


func test_burst_damages_an_enemy() -> void:
	await _make(&"warrior")
	var spider: Enemy = _spawn_spider(player.position + Vector2(14, 0))
	await wait_physics_frames(2)
	var hp: int = spider.health.current
	assert_true(player.skills.use(1), "Quake")
	await wait_physics_frames(8)
	assert_lt(spider.health.current, hp, "the shard ring hits")


func test_no_mana_blocks_the_skill() -> void:
	await _make(&"mage")
	player.mana = 1.0
	assert_eq(player.skills.block_reason(0), "Not enough mana")
	assert_false(player.skills.use(0))


func test_cooldown_runs_out() -> void:
	await _make(&"rogue")
	assert_true(player.skills.use(0))
	assert_false(player.skills.block_reason(0) == "")
	player.skills._physics_process(player.skills.skill(0).cooldown + 0.1)
	assert_eq(player.skills.block_reason(0), "")


func test_dash_rushes_forward_and_hits_on_the_way() -> void:
	await _make(&"warrior")
	var spider: Enemy = _spawn_spider(player.position + Vector2(40, 0))
	await wait_physics_frames(2)
	var start: Vector2 = player.global_position
	var hp: int = spider.health.current
	assert_true(player.skills.use(0), "Shield Rush")
	await wait_physics_frames(2)
	assert_eq(player.state_machine.get_current_name(), &"SkillDash")
	await wait_seconds(0.3)
	assert_gt(player.global_position.x - start.x, 50.0, "rushed forward")
	var hit: bool = not is_instance_valid(spider) or spider.health.current < hp
	assert_true(hit, "hit on the way (or killed)")
	assert_ne(player.state_machine.get_current_name(), &"SkillDash")
	assert_eq(player.spin_hitbox.power, 2.5, "the spin keeps its own power")


func test_vault_leaps_backwards_untouchable() -> void:
	await _make(&"ranger")
	var start: Vector2 = player.global_position
	assert_true(player.skills.use(1), "Vault")
	await wait_physics_frames(2)
	assert_true(player.hurtbox.invulnerable)
	await wait_seconds(0.3)
	assert_lt(player.global_position.x - start.x, -50.0, "leapt back")


func test_blink_teleports_ahead() -> void:
	await _make(&"mage")
	var start: Vector2 = player.global_position
	assert_true(player.skills.use(1), "Blink")
	assert_almost_eq(player.global_position.x - start.x, 72.0, 1.0)
	assert_true(player.hurtbox.invulnerable)


func test_buff_raises_stats_then_wears_off() -> void:
	await _make(&"warrior")
	var attack: float = player.stats.get_stat(&"attack")
	var defense: float = player.stats.get_stat(&"defense")
	assert_true(player.skills.use(2), "Battle Cry")
	assert_true(player.skills.is_buffed(&"battle_cry"))
	assert_almost_eq(player.stats.get_stat(&"attack"), attack * 1.4, 0.01)
	assert_eq(player.stats.get_stat(&"defense"), defense + 3.0)
	player.refresh_stats()
	assert_eq(player.stats.get_stat(&"defense"), defense + 3.0, "gear changes keep buffs")
	player.skills._physics_process(8.1)
	assert_false(player.skills.is_buffed(&"battle_cry"))
	assert_eq(player.stats.get_stat(&"attack"), attack)


func test_heal_restores_hp() -> void:
	await _make(&"druid")
	player.health.current = 5
	assert_true(player.skills.use(1), "Rejuvenate")
	var expected: int = 8 + roundi(player.stats.get_stat(&"magic") * 2.0)
	assert_eq(player.health.current, mini(player.health.max_health, 5 + expected))


func test_summon_binds_two_spirits() -> void:
	await _make(&"summoner")
	assert_true(player.skills.use(1), "Call the Pack")
	await wait_physics_frames(1)
	assert_eq(player.abilities.minions().size(), 2)


func test_key_press_casts_from_idle() -> void:
	await _make(&"rogue")
	watch_signals(EventBus)
	var press: InputEventAction = InputEventAction.new()
	press.action = &"skill_1"
	press.pressed = true
	Input.parse_input_event(press)
	await wait_physics_frames(3)
	var release: InputEventAction = InputEventAction.new()
	release.action = &"skill_1"
	Input.parse_input_event(release)
	assert_signal_emitted(EventBus, "skill_used")
	assert_gt(player.skills.cooldown_left(0), 0.0)
