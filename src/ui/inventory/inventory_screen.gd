class_name InventoryScreen
extends CanvasLayer
## Bag + equipment + character sheet. Pauses the game while open.
## Drawn in code; invisible Buttons sit over each slot so keyboard, gamepad
## (focus navigation) and mouse all work the same way.
##   Enter/click/A: equip or use · X/Delete/right-click: drop · I/Tab/Esc: close

const PANEL_RECT: Rect2 = Rect2(36, 18, 408, 234)
const SLOT_SIZE: Vector2 = Vector2(20, 20)
const GRID_ORIGIN: Vector2 = Vector2(196, 30)
const GRID_COLUMNS: int = 8
const GRID_PITCH: int = 24
const EQUIP_ORIGIN: Vector2 = Vector2(150, 30)
const DETAILS_RECT: Rect2 = Rect2(150, 108, 250, 118)
const PICKUP_SCENE: PackedScene = preload("res://src/items/pickup/item_pickup.tscn")
const EQUIP_SLOTS: Array[EquipmentData.Slot] = [
	EquipmentData.Slot.WEAPON, EquipmentData.Slot.OFFHAND
]

var _canvas: Control
var _bag_buttons: Array[Button] = []
var _equip_buttons: Dictionary[EquipmentData.Slot, Button] = {}
var _focused_bag: int = -1
var _focused_equip: int = -1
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
	elif visible and event.is_action_pressed(&"drop_item") and _focused_bag >= 0:
		_drop(_focused_bag)
		get_viewport().set_input_as_handled()


# --- Buttons ------------------------------------------------------------


func _build_buttons() -> void:
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	for i: int in Character.INVENTORY_SIZE:
		var cell: Vector2 = Vector2(i % GRID_COLUMNS, i / GRID_COLUMNS) * GRID_PITCH
		var button: Button = _make_button(PANEL_RECT.position + GRID_ORIGIN + cell, empty)
		button.pressed.connect(_activate_bag.bind(i))
		button.focus_entered.connect(_on_focus.bind(i, -1))
		button.gui_input.connect(_on_bag_gui_input.bind(i))
		_bag_buttons.append(button)
	for n: int in EQUIP_SLOTS.size():
		var slot: EquipmentData.Slot = EQUIP_SLOTS[n]
		var pos: Vector2 = PANEL_RECT.position + EQUIP_ORIGIN + Vector2(0, n * 36)
		var button: Button = _make_button(pos, empty)
		button.pressed.connect(_activate_equip.bind(slot))
		button.focus_entered.connect(_on_focus.bind(-1, slot))
		_equip_buttons[slot] = button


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
	_canvas.queue_redraw()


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
	if stack.item.is_usable():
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
	_draw_bag(player.character.inventory, o)
	_draw_details(player.character, o + DETAILS_RECT.position)
	UiTheme.draw_text(
		c,
		o + Vector2(8, PANEL_RECT.size.y - 6),
		"Enter/click: equip·use   X/right-click: drop   I/Esc: close",
		UiTheme.TEXT_DIM
	)


func _draw_character(player: Player, at: Vector2) -> void:
	var c: Control = _canvas
	var character: Character = player.character
	var stats: StatsComponent = player.stats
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
	for n: int in EQUIP_SLOTS.size():
		var slot: EquipmentData.Slot = EQUIP_SLOTS[n]
		var pos: Vector2 = o + EQUIP_ORIGIN + Vector2(0, n * 36)
		UiTheme.draw_text(
			_canvas, pos + Vector2(0, -2), EquipmentData.SLOT_NAMES[slot], UiTheme.TEXT_DIM
		)
		_draw_slot(pos, character.equipped(slot), _focused_equip == slot)


func _draw_bag(inventory: Inventory, o: Vector2) -> void:
	UiTheme.draw_text(
		_canvas,
		o + GRID_ORIGIN + Vector2(0, -2),
		"Bag %d/%d" % [inventory.used_slots(), inventory.size()],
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
	var p: Vector2 = at + Vector2(6, 12)
	if stack == null:
		UiTheme.draw_text(c, p, "Empty slot", UiTheme.TEXT_DIM)
	else:
		var item: ItemData = stack.item
		UiTheme.draw_text(c, p, stack.display_name(), item.get_rarity_color())
		p.y += 10
		UiTheme.draw_text(
			c, p, "%s · %s" % [item.get_rarity_name(), item.get_type_label()], UiTheme.TEXT_DIM
		)
		p.y += 12
		var equipment: EquipmentData = item as EquipmentData
		if equipment != null:
			for mod: StatModifier in equipment.modifiers:
				UiTheme.draw_text(c, p, mod.describe())
				p.y += 10
			for affix: AffixRoll in stack.affixes:
				UiTheme.draw_text(c, p, affix.describe(), UiTheme.XP)
				p.y += 10
			if not character.class_data.can_use(item):
				UiTheme.draw_text(
					c, p, "%s can't use this" % character.class_data.display_name, UiTheme.BAD
				)
				p.y += 10
		if item.heal_amount > 0:
			UiTheme.draw_text(c, p, "Heals %d HP" % item.heal_amount, UiTheme.GOOD)
			p.y += 10
		p.y += 2
		UiTheme.draw_text(c, p, item.description, UiTheme.TEXT_DIM, UiTheme.FONT_SIZE)
	if _message != "":
		UiTheme.draw_text(c, at + Vector2(6, DETAILS_RECT.size.y - 6), _message, _message_color)


func _num(value: float) -> String:
	return str(snappedf(value, 0.1)).trim_suffix(".0")
