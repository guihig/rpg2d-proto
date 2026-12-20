class_name StashScreen
extends MenuScreen
## Moves items between the bag and the stash (shared storage in town).
## Enter/click: move the stack to the other side · O/Y or Sort buttons: sort
## both sides · Esc: close.

var _bag: ItemGrid
var _stash: ItemGrid
var _details: RichTextLabel


func _build(parent: Control) -> void:
	var title: Label = label("Stash", UiTheme.ACCENT)
	title.position = Vector2(8, 4)
	parent.add_child(title)
	var stash_label: Label = label("Stored", UiTheme.TEXT_DIM)
	stash_label.position = Vector2(8, 18)
	parent.add_child(stash_label)
	_stash = ItemGrid.new()
	_stash.position = Vector2(8, 32)
	_stash.slot_activated.connect(_move.bind(true))
	_stash.slot_focused.connect(_show.bind(true))
	parent.add_child(_stash)
	UiTheme.small_button(parent, "Sort", Rect2(158, 15, 40, 12)).pressed.connect(_sort.bind(true))

	var bag_label: Label = label("Bag", UiTheme.TEXT_DIM)
	bag_label.position = Vector2(206, 18)
	parent.add_child(bag_label)
	_bag = ItemGrid.new()
	_bag.position = Vector2(206, 32)
	_bag.slot_activated.connect(_move.bind(false))
	_bag.slot_focused.connect(_show.bind(false))
	parent.add_child(_bag)
	UiTheme.small_button(parent, "Sort", Rect2(356, 15, 40, 12)).pressed.connect(_sort.bind(false))

	_details = RichTextLabel.new()
	_details.bbcode_enabled = true
	_details.scroll_active = false
	_details.position = Vector2(206, 112)
	_details.size = Vector2(194, 90)
	_details.add_theme_font_size_override(&"normal_font_size", UiTheme.FONT_SIZE)
	parent.add_child(_details)


func _on_open() -> void:
	_stash.bind(character().stash, 8)
	_bag.bind(character().inventory, 8)
	_bag.focus_slot.call_deferred(0)
	say("Enter/click: move between bag and stash  ·  O: sort  ·  Esc: close")


func _sort(stash: bool) -> void:
	var target: Inventory = character().stash if stash else character().inventory
	target.sort(character().class_data)
	say("%s sorted." % ("Stash" if stash else "Bag"), UiTheme.TEXT_DIM)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"sort_items"):
		_sort(true)
		_sort(false)
		say("Stash and bag sorted.", UiTheme.TEXT_DIM)
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)


## Moves the whole stack from one side to the other.
func _move(index: int, from_stash: bool) -> void:
	var source: Inventory = character().stash if from_stash else character().inventory
	var target: Inventory = character().inventory if from_stash else character().stash
	var stack: ItemStack = source.slots[index]
	if stack == null:
		return
	var left: int = target.add_stack(stack)
	if left == stack.count:
		say("No room.", UiTheme.BAD)
		return
	if left == 0:
		source.slots[index] = null
	else:
		stack.count = left
	source.changed.emit()
	_show(index, from_stash)


func _show(index: int, from_stash: bool) -> void:
	var source: Inventory = character().stash if from_stash else character().inventory
	_details.text = ItemTooltip.bbcode(source.slots[index], character().class_data)
