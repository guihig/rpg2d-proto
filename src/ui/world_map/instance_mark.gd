class_name InstanceMark
extends RefCounted
## The mark of a dungeon or raid entrance on the world map and the minimap: a stone doorway
## with a swirling portal (a raid's is bigger, framed in gold, and burns red), and the
## tooltip that names it ("Noonfall · Dungeon · 29–30", the levels colored by the gap to the
## hero's, as on nameplates). Entrances are TravelGates with `instance_levels` set; they join
## GROUP.

const GROUP: StringName = &"instance_entrances"
## How near the pointer must be (screen px) to show the tooltip.
const HOVER: float = 6.0
const DUNGEON: PackedStringArray = [
	"..KKKKK..",
	".K55555K.",
	"K5543455K",
	"K43abc34K",
	"K43cab34K",
	"K43bca34K",
	"K43abc34K",
	"K43cab34K",
	"KKKKKKKKK",
]
const RAID: PackedStringArray = [
	"K...KKK...K",
	"YK.KYYYK.KY",
	".KKYzzzYKK.",
	"KYzYyyyYzYK",
	"KYy3abc3yYK",
	"KYy3cab3yYK",
	"KYy3bca3yYK",
	"KYy3abc3yYK",
	"KYy3cab3yYK",
	"KYy3bca3yYK",
	"KKKKKKKKKKK",
]
const STONE: Dictionary[String, Color] = {
	"K": Color("140c1c"),
	"3": Color("4e4a5a"),
	"4": Color("7a7486"),
	"5": Color("a8a2b0"),
	"y": Color("9a6a1c"),
	"Y": Color("e0a830"),
	"z": Color("fff0a0"),
}
## The portal's three swirl tones, cycled: dungeons blue-violet, raids red-gold.
const DUNGEON_SWIRL: Array[Color] = [Color("3a2a8a"), Color("6a5ae0"), Color("b8b0ff")]
const RAID_SWIRL: Array[Color] = [Color("6a1418"), Color("d8452e"), Color("ffb84d")]


## Draws the mark for `gate` centered on `at` (screen px) on `canvas`.
static func draw(canvas: CanvasItem, at: Vector2, raid: bool, time: float) -> void:
	var rows: PackedStringArray = RAID if raid else DUNGEON
	var swirl: Array[Color] = RAID_SWIRL if raid else DUNGEON_SWIRL
	var turn: int = int(time * 6.0) % 3
	var corner: Vector2 = (at - Vector2(rows[0].length(), rows.size()) / 2.0).floor()
	for y: int in rows.size():
		var row: String = rows[y]
		for x: int in row.length():
			var key: String = row[x]
			var color: Color
			if key == ".":
				continue
			if key in "abc":
				color = swirl[("abc".find(key) + turn) % 3]
			else:
				color = STONE[key]
			canvas.draw_rect(Rect2(corner + Vector2(x, y), Vector2.ONE), color)


## "Noonfall · Dungeon · 29–30".
static func label(gate: TravelGate) -> String:
	var levels: Vector2i = gate.instance_levels
	return "%s · %s · %d–%d" % [gate.title, "Raid" if gate.raid else "Dungeon", levels.x, levels.y]


## The gate in `gates` drawn nearest `pointer` (within HOVER), or null. `place` turns a
## world position into the screen position the mark was drawn at.
static func hovered(gates: Array[Node], pointer: Vector2, place: Callable) -> TravelGate:
	var best: TravelGate = null
	var nearest: float = HOVER
	for node: Node in gates:
		var gate: TravelGate = node as TravelGate
		if gate == null:
			continue
		var gap: float = (place.call(gate.global_position) as Vector2).distance_to(pointer)
		if gap <= nearest:
			nearest = gap
			best = gate
	return best


## A dark box above `at` with the gate's name and kind in cream and its levels colored by the
## gap to `hero_level`; kept inside `bounds`.
static func tooltip(
	canvas: CanvasItem, at: Vector2, gate: TravelGate, hero_level: int, bounds: Rect2
) -> void:
	var levels: Vector2i = gate.instance_levels
	var head: String = "%s · %s · " % [gate.title, "Raid" if gate.raid else "Dungeon"]
	var tail: String = "%d–%d" % [levels.x, levels.y]
	var wide: float = PixelText.width(head) + PixelText.width(tail) + 6.0
	var box: Rect2 = Rect2(at + Vector2(-wide / 2.0, -20.0), Vector2(wide, 11.0))
	box.position.x = clampf(box.position.x, bounds.position.x, bounds.end.x - box.size.x)
	box.position.y = maxf(box.position.y, bounds.position.y)
	canvas.draw_rect(box.grow(1.0), PixelText.CREAM)
	canvas.draw_rect(box, Color(PixelText.INK, 0.92))
	var text_at: Vector2 = box.position + Vector2(3.0, 8.0)
	PixelText.draw(canvas, text_at, head, PixelText.CREAM)
	var tint: Color = EnemyScaling.tag_color(levels.x, hero_level)
	PixelText.draw(canvas, text_at + Vector2(PixelText.width(head), 0.0), tail, tint)
