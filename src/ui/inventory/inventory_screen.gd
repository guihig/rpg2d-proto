class_name InventoryScreen
extends CanvasLayer
## Bag + equipment + character sheet. Pauses the game while open.
## Drawn in code; invisible Buttons sit over each slot so keyboard, gamepad
## (focus navigation) and mouse all work the same way.
##   Enter/click/A: equip or use · X/Delete/right-click: drop
##   O/Y or the Sort button: sort + stack · B/Tab/Esc: close

const PANEL_RECT: Rect2 = Rect2(8, 4, 464, 262)
const SLOT_SIZE: Vector2 = Vector2(20, 20)
## Backpack grid (panel coordinates): 14 columns, as many slots as the bags give.
const GRID_ORIGIN: Vector2 = Vector2(150, 64)
const GRID_COLUMNS: int = 14
const GRID_PITCH: int = 22
## Gear (six armor slots, then weapon, off-hand, Echo) and bag slots share the
## top row.
const EQUIP_ORIGIN: Vector2 = Vector2(150, 24)
const BAGS_ORIGIN: Vector2 = Vector2(364, 24)
const DETAILS_RECT: Rect2 = Rect2(150, 156, 308, 88)
const PICKUP_SCENE: PackedScene = preload("res://src/items/pickup/item_pickup.tscn")
const EQUIP_SLOTS: Array[EquipmentData.Slot] = [
	EquipmentData.Slot.HEAD,
	EquipmentData.Slot.SHOULDERS,
	EquipmentData.Slot.CHEST,
	EquipmentData.Slot.CLOAK,
	EquipmentData.Slot.LEGS,
	EquipmentData.Slot.FEET,
	EquipmentData.Slot.WEAPON,
	EquipmentData.Slot.OFFHAND,
	EquipmentData.Slot.ECHO,
]
## Faint letter in each empty gear slot.
const EQUIP_HINTS: Array[String] = ["H", "S", "C", "K", "L", "F", "W", "O", "E"]
const EQUIP_PITCH: int = 22
## Extra space between the armor slots and the weapon slots.
const EQUIP_GAP: int = 8
## Where the character's look is shown, from the sheet's origin.
const PREVIEW_OFFSET: Vector2 = Vector2(98, 24)
const SORT_RECT: Rect2 = Rect2(410, 46, 48, 12)

var _canvas: Control
var _bag_buttons: Array[Button] = []
var _equip_buttons: Dictionary[EquipmentData.Slot, Button] = {}
var _bag_slot_buttons: Array[Button] = []
var _focused_bag_slot: int = -1
var _focused_bag: int = -1
var _focused_equip: int = -1
var _sort_button: Button
var _message: String = ""
var _message_color: Color = UiTheme.TEXT_DIM


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_canvas = Control.new()
	_canvas.theme = UiTheme.get_theme()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.draw.connect(_draw_screen)
	add_child(_canvas)
	_build_buttons()


func is_open() -> bool:
	return visible


func open() -> void:
	var player: Player = _player()
	if player == null or player.health.is_dead() or get_tree().paused:
		return
	visible = true
	get_tree().paused = true
	_message = ""
	_sync_buttons()
	(_bag_buttons[0] as Button).grab_focus()
	_canvas.queue_redraw()


func close() -> void:
	visible = false
	get_tree().paused = false
	SaveManager.save_game()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"inventory"):
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed(&"sort_items"):
		_sort()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed(&"drop_item") and _focused_bag >= 0:
		_drop(_focused_bag)
		get_viewport().set_input_as_handled()


# --- Buttons ------------------------------------------------------------


func _build_buttons() -> void:
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	for i: int in BagSlots.MAX_SIZE:
		var cell: Vector2 = Vector2(i % GRID_COLUMNS, i / GRID_COLUMNS) * GRID_PITCH
		var button: Button = _make_button(PANEL_RECT.position + GRID_ORIGIN + cell, empty)
		button.pressed.connect(_activate_bag.bind(i))
		button.focus_entered.connect(_on_focus.bind(i, -1))
		button.gui_input.connect(_on_bag_gui_input.bind(i))
		_bag_buttons.append(button)
	for n: int in EQUIP_SLOTS.size():
		var slot: EquipmentData.Slot = EQUIP_SLOTS[n]
		var button: Button = _make_button(PANEL_RECT.position + _equip_pos(n), empty)
		button.pressed.connect(_activate_equip.bind(slot))
		button.focus_entered.connect(_on_focus.bind(-1, slot))
		_equip_buttons[slot] = button
	for n: int in BagSlots.COUNT:
		var pos: Vector2 = PANEL_RECT.position + BAGS_ORIGIN + Vector2(n * EQUIP_PITCH, 0)
		var button: Button = _make_button(pos, empty)
		button.pressed.connect(_activate_bag_slot.bind(n))
		button.focus_entered.connect(_on_bag_slot_focus.bind(n))
		_bag_slot_buttons.append(button)
	_sort_button = UiTheme.small_button(
		_canvas, "Sort (O)", Rect2(PANEL_RECT.position + SORT_RECT.position, SORT_RECT.size)
	)
	_sort_button.pressed.connect(_sort)


## Gear slot `n`'s position in the panel.
func _equip_pos(n: int) -> Vector2:
	var gap: int = EQUIP_GAP if n >= EquipmentData.ARMOR_SLOTS.size() else 0
	return EQUIP_ORIGIN + Vector2(n * EQUIP_PITCH + gap, 0)


func _make_button(pos: Vector2, style: StyleBox) -> Button:
	var button: Button = Button.new()
	button.position = pos
	button.size = SLOT_SIZE
	button.focus_mode = Control.FOCUS_ALL
	for state: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled"]:
		button.add_theme_stylebox_override(state, style)
	button.mouse_entered.connect(button.grab_focus)
	_canvas.add_child(button)
	return button


func _on_focus(bag_index: int, equip_slot: int) -> void:
	_focused_bag = bag_index
	_focused_equip = equip_slot
	_focused_bag_slot = -1
	_canvas.queue_redraw()


func _on_bag_slot_focus(index: int) -> void:
	_on_focus(-1, -1)
	_focused_bag_slot = index


## Only slots the backpack actually has can be focused or clicked.
func _sync_buttons() -> void:
	var player: Player = _player()
	if player == null:
		return
	var size: int = player.character.inventory.size()
	for i: int in _bag_buttons.size():
		_bag_buttons[i].visible = i < size
	if _focused_bag >= size:
		_bag_buttons[size - 1].grab_focus()


func _on_bag_gui_input(event: InputEvent, index: int) -> void:
	var mouse: InputEventMouseButton = event as InputEventMouseButton
	if mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_RIGHT:
		_drop(index)


# --- Actions ------------------------------------------------------------


func _activate_bag(index: int) -> void:
	var player: Player = _player()
	var stack: ItemStack = player.character.inventory.slots[index]
	if stack == null:
		return
	if stack.item is BagData:
		var problem: String = player.character.bags.equip_from(index)
		if problem == "":
			_say(
				"Equipped %s (+%d slots)." % [stack.item.display_name, stack.item.slots],
				UiTheme.GOOD
			)
		else:
			_say(problem, UiTheme.BAD)
		_sync_buttons()
	elif stack.item.is_usable():
		if player.use_item(index):
			_say("Used %s." % stack.item.display_name, UiTheme.GOOD)
	elif stack.item is EquipmentData:
		if player.character.equip_from_inventory(index):
			_say("Equipped %s." % stack.display_name(), UiTheme.GOOD)
		else:
			_say("A %s can't use that." % player.character.class_data.display_name, UiTheme.BAD)
	_canvas.queue_redraw()


func _activate_equip(slot: EquipmentData.Slot) -> void:
	var character: Character = _player().character
	var stack: ItemStack = character.equipped(slot)
	if stack == null:
		return
	if character.unequip(slot):
		_say("Unequipped %s." % stack.display_name(), UiTheme.TEXT_DIM)
	else:
		_say("Bag is full.", UiTheme.BAD)
	_canvas.queue_redraw()


func _activate_bag_slot(index: int) -> void:
	var bags: BagSlots = _player().character.bags
	var bag: BagData = bags.bag(index)
	if bag == null:
		_say("Empty bag slot: use a bag from your backpack.", UiTheme.TEXT_DIM)
	else:
		var problem: String = bags.unequip(index)
		if problem == "":
			_say("Took off %s." % bag.display_name, UiTheme.TEXT_DIM)
		else:
			_say(problem, UiTheme.BAD)
		_sync_buttons()
	_canvas.queue_redraw()


func _sort() -> void:
	var character: Character = _player().character
	character.inventory.sort(character.class_data)
	_say("Bag sorted.", UiTheme.TEXT_DIM)
	_canvas.queue_redraw()


func _drop(index: int) -> void:
	var player: Player = _player()
	var stack: ItemStack = player.character.inventory.take(index)
	if stack == null:
		return
	var pickup: ItemPickup = PICKUP_SCENE.instantiate()
	pickup.stack = stack
	pickup.pickup_delay = 1.5
	pickup.magnet = false
	pickup.position = player.position + player.facing * 16.0
	player.get_parent().add_child(pickup)
	_say("Dropped %s." % stack.display_name(), UiTheme.TEXT_DIM)
	_canvas.queue_redraw()


func _say(text: String, color: Color) -> void:
	_message = text
	_message_color = color


func _player() -> Player:
	return get_tree().get_first_node_in_group(Player.GROUP) as Player


# --- Drawing ------------------------------------------------------------


func _draw_screen() -> void:
	var player: Player = _player()
	if player == null:
		return
	var c: Control = _canvas
	var o: Vector2 = PANEL_RECT.position
	c.draw_rect(Rect2(Vector2.ZERO, Vector2(480, 270)), Color(0, 0, 0, 0.55))
	c.draw_rect(PANEL_RECT, Color(UiTheme.BG, 0.96))
	c.draw_rect(PANEL_RECT, UiTheme.BORDER, false, 1.0)
	_draw_character(player, o + Vector2(8, 12))
	_draw_equipment(player.character, o)
	_draw_bag_slots(player.character.bags, o)
	_draw_bag(player.character.inventory, o)
	_draw_details(player.character, o + DETAILS_RECT.position)
	UiTheme.draw_text(
		c,
		o + Vector2(8, PANEL_RECT.size.y - 6),
		"Enter/click: equip · use · open bag   X/right-click: drop   O: sort   B/Esc: close",
		UiTheme.TEXT_DIM
	)


func _draw_character(player: Player, at: Vector2) -> void:
	var c: Control = _canvas
	var character: Character = player.character
	var stats: StatsComponent = player.stats
	# The character as they look now (their gear), first idle frame at 2×.
	var look: Texture2D = player.sprite.texture
	if look != null:
		var frame: Vector2 = Vector2(PuppetRenderer.W, PuppetRenderer.H)
		c.draw_rect(
			Rect2(at + PREVIEW_OFFSET - Vector2(2, 2), frame * 2.0 + Vector2(4, 4)), UiTheme.PANEL
		)
		c.draw_texture_rect_region(
			look, Rect2(at + PREVIEW_OFFSET, frame * 2.0), Rect2(Vector2.ZERO, frame)
		)
	UiTheme.draw_text(
		c, at, "%s  Lv %d" % [character.class_data.display_name, character.level], UiTheme.ACCENT
	)
	UiTheme.draw_bar(
		c,
		Rect2(at + Vector2(0, 5), Vector2(128, 3)),
		float(character.xp) / float(character.xp_to_next()),
		UiTheme.XP
	)
	UiTheme.draw_text(
		c,
		at + Vector2(0, 17),
		"XP %d / %d" % [character.xp, character.xp_to_next()],
		UiTheme.TEXT_DIM
	)
	UiTheme.draw_text(
		c,
		at + Vector2(0, 17),
		"%d gold" % character.gold,
		UiTheme.ACCENT,
		UiTheme.FONT_SIZE,
		HORIZONTAL_ALIGNMENT_RIGHT,
		128.0
	)
	var base: StatBlock = character.stat_block()
	var rows: Array = [
		["HP", "%d/%d" % [player.health.current, player.health.max_health], 0.0],
		["Attack", _num(stats.get_stat(&"attack")), stats.get_stat(&"attack") - base.attack],
		["Defense", _num(stats.get_stat(&"defense")), stats.get_stat(&"defense") - base.defense],
		["Magic", _num(stats.get_stat(&"magic")), stats.get_stat(&"magic") - base.magic],
		[
			"Speed",
			_num(stats.get_stat(&"move_speed")),
			stats.get_stat(&"move_speed") - base.move_speed
		],
		["Crit", "%d%%" % roundi(stats.get_stat(&"crit_chance") * 100.0), 0.0],
	]
	var y: float = 30.0
	for row: Array in rows:
		UiTheme.draw_text(c, at + Vector2(0, y), row[0], UiTheme.TEXT_DIM)
		var color: Color = UiTheme.GOOD if row[2] > 0.05 else UiTheme.TEXT
		UiTheme.draw_text(c, at + Vector2(52, y), row[1], color)
		y += 10.0
	y += 6.0
	UiTheme.draw_text(c, at + Vector2(0, y), "Skills", UiTheme.ACCENT)
	y += 10.0
	for skill: StringName in Character.SKILLS:
		var level: int = character.skill_level(skill)
		var xp: int = character.skill_xp[skill]
		var floor_xp: int = XpCurve.skill_xp_for_level(level)
		var next_xp: int = XpCurve.skill_xp_for_level(level + 1)
		var ratio: float = (
			1.0 if next_xp <= floor_xp else float(xp - floor_xp) / (next_xp - floor_xp)
		)
		UiTheme.draw_text(c, at + Vector2(0, y), Character.SKILL_NAMES[skill], UiTheme.TEXT_DIM)
		UiTheme.draw_text(c, at + Vector2(52, y), str(level))
		UiTheme.draw_bar(c, Rect2(at + Vector2(70, y - 5), Vector2(58, 3)), ratio, UiTheme.XP)
		y += 10.0


func _draw_equipment(character: Character, o: Vector2) -> void:
	UiTheme.draw_text(_canvas, o + EQUIP_ORIGIN + Vector2(0, -3), "Gear", UiTheme.TEXT_DIM)
	for n: int in EQUIP_SLOTS.size():
		var slot: EquipmentData.Slot = EQUIP_SLOTS[n]
		var pos: Vector2 = o + _equip_pos(n)
		_draw_slot(pos, character.equipped(slot), _focused_equip == slot)
		if character.equipped(slot) == null:
			_draw_slot_hint(pos, EQUIP_HINTS[n])


func _draw_bag_slots(bags: BagSlots, o: Vector2) -> void:
	UiTheme.draw_text(_canvas, o + BAGS_ORIGIN + Vector2(0, -3), "Bags", UiTheme.TEXT_DIM)
	for n: int in BagSlots.COUNT:
		var pos: Vector2 = o + BAGS_ORIGIN + Vector2(n * EQUIP_PITCH, 0)
		_draw_slot(pos, bags.bags[n], _focused_bag_slot == n)
		if bags.bags[n] == null:
			_draw_slot_hint(pos, "+")


## Faint letter in an empty slot so its purpose reads at a glance.
func _draw_slot_hint(pos: Vector2, text: String) -> void:
	UiTheme.draw_text(
		_canvas,
		pos + Vector2(0, 13),
		text,
		Color(UiTheme.TEXT_DIM, 0.4),
		UiTheme.FONT_SIZE,
		HORIZONTAL_ALIGNMENT_CENTER,
		SLOT_SIZE.x
	)


func _draw_bag(inventory: Inventory, o: Vector2) -> void:
	UiTheme.draw_text(
		_canvas,
		o + GRID_ORIGIN + Vector2(0, -2),
		"Backpack %d/%d" % [inventory.used_slots(), inventory.size()],
		UiTheme.TEXT_DIM
	)
	for i: int in inventory.size():
		var cell: Vector2 = Vector2(i % GRID_COLUMNS, i / GRID_COLUMNS) * GRID_PITCH
		_draw_slot(o + GRID_ORIGIN + cell, inventory.slots[i], _focused_bag == i)


func _draw_slot(pos: Vector2, stack: ItemStack, focused: bool) -> void:
	var c: Control = _canvas
	var rect: Rect2 = Rect2(pos, SLOT_SIZE)
	c.draw_rect(rect, UiTheme.PANEL)
	var border: Color = UiTheme.BORDER
	if stack != null:
		border = stack.item.get_rarity_color()
		c.draw_texture(stack.item.icon, pos + Vector2(2, 2))
		if stack.count > 1:
			UiTheme.draw_text(c, pos + Vector2(11, 19), str(stack.count))
	c.draw_rect(rect, border, false, 1.0)
	if focused:
		c.draw_rect(rect.grow(2), UiTheme.ACCENT, false, 1.0)


func _draw_details(character: Character, at: Vector2) -> void:
	var c: Control = _canvas
	c.draw_rect(Rect2(at, DETAILS_RECT.size), Color(UiTheme.PANEL, 0.6))
	var stack: ItemStack = null
	if _focused_bag >= 0:
		stack = character.inventory.slots[_focused_bag]
	elif _focused_equip >= 0:
		stack = character.equipped(_focused_equip as EquipmentData.Slot)
	elif _focused_bag_slot >= 0:
		stack = character.bags.bags[_focused_bag_slot]
	var p: Vector2 = at + Vector2(6, 12)
	if stack == null and _focused_bag_slot >= 0:
		UiTheme.draw_text(
			c, p, "Empty bag slot: use a bag from your backpack to add space.", UiTheme.TEXT_DIM
		)
	elif stack == null:
		UiTheme.draw_text(c, p, "Empty slot", UiTheme.TEXT_DIM)
	else:
		for line: Array in ItemTooltip.lines(stack, character.class_data):
			for part: String in UiTheme.wrap(line[0], DETAILS_RECT.size.x - 12):
				UiTheme.draw_text(c, p, part, line[1])
				p.y += 10
	if _message != "":
		UiTheme.draw_text(c, at + Vector2(6, DETAILS_RECT.size.y - 6), _message, _message_color)


func _num(value: float) -> String:
	return str(snappedf(value, 0.1)).trim_suffix(".0")
