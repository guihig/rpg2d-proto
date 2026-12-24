extends "res://tests/integration/talent_case.gd"
## The talents of the Hunt and Shadow wedges that depend on
## the moment, on a real Player with real enemies.

# --- Hunt ---------------------------------------------------------------


func test_long_sight_and_clean_through_change_bullets() -> void:
	await _make(&"ranger", [&"hunt_long_sight", &"hunt_clean_through"])
	var pattern: BulletPattern = player.character.class_data.basic_pattern
	player.emitter.fire(pattern, Vector2.RIGHT)
	await wait_physics_frames(2)
	for node: Node in pool.get_children():
		var bullet: Projectile = node as Projectile
		if bullet.active:
			assert_gt(bullet._life, pattern.lifetime * 1.1)
			assert_eq(bullet._pierce_left, pattern.pierce + 1)
			return
	fail_test("no bullet")


func test_far_and_close_foes_and_bosses() -> void:
	await _make(&"warrior")
	var near: Enemy = _dummy(Vector2(30, 0))
	var plain: int = _hit(near)
	await _make(&"warrior", [&"hunt_far_hunter"])
	near = _dummy(Vector2(30, 0))
	var far: Enemy = _dummy(Vector2(90, 0))
	assert_almost_eq(float(_hit(near)), plain * 0.65, 1.5)
	assert_almost_eq(float(_hit(far)), plain * 1.35, 1.5)
	await _make(&"warrior", [&"hunt_marked_prey"])
	var boss: Enemy = _dummy(Vector2(40, 0), GNAWJAW)
	boss.hurtbox.invulnerable = false
	var marked: int = _hit(boss)
	player.character.talents.reset()
	assert_almost_eq(float(marked), _hit(boss) * 1.2, 1.5)


func test_walking_fire_keeps_your_pace() -> void:
	await _make(&"ranger", [&"hunt_walking_fire"])
	player.state_machine.transition_to(&"Charge")
	assert_eq(player.state_machine.current._move_factor, 1.0)
	player.state_machine.transition_to(&"Attack", {"charged": true})
	assert_eq(player.state_machine.current._move_factor, 1.0)


# --- Shadow -------------------------------------------------------------


func test_first_cut_only_on_unhurt_foes() -> void:
	await _make(&"warrior", [&"shadow_first_cut"])
	var enemy: Enemy = _dummy(Vector2(30, 0))
	var first: int = _hit(enemy)
	assert_almost_eq(float(first), _hit(enemy) * 1.3, 1.5)


func test_ghost_step_guards_after_dash_and_blink() -> void:
	await _make(&"mage", [&"shadow_ghost_step"])
	assert_true(player.skills.use(1), "Blink")
	assert_true(player.is_guarded())
	await _make(&"warrior", [&"shadow_ghost_step"])
	assert_true(player.skills.use(0), "Shield Rush")
	while player.state_machine.get_current_name() == &"SkillDash":
		await wait_physics_frames(1)
	assert_true(player.is_guarded())
	assert_true(player.hurtbox.invulnerable)


func test_fast_hands_speed_up_any_class() -> void:
	for class_id: StringName in [&"warrior", &"ranger"]:
		await _make(class_id)
		player.state_machine.transition_to(&"Attack", {"charged": false})
		var plain: float = player.state_machine.current._duration
		await _make(class_id, [&"shadow_fast_hands"])
		player.state_machine.transition_to(&"Attack", {"charged": false})
		assert_almost_eq(player.state_machine.current._duration, plain / 1.12, 0.001)


func test_deep_pockets() -> void:
	await _make(&"warrior", [&"shadow_deep_pockets"])
	var total: int = 0
	for i: int in 1000:
		total += LootDropComponent.with_find(3, GameState.rng)
	assert_between(total, 3500, 3700)
	player.character.talents.reset()
	assert_eq(LootDropComponent.with_find(3, GameState.rng), 3)


func test_paper_thin() -> void:
	await _make(&"warrior")
	var full: int = player.health.max_health
	await _make(&"warrior", [&"shadow_paper_thin"])
	assert_almost_eq(float(player.health.max_health), full * 0.65, 1.5)
	player.start_dodge_cooldown()
	assert_almost_eq(player._dodge_cooldown_left, Player.DODGE_COOLDOWN * 0.2, 0.001)
