extends RefCounted
## Paints the HUD sheet (assets/ui/hud.png, regions in HudSheet): carved wood
## and brass, in the project palette. Run by tools/build_art.gd.

const Sheet = preload("res://src/ui/hud/hud_sheet.gd")
const SEED: int = 4321
const SUN: Array[String] = [
	"..z.z..", ".......", "z.zzz.z", "..zzz..", "z.zzz.z", ".......", "..z.z.."
]
const MOON: Array[String] = [
	"..ww...", ".ww....", "ww.....", "ww.....", "www...w", ".wwwww.", "..www.."
]
## The brass ring from the hole outward.
const RING: Array[String] = ["k", "y", "Y", "z", "y", "k"]

var _art: SceneTree
var _image: Image
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


## `art` is the running tools/build_art.gd (for its palette).
func _init(art: SceneTree) -> void:
	_art = art


func build_sheet() -> Image:
	_rng.seed = SEED
	_image = Image.create_empty(Sheet.SIZE.x, Sheet.SIZE.y, false, Image.FORMAT_RGBA8)
	_wood(Sheet.PLAQUE)
	for at: Vector2i in [Vector2i(5, 11), Vector2i(214, 11)]:
		_stud(Sheet.PLAQUE.position + at)
	_wood(Sheet.PLANK)
	_wood(Sheet.SIGN)
	_lantern(Sheet.LANTERN.position)
	_slot(Sheet.SLOT)
	_cut(Sheet.LEVEL_TAG, 2, "k")
	_cut(Sheet.LEVEL_TAG.grow(-1), 2, "Y")
	_map(SUN, Sheet.SUN.position)
	_map(MOON, Sheet.MOON.position)
	_ring()
	return _image


func _color(key: String) -> Color:
	return _art.call(&"color", key)


## The dark hollow behind icons, bars and flames: outline warmed with wood.
func _hollow() -> Color:
	return _color("k").lerp(_color("n"), 0.3)


func _fill(rect: Rect2i, color: Color) -> void:
	_image.fill_rect(rect, color)


## A filled box with its corners cut by `corner` px.
func _cut(rect: Rect2i, corner: int, key: String) -> void:
	for y: int in rect.size.y:
		var inset: int = maxi(0, corner - mini(y, rect.size.y - 1 - y))
		_fill(
			Rect2i(rect.position + Vector2i(inset, y), Vector2i(rect.size.x - 2 * inset, 1)),
			_color(key)
		)


## A plank: outline, a lit top edge, a dark bottom one and broken grain lines.
func _wood(rect: Rect2i) -> void:
	_cut(rect, 2, "k")
	var body: Rect2i = rect.grow(-1)
	_cut(body, 1, "m")
	_fill(Rect2i(body.position + Vector2i(1, 0), Vector2i(body.size.x - 2, 1)), _color("j"))
	_fill(
		Rect2i(body.position + Vector2i(1, body.size.y - 1), Vector2i(body.size.x - 2, 1)),
		_color("n")
	)
	var light: Color = _color("m").lerp(_color("l"), 0.4)
	for y: int in range(3, body.size.y - 2, 4):
		var x: int = 2
		while x < body.size.x - 6:
			var length: int = _rng.randi_range(6, 21)
			_fill(
				Rect2i(
					body.position + Vector2i(x, y), Vector2i(mini(length, body.size.x - 3 - x), 1)
				),
				_color("n") if _rng.randf() < 0.6 else light
			)
			x += length + _rng.randi_range(3, 9)


func _stud(at: Vector2i) -> void:
	_fill(Rect2i(at, Vector2i(3, 3)), _color("k"))
	_fill(Rect2i(at, Vector2i(2, 2)), _color("z"))
	_fill(Rect2i(at + Vector2i.ONE, Vector2i.ONE), _color("y"))


## Hook, cap, brass cage with dark glass, and a base for the number.
func _lantern(at: Vector2i) -> void:
	_fill(Rect2i(at + Vector2i(12, 0), Vector2i(3, 4)), _color("k"))
	_cut(Rect2i(at + Vector2i(4, 3), Vector2i(19, 5)), 2, "k")
	_cut(Rect2i(at + Vector2i(5, 4), Vector2i(17, 3)), 1, "Y")
	_fill(Rect2i(at + Vector2i(6, 4), Vector2i(15, 1)), _color("z"))
	_fill(Rect2i(at + Vector2i(1, 7), Vector2i(25, 38)), _color("k"))
	_fill(Rect2i(at + Vector2i(2, 8), Vector2i(23, 36)), _color("y"))
	_fill(Rect2i(at + Vector2i(2, 8), Vector2i(1, 36)), _color("z"))
	var glass: Rect2i = Rect2i(at + Sheet.LANTERN_GLASS.position, Sheet.LANTERN_GLASS.size)
	_fill(glass.grow(1), _color("k"))
	_fill(glass, _hollow())
	_cut(Rect2i(at + Vector2i(0, 43), Vector2i(27, 10)), 2, "k")
	_cut(Rect2i(at + Vector2i(1, 44), Vector2i(25, 8)), 1, "Y")


func _slot(rect: Rect2i) -> void:
	_fill(rect, _color("k"))
	_fill(rect.grow(-1), _color("Y"))
	_fill(rect.grow(-2), _hollow())


func _map(rows: Array[String], at: Vector2i) -> void:
	for y: int in rows.size():
		for x: int in rows[y].length():
			if rows[y][x] != ".":
				_image.set_pixel(at.x + x, at.y + y, _color(rows[y][x]))


func _ring() -> void:
	var middle: Vector2i = Sheet.MAP_RING.size / 2
	for y: int in Sheet.MAP_RING.size.y:
		for x: int in Sheet.MAP_RING.size.x:
			var from: Vector2 = Vector2(Vector2i(x, y) - middle)
			var band: int = roundi(from.length() - Sheet.MAP_RADIUS)
			if band < 0 or band >= RING.size():
				continue
			var color: Color = _color(RING[band])
			if band > 0 and band < RING.size() - 1 and from.x + from.y > Sheet.MAP_RADIUS * 0.6:
				color = color.lerp(_color("k"), 0.28)
			_image.set_pixelv(Sheet.MAP_RING.position + Vector2i(x, y), color)
