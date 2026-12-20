class_name ItemGrid
extends GridContainer
## Grid of ItemSlotButtons mirroring an Inventory (refreshes on `changed`).

signal slot_activated(index: int)
signal slot_alt(index: int)
signal slot_focused(index: int)

var inventory: Inventory
var _buttons: Array[ItemSlotButton] = []


func _init() -> void:
	columns = 8
	add_theme_constant_override(&"h_separation", 3)
	add_theme_constant_override(&"v_separation", 3)


func bind(p_inventory: Inventory, p_columns: int = 8) -> void:
	if inventory != null and inventory.changed.is_connected(refresh):
		inventory.changed.disconnect(refresh)
	inventory = p_inventory
	columns = p_columns
	for button: ItemSlotButton in _buttons:
		button.queue_free()
	_buttons.clear()
	for i: int in inventory.size():
		var button: ItemSlotButton = ItemSlotButton.new()
		button.pressed.connect(func() -> void: slot_activated.emit(i))
		button.alt_pressed.connect(func() -> void: slot_alt.emit(i))
		button.focus_entered.connect(func() -> void: slot_focused.emit(i))
		add_child(button)
		_buttons.append(button)
	inventory.changed.connect(refresh)
	refresh()


func refresh() -> void:
	for i: int in _buttons.size():
		_buttons[i].stack = inventory.slots[i]


func focus_slot(index: int = 0) -> void:
	if index >= 0 and index < _buttons.size():
		_buttons[index].grab_focus()


func has_focus_inside() -> bool:
	for button: ItemSlotButton in _buttons:
		if button.has_focus():
			return true
	return false
