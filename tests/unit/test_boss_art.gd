extends GutTest
## The boss sheet (BossSheet): every boss has three sides and every animation,
## and BossAnimator shows what the fight does.

const DIR: String = "res://src/entities/enemies/boss/"

var _sheet: Image


func before_all() -> void:
	_sheet = (load(BossSheet.PATH) as Texture2D).get_image()


func _frame(boss: int, view: int, i: int) -> Image:
	var cell: int = BossSheet.CELL
	var at: Vector2i = Vector2i(i, boss * BossSheet.VIEWS + view) * cell
	return _sheet.get_region(Rect2i(at, Vector2i(cell, cell)))


func _spawn(id: StringName) -> Boss:
	var boss: Boss = (load(DIR + "%s.tscn" % id) as PackedScene).instantiate()
	add_child_autofree(boss)
	boss.set_physics_process(false)
	boss.state_machine.set_physics_process(false)
	return boss


func test_every_boss_has_three_sides() -> void:
	for boss: int in BossSheet.BOSSES.size():
		var front: PackedByteArray = _frame(boss, HeroPieces.FRONT, 0).get_data()
		var back: PackedByteArray = _frame(boss, HeroPieces.BACK, 0).get_data()
		var side: PackedByteArray = _frame(boss, HeroPieces.SIDE, 0).get_data()
		assert_ne(front, back, "%s has a back" % BossSheet.BOSSES[boss])
		assert_ne(front, side, "%s has a side" % BossSheet.BOSSES[boss])


func test_every_animation_has_its_own_drawing() -> void:
	for boss: int in BossSheet.BOSSES.size():
		for view: int in BossSheet.VIEWS:
			var seen: Array[PackedByteArray] = []
			for anim: StringName in BossSheet.ANIMS:
				var drawing: PackedByteArray = (
					_frame(boss, view, BossSheet.ANIMS[anim].x).get_data()
				)
				var id: String = "%s %s, view %d" % [BossSheet.BOSSES[boss], anim, view]
				assert_false(drawing in seen, id)
				seen.append(drawing)


func test_animations_fill_the_columns() -> void:
	var next: int = 0
	for anim: StringName in BossSheet.ANIMS:
		assert_eq(BossSheet.ANIMS[anim].x, next, anim)
		next += BossSheet.ANIMS[anim].y
	assert_eq(next, BossSheet.COLUMNS)


func test_frames_keep_inside_their_cell() -> void:
	var cell: int = BossSheet.CELL
	for boss: int in BossSheet.BOSSES.size():
		var top: int = cell
		for view: int in BossSheet.VIEWS:
			top = mini(top, _frame(boss, view, 0).get_used_rect().position.y)
		assert_eq(BossSheet.TOPS[boss], top, "TOPS of %s" % BossSheet.BOSSES[boss])


func test_every_scene_uses_its_rows() -> void:
	for row: int in BossSheet.BOSSES.size():
		var boss: Boss = _spawn(BossSheet.BOSSES[row])
		var frames: BossAnimator = boss.get_node(^"Frames")
		assert_eq(boss.sprite.texture.resource_path, BossSheet.PATH)
		assert_eq(boss.sprite.hframes, BossSheet.COLUMNS)
		assert_eq(boss.sprite.vframes, BossSheet.BOSSES.size() * BossSheet.VIEWS)
		assert_eq(frames.row_offset, row * BossSheet.VIEWS * BossSheet.COLUMNS)
		assert_eq(boss.head_y(), BossSheet.TOPS[row] - BossSheet.CELL / 2.0)


func test_it_shows_the_side_it_turns() -> void:
	var boss: Boss = _spawn(&"hollow_warden")
	var frames: BossAnimator = boss.get_node(^"Frames")
	for turn: Array in [
		[Vector2.UP, HeroPieces.BACK, false],
		[Vector2.LEFT, HeroPieces.SIDE, true],
		[Vector2.DOWN, HeroPieces.FRONT, false],
		[Vector2.RIGHT, HeroPieces.SIDE, false]
	]:
		boss.face(turn[0])
		frames._process(0.01)
		var row: int = boss.sprite.frame / BossSheet.COLUMNS
		assert_eq(row % BossSheet.VIEWS, turn[1])
		assert_eq(boss.sprite.flip_h, turn[2])


func test_it_shows_what_the_fight_does() -> void:
	var boss: Boss = _spawn(&"ashen_vow")
	var frames: BossAnimator = boss.get_node(^"Frames")
	boss.acted.emit(&"windup", 0.8)
	frames._process(0.79)
	var last: int = BossSheet.ANIMS[&"windup"].x + BossSheet.ANIMS[&"windup"].y - 1
	assert_eq(boss.sprite.frame % BossSheet.COLUMNS, last, "waits with the sword up")
	for step: Array in [
		[&"strike", &"slam"],
		[&"rear", &"rear"],
		[&"charge", &"charge"],
		[&"cast", &"cast"],
		[&"release", &"release"],
		[&"roar", &"roar"],
		[&"hurt", &"hurt"]
	]:
		boss.acted.emit(step[0], 0.5)
		frames._process(0.1)
		assert_eq(frames.playing, step[1])
	boss.acted.emit(&"idle", 0.0)
	frames._process(0.01)
	assert_eq(frames.playing, &"idle")


## Its own glow and the hero's lantern add up; a pale boss would turn white.
func test_pale_bosses_take_less_light() -> void:
	for id: StringName in [&"pale_regent", &"marrow_choir"]:
		var boss: Boss = _spawn(id)
		var glow: FlickerLight = boss.get_node(^"Glow")
		var light: float = glow.strength + CaveLighting.LANTERN_ENERGY
		var share: float = (boss.sprite.material as ShaderMaterial).get_shader_parameter(
			&"light_share"
		)
		assert_lt(CaveLighting.DARK.g + light * share, 1.15, "%s keeps its colors" % id)
