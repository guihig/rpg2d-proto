extends RefCounted
## Paints assets/sprites/bosses.png (layout: BossSheet) for tools/build_bosses.gd.
## Each boss is a model of simple solids (boss_models_*.gd) put in every pose
## (boss_pose.gd) and drawn as pixels from three sides (boss_canvas.gd). Bosses
## are painted at the same time on the worker threads.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")
const MODELS: Array[GDScript] = [
	preload("res://tools/content/boss_models_burrows.gd"),
	preload("res://tools/content/boss_models_hollow.gd"),
	preload("res://tools/content/boss_models_heart.gd"),
	preload("res://tools/content/boss_models_cistern.gd"),
	preload("res://tools/content/boss_models_tombs.gd"),
	preload("res://tools/content/boss_models_belfry.gd"),
	preload("res://tools/content/boss_models_gullet.gd"),
	preload("res://tools/content/boss_models_hive.gd"),
	preload("res://tools/content/boss_models_vault.gd"),
	preload("res://tools/content/boss_models_kiln.gd"),
	preload("res://tools/content/boss_models_barrow.gd"),
	preload("res://tools/content/boss_models_hall.gd"),
	preload("res://tools/content/boss_models_breath.gd"),
	preload("res://tools/content/boss_models_winter.gd"),
]

var errors: int = 0
var _sheet: Image
var _lock: Mutex = Mutex.new()


func build(only: Array[StringName] = []) -> Image:
	PuppetRenderer.palette_color("k")  # loads the palette before the threads need it
	var cell: int = BossSheet.CELL
	_sheet = Image.create_empty(
		cell * BossSheet.COLUMNS,
		cell * BossSheet.VIEWS * BossSheet.BOSSES.size(),
		false,
		Image.FORMAT_RGBA8
	)
	var group: int = WorkerThreadPool.add_group_task(
		_paint_rows.bind(only), BossSheet.BOSSES.size() * BossSheet.VIEWS
	)
	WorkerThreadPool.wait_for_group_task_completion(group)
	return _sheet


func _paint_rows(row: int, only: Array[StringName]) -> void:
	var boss: int = row / BossSheet.VIEWS
	var id: StringName = BossSheet.BOSSES[boss]
	if not only.is_empty() and id not in only:
		return
	var cell: int = BossSheet.CELL
	var canvas: BossCanvas = BossCanvas.new(cell)
	var strip: Image = Image.create_empty(cell * BossSheet.COLUMNS, cell, false, Image.FORMAT_RGBA8)
	for anim: StringName in BossSheet.ANIMS:
		var span: Vector2i = BossSheet.ANIMS[anim]
		for i: int in span.y:
			canvas.begin(row % BossSheet.VIEWS, cell / 2 + BossSheet.GROUND[boss])
			var pose: BossPose = BossPose.of(anim, i)
			for models: GDScript in MODELS:
				if models.new().draw(id, canvas, pose):
					break
			var frame: Image = canvas.image()
			var used: Rect2i = frame.get_used_rect()
			var fits: bool = Rect2i(1, 1, cell - 2, cell - 2).encloses(used)
			if not fits:
				_fail("%s %s %d, view %d touches its edge: %s" % [id, anim, i, row % 3, used])
			strip.blit_rect(frame, Rect2i(0, 0, cell, cell), Vector2i((span.x + i) * cell, 0))
	strip = HeroSheet.outlined(strip)
	_lock.lock()
	_sheet.blit_rect(strip, Rect2i(Vector2i.ZERO, strip.get_size()), Vector2i(0, row * cell))
	_lock.unlock()


func _fail(text: String) -> void:
	_lock.lock()
	errors += 1
	_lock.unlock()
	push_error(text)
