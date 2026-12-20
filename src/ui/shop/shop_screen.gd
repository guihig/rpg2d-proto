class_name ShopScreen
extends MenuScreen
## Buy from a ShopData (left list) and sell from the bag (right grid).
## Enter/click: buy or sell one · Esc: leave.

var shop: ShopData
var _stock_list: VBoxContainer
var _bag: ItemGrid
var _gold: Label
var _title: Label
var _details: RichTextLabel


func open_shop(p_shop: ShopData) -> bool:
	shop = p_shop
	return open()


func _build(parent: Control) -> void:
	_title = label("", UiTheme.ACCENT)
	_title.position = Vector2(8, 4)
	parent.add_child(_title)
	_gold = label("", Color("ffd23f"))
	_gold.position = Vector2(300, 4)
	_gold.size = Vector2(100, 12)
	_gold.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	parent.add_child(_gold)

	var buy_label: Label = label("Buy", UiTheme.TEXT_DIM)
	buy_label.position = Vector2(8, 18)
	parent.add_child(buy_label)
	# Scrolls (following focus) once the stock outgrows the panel.
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(scroll)
	scroll.position = Vector2(8, 32)
	scroll.size = Vector2(182, 170)
	_stock_list = VBoxContainer.new()
	_stock_list.custom_minimum_size = Vector2(170, 0)
	_stock_list.add_theme_constant_override(&"separation", 2)
	scroll.add_child(_stock_list)

	var sell_label: Label = label("Sell (from your bag)", UiTheme.TEXT_DIM)
	sell_label.position = Vector2(196, 18)
	parent.add_child(sell_label)
	_bag = ItemGrid.scrolled(parent, Vector2(196, 32), Vector2(204, 74))
	_bag.slot_activated.connect(_sell)
	_bag.slot_focused.connect(_on_bag_focus)

	_details = RichTextLabel.new()
	_details.bbcode_enabled = true
	_details.fit_content = true
	_details.scroll_active = false
	_details.position = Vector2(196, 112)
	_details.size = Vector2(204, 90)
	_details.add_theme_font_size_override(&"normal_font_size", UiTheme.FONT_SIZE)
	parent.add_child(_details)


func _on_open() -> void:
	_title.text = shop.display_name
	_bag.bind(character().inventory)
	for child: Node in _stock_list.get_children():
		child.queue_free()
	for i: int in shop.stock.size():
		var item: ItemData = shop.stock[i]
		var button: Button = Button.new()
		button.text = "%s  —  %dg" % [item.display_name, shop.buy_price(item)]
		button.icon = item.icon
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(170, 20)
		button.pressed.connect(_buy.bind(i))
		button.focus_entered.connect(_on_stock_focus.bind(i))
		button.mouse_entered.connect(button.grab_focus)
		_stock_list.add_child(button)
	_refresh_gold()
	say(shop.greeting)
	if not shop.stock.is_empty():
		(_stock_list.get_child(0) as Button).grab_focus.call_deferred()


func _refresh_gold() -> void:
	_gold.text = "%d gold" % character().gold


func _buy(index: int) -> void:
	var item: ItemData = shop.stock[index]
	match shop.buy(character(), index):
		ShopData.Result.OK:
			say("Bought %s." % item.display_name, UiTheme.GOOD)
		ShopData.Result.NO_GOLD:
			say("Not enough gold.", UiTheme.BAD)
		ShopData.Result.BAG_FULL:
			say("Your bag is full.", UiTheme.BAD)
	_refresh_gold()


func _sell(index: int) -> void:
	var stack: ItemStack = character().inventory.slots[index]
	if stack == null:
		return
	var name: String = stack.display_name()
	var gold: int = ShopData.sell(character(), index)
	say("Sold %s for %dg." % [name, gold], UiTheme.GOOD)
	_refresh_gold()
	_on_bag_focus(index)


func _on_stock_focus(index: int) -> void:
	var item: ItemData = shop.stock[index]
	_details.text = ItemTooltip.bbcode(ItemStack.new(item), character().class_data)


func _on_bag_focus(index: int) -> void:
	var stack: ItemStack = character().inventory.slots[index]
	if stack == null:
		_details.text = ""
		return
	_details.text = (
		ItemTooltip.bbcode(stack, character().class_data)
		+ "\n[color=#ffd23f]Sells for %dg[/color]" % ShopData.sell_price(stack)
	)
