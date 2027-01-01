class_name InventoryScreen
extends BookPage
## The hero page: gear, stats and skill levels on the left, the backpack, bags
## and the chosen item on the right. Drawn in code; invisible Buttons sit over
## each slot so keyboard, gamepad (focus navigation) and mouse all work the
## same way.
##   Enter/click/A: equip or use · X/Delete/right-click: drop
##   O/Y or the Sort button: sort + stack · B/Tab/Esc: close
##   G or the button by the heading: flip to the materials pouch (and the tools)

const SLOT_SIZE: Vector2 = BookArt.SLOT_SIZE
## The backpack (panel coordinates) shows this many rows and scrolls.
const GRID_ORIGIN: Vector2 = Vector2(RIGHT_X, 20)
const GRID_COLUMNS: int = 8
const GRID_ROWS: int = 3
const GRID_PITCH: int = 22
const BAGS_ORIGIN: Vector2 = Vector2(RIGHT_X, 89)
const SORT_RECT: Rect2 = Rect2(RIGHT_X + 148, 92, 32, 14)
const DETAILS_AT: Vector2 = Vector2(RIGHT_X, 120)
const DETAILS_LINES: int = 10
const LINE: float = 9.0
const SET_LINE: float = 8.0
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
	EquipmentData.Slot.RANGED,
	EquipmentData.Slot.ECHO,
]
## Where each gear slot sits around the hero: armor down both sides, hands and
## Echo below.
const EQUIP_AT: Array[Vector2] = [
	Vector2(28, 20),
	Vector2(28, 44),
	Vector2(28, 68),
	Vector2(142, 20),
	Vector2(142, 44),
	Vector2(142, 68),
	Vector2(49, 92),
	Vector2(73, 92),
	Vector2(97, 92),
	Vector2(121, 92),
]
## Faint letter in each empty gear slot.
const EQUIP_HINTS: Array[String] = ["H", "S", "C", "K", "L", "F", "W", "O", "R", "E"]
const PORTRAIT: Rect2 = Rect2(60, 20, 70, 68)
const STATS_Y: float = 126.0
const SKILLS_Y: float = 161.0
const SKILL_PITCH: float = 9.0
## Seconds news stays on the key line.
const NEWS_TIME: float = 3.0

var _bag_buttons: Array[Button] = []
var _equip_buttons: Dictionary[EquipmentData.Slot, Button] = {}
var _bag_slot_buttons: Array[Button] = []
var _focused_bag_slot: int = -1
var _focused_bag: int = -1
var _focused_equip: int = -1
## The pouch and the tools are on show instead of the backpack and the bags.
var _in_pouch: bool = false
var _flip: Button
## First backpack row on show.
var _top_row: int = 0
## Counts news, so only the latest one clears the key line.
var _said: int = 0


func page() -> Page:
	return Page.HERO


func open_action() -> StringName:
	return &"inventory"


func open() -> bool:
	var player: Player = _player()
	if player == null or player.health.is_dead():
		return false
	return super.open()


func _build(_parent: Control) -> void:
	_ink.draw.connect(_draw_pages)
	# The left page is full (stats and skills): news goes on the key line, for a while.
	_message.position = HINT_AT
	_message.size = Vector2(PAGE_WIDTH, 10)
	_message.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_build_buttons()


func say(text: String, color: Color = Paper.DIM) -> void:
	super.say(text, color)
	_said += 1
	_hint.visible = text == ""
	var said: int = _said
	get_tree().create_timer(NEWS_TIME, true).timeout.connect(
		func() -> void:
			if said == _said:
				_message.text = ""
				_hint.visible = true
	)


func _on_open() -> void:
	hint("Enter: use   X: drop   O: sort   G: materials")
	_show_pouch(false)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"sort_items"):
		_sort()
	elif visible and event.is_action_pressed(&"drop_item") and _focused_bag >= 0:
		_drop(_focused_bag)
	elif visible and event.is_action_pressed(&"pouch"):
		_show_pouch(not _in_pouch)
	else:
		super._unhandled_input(event)
		return
	get_viewport().set_input_as_handled()


## Shows the materials pouch (or the backpack again) on the right page.
func _show_pouch(pouch: bool) -> void:
	_in_pouch = pouch
	_flip.text = "Bag" if pouch else "Materials"
	_top_row = 0
	set_heading_text(character())
	_sync_buttons()
	(_bag_buttons[0] as Button).grab_focus()
	_on_focus(0, -1)


## What the grid shows: the backpack or the pouch.
func _shown() -> Inventory:
	return character().inventory.pouch if _in_pouch else character().inventory


func _gui_scroll(event: InputEvent) -> void:
	var mouse: InputEventMouseButton = event as InputEventMouseButton
	if mouse == null or not mouse.pressed:
		return
	if mouse.button_index == MOUSE_BUTTON_WHEEL_UP:
		_scroll_to(_top_row - 1)
	elif mouse.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_scroll_to(_top_row + 1)


# --- Buttons ------------------------------------------------------------


func _build_buttons() -> void:
	_add_grid_buttons(BagSlots.MAX_SIZE)
	for n: int in EQUIP_SLOTS.size():
		var slot: EquipmentData.Slot = EQUIP_SLOTS[n]
		var button: Button = _make_button(EQUIP_AT[n])
		button.pressed.connect(_activate_equip.bind(slot))
		button.focus_entered.connect(_on_focus.bind(-1, slot))
		_equip_buttons[slot] = button
	for n: int in BagSlots.COUNT:
		var button: Button = _make_button(BAGS_ORIGIN + Vector2(n * GRID_PITCH, 0))
		button.pressed.connect(_activate_bag_slot.bind(n))
		button.focus_entered.connect(_on_bag_slot_focus.bind(n))
		_bag_slot_buttons.append(button)
	UiTheme.small_button(panel, "Sort", SORT_RECT).pressed.connect(_sort)
	_flip = UiTheme.small_button(panel, "Materials", POUCH_BUTTON)
	_flip.pressed.connect(func() -> void: _show_pouch(not _in_pouch))


## Buttons over the grid, up to `count` of them (a pouch can outgrow any bag).
func _add_grid_buttons(count: int) -> void:
	for i: int in range(_bag_buttons.size(), count):
		var button: Button = _make_button(Vector2.ZERO)
		button.pressed.connect(_activate_bag.bind(i))
		button.focus_entered.connect(_on_bag_focus.bind(i))
		button.gui_input.connect(_on_bag_gui_input.bind(i))
		_bag_buttons.append(button)


func _make_button(at: Vector2) -> Button:
	var button: Button = Button.new()
	button.focus_mode = Control.FOCUS_ALL
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	for state: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled"]:
		button.add_theme_stylebox_override(state, empty)
	button.mouse_entered.connect(button.grab_focus)
	panel.add_child(button)
	button.position = at
	button.size = SLOT_SIZE
	return button


func _on_focus(bag_index: int, equip_slot: int) -> void:
	_focused_bag = bag_index
	_focused_equip = equip_slot
	_focused_bag_slot = -1
	_ink.queue_redraw()


func _on_bag_focus(index: int) -> void:
	_on_focus(index, -1)
	var row: int = index / GRID_COLUMNS
	if row < _top_row:
		_scroll_to(row)
	elif row >= _top_row + GRID_ROWS:
		_scroll_to(row - GRID_ROWS + 1)


func _on_bag_slot_focus(index: int) -> void:
	_on_focus(-1, -1)
	_focused_bag_slot = index


func _rows() -> int:
	return ceili(float(_shown().size()) / GRID_COLUMNS)


func _scroll_to(row: int) -> void:
	_top_row = clampi(row, 0, maxi(0, _rows() - GRID_ROWS))
	_sync_buttons()
	_ink.queue_redraw()


## Places the buttons for the rows on show. The row just above and just below
## keep an unseen strip of button at the edge, so the arrow keys can scroll.
func _sync_buttons() -> void:
	var size: int = _shown().size()
	_add_grid_buttons(size)
	for i: int in _bag_buttons.size():
		var row: int = i / GRID_COLUMNS - _top_row
		var button: Button = _bag_buttons[i]
		button.visible = i < size and row >= -1 and row <= GRID_ROWS
		button.position = GRID_ORIGIN + Vector2(i % GRID_COLUMNS, row) * GRID_PITCH
		button.size = SLOT_SIZE
		button.mouse_filter = Control.MOUSE_FILTER_STOP
		if row == -1 or row == GRID_ROWS:
			button.position.y = GRID_ORIGIN.y + (-1.0 if row < 0 else GRID_ROWS * GRID_PITCH - 1.0)
			button.size.y = 1
			button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _focused_bag >= size:
		_bag_buttons[size - 1].grab_focus()
	for n: int in _bag_slot_buttons.size():
		_bag_slot_buttons[n].visible = not _in_pouch or n < ToolBelt.KINDS.size()


func _on_bag_gui_input(event: InputEvent, index: int) -> void:
	var mouse: InputEventMouseButton = event as InputEventMouseButton
	if mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_RIGHT:
		_drop(index)
	_gui_scroll(event)


# --- Actions ------------------------------------------------------------


func _activate_bag(index: int) -> void:
	var player: Player = _player()
	var stack: ItemStack = _shown().slots[index]
	if stack == null:
		return
	if stack.item is AmmoData:
		player.character.nocked = stack.item.id
		Audio.play(&"equip")
		say("You shoot %ss first now." % stack.item.display_name, Paper.GOOD)
	elif stack.item is CampKitData:
		var why: String = player.camping.problem(stack.item)
		if why != "":
			say(why + ".", Paper.BAD)
			Audio.play(&"denied")
		else:
			close()
			player.camping.begin(stack.item)
			return
	elif _in_pouch:
		say("Forges, workbenches, cauldrons and quests take it from here.")
	elif stack.item is ToolData:
		if player.character.belt.equip_from(index):
			var quiver: bool = (stack.item as ToolData).kind == ToolBelt.QUIVER
			var news: String = "Your arrows are with your materials now."
			if not quiver:
				news = "You work with the %s now." % stack.item.display_name
			say(news, Paper.GOOD)
			Audio.play(&"equip")
	elif stack.item is BagData:
		var problem: String = player.character.bags.equip_from(index)
		if problem == "":
			Audio.play(&"equip")
			say(
				"Equipped %s (+%d slots)." % [stack.item.display_name, stack.item.slots], Paper.GOOD
			)
		else:
			say(problem, Paper.BAD)
		_sync_buttons()
	elif stack.item.is_usable():
		var dish: bool = stack.item is MealData
		if player.use_item(index):
			say("%s %s." % ["You eat the" if dish else "Used", stack.item.display_name], Paper.GOOD)
		elif dish:
			say(player.meals.problem() + ".", Paper.BAD)
	elif stack.item is EquipmentData:
		if player.character.equip_from_inventory(index):
			say("Equipped %s." % stack.display_name(), Paper.GOOD)
			Audio.play(&"equip")
		else:
			say("A %s can't use that." % player.character.class_data.display_name, Paper.BAD)
	_ink.queue_redraw()


func _activate_equip(slot: EquipmentData.Slot) -> void:
	var character: Character = _player().character
	var stack: ItemStack = character.equipped(slot)
	if stack == null:
		return
	if character.unequip(slot):
		say("Unequipped %s." % stack.display_name(), Paper.DIM)
		Audio.play(&"unequip")
	else:
		say("Bag is full.", Paper.BAD)
	_ink.queue_redraw()


func _activate_bag_slot(index: int) -> void:
	if _in_pouch:
		say("Use a better tool from your bag to swap it.")
		return
	var bags: BagSlots = _player().character.bags
	var bag: BagData = bags.bag(index)
	if bag == null:
		say("Empty bag slot: use a bag from your backpack.", Paper.DIM)
	else:
		var problem: String = bags.unequip(index)
		if problem == "":
			say("Took off %s." % bag.display_name, Paper.DIM)
			Audio.play(&"unequip")
		else:
			say(problem, Paper.BAD)
		_sync_buttons()
	_ink.queue_redraw()


func _sort() -> void:
	var character: Character = _player().character
	character.inventory.sort(character.class_data)
	say("Bag and materials sorted.", Paper.DIM)
	Audio.play(&"sort")
	_ink.queue_redraw()


func _drop(index: int) -> void:
	var player: Player = _player()
	var stack: ItemStack = _shown().take(index)
	if stack == null:
		return
	var pickup: ItemPickup = PICKUP_SCENE.instantiate()
	pickup.stack = stack
	pickup.pickup_delay = 1.5
	pickup.magnet = false
	pickup.position = player.position + player.facing * 16.0
	player.get_parent().add_child(pickup)
	say("Dropped %s." % stack.display_name(), Paper.DIM)
	Audio.play(&"unequip")
	_ink.queue_redraw()


func _player() -> Player:
	return get_tree().get_first_node_in_group(Player.GROUP) as Player


# --- Drawing ------------------------------------------------------------


func _draw_pages() -> void:
	var player: Player = _player()
	if player == null:
		return
	var hero: Character = player.character
	set_heading_text(hero)
	_draw_hero(player)
	_draw_stats(player)
	var gear_set: GearSetData = ItemTooltip.set_of(_focused_stack(hero))
	if gear_set == null:
		_draw_skills(hero)
	else:
		_draw_set(hero, gear_set)
	_draw_bag(hero)
	_draw_details(hero)


## Headings change with the gold and the level, so they are set while drawing.
func set_heading_text(hero: Character) -> void:
	_headings[0] = [hero.class_data.display_name, "Level %d" % hero.level]
	_headings[1] = ["Materials" if _in_pouch else "Bag", "%d gold" % hero.gold]


## The hero as they look now (their gear), between the gear slots.
func _draw_hero(player: Player) -> void:
	_ink.draw_rect(PORTRAIT, Color("c9ab7a"))
	BookArt.frame(_ink, PORTRAIT, Paper.FAINT)
	var look: Texture2D = player.sprite.texture
	if look != null:
		var frame: Vector2 = Vector2(HeroSheet.W, HeroSheet.H)
		var at: Vector2 = PORTRAIT.position + Vector2((PORTRAIT.size.x - frame.x * 3.0) / 2.0, -5)
		_ink.draw_texture_rect_region(look, Rect2(at, frame * 3.0), Rect2(Vector2.ZERO, frame))
	for n: int in EQUIP_SLOTS.size():
		var slot: EquipmentData.Slot = EQUIP_SLOTS[n]
		BookArt.slot(
			_ink,
			EQUIP_AT[n],
			player.character.equipped(slot),
			_focused_equip == slot,
			EQUIP_HINTS[n]
		)


## Six stats in two columns; green when gear and talents raise them.
func _draw_stats(player: Player) -> void:
	var stats: StatsComponent = player.stats
	var base: StatBlock = player.character.stat_block()
	var rows: Array[Array] = [
		["Health", "%d / %d" % [player.health.current, player.health.max_health], 0.0],
		["Attack", _num(stats.get_stat(&"attack")), stats.get_stat(&"attack") - base.attack],
		["Defense", _num(stats.get_stat(&"defense")), stats.get_stat(&"defense") - base.defense],
		["Magic", _num(stats.get_stat(&"magic")), stats.get_stat(&"magic") - base.magic],
		[
			"Speed",
			_num(stats.get_stat(&"move_speed")),
			stats.get_stat(&"move_speed") - base.move_speed
		],
		["Crit", _crit_text(stats), 0.0],
	]
	BookArt.rule(_ink, Vector2(LEFT_X, STATS_Y - 10.0), PAGE_WIDTH)
	for i: int in rows.size():
		var at: Vector2 = Vector2(LEFT_X + (i / 3) * 96.0, STATS_Y + (i % 3) * 10.0)
		BookArt.ink(_ink, at, rows[i][0], Paper.DIM)
		var color: Color = Paper.GOOD if rows[i][2] > 0.05 else Paper.INK
		BookArt.ink(_ink, at + Vector2(84, 0), rows[i][1], color, PixelText.Align.RIGHT)


## Chance and multiplier as hits use them (`DamageCalc.CRIT_CAP`): "75% x2.2".
static func _crit_text(stats: StatsComponent) -> String:
	var chance: float = stats.get_stat(&"crit_chance")
	var times: float = stats.get_stat(&"crit_multiplier")
	times += maxf(0.0, chance - DamageCalc.CRIT_CAP)
	return "%d%% x%.1f" % [roundi(minf(chance, DamageCalc.CRIT_CAP) * 100.0), times]


## Experience, then every skill's level with its progress.
func _draw_skills(hero: Character) -> void:
	BookArt.rule(_ink, Vector2(LEFT_X, SKILLS_Y - 10.0), PAGE_WIDTH)
	var rows: Array[Array] = [
		["XP", "%d / %d" % [hero.xp, hero.xp_to_next()], float(hero.xp) / hero.xp_to_next()]
	]
	for skill: StringName in Character.SKILLS:
		var level: int = hero.skill_level(skill)
		var from: int = XpCurve.skill_xp_for_level(level)
		var to: int = XpCurve.skill_xp_for_level(level + 1)
		var ratio: float = 1.0 if to <= from else float(hero.skill_xp[skill] - from) / (to - from)
		rows.append([Character.SKILL_NAMES[skill], str(level), ratio])
	var half: int = ceili(rows.size() / 2.0)
	for i: int in rows.size():
		var at: Vector2 = Vector2(LEFT_X + (i / half) * 96.0, SKILLS_Y + (i % half) * SKILL_PITCH)
		# The progress fills the row behind its words: a bar under them would cut the
		# letters that hang below the line.
		var row: Rect2 = Rect2(at + Vector2(-1, -8), Vector2(86, SKILL_PITCH - 1))
		_ink.draw_rect(row, Color(Paper.FAINT, 0.25))
		row.size.x = roundf(row.size.x * clampf(rows[i][2], 0.0, 1.0))
		_ink.draw_rect(row, Color(Paper.GOLD if i == 0 else Paper.BLUE, 0.3))
		BookArt.ink(_ink, at, rows[i][0], Paper.DIM)
		BookArt.ink(_ink, at + Vector2(84, 0), rows[i][1], Paper.INK, PixelText.Align.RIGHT)


## In place of the skills while a piece of a set is chosen: the set's bonuses and
## its pieces (faint = not worn).
func _draw_set(hero: Character, gear_set: GearSetData) -> void:
	BookArt.rule(_ink, Vector2(LEFT_X, SKILLS_Y - 10.0), PAGE_WIDTH)
	var at: Vector2 = Vector2(LEFT_X, SKILLS_Y - 1.0)
	var lines: Array[Array] = _wrapped(ItemTooltip.set_lines(gear_set, hero), PAGE_WIDTH)
	for line: Array in lines:
		BookArt.ink(_ink, at, line[0], line[1])
		at.y += SET_LINE
	for i: int in gear_set.pieces.size():
		var piece: EquipmentData = ItemDB.get_item(gear_set.pieces[i])
		var worn: ItemStack = hero.equipped(piece.slot)
		var has: bool = worn != null and worn.item.id == piece.id
		var icon_at: Vector2 = Vector2(LEFT_X + i * 18.0, at.y - 6.0)
		_ink.draw_texture(piece.icon, icon_at, Color.WHITE if has else Color(1, 1, 1, 0.35))


func _draw_bag(hero: Character) -> void:
	var inventory: Inventory = _shown()
	var first: int = _top_row * GRID_COLUMNS
	for i: int in range(first, mini(first + GRID_ROWS * GRID_COLUMNS, inventory.size())):
		var cell: Vector2 = Vector2(i % GRID_COLUMNS, i / GRID_COLUMNS - _top_row) * GRID_PITCH
		BookArt.slot(_ink, GRID_ORIGIN + cell, inventory.slots[i], _focused_bag == i)
	var rows: int = _rows()
	if rows > GRID_ROWS:
		var track: Rect2 = Rect2(RIGHT_X + 180, GRID_ORIGIN.y, 3, GRID_ROWS * GRID_PITCH - 2)
		_ink.draw_rect(track, Color(Paper.FAINT, 0.5))
		var share: float = track.size.y / rows
		_ink.draw_rect(
			Rect2(
				track.position + Vector2(0, roundf(share * _top_row)),
				Vector2(3, roundf(share * GRID_ROWS))
			),
			Paper.DIM
		)
	var below: Array[ItemStack] = hero.bags.bags
	if _in_pouch:
		below = hero.belt.stacks()
	for n: int in below.size():
		var at: Vector2 = BAGS_ORIGIN + Vector2(n * GRID_PITCH, 0)
		BookArt.slot(_ink, at, below[n], _focused_bag_slot == n, "+")
	BookArt.ink(
		_ink,
		Vector2(RIGHT_X + 142, 102),
		"%d / %d" % [inventory.used_slots(), inventory.size()],
		Paper.DIM,
		PixelText.Align.RIGHT
	)
	BookArt.rule(_ink, Vector2(RIGHT_X, 111), PAGE_WIDTH)


func _focused_stack(hero: Character) -> ItemStack:
	if _focused_bag >= 0 and _focused_bag < _shown().size():
		return _shown().slots[_focused_bag]
	if _focused_equip >= 0:
		return hero.equipped(_focused_equip as EquipmentData.Slot)
	if _focused_bag_slot >= 0 and _in_pouch:
		return hero.belt.stacks()[_focused_bag_slot]
	if _focused_bag_slot >= 0:
		return hero.bags.bags[_focused_bag_slot]
	return null


func _draw_details(hero: Character) -> void:
	var stack: ItemStack = _focused_stack(hero)
	if stack == null:
		var text: String = "Empty slot"
		if _focused_bag_slot >= 0:
			text = "Use a bag from your backpack to put it here."
			if _in_pouch:
				text = "Use a quiver here and arrows take no bag space."
		BookArt.ink(_ink, DETAILS_AT, text, Paper.DIM)
		return
	var better: Array[Array] = []
	if _focused_bag >= 0:
		better = ItemTooltip.compare(stack, hero)
	var left: Array[Array] = _wrapped(
		ItemTooltip.lines(stack, hero.class_data), 180.0 if better.is_empty() else 98.0
	)
	_draw_lines(left, DETAILS_AT)
	_draw_lines(_wrapped(better, 78.0), DETAILS_AT + Vector2(102, 0))


func _wrapped(lines: Array[Array], width: float) -> Array[Array]:
	var result: Array[Array] = []
	for line: Array in lines:
		for part: String in UiTheme.wrap(line[0], width):
			result.append([part, line[1]])
	return result


func _draw_lines(lines: Array[Array], at: Vector2) -> void:
	for i: int in mini(lines.size(), DETAILS_LINES):
		BookArt.ink(_ink, at + Vector2(0, i * LINE), lines[i][0], lines[i][1])


func _num(value: float) -> String:
	return str(snappedf(value, 0.1)).trim_suffix(".0")
