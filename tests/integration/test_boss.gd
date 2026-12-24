extends GutTest
## The Hollow Warden in its arena: wakes up, changes phase with a roar,
## telegraphed attacks land, summons are capped, and its death pays out.

const HEART: PackedScene = preload("res://src/world/dungeons/heart.tscn")

var arena: OpenDungeon
var boss: Boss
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_boss/"
	GameState.reseed(77)
	GameState.new_character(&"warrior")
	GameState.spawn_point = &"Default"
	arena = HEART.instantiate()
	add_child_autofree(arena)
	await wait_physics_frames(3)
	boss = _lair().boss


func after_each() -> void:
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir


func _lair() -> BossLair:
	return arena.get_node(^"World/HeartChamber")


## Steps into the Heart, which starts the fight.
func _wake() -> void:
	arena.player.global_position = _lair().room_rect.get_center() + Vector2(0, 70)
	await wait_physics_frames(5)


func _fight() -> Node:
	return boss.get_node(^"StateMachine/Fight")


func test_phase_thresholds() -> void:
	var data: BossData = boss.boss_data()
	assert_eq(data.phase_count(), 3)
	assert_eq(data.phase_for(1.0), 0)
	assert_eq(data.phase_for(0.66), 1)
	assert_eq(data.phase_for(0.2), 2)
	assert_eq(data.attacks_for(5), data.attacks_for(2), "clamped to the last phase")


func test_sleeps_until_you_step_in() -> void:
	assert_not_null(boss)
	arena.player.global_position = boss.global_position + Vector2(0, 480)
	await wait_physics_frames(5)
	assert_false(boss.awake)
	arena.player.global_position = boss.global_position + Vector2(0, 80)
	await wait_physics_frames(3)
	assert_true(boss.awake)
	assert_true(boss.hurtbox.invulnerable, "intro roar")


func test_phase_change_roars_and_clears_bullets() -> void:
	await _wake()
	await wait_seconds(boss.boss_data().roar_time + 0.2)
	assert_false(boss.hurtbox.invulnerable)
	var pool: ProjectilePool = ProjectilePool.find(get_tree())
	pool.spawn(Vector2(10, 10), Vector2.RIGHT, &"enemy", 1, 8, 5.0)
	watch_signals(boss)
	boss.health.take_damage(int(boss.health.max_health * 0.4))
	await wait_physics_frames(2)
	assert_eq(boss.phase, 1)
	assert_signal_emitted_with_parameters(boss, "phase_changed", [1])
	assert_true(boss.hurtbox.invulnerable)
	assert_eq(pool.free_count(), pool.size, "bullets cleared")
	assert_false(boss.hurtbox.receive(DamageInfo.create(50, &"player")), "can't be hurt mid-roar")


func test_enrage_speeds_up() -> void:
	var speed: float = boss.stats.get_stat(&"move_speed")
	boss.enter_phase(2)
	assert_gt(boss.stats.get_stat(&"move_speed"), speed * 1.5)


func test_slam_hits_player_in_range() -> void:
	await _wake()
	await wait_seconds(boss.boss_data().roar_time + 0.1)
	arena.player.global_position = boss.global_position + Vector2(20, 0)
	var fight: Node = _fight()
	fight.attack = "slam"
	fight._start_windup()
	assert_gte(boss.slam_telegraph, 0.0, "telegraph shown")
	var hp: int = arena.player.health.current
	await wait_seconds(boss.boss_data().slam_windup + 0.15)
	assert_lt(arena.player.health.current, hp, "slam landed")


func test_summons_are_capped() -> void:
	var data: BossData = boss.boss_data()
	for i: int in 4:
		boss.summon()
		await wait_physics_frames(2)
	assert_eq(boss.living_adds(), data.max_adds)


func test_death_pays_out_and_opens_the_waystone() -> void:
	var quest: QuestData = QuestDB.get_quest(&"elder_3_heart")
	GameState.character.quests.accept(quest)
	var waystone: TravelGate = arena.get_node(^"World/WaystoneHeart")
	assert_true(waystone.locked)
	var xp_before: int = GameState.character.xp + GameState.character.level * 1000
	await _wake()
	boss.health.take_damage(99999)
	await wait_physics_frames(4)
	assert_eq(GameState.character.quests.progress(quest, 0, GameState.character.inventory), 1)
	assert_gt(GameState.character.xp + GameState.character.level * 1000, xp_before, "XP awarded")
	await wait_seconds(0.5)
	assert_false(waystone.locked, "room cleared")


func test_raid_runs_at_level_9() -> void:
	assert_eq(boss.level, 9, "the Heart is a raid")
	assert_eq(arena.level_range, Vector2i(8, 9))


func test_the_raid_starts_over_each_day_and_not_before() -> void:
	var clock: WorldClock = GameState.character.clock
	assert_false(clock.is_locked(&"warden_heart"))
	await _wake()
	boss.health.take_damage(99999)
	await wait_physics_frames(4)
	assert_true(clock.is_locked(&"warden_heart"), "the world map says so")
	await _enter_again()
	assert_true(arena.is_boss_dead(&"hollow_warden"), "still today")
	assert_null(_lair().boss)
	clock.advance(clock.time_to_reset() + 1.0)
	assert_false(clock.is_locked(&"warden_heart"))
	await _enter_again()
	assert_false(arena.is_boss_dead(&"hollow_warden"), "it beats again")
	assert_not_null(_lair().boss)


func test_an_unfinished_raid_is_over_the_next_day() -> void:
	arena.runs().mark(&"heart", DungeonRuns.boss_key(&"cinder_maw"))
	await _enter_again()
	assert_true(arena.is_boss_dead(&"cinder_maw"))
	var clock: WorldClock = GameState.character.clock
	clock.advance(clock.time_to_reset() + 1.0)
	GameState.spawn_point = &"WaystoneHeartLastFire"
	await _enter_again()
	assert_true(arena.is_boss_dead(&"cinder_maw"), "not while you are inside")
	GameState.spawn_point = &"FromRidge"
	await _enter_again()
	assert_false(arena.is_boss_dead(&"cinder_maw"))


func test_a_locked_out_boss_pays_nothing() -> void:
	GameState.character.clock.lock(&"warden_heart")
	await _wake()
	assert_true(boss.is_locked_out())
	assert_null((boss.get_node(^"LootDrop") as LootDropComponent).loot_table)


func _enter_again() -> void:
	arena.free()
	arena = HEART.instantiate()
	add_child_autofree(arena)
	await wait_physics_frames(3)
