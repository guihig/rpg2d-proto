class_name ZoneBanner
extends CanvasLayer
## The zone's name across the top of the screen when you walk into it
## ("Hearthmeadow · Lv 1–3"). Fades in, holds, fades out.

const HOLD: float = 2.2
const FADE: float = 0.4

var text: String = ""
var _time: float = INF
var _canvas: Control


func _ready() -> void:
	layer = 5
	_canvas = Control.new()
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_banner)
	add_child(_canvas)


func show_text(value: String) -> void:
	text = value
	_time = 0.0


func is_showing() -> bool:
	return _time < HOLD + 2.0 * FADE


func _process(delta: float) -> void:
	if is_showing():
		_time += delta
		_canvas.queue_redraw()


func _draw_banner() -> void:
	if not is_showing():
		return
	var alpha: float = clampf(minf(_time / FADE, (HOLD + 2.0 * FADE - _time) / FADE), 0.0, 1.0)
	var width: float = _canvas.size.x
	_canvas.draw_rect(Rect2(0, 56, width, 16), Color(UiTheme.BG, 0.6 * alpha))
	UiTheme.draw_text(
		_canvas,
		Vector2(0, 67),
		text,
		Color(UiTheme.ACCENT, alpha),
		UiTheme.FONT_SIZE,
		HORIZONTAL_ALIGNMENT_CENTER,
		width
	)
