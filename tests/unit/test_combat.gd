extends GutTest
## DamageCalc, Hurtbox and KnockbackComponent (no physics needed).


func _rng(seed_value: int = 1) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_mitigate_zero_defense_is_identity() -> void:
	assert_eq(DamageCalc.mitigate(20, 0), 20)


func test_mitigate_k_defense_halves() -> void:
	assert_eq(DamageCalc.mitigate(20, DamageCalc.DEFENSE_K), 10)


func test_mitigate_minimum_one() -> void:
	assert_eq(DamageCalc.mitigate(1, 10000), 1)
	assert_eq(DamageCalc.mitigate(0, 0), 0)


func test_roll_no_crit() -> void:
	var r: Dictionary = DamageCalc.roll_outgoing(5, 10, 0.0, 2.0, _rng())
	assert_eq(r.amount, 15)
	assert_false(r.is_crit)


func test_crit_chance_stops_at_the_cap() -> void:
	var rng: RandomNumberGenerator = _rng()
	var crits: int = 0
	for i: int in 2000:
		if DamageCalc.roll_outgoing(5, 10, 1.4, 2.0, rng).is_crit:
			crits += 1
	assert_almost_eq(crits / 2000.0, DamageCalc.CRIT_CAP, 0.04)


func test_crit_over_the_cap_adds_to_the_multiplier() -> void:
	var rng: RandomNumberGenerator = _rng()
	for i: int in 50:
		var r: Dictionary = DamageCalc.roll_outgoing(5, 10, 1.0, 2.0, rng)
		if r.is_crit:
			assert_eq(r.amount, roundi(15 * (2.0 + 1.0 - DamageCalc.CRIT_CAP)))
			return
	fail_test("no crit in 50 rolls at the cap")


func test_roll_is_deterministic_for_seed() -> void:
	var a: Dictionary = DamageCalc.roll_outgoing(1, 1, 0.5, 2.0, _rng(42))
	var b: Dictionary = DamageCalc.roll_outgoing(1, 1, 0.5, 2.0, _rng(42))
	assert_eq(a, b)


func _make_target(defense: int = 0) -> Hurtbox:
	var stats: StatsComponent = StatsComponent.new()
	stats.base = StatBlock.new()
	stats.base.max_hp = 100
	stats.base.defense = defense
	var health: HealthComponent = HealthComponent.new()
	health.stats = stats
	var kb: KnockbackComponent = KnockbackComponent.new()
	var hurtbox: Hurtbox = Hurtbox.new()
	hurtbox.team = &"enemy"
	hurtbox.stats = stats
	hurtbox.health = health
	hurtbox.knockback = kb
	for n: Node in [stats, health, kb, hurtbox]:
		add_child_autofree(n)
	return hurtbox


func test_hurtbox_applies_defense_to_health() -> void:
	var hb: Hurtbox = _make_target(50)
	assert_true(hb.receive(DamageInfo.create(20, &"player")))
	assert_eq(hb.health.current, 90)


func test_hurtbox_ignores_same_team() -> void:
	var hb: Hurtbox = _make_target()
	assert_false(hb.receive(DamageInfo.create(20, &"enemy")))
	assert_eq(hb.health.current, 100)


func test_hurtbox_ignores_while_invulnerable() -> void:
	var hb: Hurtbox = _make_target()
	hb.invulnerable = true
	assert_false(hb.receive(DamageInfo.create(20, &"player")))


func test_hurtbox_invulnerability_window() -> void:
	var hb: Hurtbox = _make_target()
	hb.invulnerability_time = 0.1
	assert_true(hb.receive(DamageInfo.create(5, &"player")))
	assert_false(hb.receive(DamageInfo.create(5, &"player")))
	await wait_seconds(0.3)
	assert_true(hb.receive(DamageInfo.create(5, &"player")))


func test_hurtbox_applies_knockback_with_resistance() -> void:
	var hb: Hurtbox = _make_target()
	hb.knockback.resistance = 0.5
	var info: DamageInfo = DamageInfo.create(1, &"player")
	info.knockback = Vector2(100, 0)
	hb.receive(info)
	assert_eq(hb.knockback.velocity, Vector2(50, 0))


func test_knockback_decays_to_zero() -> void:
	var kb: KnockbackComponent = autofree(KnockbackComponent.new())
	kb.apply(Vector2(90, 0))
	kb.tick(0.05)  # decay 900/s → -45
	assert_eq(kb.velocity, Vector2(45, 0))
	kb.tick(1.0)
	assert_false(kb.is_active())


func test_bullet_cut_arc() -> void:
	var at: Vector2 = Vector2(100, 100)
	assert_true(ProjectilePool.in_arc(at + Vector2(20, 5), at, Vector2.RIGHT, 24.0, 2.2))
	assert_false(ProjectilePool.in_arc(at + Vector2(-20, 0), at, Vector2.RIGHT, 24.0, 2.2))
	assert_false(
		ProjectilePool.in_arc(at + Vector2(30, 0), at, Vector2.RIGHT, 24.0, 2.2), "too far"
	)
	assert_true(ProjectilePool.in_arc(at + Vector2(-20, 0), at, Vector2.RIGHT, 24.0, TAU), "spin")
	assert_true(ProjectilePool.in_arc(at + Vector2(-2, 0), at, Vector2.RIGHT, 24.0, 2.2), "on top")
