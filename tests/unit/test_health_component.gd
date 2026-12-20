extends GutTest

var health: HealthComponent


func before_each() -> void:
	health = HealthComponent.new()
	health.max_health = 10
	add_child_autofree(health)


func test_starts_full() -> void:
	assert_eq(health.current, 10)


func test_damage_reduces_and_clamps() -> void:
	assert_eq(health.take_damage(4), 4)
	assert_eq(health.current, 6)
	assert_eq(health.take_damage(50), 6)
	assert_eq(health.current, 0)


func test_dies_once() -> void:
	watch_signals(health)
	health.take_damage(10)
	health.take_damage(10)
	assert_signal_emit_count(health, "died", 1)
	assert_true(health.is_dead())


func test_heal_clamps_and_ignores_dead() -> void:
	health.take_damage(3)
	assert_eq(health.heal(10), 3)
	health.take_damage(10)
	assert_eq(health.heal(5), 0)


func test_zero_or_negative_damage_does_nothing() -> void:
	watch_signals(health)
	assert_eq(health.take_damage(0), 0)
	assert_eq(health.take_damage(-5), 0)
	assert_signal_not_emitted(health, "damaged")


func test_set_max_keeps_ratio() -> void:
	health.take_damage(5)  # 50%
	health.set_max_health(20)
	assert_eq(health.current, 10)


func test_follows_stats_max_hp() -> void:
	var stats: StatsComponent = StatsComponent.new()
	stats.base = StatBlock.new()
	stats.base.max_hp = 30
	var h: HealthComponent = HealthComponent.new()
	h.stats = stats
	add_child_autofree(stats)
	add_child_autofree(h)
	assert_eq(h.max_health, 30)
	stats.add_modifier(StatModifier.create(&"max_hp", 10))
	assert_eq(h.max_health, 40)
	assert_eq(h.current, 40)
