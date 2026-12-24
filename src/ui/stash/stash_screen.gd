class_name StashScreen
extends MenuScreen
## Moves items between the bag and the stash (shared storage in town).
## Enter/click: move the stack to the other side · O/Y or Sort buttons: sort
## both sides · Esc: close.

var _bag: ItemGrid
var _stash: ItemGrid
var _details: RichTextLabel
## The chosen piece's set, under the stash.
var _set: RichTextLabel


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
	_details = details_box(parent, Rect2(RIGHT_X, 96, PAGE_WIDTH, 108))
	_set = details_box(parent, Rect2(LEFT_X, 156, PAGE_WIDTH, 50))


func _on_open() -> void:
	set_heading(0, "Stash")
	set_heading(1, "Your bag")
	_stash.bind(character().stash, 8)
	_bag.bind(character().inventory, 8)
	_bag.focus_slot.call_deferred(0)
	hint("Enter: move   O: sort   Esc: close")


func _sort(stash: bool) -> void:
	var target: Inventory = character().stash if stash else character().inventory
	target.sort(character().class_data)
	Audio.play(&"sort")
	say("%s sorted." % ("Stash" if stash else "Bag"), Paper.DIM)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"sort_items"):
		_sort(true)
		_sort(false)
		say("Stash and bag sorted.", Paper.DIM)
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
		say("No room.", Paper.BAD)
		return
	if left == 0:
		source.slots[index] = null
	else:
		stack.count = left
	source.changed.emit()
	_show(index, from_stash)


func _show(index: int, from_stash: bool) -> void:
	var source: Inventory = character().stash if from_stash else character().inventory
	_details.text = ItemTooltip.bbcode(source.slots[index], character(), false)
	_set.text = ItemTooltip.set_bbcode(source.slots[index], character())
