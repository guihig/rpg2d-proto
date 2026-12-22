extends GutTest
## The living world (open world phase 8): level tag colors, resting and the
## clock skip.


func test_level_tag_colors_follow_the_xp_gap() -> void:
	assert_eq(EnemyScaling.tag_color(8, 5), EnemyScaling.TAG_RED, "3 above")
	assert_eq(EnemyScaling.tag_color(6, 5), EnemyScaling.TAG_ORANGE, "1 above")
	assert_eq(EnemyScaling.tag_color(5, 5), EnemyScaling.TAG_YELLOW, "even")
	assert_eq(EnemyScaling.tag_color(3, 5), EnemyScaling.TAG_YELLOW, "2 below: full XP")
	assert_eq(EnemyScaling.tag_color(2, 5), EnemyScaling.TAG_GREEN, "3 below: less XP")
	assert_eq(EnemyScaling.tag_color(1, 5), EnemyScaling.TAG_GREEN)
	assert_eq(EnemyScaling.tag_color(1, 6), EnemyScaling.TAG_GREY, "5 below: hardly any XP")


func test_resting_skips_to_nightfall_or_dawn() -> void:
	var clock: WorldClock = WorldClock.new()
	clock.set_hour(10.0)
	assert_eq(RestSpot.wake_hour(clock.is_night()), RestSpot.NIGHTFALL)
	clock.skip_to(RestSpot.NIGHTFALL)
	assert_eq(clock.hour_text(), "20:00")
	assert_eq(clock.day(), 0, "same day")
	assert_true(clock.is_night(), "nightfall is night")
	assert_eq(RestSpot.wake_hour(clock.is_night()), RestSpot.DAWN)
	clock.skip_to(RestSpot.DAWN)
	assert_eq(clock.hour_text(), "06:00")
	assert_eq(clock.day(), 1, "a new day")
	assert_false(clock.is_night())
