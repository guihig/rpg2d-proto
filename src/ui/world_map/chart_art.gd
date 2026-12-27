class_name ChartArt
extends RefCounted
## The sea chart's drawing: inked waves on pale sea, latitude marks, a compass rose and
## each land's little picture (assets/sprites/chart/, made by tools/build_world.gd) at
## its place from Lands.ALL. Shared by the ship's SeaChartScreen and the world map's
## zoomed-out view.

const SEA: Color = Color("a9c4b4")
const SEA_LINE: Color = Color("7fa39b")
const PAPER_LIGHT: Color = Color("f2dfb8")

var _pictures: Dictionary[StringName, Texture2D] = {}


func _init() -> void:
	for id: StringName in Lands.ALL:
		var path: String = Lands.CHART_PICTURE % id
		if ResourceLoader.exists(path):
			_pictures[id] = load(path)


## Where land `id`'s middle is on a chart drawn in `chart`.
static func at(chart: Rect2, id: StringName) -> Vector2:
	return chart.position + (Lands.ALL[Lands.known(id)].chart as Vector2)


## The size of land `id`'s picture (a stand-in box when it has none).
func picture_size(id: StringName) -> Vector2:
	return _pictures[id].get_size() if _pictures.has(id) else Vector2(20, 14)


## Where a point of land `id`'s own map picture (0..1 across it) falls on the chart.
func on_land(chart: Rect2, id: StringName, fraction: Vector2) -> Vector2:
	var size: Vector2 = picture_size(id)
	return (at(chart, id) - size / 2.0).round() + (fraction * size).floor()


## The frame, the sea, its waves and marks, and the compass.
func draw_sea(canvas: CanvasItem, chart: Rect2) -> void:
	canvas.draw_rect(chart.grow(1), Paper.INK)
	canvas.draw_rect(chart, SEA)
	for row: int in 13:
		for column: int in 11:
			var nudge: int = posmod(hash(Vector2i(column, row)), 17)
			var wave: Vector2 = chart.position + Vector2(column * 27 + nudge, 10 + row * 16)
			if posmod(hash(Vector2i(row, column)), 5) < 2 and wave.x < chart.end.x - 14:
				canvas.draw_rect(Rect2(wave, Vector2(3, 1)), SEA_LINE)
				canvas.draw_rect(Rect2(wave + Vector2(3, -1), Vector2(3, 1)), SEA_LINE)
				canvas.draw_rect(Rect2(wave + Vector2(6, 0), Vector2(3, 1)), SEA_LINE)
	for i: int in 18:
		var mark: Rect2 = Rect2(chart.position + Vector2(i * 16, 0), Vector2(8, 2))
		canvas.draw_rect(mark, Paper.DIM)
		mark.position.y = chart.end.y - 2
		canvas.draw_rect(mark, Paper.DIM)
	var rose: Vector2 = chart.position + Vector2(24, 188)
	for turn: int in 4:
		var way: Vector2 = Vector2.UP.rotated(turn * PI / 2.0)
		var side: Vector2 = way.orthogonal() * 3.0
		var point: Vector2 = rose + way * 15.0
		canvas.draw_colored_polygon([rose, rose + (way * 4.0 + side), point], Paper.INK)
		canvas.draw_colored_polygon([rose, rose + (way * 4.0 - side), point], PAPER_LIGHT)
	PixelText.draw(canvas, rose + Vector2(1, -17), "N", Paper.INK, PixelText.Align.CENTER, false)


## Land `id`'s picture. Draw every picture before any name: a name may run under the
## next land.
func draw_land(canvas: CanvasItem, chart: Rect2, id: StringName) -> void:
	if _pictures.has(id):
		var size: Vector2 = picture_size(id)
		canvas.draw_texture(_pictures[id], (at(chart, id) - size / 2.0).round())


## Land `id`'s name under its picture in `color`, without "The" to keep it short.
func draw_name(canvas: CanvasItem, chart: Rect2, id: StringName, color: Color) -> void:
	var text: Vector2 = at(chart, id) + Vector2(0, picture_size(id).y / 2.0 + 8)
	var name: String = Lands.title(id).trim_prefix("The ")
	PixelText.draw(canvas, text, name, color, PixelText.Align.CENTER)


## The fold of the book running down the middle of the page, over `rect`.
static func draw_fold(canvas: CanvasItem, middle_x: float, rect: Rect2) -> void:
	for x: int in range(-6, 7):
		var fold: float = 0.35 * pow(1.0 - absf(x) / 7.0, 1.6)
		canvas.draw_rect(
			Rect2(middle_x + x, rect.position.y, 1, rect.size.y), Color(Paper.INK, fold)
		)
