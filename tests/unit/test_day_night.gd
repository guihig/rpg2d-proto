extends GutTest
## Day and night (open world phase 7): the world clock's hours and daylight,
## the sky color, camps at night and night-only herbs.

const WARRIOR: ClassData = preload("res://data/classes/warrior.tres")
const MOONPETAL_NODE: GatherData = preload("res://data/gathering/moonpetal.tres")
const SUNLEAF_NODE: GatherData = preload("res://data/gathering/sunleaf.tres")
const WISP: PackedScene = preload("res://src/entities/enemies/wisp.tscn")

var clock: WorldClock


func before_each() -> void:
	clock = WorldClock.new()
	GameState.new_character(&"warrior")


func test_a_new_day_starts_at_six_in_the_morning() -> void:
	assert_almost_eq(clock.hour(), 6.0, 0.001)
	assert_eq(clock.hour_text(), "06:00")
	assert_false(clock.is_night(), "dawn is not night")
	clock.advance(WorldClock.DAY_LENGTH / 24.0 * 6.5)
	assert_eq(clock.hour_text(), "12:30")
	assert_eq(clock.text(), "Day 1 · 12:30")


func test_daylight_over_the_day() -> void:
	assert_eq(WorldClock.daylight_at(12.0), 1.0, "noon")
	assert_eq(WorldClock.daylight_at(0.0), 0.0, "midnight")
	assert_eq(WorldClock.daylight_at(23.0), 0.0)
	assert_almost_eq(WorldClock.daylight_at(19.5), 0.5, 0.001, "dusk ramps down")
	assert_almost_eq(WorldClock.daylight_at(5.5), 0.5, 0.001, "dawn ramps up")
	var night_hours: int = 0
	for hour: int in 24:
		if WorldClock.daylight_at(hour) < WorldClock.NIGHT_BELOW:
			night_hours += 1
	assert_between(night_hours, 8, 10, "about 9 hours of the 24 are night")


func test_set_hour_stays_on_the_same_day() -> void:
	clock.advance(WorldClock.DAY_LENGTH * 2.0 + 10.0)
	clock.lock(&"raid")
	clock.set_hour(22.0)
	assert_eq(clock.day(), 2)
	assert_eq(clock.hour_text(), "22:00")
	assert_true(clock.is_night())
	assert_true(clock.is_locked(&"raid"), "moving the hour keeps today's lockouts")
	clock.set_hour(3.0)
	assert_eq(clock.day(), 2, "03:00 is the end of the same day")
	assert_true(clock.is_night())


func test_the_sky_darkens_at_night() -> void:
	assert_eq(DayNight.sky_at(1.0), Color.WHITE)
	var night: Color = DayNight.sky_at(0.0)
	assert_lt(night.get_luminance(), 0.5, "night is dark")
	assert_gt(night.b, night.r, "and blue")


func test_camps_are_a_level_higher_at_night() -> void:
	var camp: Camp = Camp.new()
	camp.level = 3
	autofree(camp)
	GameState.character.clock.set_hour(12.0)
	assert_eq(camp.spawn_level(), 3)
	assert_true(camp.is_out())
	GameState.character.clock.set_hour(23.0)
	assert_eq(camp.spawn_level(), 3 + Camp.NIGHT_LEVELS)


func test_night_camps_come_out_at_night_and_leave_at_dawn() -> void:
	var camp: Camp = Camp.new()
	camp.members = [WISP, WISP]
	camp.level = 2
	camp.night_only = true
	GameState.character.clock.set_hour(12.0)
	add_child_autofree(camp)
	var player: Node2D = Node2D.new()
	player.add_to_group(Player.GROUP)
	add_child_autofree(player)
	await wait_physics_frames(20)
	assert_eq(camp.phase, Camp.Phase.ASLEEP, "asleep by day even with you close")
	GameState.character.clock.set_hour(23.0)
	assert_eq(camp.spawn_level(), 2, "night camps are tuned for the night already")
	await wait_physics_frames(20)
	assert_eq(camp.alive().size(), 2, "out at night")
	GameState.character.clock.set_hour(9.0)
	await wait_physics_frames(20)
	assert_eq(camp.phase, Camp.Phase.ASLEEP, "gone by day")
	assert_eq(camp.alive().size(), 0)


func test_moonpetals_open_only_at_night() -> void:
	var character: Character = Character.create(WARRIOR)
	character.add_skill_xp(GatherData.SKILL, XpCurve.skill_xp_for_level(2))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	assert_true(MOONPETAL_NODE.night_only)
	assert_ne(MOONPETAL_NODE.closed_region, MOONPETAL_NODE.region, "closed looks different")
	assert_eq(MOONPETAL_NODE.check(character, false), GatherData.Result.CLOSED)
	assert_eq(MOONPETAL_NODE.gather(character, rng, false), 0)
	assert_eq(MOONPETAL_NODE.check(character, true), GatherData.Result.OK)
	assert_gt(MOONPETAL_NODE.gather(character, rng, true), 0)
	assert_eq(SUNLEAF_NODE.check(character, false), GatherData.Result.OK, "sunleaf any time")
