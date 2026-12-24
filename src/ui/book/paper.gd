class_name Paper
extends RefCounted
## Ink colors and the Theme for menus drawn on the book's pages (the HUD and
## dark screens use UiTheme).

const INK: Color = Color("3a2620")
const DIM: Color = Color("7a5a48")
const FAINT: Color = Color("b59566")
const GOOD: Color = Color("2f7a2f")
const BAD: Color = Color("b03030")
const ACCENT: Color = Color("8e2438")
const GOLD: Color = Color("8c5518")
const BLUE: Color = Color("2f62b0")
const SPIRIT: Color = Color("1f5e66")
const RARITY: Dictionary[ItemData.Rarity, Color] = {
	ItemData.Rarity.COMMON: INK,
	ItemData.Rarity.UNCOMMON: Color("2f7a2f"),
	ItemData.Rarity.RARE: Color("2f62b0"),
	ItemData.Rarity.EPIC: Color("7a3fa8"),
	ItemData.Rarity.LEGENDARY: Color("b45a10"),
}

static var _theme: Theme


## The color of an item's name on paper.
static func rarity(item: ItemData) -> Color:
	return RARITY[item.rarity]


static func get_theme() -> Theme:
	if _theme != null:
		return _theme
	var theme: Theme = Theme.new()
	theme.default_font_size = PixelText.SMALL_SIZE
	theme.default_font = PixelText.SMALL
	for kind: StringName in [&"Button", &"LineEdit"]:
		theme.set_stylebox(&"normal", kind, BookArt.patch(BookSheet.BUTTON_PLAIN))
		theme.set_stylebox(&"hover", kind, BookArt.patch(BookSheet.BUTTON))
		theme.set_stylebox(&"pressed", kind, BookArt.patch(BookSheet.BUTTON))
		theme.set_stylebox(&"focus", kind, BookArt.patch(BookSheet.BUTTON))
		theme.set_stylebox(&"disabled", kind, BookArt.patch(BookSheet.BUTTON_PLAIN))
	theme.set_stylebox(&"focus", &"LineEdit", BookArt.patch(BookSheet.BUTTON_PLAIN))
	for state: StringName in [
		&"font_color", &"font_hover_color", &"font_focus_color", &"font_pressed_color"
	]:
		theme.set_color(state, &"Button", INK)
	theme.set_color(&"font_hover_pressed_color", &"Button", INK)
	theme.set_color(&"font_disabled_color", &"Button", DIM)
	theme.set_color(&"font_color", &"LineEdit", INK)
	theme.set_color(&"caret_color", &"LineEdit", INK)
	theme.set_color(&"font_placeholder_color", &"LineEdit", DIM)
	theme.set_color(&"font_color", &"Label", INK)
	theme.set_color(&"default_color", &"RichTextLabel", INK)
	theme.set_constant(&"line_separation", &"RichTextLabel", 1)
	theme.set_constant(&"line_spacing", &"Label", 1)
	theme.set_constant(&"separation", &"VBoxContainer", 2)
	theme.set_constant(&"separation", &"HBoxContainer", 4)
	theme.set_stylebox(&"panel", &"Panel", BookArt.patch(BookSheet.CARD))
	_theme = theme
	return theme


## Scroll lists with a slim ink bar instead of the default grey one.
static func style_scroll(scroll: ScrollContainer) -> void:
	var bar: VScrollBar = scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = 3
	bar.add_theme_stylebox_override(&"scroll", UiTheme.box(FAINT, FAINT, 0, 0.4, 0))
	for state: StringName in [&"grabber", &"grabber_highlight", &"grabber_pressed"]:
		bar.add_theme_stylebox_override(state, UiTheme.box(DIM, DIM, 0, 1.0, 0))
