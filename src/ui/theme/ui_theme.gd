class_name UiTheme
extends RefCounted
## Shared colors + a Theme built in code (small fonts, flat boxes) for the
## 480×270 UI. Assign UiTheme.get_theme() to a UI root Control.

const BG: Color = Color("1a1c2c")
const PANEL: Color = Color("262b44")
const PANEL_LIGHT: Color = Color("333c57")
const BORDER: Color = Color("566c86")
const ACCENT: Color = Color("ffcd75")
const TEXT: Color = Color("f4f4f4")
const TEXT_DIM: Color = Color("94b0c2")
const GOOD: Color = Color("6ee06e")
const BAD: Color = Color("ef5d5d")
const HP: Color = Color("e0434b")
const XP: Color = Color("41a6f6")
const FONT_SIZE: int = 8

static var _theme: Theme


static func get_theme() -> Theme:
	if _theme != null:
		return _theme
	var theme: Theme = Theme.new()
	theme.default_font_size = FONT_SIZE
	theme.set_stylebox(&"normal", &"Button", box(PANEL, BORDER))
	theme.set_stylebox(&"hover", &"Button", box(PANEL_LIGHT, BORDER))
	theme.set_stylebox(&"pressed", &"Button", box(BG, ACCENT))
	theme.set_stylebox(&"focus", &"Button", box(Color.TRANSPARENT, ACCENT))
	theme.set_stylebox(&"disabled", &"Button", box(BG, PANEL_LIGHT))
	for state: StringName in [&"font_color", &"font_hover_color", &"font_focus_color"]:
		theme.set_color(state, &"Button", TEXT)
	theme.set_color(&"font_pressed_color", &"Button", ACCENT)
	theme.set_color(&"font_disabled_color", &"Button", TEXT_DIM)
	theme.set_stylebox(&"panel", &"Panel", box(BG, BORDER, 1, 0.94))
	theme.set_stylebox(&"panel", &"PanelContainer", box(BG, BORDER, 1, 0.94))
	theme.set_color(&"font_color", &"Label", TEXT)
	theme.set_constant(&"separation", &"VBoxContainer", 3)
	theme.set_constant(&"separation", &"HBoxContainer", 4)
	_theme = theme
	return theme


static func box(
	bg: Color, border: Color, width: int = 1, alpha: float = 1.0, padding: int = 3
) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(bg, bg.a * alpha)
	style.border_color = border
	style.set_border_width_all(width)
	style.set_content_margin_all(padding)
	return style


## Draws a labelled bar (used by HUD and menus).
static func draw_bar(
	canvas: CanvasItem, rect: Rect2, ratio: float, fill: Color, back: Color = Color(0, 0, 0, 0.5)
) -> void:
	canvas.draw_rect(rect.grow(1), Color(0.05, 0.03, 0.08))
	canvas.draw_rect(rect, back)
	canvas.draw_rect(
		Rect2(rect.position, Vector2(roundf(rect.size.x * clampf(ratio, 0.0, 1.0)), rect.size.y)),
		fill
	)


static func draw_text(
	canvas: CanvasItem,
	pos: Vector2,
	text: String,
	color: Color = TEXT,
	size: int = FONT_SIZE,
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
	width: float = -1.0
) -> void:
	canvas.draw_string(ThemeDB.fallback_font, pos, text, align, width, size, color)


## Splits text into lines that fit `width` pixels (word wrap; keeps "\n").
static func wrap(text: String, width: float, size: int = FONT_SIZE) -> PackedStringArray:
	var font: Font = ThemeDB.fallback_font
	var result: PackedStringArray = []
	for paragraph: String in text.split("\n"):
		var line: String = ""
		for word: String in paragraph.split(" "):
			var candidate: String = word if line == "" else line + " " + word
			if (
				line != ""
				and font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width
			):
				result.append(line)
				line = word
			else:
				line = candidate
		result.append(line)
	return result


## A small flat button (no padding) added to `parent` at `rect`. Size is set
## after add_child because the theme resizes a Control when it enters the tree.
static func small_button(parent: Control, text: String, rect: Rect2) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override(&"font_size", FONT_SIZE)
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_content_margin_all(0)
	var hover: StyleBoxFlat = style.duplicate()
	hover.border_color = ACCENT
	for state: StringName in [&"normal", &"focus", &"disabled"]:
		button.add_theme_stylebox_override(state, style)
	for state: StringName in [&"hover", &"pressed"]:
		button.add_theme_stylebox_override(state, hover)
	parent.add_child(button)
	button.position = rect.position
	button.size = rect.size
	return button
