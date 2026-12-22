extends GutTest
## Enemy levels in the open world (EnemyScaling).

const SPIDER: EnemyData = preload("res://data/enemies/cave_spider.tres")


func test_stats_grow_with_level_and_shrink_below() -> void:
	var base: StatBlock = SPIDER.stats
	var same: StatBlock = EnemyScaling.stats(base, 2, 2)
	assert_eq(same.max_hp, base.max_hp)
	assert_ne(same, base, "always a copy")
	var higher: StatBlock = EnemyScaling.stats(base, 2, 4)
	assert_eq(higher.max_hp, roundi(base.max_hp * 1.4))
	assert_gte(higher.attack, base.attack)
	var lower: StatBlock = EnemyScaling.stats(base, 2, -10)
	assert_eq(lower.max_hp, roundi(base.max_hp * 0.5), "never below half")


func test_xp_follows_level_and_gap() -> void:
	assert_eq(EnemyScaling.xp(4, 2, 2, 1), 4, "even fight")
	assert_eq(EnemyScaling.xp(4, 2, 4, 4), 6, "+25% per level above base")
	assert_eq(EnemyScaling.xp(10, 2, 2, 5), 6, "3 levels below you: 60%")
	assert_eq(EnemyScaling.xp(10, 2, 2, 6), 3, "4 below: 30%")
	assert_eq(EnemyScaling.xp(10, 2, 2, 9), 1, "grey: 10%")
	assert_eq(EnemyScaling.xp(1, 1, 1, 30), 1, "never zero")


func test_enemies_have_base_levels() -> void:
	assert_eq(SPIDER.level, 2)
	assert_eq((load("res://data/enemies/dewling.tres") as EnemyData).level, 1)
	assert_eq((load("res://data/enemies/hollow_warden.tres") as EnemyData).level, 6)
