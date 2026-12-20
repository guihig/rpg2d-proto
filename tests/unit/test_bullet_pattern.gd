extends GutTest


func _pattern(count: int, spread: float, rotation: float = 0.0) -> BulletPattern:
	var pattern: BulletPattern = BulletPattern.new()
	pattern.count = count
	pattern.spread_degrees = spread
	pattern.rotation_per_wave_degrees = rotation
	return pattern


func test_single_shot_goes_along_aim() -> void:
	var dirs: Array[Vector2] = _pattern(1, 0).directions(Vector2.DOWN)
	assert_eq(dirs.size(), 1)
	assert_almost_eq(dirs[0], Vector2.DOWN, Vector2.ONE * 0.001)


func test_arc_is_centered_and_includes_ends() -> void:
	var dirs: Array[Vector2] = _pattern(3, 90).directions(Vector2.RIGHT)
	assert_eq(dirs.size(), 3)
	assert_almost_eq(rad_to_deg(dirs[0].angle()), -45.0, 0.01)
	assert_almost_eq(rad_to_deg(dirs[1].angle()), 0.0, 0.01)
	assert_almost_eq(rad_to_deg(dirs[2].angle()), 45.0, 0.01)


func test_ring_has_no_duplicate_at_360() -> void:
	var dirs: Array[Vector2] = _pattern(4, 360).directions(Vector2.RIGHT)
	assert_eq(dirs.size(), 4)
	assert_almost_eq(dirs[0], Vector2.RIGHT, Vector2.ONE * 0.001)
	assert_almost_eq(dirs[2], Vector2.LEFT, Vector2.ONE * 0.001)


func test_rotation_per_wave() -> void:
	var dirs: Array[Vector2] = _pattern(1, 0, 90).directions(Vector2.RIGHT, 1)
	assert_almost_eq(dirs[0], Vector2.DOWN, Vector2.ONE * 0.001)


func test_duration() -> void:
	var pattern: BulletPattern = _pattern(1, 0)
	pattern.waves = 4
	pattern.wave_delay = 0.25
	assert_almost_eq(pattern.duration(), 0.75, 0.0001)


func test_data_patterns_load() -> void:
	for path: String in [
		"res://data/patterns/wisp_spread.tres", "res://data/patterns/wisp_ring.tres"
	]:
		var pattern: BulletPattern = load(path)
		assert_not_null(pattern, path)
		assert_gt(pattern.directions(Vector2.RIGHT).size(), 0, path)
