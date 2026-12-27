class_name CraftScreen
extends MenuScreen
## Crafts from a RecipeBook: recipe list on the left, what it makes and needs on
## the right. Enter/click: craft one · Esc: leave. Forges and workbenches have tabs
## (TABS; G turns to the next one), the last of which works on gear you have
## (GearBench, PatchBench).

enum Tab { WEAPONS, ARMOR, BARS, IMPROVE, BAGS, PATCH }

## Tab -> [name, width of its button].
## Each tab's word; its button is as wide as the word needs (UiTheme.small_button).
const TABS: Dictionary[Tab, Array] = {
	Tab.WEAPONS: ["Weapons", 0.0],
	Tab.ARMOR: ["Armor", 0.0],
	Tab.BARS: ["Bars", 0.0],
	Tab.IMPROVE: ["Improve", 0.0],
	Tab.BAGS: ["Bags", 0.0],
	Tab.PATCH: ["Patch", 0.0],
}
## The tabs of each craft's station; crafts that aren't here show one list.
const STATIONS: Dictionary[StringName, Array] = {
	GearWork.SKILL: [Tab.WEAPONS, Tab.ARMOR, Tab.BARS, Tab.IMPROVE],
	GearPatch.SKILL: [Tab.ARMOR, Tab.BAGS, Tab.PATCH],
}
const SOUNDS: Dictionary[StringName, StringName] = {
	&"alchemy": &"craft_brew", &"cooking": &"craft_cook", GearPatch.SKILL: &"craft_leather"
}
const TABS_Y: float = 28.0
const LIST: Rect2 = Rect2(LEFT_X, 32, PAGE_WIDTH, 160)
const FORGE_LIST: Rect2 = Rect2(LEFT_X, 44, PAGE_WIDTH, 148)

var book: RecipeBook
## The tab on show. A station opens on the one you left it at.
var tab: Tab = Tab.WEAPONS
## Craft -> the tab its station was left at.
var _left_at: Dictionary[StringName, Tab] = {}
var _recipes: Array[RecipeData] = []
var _list: VBoxContainer
var _skill: Label
var _details: RichTextLabel
var _focused: int = 0
var _tab_buttons: Dictionary[Tab, Button] = {}
var _benches: Dictionary[Tab, GearBench] = {}


func open_book(p_book: RecipeBook) -> bool:
	book = p_book
	return open()


func _build(parent: Control) -> void:
	_list = scroll_list(parent, LIST)
	_benches = {Tab.IMPROVE: GearBench.new(), Tab.PATCH: PatchBench.new()}
	for bench: GearBench in _benches.values():
		parent.add_child(bench)
		bench.setup(self, FORGE_LIST)
		bench.told.connect(say)
		bench.worked.connect(_refresh_skill)
	for i: Tab in TABS:
		var button: Button = UiTheme.small_button(
			parent, TABS[i][0], Rect2(LEFT_X, TABS_Y, TABS[i][1], 13)
		)
		button.pressed.connect(turn_to.bind(i))
		_tab_buttons[i] = button
	_skill = label("", Paper.BLUE)
	_skill.position = Vector2(LEFT_X, 19)
	parent.add_child(_skill)
	_details = details_box(parent, Rect2(RIGHT_X, 22, PAGE_WIDTH, 182))


func _on_open() -> void:
	set_heading(0, book.display_name)
	var tabs: Array = _tabs()
	var x: float = LEFT_X
	for i: Tab in _tab_buttons:
		_tab_buttons[i].visible = i in tabs
		if i in tabs:
			_tab_buttons[i].position.x = x
			x += _tab_buttons[i].size.x + 2.0
	var area: Rect2 = LIST if tabs.is_empty() else FORGE_LIST
	var scroll: ScrollContainer = _list.get_parent()
	scroll.position = area.position
	scroll.size = area.size
	turn_to(_left_at.get(book.skill, tabs[0] if not tabs.is_empty() else tab))
	say(book.greeting)


## Shows the recipes of `to`, or its bench. Stations without tabs show everything.
func turn_to(to: Tab) -> void:
	tab = to
	var tabbed: bool = not _tabs().is_empty()
	if tabbed:
		_left_at[book.skill] = tab
	var bench: GearBench = _benches.get(tab) if tabbed else null
	for i: Tab in _tab_buttons:
		var color: Color = Paper.INK if i == tab else Paper.DIM
		for state: StringName in [&"font_color", &"font_hover_color"]:
			_tab_buttons[i].add_theme_color_override(state, color)
	for other: GearBench in _benches.values():
		other.visible = other == bench
	(_list.get_parent() as Control).visible = bench == null
	_details.visible = bench == null
	_focused = 0
	_recipes = book.sorted_for(character().class_data)
	if tabbed:
		_recipes = _recipes.filter(func(r: RecipeData) -> bool: return tab_of(r) == tab)
	var verb: String = "cook one" if book.skill == &"cooking" else "make one"
	if bench != null:
		verb = "patch" if tab == Tab.PATCH else "improve"
	hint("Enter: %s   Esc: leave%s" % [verb, "   G: next list" if tabbed else ""])
	_fill()
	if bench != null:
		bench.open()


## The tab a forge or workbench shows `recipe` on.
static func tab_of(recipe: RecipeData) -> Tab:
	var gear: EquipmentData = recipe.output as EquipmentData
	if gear != null and gear.is_armor():
		return Tab.ARMOR
	if recipe.skill == GearPatch.SKILL:
		return Tab.BAGS
	return Tab.WEAPONS if gear != null or recipe.output is AmmoData else Tab.BARS


func _tabs() -> Array:
	return STATIONS.get(book.skill, [])


func _unhandled_input(event: InputEvent) -> void:
	if visible and not _tabs().is_empty() and event.is_action_pressed(&"pouch"):
		var tabs: Array = _tabs()
		turn_to(tabs[(tabs.find(tab) + 1) % tabs.size()])
		Audio.play(&"page_turn")
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)


func _fill() -> void:
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for i: int in _recipes.size():
		var button: Button = Button.new()
		button.icon = _recipes[i].output.icon
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_craft.bind(i))
		button.focus_entered.connect(_show.bind(i))
		button.mouse_entered.connect(button.grab_focus)
		_list.add_child(button)
	_refresh()
	focus_first(_list)


func _refresh_skill() -> void:
	var c: Character = character()
	var level: int = c.skill_level(book.skill)
	var xp: int = c.skill_xp[book.skill]
	_skill.text = (
		"%s %d  (%d/%d xp)"
		% [_skill_name(book.skill), level, xp, XpCurve.skill_xp_for_level(level + 1)]
	)
	set_heading(1, "Gear" if not _details.visible else "Recipe", "%d gold" % c.gold)


func _refresh() -> void:
	_refresh_skill()
	var c: Character = character()
	for i: int in _recipes.size():
		var recipe: RecipeData = _recipes[i]
		var button: Button = _list.get_child(i)
		var result: RecipeData.Result = recipe.check(c)
		var count: String = " x%d" % recipe.output_count if recipe.output_count > 1 else ""
		button.text = recipe.output.display_name + count
		if result == RecipeData.Result.LOW_SKILL:
			button.text += "  (%s %d)" % [_skill_name(recipe.skill), recipe.skill_level]
		var color: Color = Paper.INK if result == RecipeData.Result.OK else Paper.DIM.darkened(0.25)
		if result == RecipeData.Result.LOW_SKILL:
			color = Paper.DIM.lightened(0.1)
		for state: StringName in [&"font_color", &"font_focus_color", &"font_hover_color"]:
			button.add_theme_color_override(state, color)
	if not _recipes.is_empty():
		_show(_focused)


func _show(index: int) -> void:
	_focused = index
	var recipe: RecipeData = _recipes[index]
	var c: Character = character()
	var text: String = ItemTooltip.bbcode(ItemStack.new(recipe.output), c)
	text += "\n\n[color=%s]Needs[/color]" % Paper.DIM.to_html()
	for ingredient: RecipeIngredient in recipe.ingredients:
		var have: int = c.inventory.count_of(ingredient.item.id)
		text += _need_line(
			"%s  %d/%d" % [ingredient.item.display_name, have, ingredient.count],
			have >= ingredient.count
		)
	if recipe.gold_cost > 0:
		text += _need_line("%d gold" % recipe.gold_cost, c.gold >= recipe.gold_cost)
	var skill_ok: bool = c.skill_level(recipe.skill) >= recipe.skill_level
	text += _need_line("%s %d" % [_skill_name(recipe.skill), recipe.skill_level], skill_ok)
	var masterwork: float = recipe.masterwork_chance(c)
	if masterwork > 0.0:
		text += (
			"\n[color=%s]Masterwork chance %d%% (+1 affix)[/color]"
			% [Paper.ACCENT.to_html(), roundi(masterwork * 100.0)]
		)
	text += (
		"\n[color=%s]+%d %s xp[/color]"
		% [Paper.BLUE.to_html(), recipe.xp, _skill_name(recipe.skill)]
	)
	_details.text = text


static func _skill_name(skill: StringName) -> String:
	return Character.SKILL_NAMES.get(skill, String(skill))


func _need_line(text: String, ok: bool) -> String:
	var color: Color = Paper.GOOD if ok else Paper.BAD
	return "\n[color=%s]  %s[/color]" % [color.to_html(), text]


func _craft(index: int) -> void:
	var recipe: RecipeData = _recipes[index]
	match recipe.check(character()):
		RecipeData.Result.LOW_SKILL:
			say(
				"You need %s %d for that." % [_skill_name(recipe.skill), recipe.skill_level],
				Paper.BAD
			)
		RecipeData.Result.MISSING:
			say("You're missing materials.", Paper.BAD)
		RecipeData.Result.NO_GOLD:
			say("Not enough gold.", Paper.BAD)
		RecipeData.Result.BAG_FULL:
			say("Your bag is full.", Paper.BAD)
		RecipeData.Result.OK:
			var base_affixes: int = 0
			if recipe.output is EquipmentData:
				base_affixes = (recipe.output as EquipmentData).affix_count()
			var stack: ItemStack = recipe.craft(character(), GameState.rng)
			var masterwork: bool = stack.affixes.size() > base_affixes
			var text: String = (
				"%s %s." % ["Cooked" if stack.item is MealData else "Crafted", stack.display_name()]
			)
			if masterwork:
				text = "Masterwork! " + text
			say(text, Paper.ACCENT if masterwork else Paper.GOOD)
			Audio.play(SOUNDS.get(recipe.skill, &"craft_smith"))
			EventBus.item_crafted.emit(stack.item.id)
	_refresh()
