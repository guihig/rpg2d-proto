class_name BookTab
extends Button
## A bookmark along the top of the book. The open page's tab is paper and
## stands taller; the others are wood and turn to their page when clicked.

const SIZE: Vector2 = Vector2(60, 20)
const TOP: float = 6.0

var active: bool = false:
	set(value):
		active = value
		queue_redraw()


func _init(p_text: String = "") -> void:
	focus_mode = Control.FOCUS_NONE
	tooltip_text = ""
	name = "Tab " + p_text
	set_meta(&"title", p_text)
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	for state: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled"]:
		add_theme_stylebox_override(state, empty)
	custom_minimum_size = SIZE
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)


func set_title(value: String) -> void:
	set_meta(&"title", value)
	queue_redraw()


func _draw() -> void:
	BookArt.piece(self, BookSheet.TAB_ON if active else BookSheet.TAB_OFF, Vector2.ZERO)
	var color: Color = Paper.INK
	if not active:
		color = BookArt.GOLD_RING if is_hovered() else PixelText.CREAM
	PixelText.draw(
		self,
		Vector2(30.5, 11 if active else 13),
		get_meta(&"title"),
		color,
		PixelText.Align.CENTER,
		false
	)
