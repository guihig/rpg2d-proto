extends GutTest
## The bullet-hell pieces of BulletPattern (walls with a door, lines at layered
## speeds) and the rules boss_tuning.gd keeps for every boss.

const Tuning = preload("res://tools/content/boss_tuning.gd")


func _ring(count: int) -> BulletPattern:
	var ring: BulletPattern = BulletPattern.new()
	ring.count = count
	ring.spread_degrees = 360.0
	return ring


func test_a_wall_leaves_a_door_where_you_stand() -> void:
	var wall: BulletPattern = _ring(24)
	wall.gap_degrees = 60.0
	var dirs: Array[Vector2] = wall.directions(Vector2.RIGHT)
	assert_between(dirs.size(), 19, 21)
	for dir: Vector2 in dirs:
		assert_gt(absf(dir.angle()), deg_to_rad(29.0), "nothing in the door")


func test_the_door_moves_each_wave() -> void:
	var wall: BulletPattern = _ring(24)
	wall.gap_degrees = 40.0
	wall.gap_drift_degrees = 90.0
	var aimed: bool = false
	for dir: Vector2 in wall.directions(Vector2.RIGHT, 1):
		aimed = aimed or absf(dir.angle()) < 0.1
	assert_true(aimed, "where the door was is closed")
	for dir: Vector2 in wall.directions(Vector2.RIGHT, 1):
		assert_gt(absf(angle_difference(dir.angle(), PI / 2.0)), deg_to_rad(19.0))


func test_lines_fire_each_direction_at_layered_speeds() -> void:
	var lines: BulletPattern = BulletPattern.new()
	lines.speed = 100.0
	lines.layers = 3
	lines.layer_speed = 0.5
	assert_eq(lines.speeds(), PackedFloat32Array([100.0, 50.0, 25.0]))
	assert_false(lines.shapes_flight())
	lines.burst_count = 6
	assert_true(lines.shapes_flight())


func test_the_offset_turns_the_whole_pattern() -> void:
	var sweep: BulletPattern = BulletPattern.new()
	sweep.aim_offset_degrees = -60.0
	assert_almost_eq(sweep.directions(Vector2.RIGHT)[0].angle(), deg_to_rad(-60.0), 0.001)


func test_every_boss_has_three_signatures() -> void:
	for file: String in DirAccess.get_files_at("res://data/enemies/"):
		var data: EnemyData = load("res://data/enemies/" + file.trim_suffix(".remap"))
		if not data is BossData:
			continue
		var boss: BossData = data
		assert_true(Tuning.SIGNATURES.has(boss.id), "%s has signatures" % boss.id)
		assert_eq(boss.extra_patterns.size(), 3, "%s" % boss.id)
		assert_eq(boss.combo.size(), 3, "%s chains" % boss.id)
		assert_gt(boss.last_stand_below, 0.0)
		var last: PackedStringArray = boss.attacks_for(boss.phase_count() - 1)
		var first: PackedStringArray = boss.attacks_for(0)
		for kind: StringName in boss.extra_patterns:
			assert_has(last, String(kind), "%s uses %s at the end" % [boss.id, kind])
			assert_true(boss.casts.has(kind), "%s names %s" % [boss.id, kind])
			assert_false(boss.casts[kind].interruptible, "a signature can't be broken")
			assert_ne(boss.extra_patterns[kind].look, &"", "%s %s has a look" % [boss.id, kind])
		var shared: int = 0
		for kind: StringName in boss.extra_patterns:
			shared += int(String(kind) in first)
		assert_eq(shared, 1, "%s starts with one signature" % boss.id)


func test_every_signature_kind_is_known() -> void:
	var kinds: Array[String] = ["wall", "volley", "sweep", "bloom", "mines", "lines", "leap"]
	for id: StringName in Tuning.SIGNATURES:
		var seen: Dictionary[String, bool] = {}
		for row: Array in Tuning.SIGNATURES[id]:
			assert_has(kinds, row[0], "%s" % id)
			assert_false(seen.has(row[0]), "%s repeats %s" % [id, row[0]])
			seen[row[0]] = true
