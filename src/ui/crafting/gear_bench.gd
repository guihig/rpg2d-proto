class_name GearBench
extends Control
## The forge's "Improve" page: the gear you wear and carry on the left; what the
## chosen piece is, what the next step costs and its bonuses to reroll on the
## right. Enter/click on a piece improves it, on a bonus swaps that bonus for a
## gem. Rules: GearWork. The CraftScreen owns it and shows its news.

signal told(text: String, color: Color)
signal worked

const MAX_BONUSES: int = 4
const BONUS_PITCH: float = 14.0

var _screen: MenuScreen
var _list: VBoxContainer
var _details: RichTextLabel
var _bonuses: Array[Button] = []
var _gear: Array[ItemStack] = []
var _chosen: int = 0


## Builds its controls on `screen`'s two pages.
func setup(screen: MenuScreen, list_rect: Rect2) -> void:
	_screen = screen
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list = screen.scroll_list(self, list_rect)
	_details = screen.details_box(self, Rect2(MenuScreen.RIGHT_X, 22, MenuScreen.PAGE_WIDTH, 124))
	for i: int in MAX_BONUSES:
		var button: Button = Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_reroll.bind(i))
		button.mouse_entered.connect(button.grab_focus)
		add_child(button)
		button.position = Vector2(MenuScreen.RIGHT_X, 148 + i * BONUS_PITCH)
		button.size = Vector2(MenuScreen.PAGE_WIDTH, BONUS_PITCH - 1.0)
		_bonuses.append(button)


## Lists the gear again (worn first) and focuses the first piece.
func open() -> void:
	_chosen = 0
	_fill()
	if _gear.is_empty():
		_details.text = _nothing()
	_screen.focus_first(_list)


# What a bench is about; PatchBench does other work on the same pages.


func _nothing() -> String:
	return "You carry no gear to work on."


func _works_on(stack: ItemStack) -> bool:
	return GearWork.can_grow(stack)


## Whether `hero` has all it takes to work on `stack` now.
func _is_ready(hero: Character, stack: ItemStack) -> bool:
	return GearWork.check_upgrade(hero, stack) == GearWork.Result.OK


## What can be done to `stack` and what it costs, as BBCode lines.
func _offer(stack: ItemStack) -> String:
	var text: String = _cost_line("Improve to +%d" % (stack.upgrade + 1), stack, false)
	if stack.upgrade >= GearWork.MAX_UPGRADE:
		text = "[color=#%s]It can't get any better.[/color]" % Paper.ACCENT.to_html(false)
	if not stack.affixes.is_empty():
		text += "\n" + _cost_line("Swap a bonus", stack, true)
	return text


## The pieces of `stack` that can be swapped one by one.
func _swaps(stack: ItemStack) -> PackedStringArray:
	var out: PackedStringArray = []
	for affix: AffixRoll in stack.affixes:
		out.append("Swap %s" % affix.describe())
	return out


func _fill() -> void:
	var hero: Character = _screen.character()
	_gear.clear()
	for stack: ItemStack in hero.equipment.values() + hero.inventory.slots:
		if _works_on(stack):
			_gear.append(stack)
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for i: int in _gear.size():
		var button: Button = Button.new()
		button.icon = _gear[i].item.icon
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.clip_text = true
		button.pressed.connect(_improve.bind(i))
		button.focus_entered.connect(_show.bind(i))
		button.mouse_entered.connect(button.grab_focus)
		_list.add_child(button)
	_refresh()


func _refresh() -> void:
	var hero: Character = _screen.character()
	for i: int in _gear.size():
		var button: Button = _list.get_child(i)
		button.text = _gear[i].display_name()
		if _gear[i] in hero.equipment.values():
			button.text += "  (worn)"
		var ready: bool = _is_ready(hero, _gear[i])
		for state: StringName in [&"font_color", &"font_focus_color", &"font_hover_color"]:
			button.add_theme_color_override(state, Paper.INK if ready else Paper.DIM)
	_show(_chosen)


func _show(index: int) -> void:
	_chosen = index
	for button: Button in _bonuses:
		button.visible = false
	if index >= _gear.size():
		return
	var hero: Character = _screen.character()
	var stack: ItemStack = _gear[index]
	var text: String = "\n".join(ItemTooltip.colored(ItemTooltip.lines(stack, hero.class_data)))
	_details.text = text + "\n" + _offer(stack)
	var swaps: PackedStringArray = _swaps(stack)
	for i: int in mini(swaps.size(), MAX_BONUSES):
		_bonuses[i].visible = true
		_bonuses[i].text = swaps[i]


## "Improve to +2: 2/2 Steel Bar, 50 gold, Blacksmithing 3", red where it's short.
func _cost_line(what: String, stack: ItemStack, reroll: bool) -> String:
	var hero: Character = _screen.character()
	var cost: Dictionary = GearWork.reroll_cost(stack) if reroll else GearWork.upgrade_cost(stack)
	var item: ItemData = cost.item
	var have: int = hero.inventory.count_of(item.id)
	var parts: PackedStringArray = [
		_need("%d/%d %s" % [have, cost.count, item.display_name], have >= cost.count),
		_need("%d gold" % cost.gold, hero.gold >= cost.gold),
	]
	if hero.skill_level(GearWork.SKILL) < cost.level:
		parts.append(_need("%s %d" % [Character.SKILL_NAMES[GearWork.SKILL], cost.level], false))
	return "[color=#%s]%s:[/color] %s" % [Paper.DIM.to_html(false), what, ", ".join(parts)]


func _need(text: String, ok: bool) -> String:
	return "[color=#%s]%s[/color]" % [(Paper.GOOD if ok else Paper.BAD).to_html(false), text]


func _improve(index: int) -> void:
	var stack: ItemStack = _gear[index]
	var result: GearWork.Result = GearWork.upgrade(_screen.character(), stack)
	if result == GearWork.Result.OK:
		Audio.play(&"craft_smith")
		told.emit("%s is better now." % stack.display_name(), Paper.GOOD)
	else:
		_refuse(result, GearWork.upgrade_cost(stack))
	_after()


func _reroll(index: int) -> void:
	var stack: ItemStack = _gear[_chosen]
	var before: String = stack.affixes[index].describe()
	var result: GearWork.Result = GearWork.reroll(_screen.character(), stack, index, GameState.rng)
	if result == GearWork.Result.OK:
		Audio.play(&"craft_smith")
		Audio.play(&"drop_rare")
		told.emit("%s became %s." % [before, stack.affixes[index].describe()], Paper.GOOD)
	else:
		_refuse(result, GearWork.reroll_cost(stack))
	_after()


func _refuse(result: GearWork.Result, cost: Dictionary) -> void:
	var text: String = "That can't be worked on."
	match result:
		GearWork.Result.MAXED:
			text = "It can't get any better."
		GearWork.Result.LOW_SKILL:
			text = "You need %s %d for that." % [Character.SKILL_NAMES[GearWork.SKILL], cost.level]
		GearWork.Result.MISSING:
			text = "You need %d %s." % [cost.count, (cost.item as ItemData).display_name]
		GearWork.Result.NO_GOLD:
			text = "Not enough gold."
	told.emit(text, Paper.BAD)


func _after() -> void:
	_refresh()
	worked.emit()
