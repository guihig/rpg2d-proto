class_name BookPage
extends MenuScreen
## A menu that is a page of the hero's book. Its key opens it, turns to it from
## another page, or closes the book when it is already open. The tabs and
## `page_prev`/`page_next` turn pages too.

enum Page { HERO, TALENTS, SKILLS, QUESTS, MAP }

const GROUP: StringName = &"book_pages"
const TITLES: Dictionary[Page, String] = {
	Page.HERO: "Hero & bag",
	Page.TALENTS: "Talents",
	Page.SKILLS: "Skills",
	Page.QUESTS: "Quests",
	Page.MAP: "Map",
}
const TAB_PITCH: float = 62.0

var _tabs: Dictionary[Page, BookTab] = {}


func _ready() -> void:
	super._ready()
	add_to_group(GROUP)


## Override: which page this is.
func page() -> Page:
	return Page.HERO


## Override: the action that opens it.
func open_action() -> StringName:
	return &""


## The page of this scene showing `wanted`, or null (dungeons have no map).
func find_page(wanted: Page) -> BookPage:
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		var other: BookPage = node as BookPage
		if other != null and other.page() == wanted:
			return other
	return null


## The page that is open now, or null.
func open_page() -> BookPage:
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		var other: BookPage = node as BookPage
		if other != null and other.visible:
			return other
	return null


## Shows `wanted` instead of this page; the game stays paused.
func turn_to(wanted: Page) -> bool:
	var next: BookPage = find_page(wanted)
	if not visible or next == null or next == self:
		return false
	visible = false
	next.reveal()
	return true


## Turns `step` pages on, skipping pages this scene doesn't have.
func turn_by(step: int) -> void:
	var wanted: int = page()
	for _try: int in Page.size():
		wanted = posmod(wanted + step, Page.size())
		if turn_to(wanted as Page):
			return


func reveal() -> void:
	super.reveal()
	for other: Page in _tabs:
		_tabs[other].visible = find_page(other) != null


func _build_tabs(root: Control) -> void:
	for other: Page in TITLES:
		var tab: BookTab = BookTab.new(TITLES[other])
		tab.active = other == page()
		tab.pressed.connect(turn_to.bind(other))
		root.add_child(tab)
		tab.position = TAB_AT + Vector2(other * TAB_PITCH, 0)
		_tabs[other] = tab


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(open_action()):
		var current: BookPage = open_page()
		if visible:
			close()
		elif current != null:
			current.turn_to(page())
		else:
			open()
	elif not visible:
		return
	elif event.is_action_pressed(&"ui_cancel"):
		close()
	elif event.is_action_pressed(&"page_prev"):
		turn_by(-1)
	elif event.is_action_pressed(&"page_next"):
		turn_by(1)
	else:
		return
	get_viewport().set_input_as_handled()
