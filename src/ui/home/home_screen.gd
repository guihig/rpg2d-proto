class_name HomeScreen
extends MenuScreen
## The plans of the hero's home: buying the plot at its sign, then building rooms, and at
## the desk inside also buying furniture and taking it out of storage, and at the sign
## digging garden beds. The rules are in Homestead and Garden. Enter/click: buy, build or
## put down · G: the other tab · Esc: leave.

## A piece to put down in the house; the book has closed for it.
signal furniture_taken(id: StringName)

enum Kind { PLOT, MOVE, ROOM, PIECE, BED }

const LIST: Rect2 = Rect2(LEFT_X, 34, PAGE_WIDTH, 158)
const TABS: Array[String] = ["Rooms", "Furniture"]
## The second one at the sign outside.
const GARDEN_TAB: String = "Garden"
const GARDEN_RESULTS: Dictionary[Garden.Result, Homestead.Result] = {
	Garden.Result.OK: Homestead.Result.OK,
	Garden.Result.FULL: Homestead.Result.OWNED,
	Garden.Result.MISSING: Homestead.Result.MISSING,
	Garden.Result.NO_GOLD: Homestead.Result.NO_GOLD,
	Garden.Result.NO_PLOT: Homestead.Result.NO_PLOT,
}
const BED_TEXT: String = (
	"Good soil in a wooden frame, beside the house. Plant seeds and come back when they are"
	+ " ripe: they grow while you are away. Watered soil grows twice as fast for half a day."
	+ " The garden stays with its land."
)
const REASONS: Dictionary[Homestead.Result, String] = {
	Homestead.Result.MISSING: "You're missing materials.",
	Homestead.Result.NO_GOLD: "Not enough gold.",
	Homestead.Result.NEEDS_ROOM: "Another room has to come first.",
	Homestead.Result.NO_PLOT: "That isn't your land.",
}

## The land of the plot whose sign this is (or where the house stands).
var land: StringName
## At the desk: furniture can be put down from here.
var inside: bool = false
## The second tab: furniture inside, the garden outside.
var _other_tab: bool = false
var _tabs: Array[Button] = []
var _list: VBoxContainer
var _details: RichTextLabel
## [Kind, data (HomePlotData, HomeRoomData, FurnitureData; null for a garden bed)]
var _rows: Array[Array] = []
var _focused: int = 0


func open_at(p_land: StringName, p_inside: bool) -> bool:
	land = p_land
	inside = p_inside
	_other_tab = _other_tab and inside
	_tabs[1].text = TABS[1] if inside else GARDEN_TAB
	return open()


func _build(parent: Control) -> void:
	for i: int in TABS.size():
		var tab: Button = UiTheme.small_button(
			parent, TABS[i], Rect2(LEFT_X + i * 48.0, 18, 46, 13)
		)
		tab.pressed.connect(_turn.bind(i == 1))
		_tabs.append(tab)
	_list = scroll_list(parent, LIST)
	_details = details_box(parent, Rect2(RIGHT_X, 22, PAGE_WIDTH, 182))


func _on_open() -> void:
	_turn(_other_tab)
	if not _home().owns(land):
		say("The sign says: for sale. Ask nobody, pay here.")


func _turn(other: bool) -> void:
	_other_tab = other
	for i: int in TABS.size():
		_tabs[i].visible = _has_tabs()
		var color: Color = Paper.INK if (i == 1) == other else Paper.DIM
		for state: StringName in [&"font_color", &"font_hover_color"]:
			_tabs[i].add_theme_color_override(state, color)
	_focused = 0
	_fill()


func _has_tabs() -> bool:
	return inside or _home().owns(land)


func _home() -> Homestead:
	return character().home


## What the list shows: the plot while it is for sale, then rooms (or furniture).
func _find_rows() -> Array[Array]:
	var catalog: HomeCatalog = HomeCatalog.open()
	var out: Array[Array] = []
	if not _home().owns(land):
		out.append([Kind.PLOT, catalog.plot(land)])
	elif _other_tab and not inside:
		out.append([Kind.BED, null])
	elif _home().has_house() and _home().land != land:
		out.append([Kind.MOVE, catalog.plot(land)])
	elif _other_tab:
		for piece: FurnitureData in catalog.furniture:
			out.append([Kind.PIECE, piece])
	else:
		for room: HomeRoomData in catalog.rooms:
			out.append([Kind.ROOM, room])
	return out


func _fill() -> void:
	_rows = _find_rows()
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for i: int in _rows.size():
		var button: Button = Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_use.bind(i))
		button.focus_entered.connect(_show.bind(i))
		button.mouse_entered.connect(button.grab_focus)
		_list.add_child(button)
	_refresh()
	focus_first(_list)


func _refresh() -> void:
	var mine: bool = _home().owns(land)
	set_heading(0, "Your home" if mine else "For sale")
	set_heading(1, "Plans", "%d gold" % character().gold)
	for i: int in _rows.size():
		var button: Button = _list.get_child(i)
		button.text = _row_text(i)
		var result: Homestead.Result = _check(i)
		var color: Color = Paper.DIM.darkened(0.25)
		if result == Homestead.Result.OK:
			color = Paper.INK
		elif result == Homestead.Result.OWNED:
			color = Paper.GOOD
		elif result == Homestead.Result.NEEDS_ROOM:
			color = Paper.DIM.lightened(0.1)
		for state: StringName in [&"font_color", &"font_focus_color", &"font_hover_color"]:
			button.add_theme_color_override(state, color)
	hint("Enter: %s   Esc: leave%s" % [_verb(), "   G: turn over" if _has_tabs() else ""])
	if not _rows.is_empty():
		_show(mini(_focused, _rows.size() - 1))


func _verb() -> String:
	if _rows.is_empty() or _rows[0][0] == Kind.PLOT:
		return "buy"
	if _rows[0][0] == Kind.MOVE:
		return "move"
	if _rows[0][0] == Kind.BED:
		return "dig"
	return "take" if _other_tab else "build"


func _row_text(index: int) -> String:
	var row: Array = _rows[index]
	match row[0]:
		Kind.PLOT:
			return "Buy this land"
		Kind.MOVE:
			return "Move your house here"
		Kind.BED:
			return "Garden bed  · %d/%d" % [_home().garden.beds(land).size(), Garden.MAX_BEDS]
		Kind.ROOM:
			var room: HomeRoomData = row[1]
			return room.display_name + ("  · built" if _home().has_room(room.id) else "")
	var piece: FurnitureData = row[1]
	var spare: int = _home().stored.get(piece.id, 0)
	return piece.display_name + ("  · %d in storage" % spare if spare > 0 else "")


func _check(index: int) -> Homestead.Result:
	var row: Array = _rows[index]
	match row[0]:
		Kind.PLOT:
			return _home().check_plot(character(), row[1])
		Kind.MOVE:
			return _home().check_move(character(), land, HomeCatalog.open().moving_gold)
		Kind.ROOM:
			return _home().check_room(character(), row[1], land)
		Kind.BED:
			return GARDEN_RESULTS[_home().garden.check_dig(character(), land)]
	if _home().stored.get(row[1].id, 0) > 0:
		return Homestead.Result.OK
	return _home().check_piece(character(), row[1])


func _show(index: int) -> void:
	_focused = index
	var data: Resource = _rows[index][1]
	var gold: int = 0
	var cost: Array[RecipeIngredient] = []
	var title: String = ""
	match _rows[index][0]:
		Kind.PLOT:
			title = (data as HomePlotData).title
			gold = (data as HomePlotData).price
		Kind.MOVE:
			title = "A house on wheels"
			gold = HomeCatalog.open().moving_gold
		Kind.BED:
			title = "Garden bed"
			gold = _home().garden.next_gold(land)
			cost = HomeCatalog.open().bed_cost
		_:
			title = data.get(&"display_name")
			gold = data.get(&"gold")
			cost.assign(data.get(&"cost"))
	var text: String = "[color=%s]%s[/color]\n" % [Paper.ACCENT.to_html(), title]
	if _rows[index][0] == Kind.MOVE:
		text += "Carters bring it here from %s, with everything in it." % Lands.title(_home().land)
	elif _rows[index][0] == Kind.BED:
		text += BED_TEXT
	else:
		text += data.get(&"description")
	text += _cost_text(index, cost, gold)
	_details.text = text


func _cost_text(index: int, cost: Array[RecipeIngredient], gold: int) -> String:
	var result: Homestead.Result = _check(index)
	if result == Homestead.Result.OWNED:
		var word: String = "No room for more" if _rows[index][0] == Kind.BED else "Built"
		return "\n\n[color=%s]%s[/color]" % [Paper.GOOD.to_html(), word]
	if _rows[index][0] == Kind.PIECE and _home().stored.get(_rows[index][1].id, 0) > 0:
		return "\n\n[color=%s]In storage: take it out for free[/color]" % Paper.GOOD.to_html()
	var text: String = "\n\n[color=%s]Needs[/color]" % Paper.DIM.to_html()
	if result == Homestead.Result.NEEDS_ROOM:
		var first: HomeRoomData = HomeCatalog.open().room((_rows[index][1] as HomeRoomData).needs)
		text += _need_line(first.display_name, false)
	for part: RecipeIngredient in cost:
		var have: int = character().inventory.count_of(part.item.id)
		text += _need_line(
			"%s  %d/%d" % [part.item.display_name, have, part.count], have >= part.count
		)
	if gold > 0:
		text += _need_line("%d gold" % gold, character().gold >= gold)
	return text


func _need_line(text: String, ok: bool) -> String:
	return "\n[color=%s]  %s[/color]" % [(Paper.GOOD if ok else Paper.BAD).to_html(), text]


func _use(index: int) -> void:
	var result: Homestead.Result = _check(index)
	if result == Homestead.Result.OWNED:
		return
	if result != Homestead.Result.OK:
		say(REASONS[result], Paper.BAD)
		return
	var row: Array = _rows[index]
	match row[0]:
		Kind.PLOT:
			_home().buy_plot(character(), row[1])
			_done(&"home_buy", "This land is yours.")
		Kind.MOVE:
			_home().move(character(), land, HomeCatalog.open().moving_gold)
			_done(&"home_build", "Your house stands here now.")
		Kind.ROOM:
			_home().build(character(), row[1], land)
			_done(&"home_build", "%s built." % row[1].display_name)
			if inside:
				_walk_in_again()
		Kind.PIECE:
			_take_piece(row[1])
		Kind.BED:
			_home().garden.dig(character(), land)
			_done(&"garden_dig", "A new bed. Walk up to it to plant something.")


## Good news: with a sound, and quests that asked for it hear of it.
func _done(sound: StringName, text: String) -> void:
	Audio.play(sound)
	for place: StringName in _home().places():
		EventBus.place_reached.emit(place)
	_fill()
	say(text, Paper.GOOD)


## Bought if there is none in storage, then the hero carries it.
func _take_piece(piece: FurnitureData) -> void:
	if _home().stored.get(piece.id, 0) <= 0:
		_home().buy_piece(character(), piece)
		Audio.play(&"home_buy")
	close()
	furniture_taken.emit(piece.id)


## A new room changes the house around you: the door is opened once more.
func _walk_in_again() -> void:
	close()
	SceneRouter.change_scene(HomePlot.HOME_SCENE)


func _unhandled_input(event: InputEvent) -> void:
	if visible and _has_tabs() and event.is_action_pressed(&"pouch"):
		_turn(not _other_tab)
		Audio.play(&"page_turn")
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)
