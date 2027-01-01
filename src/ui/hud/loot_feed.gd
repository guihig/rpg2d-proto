class_name LootFeed
extends Control
## The loot feed: what the hero just picked up, in the lower left above the bar. A row is
## an icon, the name in its rarity's color and a count; a dark strip behind it with a
## rarity edge. New rows slide in, a row that grows flashes, rows fade out (LootLog).
## Listens to EventBus.loot_gained and gold_gained.

const BOTTOM: float = 206.0
const LEFT: float = 4.0
const ROW: float = 17.0
const ICON: float = 16.0
const FADE: float = 0.6
const SLIDE: float = 0.15
const FLASH: float = 0.25
const STRIP: Color = Color(0.05, 0.03, 0.08, 0.62)
const COIN: Color = Color("ffd860")

var entries: LootLog = LootLog.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	EventBus.loot_gained.connect(_on_loot)
	EventBus.gold_gained.connect(entries.add_gold)


func _process(delta: float) -> void:
	entries.tick(delta)
	var player: Node2D = get_tree().get_first_node_in_group(Player.GROUP) as Node2D
	HudArt.fade_over_hero(self, area(), player, delta)
	queue_redraw()


## The part of the screen the rows take now.
func area() -> Rect2:
	var height: float = entries.rows.size() * ROW
	return Rect2(LEFT, BOTTOM - height, 128, height)


func _on_loot(stack: RefCounted) -> void:
	entries.add_stack(stack as ItemStack)


func _draw() -> void:
	var y: float = BOTTOM - entries.rows.size() * ROW
	for row: LootLog.Row in entries.rows:
		_draw_row(row, Vector2(LEFT, y))
		y += ROW


func _draw_row(row: LootLog.Row, at: Vector2) -> void:
	var alpha: float = clampf((LootLog.HOLD - row.age) / FADE, 0.0, 1.0)
	at.x -= (1.0 - clampf(row.shown / SLIDE, 0.0, 1.0)) * 24.0
	var color: Color = COIN if row.is_gold() else row.stack.item.get_rarity_color()
	var text: String = row_text(row)
	var count: String = " x%d" % row.count if row.count > 1 and not row.is_gold() else ""
	var width: float = ICON + 6.0 + PixelText.width(text + count) + 4.0
	draw_rect(Rect2(at, Vector2(width, ROW - 1.0)), Color(STRIP, STRIP.a * alpha))
	draw_rect(Rect2(at, Vector2(1, ROW - 1.0)), Color(color, alpha))
	if not row.is_gold() and row.stack.item.icon != null:
		draw_texture_rect(
			row.stack.item.icon,
			Rect2(at + Vector2(2, 0), Vector2(ICON, ICON)),
			false,
			Color(1, 1, 1, alpha)
		)
	elif row.is_gold():
		draw_texture_rect_region(
			ItemPickup.ATLAS,
			Rect2(at + Vector2(2, 0), Vector2(ICON, ICON)),
			ItemPickup.coin_cell(row.count, 0.0),
			Color(1, 1, 1, alpha)
		)
	var base: Vector2 = at + Vector2(ICON + 6.0, 11)
	PixelText.draw(self, base, text, Color(color, alpha))
	if count != "":
		# The count flashes white when the row has just grown.
		var flash: float = clampf(1.0 - (row.age - 0.0) / FLASH, 0.0, 1.0)
		var tone: Color = PixelText.CREAM.lerp(Color.WHITE, flash)
		PixelText.draw(self, base + Vector2(PixelText.width(text), 0), count, Color(tone, alpha))


## "Iron Ore", "Sharp Iron Sword +1", "+120 gold".
static func row_text(row: LootLog.Row) -> String:
	if row.is_gold():
		return "+%d gold" % row.count
	return row.stack.display_name()
