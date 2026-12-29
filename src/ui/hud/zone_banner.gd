class_name ZoneBanner
extends CanvasLayer
## The zone's name across the top of the screen when you walk into it
## ("Hearthmeadow · Lv 1–3"). Fades in, holds, fades out.

const HOLD: float = 2.2
const FADE: float = 0.4
## Below the boss plaque.
const TEXT_Y: float = 56.0
## The band behind the name: how far past the letters, in how many steps, how dark.
const BAND_PAD: float = 24.0
const BAND_STEPS: int = 4
const BAND_ALPHA: float = 0.7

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
	# A dark band that fades at the ends, so the name reads over a busy town.
	var half: float = ceilf(PixelText.title_width(text) / 2.0) + BAND_PAD
	var middle: float = _canvas.size.x / 2.0
	for i: int in BAND_STEPS:
		var inset: float = i * BAND_PAD / BAND_STEPS
		var band: Rect2 = Rect2(middle - half + inset, TEXT_Y - 13, 2.0 * (half - inset), 17)
		_canvas.draw_rect(band, Color(0.05, 0.03, 0.08, alpha * BAND_ALPHA / BAND_STEPS))
	PixelText.draw_title(
		_canvas, Vector2(_canvas.size.x / 2.0, TEXT_Y), text, Color(HeroBar.GOLD, alpha)
	)
