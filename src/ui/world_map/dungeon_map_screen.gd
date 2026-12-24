class_name DungeonMapScreen
extends BookPage
## The map page (M) inside an OpenDungeon: the dungeon's picture, its bosses
## (alive or dead this run) and, for the one picked with up/down, everything on
## their loot list. What you already own is marked.

const MAP_AT: Vector2 = Vector2(32, 20)
const BOSS_Y: float = 138.0
const ROW_H: float = 13.0
const ITEM_H: float = 18.0
const DEAD_COLOR: Color = Color("6f8f6a")
const ALIVE_COLOR: Color = Color("ff5a4a")
const STONE_COLOR: Color = Color(0.45, 1.0, 0.9)

var selected: int = 0
var _view: Control
var _texture: Texture2D
var _time: float = 0.0


func page() -> Page:
	return Page.MAP


func open_action() -> StringName:
	return &"world_map"


func dungeon() -> OpenDungeon:
	return get_parent() as OpenDungeon


func _build(parent: Control) -> void:
	_view = Control.new()
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_view)
	parent.add_child(_view)


func _on_open() -> void:
	var path: String = dungeon().map_picture
	_texture = load(path) if ResourceLoader.exists(path) else null
	set_heading(0, dungeon().title, "Run %d" % dungeon().runs().number(dungeon().dungeon_id))
	_select(selected)


## The items on a boss's list, and whether the hero's class can use them.
func loot_of(boss: BossData) -> Array[Array]:
	var out: Array[Array] = []
	for entry: LootEntry in boss.loot_table.entries:
		out.append([entry.item, character().class_data.can_use(entry.item)])
	return out


## Whether the hero has `item` on, in the bag or in the stash.
func owns(item: ItemData) -> bool:
	for worn: ItemStack in character().equipment.values():
		if worn.item.id == item.id:
			return true
	return character().inventory.find(item.id) >= 0 or character().stash.find(item.id) >= 0


func _select(index: int) -> void:
	var bosses: Array[BossData] = dungeon().bosses()
	selected = posmod(index, maxi(1, bosses.size()))
	set_heading(1, bosses[selected].display_name if not bosses.is_empty() else "")
	hint("Up and down: pick a boss   M: close")
	_view.queue_redraw()


func _process(delta: float) -> void:
	if visible:
		_time += delta
		_view.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_up"):
		_select(selected - 1)
	elif visible and event.is_action_pressed(&"ui_down"):
		_select(selected + 1)
	else:
		super._unhandled_input(event)
		return
	get_viewport().set_input_as_handled()


func _to_map(at: Vector2) -> Vector2:
	return MAP_AT + (at / 16.0).floor() - Vector2(dungeon().map_origin)


func _draw_view() -> void:
	var here: OpenDungeon = dungeon()
	if _texture != null:
		_view.draw_rect(Rect2(MAP_AT - Vector2.ONE, _texture.get_size() + Vector2(2, 2)), Paper.INK)
		_view.draw_texture(_texture, MAP_AT)
	for node: Node in get_tree().get_nodes_in_group(&"waystones"):
		var stone: Waystone = node as Waystone
		if stone.is_discovered():
			_dot(_to_map(stone.global_position), STONE_COLOR)
	var lairs: Array[BossLair] = here.lairs()
	var bosses: Array[BossData] = here.bosses()
	for i: int in lairs.size():
		var dead: bool = here.is_boss_dead(bosses[i].id)
		var at: Vector2 = _to_map(lairs[i].room_rect.get_center())
		_dot(at, DEAD_COLOR if dead else ALIVE_COLOR)
		if i == selected and int(_time * 4.0) % 2 == 0:
			_view.draw_rect(Rect2(at - Vector2(3, 3), Vector2(7, 7)), Color.WHITE, false)
		_draw_boss_row(i, bosses[i], dead)
	if int(_time * 3.0) % 3 != 0:
		_dot(_to_map(here.player.global_position), Color.WHITE)
	if not bosses.is_empty():
		_draw_loot(bosses[selected])


func _dot(at: Vector2, color: Color) -> void:
	_view.draw_rect(Rect2(at - Vector2(2, 2), Vector2(5, 5)), Paper.INK)
	_view.draw_rect(Rect2(at - Vector2(1, 1), Vector2(3, 3)), color)


func _draw_boss_row(index: int, boss: BossData, dead: bool) -> void:
	var y: float = BOSS_Y + index * ROW_H
	if index == selected:
		_view.draw_rect(Rect2(LEFT_X - 2, y - 9, PAGE_WIDTH + 4, 12), Color(Paper.GOLD, 0.25))
	BookArt.ink(_view, Vector2(LEFT_X, y), boss.display_name, Paper.DIM if dead else Paper.INK)
	BookArt.ink(
		_view,
		Vector2(LEFT_X + PAGE_WIDTH, y),
		"dead this run" if dead else "alive",
		Paper.GOOD if dead else Paper.BAD,
		PixelText.Align.RIGHT
	)


func _draw_loot(boss: BossData) -> void:
	BookArt.ink(_view, Vector2(RIGHT_X, 26), "Drops one of these per run:", Paper.DIM)
	var y: float = 32.0
	for line: Array in loot_of(boss):
		var gear: EquipmentData = line[0] as EquipmentData
		var ink: float = 1.0 if line[1] else 0.4
		_view.draw_texture(gear.icon, Vector2(RIGHT_X, y), Color(1, 1, 1, ink))
		BookArt.ink(
			_view, Vector2(RIGHT_X + 20, y + 8), gear.display_name, Color(Paper.rarity(gear), ink)
		)
		var gear_set: GearSetData = GearSetData.get_set(gear.set_id)
		var note: String = gear.get_type_label()
		if gear_set != null:
			note = "%s · %s set" % [note, gear_set.display_name]
		if not line[1]:
			note = "not for your class"
		BookArt.ink(_view, Vector2(RIGHT_X + 20, y + 15), note, Color(Paper.DIM, ink))
		if owns(gear):
			BookArt.ink(
				_view,
				Vector2(RIGHT_X + PAGE_WIDTH, y + 8),
				"owned",
				Paper.GOOD,
				PixelText.Align.RIGHT
			)
		y += ITEM_H
