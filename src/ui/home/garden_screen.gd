class_name GardenScreen
extends MenuScreen
## What to plant in an empty bed: the seeds in the pouch, with what each needs and gives
## here. The rules are in Garden. Enter/click: plant · G: with or without compost · Esc: leave.

const LIST: Rect2 = Rect2(LEFT_X, 22, PAGE_WIDTH, 170)
const REASONS: Dictionary[Garden.Result, String] = {
	Garden.Result.MISSING: "You have no seeds of that left.",
	Garden.Result.LOW_SKILL: "Your Farming isn't good enough yet.",
	Garden.Result.WRONG_LAND: "It won't grow in this soil.",
	Garden.Result.TAKEN: "Something grows here already.",
}

var land: StringName
var bed: GardenBed
var _compost: bool = false
var _list: VBoxContainer
var _details: RichTextLabel
var _seeds: Array[SeedData] = []
var _focused: int = 0


func open_at(p_land: StringName, p_bed: GardenBed) -> bool:
	land = p_land
	bed = p_bed
	return open()


func _build(parent: Control) -> void:
	_list = scroll_list(parent, LIST)
	_details = details_box(parent, Rect2(RIGHT_X, 22, PAGE_WIDTH, 182))


func _on_open() -> void:
	_seeds.clear()
	for stack: ItemStack in character().inventory.pouch.slots:
		if stack != null and stack.item is SeedData and stack.item not in _seeds:
			_seeds.append(stack.item)
	_seeds.sort_custom(func(a: SeedData, b: SeedData) -> bool: return a.level < b.level)
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for i: int in _seeds.size():
		var button: Button = Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.icon = _seeds[i].icon
		button.text = (
			"%s  · %d" % [_seeds[i].display_name, character().inventory.count_of(_seeds[i].id)]
		)
		button.pressed.connect(_plant.bind(i))
		button.focus_entered.connect(_show.bind(i))
		button.mouse_entered.connect(button.grab_focus)
		var ok: bool = _check(i) == Garden.Result.OK
		for state: StringName in [&"font_color", &"font_focus_color", &"font_hover_color"]:
			button.add_theme_color_override(state, Paper.INK if ok else Paper.DIM)
		_list.add_child(button)
	_focused = clampi(_focused, 0, maxi(0, _seeds.size() - 1))
	set_heading(0, "Seeds")
	set_heading(1, "Garden bed")
	hint("Enter: plant   Esc: leave   G: compost")
	_compost = _compost and _sacks() > 0
	if _seeds.is_empty():
		_details.text = (
			"You have no seeds.\n\nThe merchants in town sell vegetable seeds."
			+ " Wild herbs drop theirs now and then when you pick them."
		)
		return
	_show(_focused)
	focus_first(_list)


func _sacks() -> int:
	return character().inventory.count_of(Garden.COMPOST)


func _check(index: int) -> Garden.Result:
	return character().home.garden.check_plant(character(), land, bed, _seeds[index])


func _show(index: int) -> void:
	_focused = index
	var seeds: SeedData = _seeds[index]
	var more: int = int(seeds.likes(land)) + (GardenBed.COMPOST_YIELD if _compost else 0)
	var lines: PackedStringArray = [
		_line(seeds.plant_name, Paper.ACCENT),
		_line(seeds.crop.description, Paper.DIM),
		"",
		_line(
			"Farming %d" % seeds.level,
			Paper.GOOD if character().skill_level(Garden.SKILL) >= seeds.level else Paper.BAD
		),
		(
			"Gives: %s %d-%d"
			% [seeds.crop.display_name, seeds.min_yield + more, seeds.max_yield + more]
		),
		"Ripe in %d hours, %d if watered" % [seeds.hours, ceili(seeds.hours / 2.0)],
	]
	if not seeds.grows_in(land):
		lines.append(_line("Doesn't grow in this land", Paper.BAD))
	elif seeds.likes(land):
		lines.append(_line("Likes this land: one more", Paper.GOOD))
	lines.append("")
	if _compost:
		lines.append(_line("With compost: two more", Paper.GOOD))
	else:
		lines.append(_line("Compost: %d (G: use one)" % _sacks(), Paper.DIM))
	_details.text = "\n".join(lines)


func _line(text: String, color: Color) -> String:
	return "[color=%s]%s[/color]" % [color.to_html(), text]


func _plant(index: int) -> void:
	var result: Garden.Result = _check(index)
	if result != Garden.Result.OK:
		say(REASONS[result], Paper.BAD)
		return
	character().home.garden.plant(character(), land, bed, _seeds[index], _compost)
	Audio.play(&"garden_plant")
	close()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"pouch"):
		if _sacks() == 0:
			say("You have no compost.", Paper.BAD)
		elif not _seeds.is_empty():
			_compost = not _compost
			_show(_focused)
			Audio.play(&"page_turn")
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)
