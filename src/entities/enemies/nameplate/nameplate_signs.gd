class_name NameplateSigns
extends RefCounted
## The small signs on a nameplate, as pixel maps: one per role (so the type
## doesn't rest on color alone) and the shield of a cast that can't be broken.

const CASTER_SIGN: Array[String] = ["..v..", ".vwv.", "vwwwv", ".vwv.", "..v.."]
const RANGED_SIGN: Array[String] = ["..aaa", "...wa", "..w.a", "ww...", "ww..."]
const MELEE_SIGN: Array[String] = ["...ww", "r.ww.", ".rw..", ".rr..", "r..r."]
const SHIELD: Array[String] = ["ggggggg", "gwwgwwg", "gwwgwwg", "ggggggg", ".gwgwg.", "..ggg.."]
const ROLES: Dictionary[int, Array] = {
	EnemyData.CASTER: CASTER_SIGN,
	EnemyData.RANGED: RANGED_SIGN,
	EnemyData.MELEE: MELEE_SIGN,
}
const COLORS: Dictionary[String, Color] = {
	"v": Color("b48cff"),
	"a": Color("ffbf5a"),
	"r": Color("f0605a"),
	"g": Color("c9ccda"),
	"w": Color("f7f3ff"),
}


static func draw(canvas: CanvasItem, rows: Array, at: Vector2) -> void:
	for pass_index: int in 2:
		for y: int in rows.size():
			for x: int in (rows[y] as String).length():
				var key: String = rows[y][x]
				if key == ".":
					continue
				var pixel: Rect2 = Rect2(at + Vector2(x, y), Vector2.ONE)
				if pass_index == 0:
					canvas.draw_rect(pixel.grow(1), PixelText.INK)
				else:
					canvas.draw_rect(pixel, COLORS[key])
