class_name ItemSlotButton
extends Button
## One focusable inventory cell: draws the stack's icon, rarity border, count,
## and a highlight when focused. Emits `alt_pressed` on right-click.

signal alt_pressed

const SIZE: Vector2 = Vector2(20, 20)

var stack: ItemStack:
	set(value):
		stack = value
		queue_redraw()


func _init() -> void:
	custom_minimum_size = SIZE
	focus_mode = Control.FOCUS_ALL
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	for state: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled"]:
		add_theme_stylebox_override(state, empty)
	mouse_entered.connect(grab_focus)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func _gui_input(event: InputEvent) -> void:
	var mouse: InputEventMouseButton = event as InputEventMouseButton
	if mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_RIGHT:
		alt_pressed.emit()
		accept_event()


func _draw() -> void:
	BookArt.slot(self, Vector2.ZERO, stack, has_focus())
