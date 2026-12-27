class_name QuestScreen
extends BookPage
## The quest page (L): active quests on the left, the chosen one's goals, words
## and rewards on the right, and how many are finished.

var _list: VBoxContainer
var _details: RichTextLabel
var _quests: Array[QuestData] = []


func page() -> Page:
	return Page.QUESTS


func open_action() -> StringName:
	return &"quests"


func _build(parent: Control) -> void:
	_list = scroll_list(parent, Rect2(LEFT_X, 22, PAGE_WIDTH, 170))
	_details = details_box(parent, Rect2(RIGHT_X, 22, PAGE_WIDTH, 182))


func _on_open() -> void:
	var log: QuestLog = character().quests
	_quests = active_quests(character())
	set_heading(0, "Quests", "%d done" % log.done.size())
	set_heading(1, "")
	hint("Esc: close")
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_details.text = ""
	if _quests.is_empty():
		say("No quests now. Folk with a ! over their heads have work for you.")
		return
	for i: int in _quests.size():
		var button: Button = Button.new()
		button.text = _quests[i].title
		if log.is_complete(_quests[i], character().inventory):
			button.text += "   (return)"
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.focus_entered.connect(_show.bind(i))
		button.mouse_entered.connect(button.grab_focus)
		_list.add_child(button)
	(_list.get_child(0) as Button).grab_focus.call_deferred()


## Quests to turn in first, then the rest in the order they were taken.
static func active_quests(hero: Character) -> Array[QuestData]:
	var ready: Array[QuestData] = []
	var open: Array[QuestData] = []
	for id: StringName in hero.quests.active:
		var quest: QuestData = QuestDB.get_quest(id)
		if quest != null:
			(ready if hero.quests.is_complete(quest, hero.inventory) else open).append(quest)
	ready.append_array(open)
	return ready


func _show(index: int) -> void:
	var quest: QuestData = _quests[index]
	set_heading(1, quest.title)
	var parts: PackedStringArray = []
	for line: Array in describe(quest, character()):
		parts.append("[color=#%s]%s[/color]" % [(line[1] as Color).to_html(false), line[0]])
	_details.text = "\n".join(parts)


## [text, color] lines about an active quest.
static func describe(quest: QuestData, hero: Character) -> Array[Array]:
	var lines: Array[Array] = [["From %s" % quest.giver, Paper.DIM], ["", Paper.INK]]
	for i: int in quest.objectives.size():
		var goal: QuestObjective = quest.objectives[i]
		var done: int = hero.quests.progress(quest, i, hero.inventory)
		var text: String = goal.label
		if goal.kind != QuestObjective.Kind.EXPLORE or goal.count > 1:
			text += "   %d / %d" % [done, goal.count]
		lines.append([text, Paper.GOOD if done >= goal.count else Paper.INK])
	if hero.quests.is_complete(quest, hero.inventory):
		lines.append(["Return to %s" % quest.giver, Paper.GOLD])
	lines.append(["", Paper.INK])
	if not quest.offer_lines.is_empty():
		lines.append([quest.offer_lines[-1].replace("\n", " "), Paper.DIM])
		lines.append(["", Paper.INK])
	lines.append(["Reward", Paper.ACCENT])
	lines.append(["%d gold, %d XP" % [quest.reward_gold, quest.reward_xp], Paper.INK])
	for item: ItemData in quest.reward_items:
		lines.append([item.display_name, Paper.rarity(item)])
	if quest.reward_gear_rarity >= 0:
		var rarity: ItemData.Rarity = quest.reward_gear_rarity as ItemData.Rarity
		lines.append(
			["A piece of %s gear" % ItemData.RARITY_NAMES[rarity].to_lower(), Paper.RARITY[rarity]]
		)
	return lines
