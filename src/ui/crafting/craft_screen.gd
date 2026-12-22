class_name CraftScreen
extends MenuScreen
## Crafts from a RecipeBook: recipe list on the left, what it makes and needs on
## the right. Enter/click: craft one · Esc: leave.

const LIST_WIDTH: float = 170.0

var book: RecipeBook
var _recipes: Array[RecipeData] = []
var _list: VBoxContainer
var _title: Label
var _skill: Label
var _gold: Label
var _details: RichTextLabel
var _focused: int = 0


func open_book(p_book: RecipeBook) -> bool:
	book = p_book
	return open()


func _build(parent: Control) -> void:
	_title = label("", UiTheme.ACCENT)
	_title.position = Vector2(8, 4)
	parent.add_child(_title)
	_skill = label("", UiTheme.XP)
	_skill.position = Vector2(196, 4)
	parent.add_child(_skill)
	_gold = label("", Color("ffd23f"))
	_gold.position = Vector2(300, 4)
	_gold.size = Vector2(100, 12)
	_gold.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	parent.add_child(_gold)

	var list_label: Label = label("Recipes", UiTheme.TEXT_DIM)
	list_label.position = Vector2(8, 18)
	parent.add_child(list_label)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(scroll)
	scroll.position = Vector2(8, 32)
	scroll.size = Vector2(182, 170)
	_list = VBoxContainer.new()
	_list.custom_minimum_size = Vector2(LIST_WIDTH, 0)
	_list.add_theme_constant_override(&"separation", 2)
	scroll.add_child(_list)

	_details = RichTextLabel.new()
	_details.bbcode_enabled = true
	_details.scroll_active = false
	_details.position = Vector2(196, 18)
	_details.size = Vector2(204, 186)
	_details.add_theme_font_size_override(&"normal_font_size", UiTheme.FONT_SIZE)
	parent.add_child(_details)


func _on_open() -> void:
	_title.text = book.display_name
	_recipes = book.sorted_for(character().class_data)
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for i: int in _recipes.size():
		var button: Button = Button.new()
		button.icon = _recipes[i].output.icon
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(LIST_WIDTH, 20)
		button.pressed.connect(_craft.bind(i))
		button.focus_entered.connect(_show.bind(i))
		button.mouse_entered.connect(button.grab_focus)
		_list.add_child(button)
	_refresh()
	say(book.greeting)
	if not _recipes.is_empty():
		(_list.get_child(0) as Button).grab_focus.call_deferred()


func _refresh() -> void:
	var c: Character = character()
	var level: int = c.skill_level(book.skill)
	var xp: int = c.skill_xp[book.skill]
	_skill.text = (
		"%s %d  (%d/%d xp)"
		% [_skill_name(book.skill), level, xp, XpCurve.skill_xp_for_level(level + 1)]
	)
	_gold.text = "%d gold" % c.gold
	for i: int in _recipes.size():
		var recipe: RecipeData = _recipes[i]
		var button: Button = _list.get_child(i)
		var result: RecipeData.Result = recipe.check(c)
		var count: String = " x%d" % recipe.output_count if recipe.output_count > 1 else ""
		button.text = recipe.output.display_name + count
		if result == RecipeData.Result.LOW_SKILL:
			button.text += "  (%s %d)" % [_skill_name(recipe.skill), recipe.skill_level]
		var color: Color = UiTheme.TEXT if result == RecipeData.Result.OK else UiTheme.TEXT_DIM
		if result == RecipeData.Result.LOW_SKILL:
			color = UiTheme.BORDER
		for state: StringName in [&"font_color", &"font_focus_color", &"font_hover_color"]:
			button.add_theme_color_override(state, color)
	if not _recipes.is_empty():
		_show(_focused)


func _show(index: int) -> void:
	_focused = index
	var recipe: RecipeData = _recipes[index]
	var c: Character = character()
	var text: String = ItemTooltip.bbcode(ItemStack.new(recipe.output), c.class_data)
	text += "\n[color=%s]Needs[/color]" % UiTheme.TEXT_DIM.to_html()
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
			% [UiTheme.ACCENT.to_html(), roundi(masterwork * 100.0)]
		)
	text += (
		"\n[color=%s]+%d %s xp[/color]"
		% [UiTheme.XP.to_html(), recipe.xp, _skill_name(recipe.skill)]
	)
	_details.text = text


static func _skill_name(skill: StringName) -> String:
	return Character.SKILL_NAMES.get(skill, String(skill))


func _need_line(text: String, ok: bool) -> String:
	var color: Color = UiTheme.GOOD if ok else UiTheme.BAD
	return "\n[color=%s]  %s[/color]" % [color.to_html(), text]


func _craft(index: int) -> void:
	var recipe: RecipeData = _recipes[index]
	match recipe.check(character()):
		RecipeData.Result.LOW_SKILL:
			say(
				"You need %s %d for that." % [_skill_name(recipe.skill), recipe.skill_level],
				UiTheme.BAD
			)
		RecipeData.Result.MISSING:
			say("You're missing materials.", UiTheme.BAD)
		RecipeData.Result.NO_GOLD:
			say("Not enough gold.", UiTheme.BAD)
		RecipeData.Result.BAG_FULL:
			say("Your bag is full.", UiTheme.BAD)
		RecipeData.Result.OK:
			var base_affixes: int = 0
			if recipe.output is EquipmentData:
				base_affixes = (recipe.output as EquipmentData).affix_count()
			var stack: ItemStack = recipe.craft(character(), GameState.rng)
			var masterwork: bool = stack.affixes.size() > base_affixes
			var text: String = "Crafted %s." % stack.display_name()
			if masterwork:
				text = "Masterwork! " + text
			say(text, UiTheme.ACCENT if masterwork else UiTheme.GOOD)
			EventBus.item_crafted.emit(stack.item.id)
	_refresh()
