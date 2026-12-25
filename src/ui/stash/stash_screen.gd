class_name StashScreen
extends MenuScreen
## Moves items between the bag and the stash (shared storage in town).
## Enter/click: move the stack to the other side · O/Y or Sort buttons: sort
## both sides · G or the button: bag or materials pouch · Esc: close.

## Another box than the stash in town (the camp's chest), and its name.
var shelf: Inventory
var shelf_name: String = "Stash"
var _bag: ItemGrid
var _stash: ItemGrid
var _details: RichTextLabel
## The chosen piece's set, under the stash.
var _set: RichTextLabel
var _in_pouch: bool = false
var _flip: Button


func _build(parent: Control) -> void:
	_stash = ItemGrid.scrolled(parent, Vector2(LEFT_X - 2, 20), Vector2(184, 160))
	_stash.slot_activated.connect(_move.bind(true))
	_stash.slot_focused.connect(_show.bind(true))
	_bag = ItemGrid.scrolled(parent, Vector2(RIGHT_X - 2, 20), Vector2(184, 66))
	_bag.slot_activated.connect(_move.bind(false))
	_bag.slot_focused.connect(_show.bind(false))
	for side: int in 2:
		var x: float = (LEFT_X if side == 0 else RIGHT_X) + PAGE_WIDTH - 32.0
		var sort: Button = UiTheme.small_button(parent, "Sort", Rect2(x, 3, 32, 13))
		sort.pressed.connect(_sort.bind(side == 0))
	_flip = UiTheme.small_button(parent, "Materials", POUCH_BUTTON)
	_flip.pressed.connect(func() -> void: _show_pouch(not _in_pouch))
	_details = details_box(parent, Rect2(RIGHT_X, 96, PAGE_WIDTH, 108))
	_set = details_box(parent, Rect2(LEFT_X, 156, PAGE_WIDTH, 50))


func _on_open() -> void:
	set_heading(0, shelf_name)
	_stash.bind(_stored(), 8)
	_show_pouch(false)
	_bag.focus_slot.call_deferred(0)
	hint("Enter: move   O: sort   G: materials")


func _show_pouch(pouch: bool) -> void:
	_in_pouch = pouch
	_flip.text = "Bag" if pouch else "Materials"
	set_heading(1, "Materials" if pouch else "Your bag")
	_details.text = ""
	_set.text = ""
	_bag.bind(_carried(), 8)


## What the left page shows.
func _stored() -> Inventory:
	return shelf if shelf != null else character().stash


## What the right page shows.
func _carried() -> Inventory:
	return character().inventory.pouch if _in_pouch else character().inventory


func _sort(stash: bool) -> void:
	var target: Inventory = _stored() if stash else character().inventory
	target.sort(character().class_data)
	Audio.play(&"sort")
	say("%s sorted." % (shelf_name if stash else "Bag"), Paper.DIM)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"sort_items"):
		_sort(true)
		_sort(false)
		say("%s and bag sorted." % shelf_name, Paper.DIM)
		get_viewport().set_input_as_handled()
		return
	if visible and event.is_action_pressed(&"pouch"):
		_show_pouch(not _in_pouch)
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)


## Moves the whole stack from one side to the other.
func _move(index: int, from_stash: bool) -> void:
	var source: Inventory = _stored() if from_stash else _carried()
	var target: Inventory = character().inventory if from_stash else _stored()
	var stack: ItemStack = source.slots[index]
	if stack == null:
		return
	var left: int = target.add_stack(stack)
	if left == stack.count:
		say("No room.", Paper.BAD)
		return
	if left == 0:
		source.slots[index] = null
	else:
		stack.count = left
	source.changed.emit()
	_show(index, from_stash)


func _show(index: int, from_stash: bool) -> void:
	var source: Inventory = _stored() if from_stash else _carried()
	_details.text = ItemTooltip.bbcode(source.slots[index], character(), false)
	_set.text = ItemTooltip.set_bbcode(source.slots[index], character())
