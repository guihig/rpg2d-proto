extends GutTest

var stats: StatsComponent


func before_each() -> void:
	stats = StatsComponent.new()
	stats.base = StatBlock.new()
	stats.base.attack = 10
	add_child_autofree(stats)


func test_base_value() -> void:
	assert_eq(stats.get_stat(&"attack"), 10.0)


func test_flat_then_percent() -> void:
	stats.add_modifier(StatModifier.create(&"attack", 5))
	stats.add_modifier(StatModifier.create(&"attack", 0, 0.2))
	assert_almost_eq(stats.get_stat(&"attack"), 18.0, 0.001)  # (10+5)*1.2


func test_modifiers_only_affect_their_stat() -> void:
	stats.add_modifier(StatModifier.create(&"defense", 7))
	assert_eq(stats.get_stat(&"attack"), 10.0)
	assert_eq(stats.get_stat(&"defense"), 7.0)


func test_remove_by_source() -> void:
	stats.add_modifier(StatModifier.create(&"attack", 5, 0, &"sword"))
	stats.add_modifier(StatModifier.create(&"attack", 3, 0, &"ring"))
	watch_signals(stats)
	stats.remove_modifiers_from(&"sword")
	assert_eq(stats.get_stat(&"attack"), 13.0)
	assert_signal_emitted(stats, "stats_changed")


func test_percent_never_goes_negative() -> void:
	stats.add_modifier(StatModifier.create(&"attack", 0, -2.0))
	assert_eq(stats.get_stat(&"attack"), 0.0)


func test_unknown_stat_returns_zero() -> void:
	assert_eq(stats.get_stat(&"luck"), 0.0)
