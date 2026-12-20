extends Control
## Placeholder HUD drawn in code: HP bar, first inventory slots, controls hint.
## Polls the player each frame (cheap) instead of wiring many signals for now.

const SCREEN_W: int = 480
const SLOTS_SHOWN: int = 8
const SLOT: int = 18
const FONT_SIZE: int = 8
const HINT: String = "WASD move  ·  J / click attack (hold = spin)  ·  Space dodge"

var _font: Font


func _ready() -> void:
	_font = ThemeDB.fallback_font
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	_draw_health()
	_draw_inventory()
	draw_string(
		_font, Vector2(6, 264), HINT, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color(1, 1, 1, 0.55)
	)


func _draw_health() -> void:
	var player: Player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if player == null:
		return
	var health: HealthComponent = player.health
	var ratio: float = float(health.current) / float(health.max_health)
	var bar: Rect2 = Rect2(6, 6, 64, 6)
	draw_rect(bar.grow(1), Color(0.08, 0.05, 0.1))
	draw_rect(bar, Color(0.25, 0.1, 0.12))
	draw_rect(Rect2(bar.position, Vector2(roundf(bar.size.x * ratio), bar.size.y)), Color("e0434b"))
	var text: String = "%d/%d" % [health.current, health.max_health]
	draw_string(_font, Vector2(76, 12), text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color.WHITE)


func _draw_inventory() -> void:
	var inventory: Inventory = GameState.inventory
	var origin: Vector2 = Vector2(SCREEN_W - 6 - SLOTS_SHOWN * SLOT, 4)
	for i: int in mini(SLOTS_SHOWN, inventory.size()):
		var cell: Rect2 = Rect2(origin + Vector2(i * SLOT, 0), Vector2(16, 16))
		draw_rect(cell, Color(0.08, 0.05, 0.1, 0.7))
		var stack: ItemStack = inventory.slots[i]
		if stack == null:
			draw_rect(cell, Color(1, 1, 1, 0.15), false, 1.0)
			continue
		draw_rect(cell, stack.item.get_rarity_color(), false, 1.0)
		if stack.item.icon != null:
			draw_texture(stack.item.icon, cell.position)
		if stack.count > 1:
			draw_string(
				_font,
				cell.position + Vector2(9, 22),
				str(stack.count),
				HORIZONTAL_ALIGNMENT_LEFT,
				-1,
				FONT_SIZE,
				Color.WHITE
			)
