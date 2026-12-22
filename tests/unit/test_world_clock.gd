extends GutTest
## WorldClock: days, the clock text, raid lockouts, and saving with Character.

const WARRIOR: ClassData = preload("res://data/classes/warrior.tres")


func test_days_and_text() -> void:
	var clock: WorldClock = WorldClock.new()
	assert_eq(clock.day(), 0)
	assert_eq(clock.text(), "Day 1 · 06:00")
	clock.advance(WorldClock.DAY_LENGTH / 4.0)
	assert_eq(clock.text(), "Day 1 · 12:00")
	clock.advance(WorldClock.DAY_LENGTH)
	assert_eq(clock.day(), 1)
	assert_eq(clock.text(), "Day 2 · 12:00")
	assert_almost_eq(clock.time_to_reset(), WorldClock.DAY_LENGTH * 0.75, 0.01)


func test_lockout_lasts_until_the_next_day() -> void:
	var clock: WorldClock = WorldClock.new()
	clock.advance(100.0)
	clock.lock(&"warden_heart")
	assert_true(clock.is_locked(&"warden_heart"))
	assert_false(clock.is_locked(&"other_raid"))
	clock.advance(clock.time_to_reset() - 1.0)
	assert_true(clock.is_locked(&"warden_heart"), "still today")
	clock.advance(2.0)
	assert_false(clock.is_locked(&"warden_heart"), "reset at dawn")


func test_saved_with_the_character() -> void:
	var character: Character = Character.create(WARRIOR)
	character.clock.advance(1500.0)
	character.clock.lock(&"warden_heart")
	var copy: Character = Character.from_dict(
		character.to_dict(), func(_id: StringName) -> ClassData: return WARRIOR
	)
	assert_almost_eq(copy.clock.time, 1500.0, 0.01)
	assert_true(copy.clock.is_locked(&"warden_heart"))
