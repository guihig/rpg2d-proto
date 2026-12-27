extends GutTest
## The bullet-hell moves bosses learned (boss_tuning.gd), on the Hollow Warden
## in its arena: the leap, chained attacks, mines that turn, shots that burst.

const HEART: PackedScene = preload("res://src/world/dungeons/heart.tscn")

var arena: OpenDungeon
var boss: Boss
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_boss_moves/"
	GameState.reseed(77)
	GameState.new_character(&"warrior")
	GameState.spawn_point = &"Default"
	arena = HEART.instantiate()
	add_child_autofree(arena)
	await wait_physics_frames(3)
	boss = (arena.get_node(^"World/HeartChamber") as BossLair).boss


func after_each() -> void:
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir


func _awake() -> void:
	var room: Rect2 = (arena.get_node(^"World/HeartChamber") as BossLair).room_rect
	arena.player.global_position = room.get_center() + Vector2(0, 70)
	await wait_physics_frames(5)
	await wait_seconds(boss.boss_data().roar_time + 0.1)


func _fight() -> Node:
	return boss.get_node(^"StateMachine/Fight")


func _flying() -> Array[Projectile]:
	var out: Array[Projectile] = []
	for node: Node in ProjectilePool.find(get_tree()).get_children():
		if node is Projectile and (node as Projectile).active:
			out.append(node)
	return out


func test_the_leap_lands_where_you_stood() -> void:
	await _awake()
	var spot: Vector2 = boss.global_position + Vector2(60, 0)
	arena.player.global_position = spot
	var fight: Node = _fight()
	fight.attack = "leap"
	fight._start_windup()
	assert_almost_eq(boss.leap_to.distance_to(spot), 0.0, 1.0, "marked under you")
	assert_gte(boss.leap_telegraph, 0.0)
	var hp: int = arena.player.health.current
	var data: BossData = boss.boss_data()
	await wait_seconds(boss.boss_data().casts[&"leap"].cast_time + data.leap_time * 0.5)
	assert_lt(boss.sprite.position.y, -10.0, "in the air")
	await wait_seconds(data.leap_time * 0.5 + 0.1)
	assert_almost_eq(boss.global_position.distance_to(spot), 0.0, 6.0, "down there")
	assert_lt(arena.player.health.current, hp, "and you were still there")
	assert_eq(boss.sprite.position.y, 0.0)


func test_later_phases_chain_attacks() -> void:
	await _awake()
	var data: BossData = boss.boss_data()
	assert_eq(data.combo_for(0), 1, "the first raid doesn't chain from the start")
	boss.health.take_damage(int(boss.health.max_health * 0.5))
	await wait_seconds(data.roar_time + 0.2)
	assert_eq(boss.phase, 1)
	assert_eq(_fight()._chain_left, data.combo_for(1) - 1)


func test_a_swing_cuts_shots_but_not_sturdy_ones() -> void:
	var pool: ProjectilePool = ProjectilePool.find(get_tree())
	var at: Vector2 = Vector2(5000, 5000)
	var plain: Projectile = pool.spawn(at, Vector2.ZERO, &"enemy", 1, 8, 5.0)
	var heavy: Projectile = pool.spawn(at, Vector2.ZERO, &"enemy", 1, 8, 5.0)
	heavy.dress(load("res://data/patterns/sig_hollow_warden_wall.tres"))
	assert_true(heavy.sturdy)
	pool.cut(at, Vector2.RIGHT, 20.0, TAU, &"enemy")
	assert_false(plain.active, "cut")
	assert_true(heavy.active, "still flying")


func test_the_last_stand_is_quicker() -> void:
	var data: BossData = boss.boss_data()
	assert_lt(data.cooldown_for(2, 0.1), data.cooldown_for(2, 0.5))


func test_mines_stop_then_come_for_you() -> void:
	await _awake()
	var shots: BulletPattern = boss.boss_data().pattern_for(&"mines")
	if shots == null:  # the Warden has none: borrow one
		shots = load("res://data/patterns/sig_marrow_choir_mines.tres")
	boss.emitter.target = arena.player
	boss.emitter.fire(shots, Vector2.RIGHT)
	await wait_seconds(shots.retarget_after - 0.4)
	var still: int = 0
	for shot: Projectile in _flying():
		still += int(shot.velocity.length() < 2.0)
	assert_gt(still, 4, "hanging in the air")
	await wait_seconds(0.6)
	var toward: int = 0
	for shot: Projectile in _flying():
		var way: Vector2 = arena.player.global_position - shot.global_position
		toward += int(shot.velocity.length() > 10.0 and shot.velocity.dot(way) > 0.0)
	assert_gt(toward, 4, "and then at you")


func test_a_bloom_bursts_into_a_ring() -> void:
	await _awake()
	var shots: BulletPattern = load("res://data/patterns/sig_cinder_maw_bloom.tres")
	arena.player.global_position = boss.global_position + Vector2(0, 200)
	boss.emitter.fire(shots, Vector2.LEFT)
	await wait_physics_frames(3)
	var before: int = _flying().size()
	await wait_seconds(shots.lifetime + 0.05)
	assert_gt(_flying().size(), before * 3, "each one became a ring")
