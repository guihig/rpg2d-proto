class_name ShopScreen
extends MenuScreen
## Buy from a ShopData (left page) and sell from the bag (right page).
## Enter/click: buy or sell one · G or the button: sell from the bag or from the
## materials pouch · Esc: leave.

var shop: ShopData
var _stock_list: VBoxContainer
var _bag: ItemGrid
var _details: RichTextLabel
var _in_pouch: bool = false
var _flip: Button


func open_shop(p_shop: ShopData) -> bool:
	shop = p_shop
	return open()


func _build(parent: Control) -> void:
	_stock_list = scroll_list(parent, Rect2(LEFT_X, 22, PAGE_WIDTH, 167))
	_bag = ItemGrid.scrolled(parent, Vector2(RIGHT_X - 2, 20), Vector2(184, 66))
	_bag.slot_activated.connect(_sell)
	_bag.slot_focused.connect(_on_bag_focus)
	_flip = UiTheme.small_button(parent, "Materials", POUCH_BUTTON)
	_flip.pressed.connect(func() -> void: _show_pouch(not _in_pouch))
	_details = details_box(parent, Rect2(RIGHT_X, 96, PAGE_WIDTH, 108))


func _on_open() -> void:
	set_heading(0, shop.display_name)
	_show_pouch(false)
	for child: Node in _stock_list.get_children():
		child.queue_free()
	for i: int in shop.stock.size():
		var item: ItemData = shop.stock[i]
		var button: Button = Button.new()
		button.text = _amount(item)
		button.icon = item.icon
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_buy.bind(i))
		button.focus_entered.connect(_on_stock_focus.bind(i))
		button.mouse_entered.connect(button.grab_focus)
		_stock_list.add_child(button)
		var price: Label = label("%d gold" % shop.buy_price(item), Paper.INK)
		button.add_child(price)
		price.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		price.offset_right = -6
		price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		price.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	say(shop.greeting)
	hint("Enter: buy or sell one   G: materials   Esc: leave")
	if not shop.stock.is_empty():
		(_stock_list.get_child(-shop.stock.size()) as Button).grab_focus.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"pouch"):
		_show_pouch(not _in_pouch)
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)


func _show_pouch(pouch: bool) -> void:
	_in_pouch = pouch
	_flip.text = "Bag" if pouch else "Materials"
	_details.text = ""
	_bag.bind(_source())
	_refresh_gold()


## What is for sale on the right page.
func _source() -> Inventory:
	return character().inventory.pouch if _in_pouch else character().inventory


## "Plain Arrow x25" for what is sold by the bundle.
func _amount(item: ItemData) -> String:
	return "%s x%d" % [item.display_name, item.bundle] if item.bundle > 1 else item.display_name


func _refresh_gold() -> void:
	set_heading(1, "Materials" if _in_pouch else "Your bag", "%d gold" % character().gold)


func _buy(index: int) -> void:
	var item: ItemData = shop.stock[index]
	match shop.buy(character(), index):
		ShopData.Result.OK:
			say("Bought %s." % _amount(item), Paper.GOOD)
			Audio.play(&"trade")
		ShopData.Result.NO_GOLD:
			say("Not enough gold.", Paper.BAD)
		ShopData.Result.BAG_FULL:
			say("Your bag is full.", Paper.BAD)
	_refresh_gold()


func _sell(index: int) -> void:
	var stack: ItemStack = _source().slots[index]
	if stack == null:
		return
	var name: String = stack.display_name()
	if stack.item.bundle > 1:
		name += " x%d" % mini(stack.count, stack.item.bundle)
	var gold: int = ShopData.sell(character(), index, _source())
	say("Sold %s for %d gold." % [name, gold], Paper.GOOD)
	Audio.play(&"trade")
	_refresh_gold()
	_on_bag_focus(index)


func _on_stock_focus(index: int) -> void:
	_details.text = ItemTooltip.bbcode(ItemStack.new(shop.stock[index]), character())


func _on_bag_focus(index: int) -> void:
	var stack: ItemStack = _source().slots[index]
	if stack == null:
		_details.text = ""
		return
	_details.text = (
		ItemTooltip.bbcode(stack, character(), false)
		+ (
			"\n[color=#%s]Sells for %d gold[/color]"
			% [Paper.GOLD.to_html(false), ShopData.sell_price(stack)]
		)
	)
