extends RefCounted
## Paints the enemy sheets for tools/build_art.gd (layout: EnemySheet):
##   assets/sprites/enemies.png  regular enemies, from assets/_source/enemies/*.txt
##                               and the rigs in enemy_rigs.gd
##   assets/sprites/companions.png  the Ranger's hound and the Druid's treant, the same way
##   assets/sprites/bosses.png   bosses: their two atlas drawings, set in motion
##                               by moving rows (breathe, step, wind up, strike, cast)

const EnemyRigs = preload("res://tools/content/enemy_rigs.gd")
const SOURCES: Array[String] = [
	"res://assets/_source/enemies/folk.txt",
	"res://assets/_source/enemies/beasts.txt",
	"res://assets/_source/enemies/spirits.txt",
	"res://assets/_source/enemies/companions.txt",
]
## Boss poses, one per frame: [drawing (0 or 1), lean of the top (px, forward),
## crouch (px), step (which half of the feet is lifted: -1 left, 1 right), shift].
const BOSS_POSES: Array[Array] = [
	[0, 0, 0, 0, 0],
	[0, 0, 0, 0, 0],
	[1, 0, 0, 0, 0],
	[1, 0, 1, 0, 0],
	[1, 0, 0, 0, 0],
	[0, 0, 0, 0, 0],
	[0, 0, 0, 0, 0],
	[0, 1, 0, -1, 0],
	[0, 1, 0, -2, 0],
	[1, 1, 0, -1, 0],
	[1, 0, 1, 0, 0],
	[0, -1, 0, 1, 0],
	[0, -1, 0, 2, 0],
	[1, -1, 0, 1, 0],
	[1, 0, 1, 0, 0],
	[1, -3, 2, 0, -2],
	[0, 4, 0, 0, 3],
	[0, 3, 1, 0, 3],
	[1, 1, 1, 0, 1],
	[0, 0, 0, 0, 0],
	[1, -2, 1, 0, -1],
	[1, -1, 0, 0, 0],
	[0, -1, -1, 0, 0],
	[0, 0, -2, 0, 0],
	[1, 0, -1, 0, 0],
]
## Bosses drawn looking left; sheets look right, or they would walk backwards.
const DRAWN_LEFT: Array[StringName] = [&"cinder_maw"]
## Share of a boss's height that is feet or hem.
const FEET: float = 0.14

var errors: int = 0


func build_enemies() -> Image:
	for path: String in SOURCES:
		HeroPieces.add_file(path)
	return _build_rows(EnemySheet.ROWS)


## The heroes' companions (after build_enemies, which reads the pieces).
func build_companions() -> Image:
	return _build_rows(EnemySheet.COMPANIONS)


func _build_rows(rows: Array[StringName]) -> Image:
	var rigs: RefCounted = EnemyRigs.new()
	var cell: int = EnemySheet.CELL
	var columns: int = EnemySheet.FRAMES * EnemySheet.VIEWS
	var fill: Image = _blank(cell * columns, cell * rows.size())
	for row: int in rows.size():
		for column: int in columns:
			var frame: Image = rigs.frame(
				rows[row], column / EnemySheet.FRAMES, column % EnemySheet.FRAMES
			)
			var used: Rect2i = frame.get_used_rect()
			if not Rect2i(1, 1, cell - 2, cell - 2).encloses(used):
				errors += 1
				push_error("%s frame %d touches its edge: %s" % [rows[row], column, used])
			fill.blit_rect(frame, Rect2i(0, 0, cell, cell), Vector2i(column, row) * cell)
	return HeroSheet.outlined(fill)


## Bosses keep the outline of their drawings, so rows are moved, never cut.
func build_bosses(atlas: Image) -> Image:
	var cell: int = EnemySheet.BOSS_CELL
	var out: Image = _blank(cell * BOSS_POSES.size(), cell * EnemySheet.BOSSES.size())
	for row: int in EnemySheet.BOSSES.size():
		var region: Rect2i = EnemySheet.BOSSES[row][1]
		var size: Vector2i = Vector2i(region.size.x / 2, region.size.y)
		for column: int in BOSS_POSES.size():
			var pose: Array = BOSS_POSES[column]
			var at: Vector2i = region.position + Vector2i(pose[0] * size.x, 0)
			var drawing: Image = atlas.get_region(Rect2i(at, size))
			if EnemySheet.BOSSES[row][0] in DRAWN_LEFT:
				drawing.flip_x()
			var frame: Image = _boss_frame(drawing, pose, EnemySheet.BOSSES[row][2])
			out.blit_rect(frame, Rect2i(0, 0, cell, cell), Vector2i(column, row) * cell)
	return out


func _boss_frame(drawing: Image, pose: Array, sways: bool) -> Image:
	var cell: int = EnemySheet.BOSS_CELL
	var size: Vector2i = drawing.get_size()
	var frame: Image = _blank(cell, cell)
	var origin: Vector2i = (Vector2i(cell, cell) - size) / 2 + Vector2i(pose[4], 0)
	var feet: int = size.y - roundi(size.y * FEET)
	var crouch: int = pose[2]
	var half: int = size.x / 2
	# Feet first; the body is drawn over them when it crouches.
	for side: int in 2:
		var lifted: bool = signi(pose[3]) == (-1 if side == 0 else 1)
		var lift: int = absi(pose[3]) if lifted and not sways else 0
		frame.blend_rect(
			drawing,
			Rect2i(side * half, feet, half, size.y - feet),
			origin + Vector2i(side * half, feet - lift)
		)
	if sways and pose[3] != 0:
		frame.fill(Color.TRANSPARENT)
		for y: int in range(feet, size.y):
			var push: int = -pose[3] * (y - feet + 1) / (size.y - feet)
			frame.blend_rect(drawing, Rect2i(0, y, size.x, 1), origin + Vector2i(push, y))
	for gap: int in range(crouch, 0):  # rising: the lowest body row stretches
		frame.blend_rect(drawing, Rect2i(0, feet - 1, size.x, 1), origin + Vector2i(0, feet + gap))
	for y: int in feet:
		var lean: int = roundi(float(pose[1]) * (feet - y) / feet)
		frame.blend_rect(drawing, Rect2i(0, y, size.x, 1), origin + Vector2i(lean, y + crouch))
	return frame


static func _blank(width: int, height: int) -> Image:
	return Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
