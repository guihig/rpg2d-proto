extends GutTest
## Enemy sheets (EnemySheet): every enemy looks where it goes and moves, and
## EnemyAnimator shows what the enemy does.

const ENEMY_DIR: String = "res://src/entities/enemies/"
const BOSS_DIR: String = "res://src/entities/enemies/boss/"
const GLIDERS: Array[StringName] = [&"shade", &"marsh", &"wisp"]

var _sheet: Image
var _bosses: Image


func before_all() -> void:
	_sheet = (load(EnemySheet.PATH) as Texture2D).get_image()
	_bosses = (load(EnemySheet.BOSS_PATH) as Texture2D).get_image()


func _frame(row: int, view: int, i: int) -> Image:
	var cell: int = EnemySheet.CELL
	var at: Vector2i = Vector2i(view * EnemySheet.FRAMES + i, row) * cell
	return _sheet.get_region(Rect2i(at, Vector2i(cell, cell)))


func _boss_frame(row: int, i: int) -> Image:
	var cell: int = EnemySheet.BOSS_CELL
	return _bosses.get_region(Rect2i(Vector2i(i, row) * cell, Vector2i(cell, cell)))


func _scenes(folder: String) -> Array[String]:
	var out: Array[String] = []
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".tscn"):
			out.append(folder + file)
	return out


func _spawn(path: String) -> Enemy:
	var enemy: Enemy = (load(path) as PackedScene).instantiate()
	add_child_autofree(enemy)
	enemy.set_physics_process(false)
	enemy.state_machine.set_physics_process(false)
	return enemy


func test_every_enemy_is_drawn_from_three_sides() -> void:
	for row: int in EnemySheet.ROWS.size():
		var id: StringName = EnemySheet.ROWS[row]
		var front: PackedByteArray = _frame(row, HeroPieces.FRONT, 0).get_data()
		var back: PackedByteArray = _frame(row, HeroPieces.BACK, 0).get_data()
		var side: PackedByteArray = _frame(row, HeroPieces.SIDE, 0).get_data()
		assert_ne(front, back, "%s has a back" % id)
		assert_ne(front, side, "%s has a side" % id)


func test_every_enemy_walks_strikes_and_casts() -> void:
	for row: int in EnemySheet.ROWS.size():
		for view: int in EnemySheet.VIEWS:
			var id: String = "%s, view %d" % [EnemySheet.ROWS[row], view]
			var idle: PackedByteArray = _frame(row, view, 0).get_data()
			for i: int in [
				HeroMotion.WALK_FIRST + 2,
				HeroMotion.ATTACK_FIRST,
				HeroMotion.ATTACK_FIRST + 1,
				HeroMotion.HURT,
				EnemySheet.CAST_FIRST
			]:
				assert_ne(_frame(row, view, i).get_data(), idle, "%s, frame %d" % [id, i])


func test_frames_keep_inside_their_cell() -> void:
	for row: int in EnemySheet.ROWS.size():
		var top: int = EnemySheet.CELL
		for view: int in EnemySheet.VIEWS:
			var used: Rect2i = _frame(row, view, 0).get_used_rect()
			top = mini(top, used.position.y)
			if EnemySheet.ROWS[row] != &"bat" and EnemySheet.ROWS[row] not in GLIDERS:
				assert_eq(used.end.y, EnemySheet.FOOT + 1, "%s stands" % EnemySheet.ROWS[row])
		assert_eq(EnemySheet.TOPS[row], top, "TOPS of %s" % EnemySheet.ROWS[row])


func test_companions_are_drawn_like_enemies() -> void:
	var sheet: Image = (load(EnemySheet.COMPANION_PATH) as Texture2D).get_image()
	var cell: int = EnemySheet.CELL
	for row: int in EnemySheet.COMPANIONS.size():
		var tops: Array[int] = []
		var views: Dictionary = {}
		for view: int in EnemySheet.VIEWS:
			var at: Vector2i = Vector2i(view * EnemySheet.FRAMES, row) * cell
			var idle: Image = sheet.get_region(Rect2i(at, Vector2i(cell, cell)))
			var used: Rect2i = idle.get_used_rect()
			tops.append(used.position.y)
			views[idle.get_data()] = true
			assert_eq(used.end.y, EnemySheet.FOOT + 1, "it stands")
		assert_eq(views.size(), 3, "front, back and side")
		assert_eq(EnemySheet.COMPANION_TOPS[row], tops.min())


func test_bosses_move() -> void:
	for row: int in EnemySheet.BOSSES.size():
		var idle: PackedByteArray = _boss_frame(row, 0).get_data()
		for i: int in [
			HeroMotion.WALK_FIRST,
			HeroMotion.ATTACK_FIRST,
			HeroMotion.ATTACK_FIRST + 1,
			EnemySheet.CAST_FIRST
		]:
			assert_ne(
				_boss_frame(row, i).get_data(), idle, "%s %d" % [EnemySheet.BOSSES[row][0], i]
			)


func test_every_scene_uses_its_row() -> void:
	var rows: Array[int] = []
	for path: String in _scenes(ENEMY_DIR):
		var enemy: Enemy = _spawn(path)
		var frames: EnemyAnimator = enemy.get_node(^"Frames")
		assert_eq(enemy.sprite.texture.resource_path, EnemySheet.PATH, path)
		assert_eq(enemy.sprite.hframes, FrameAnimator.HERO_FRAMES, path)
		assert_eq(enemy.sprite.vframes, EnemySheet.ROWS.size(), path)
		rows.append(frames.row_offset / enemy.sprite.hframes)
	rows.sort()
	assert_eq(rows, Array(range(EnemySheet.ROWS.size()), TYPE_INT, &"", null), "one row each")
	for path: String in _scenes(BOSS_DIR):
		var boss: Enemy = _spawn(path)
		var row: int = boss.sprite.frame / boss.sprite.hframes
		assert_eq(boss.sprite.vframes, EnemySheet.BOSSES.size(), path)
		assert_eq(path.get_file().get_basename(), String(EnemySheet.BOSSES[row][0]))


func test_it_looks_where_it_goes() -> void:
	var enemy: Enemy = _spawn(ENEMY_DIR + "thornback_boar.tscn")
	var frames: EnemyAnimator = enemy.get_node(^"Frames")
	enemy.face(Vector2.UP)
	frames._process(0.01)
	assert_eq(frames.view, HeroPieces.BACK, "walking away shows the back")
	enemy.face(Vector2.DOWN)
	frames._process(0.01)
	assert_eq(frames.view, HeroPieces.FRONT)
	enemy.face(Vector2.LEFT)
	frames._process(0.01)
	assert_eq(frames.view, HeroPieces.SIDE)
	assert_true(enemy.sprite.flip_h, "sheets face right")


func test_it_shows_what_the_enemy_does() -> void:
	var enemy: Enemy = _spawn(ENEMY_DIR + "lampless_chanter.tscn")
	var frames: EnemyAnimator = enemy.get_node(^"Frames")
	enemy.velocity = Vector2(50, 0)
	frames._process(0.01)
	assert_eq(frames.first, HeroMotion.WALK_FIRST)
	enemy.acted.emit(&"windup", 0.5)
	frames._process(0.4)
	assert_eq(frames.first, HeroMotion.ATTACK_FIRST, "held, even while it slides")
	enemy.acted.emit(&"strike", 0.4)
	frames._process(0.3)
	assert_eq(frames.first, HeroMotion.ATTACK_FIRST + 1)
	enemy.acted.emit(&"cast", 1.0)
	frames._process(0.9)
	assert_eq(frames.first, EnemySheet.CAST_FIRST)
	enemy.acted.emit(&"idle", 0.0)
	enemy.velocity = Vector2.ZERO
	frames._process(0.01)
	assert_eq(frames.first, HeroMotion.IDLE_FIRST)


func test_top_of_the_drawing() -> void:
	var enemy: Enemy = _spawn(ENEMY_DIR + "stone_sentinel.tscn")
	var expected: float = EnemySheet.TOPS[6] - EnemySheet.CELL / 2.0 + enemy.sprite.offset.y
	assert_eq(EnemySheet.top_of(enemy.sprite), expected)
