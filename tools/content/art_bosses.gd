extends RefCounted
## Paints assets/sprites/bosses/<id>.png (layout: BossSheet) for tools/build_bosses.gd.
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
	preload("res://tools/content/boss_models_liner.gd"),
	preload("res://tools/content/boss_models_drain.gd"),
	preload("res://tools/content/boss_models_chrysalis.gd"),
	preload("res://tools/content/boss_models_noonfall.gd"),
	preload("res://tools/content/boss_models_assembly.gd"),
	preload("res://tools/content/boss_models_firebox.gd"),
	preload("res://tools/content/boss_models_well.gd"),
	preload("res://tools/content/boss_models_eye.gd"),
	preload("res://tools/content/boss_models_loft.gd"),
	preload("res://tools/content/boss_models_nights.gd"),
	preload("res://tools/content/boss_models_gyre.gd"),
	preload("res://tools/content/boss_models_dark.gd"),
	preload("res://tools/content/boss_models_lantern.gd"),
]

var errors: int = 0
var _sheets: Dictionary[StringName, Image] = {}
var _lock: Mutex = Mutex.new()


## Paints the bosses in `only` (all of them if empty): id -> its sheet.
func build(only: Array[StringName] = []) -> Dictionary[StringName, Image]:
	PuppetRenderer.palette_color("k")  # loads the palette before the threads need it
	var ids: Array[StringName] = only if not only.is_empty() else BossSheet.BOSSES
	var size: Vector2i = Vector2i(BossSheet.COLUMNS, BossSheet.VIEWS) * BossSheet.CELL
	for id: StringName in ids:
		_sheets[id] = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var group: int = WorkerThreadPool.add_group_task(
		_paint_view.bind(ids), ids.size() * BossSheet.VIEWS
	)
	WorkerThreadPool.wait_for_group_task_completion(group)
	return _sheets


func _paint_view(row: int, ids: Array[StringName]) -> void:
	var id: StringName = ids[row / BossSheet.VIEWS]
	var view: int = row % BossSheet.VIEWS
	var ground: int = BossSheet.GROUND[BossSheet.BOSSES.find(id)]
	var cell: int = BossSheet.CELL
	var canvas: BossCanvas = BossCanvas.new(cell)
	var strip: Image = Image.create_empty(cell * BossSheet.COLUMNS, cell, false, Image.FORMAT_RGBA8)
	for anim: StringName in BossSheet.ANIMS:
		var span: Vector2i = BossSheet.ANIMS[anim]
		for i: int in span.y:
			canvas.begin(view, cell / 2 + ground)
			var pose: BossPose = BossPose.of(anim, i)
			for models: GDScript in MODELS:
				if models.new().draw(id, canvas, pose):
					break
			var frame: Image = canvas.image()
			var used: Rect2i = frame.get_used_rect()
			var fits: bool = Rect2i(1, 1, cell - 2, cell - 2).encloses(used)
			if not fits:
				_fail("%s %s %d, view %d touches its edge: %s" % [id, anim, i, view, used])
			strip.blit_rect(frame, Rect2i(0, 0, cell, cell), Vector2i((span.x + i) * cell, 0))
	strip = HeroSheet.outlined(strip)
	_lock.lock()
	_sheets[id].blit_rect(strip, Rect2i(Vector2i.ZERO, strip.get_size()), Vector2i(0, view * cell))
	_lock.unlock()


func _fail(text: String) -> void:
	_lock.lock()
	errors += 1
	_lock.unlock()
	push_error(text)
