class_name FishingLine
extends Node2D
## The line from the rod to the float, the float itself, and the two bars of a fight:
## how far in the fish is, and how much the line strains. The player's Fish state
## makes one per cast and moves the float.

const TEXTURE: Texture2D = preload("res://assets/tilesets/world_atlas.png")
const FLOAT_REGION: Rect2 = Rect2(128, 2320, 16, 16)
const DIPPED_REGION: Rect2 = Rect2(144, 2320, 16, 16)
const LINE_COLOR: Color = Color(0.95, 0.93, 0.88, 0.75)
const TIGHT_COLOR: Color = Color("e0584a")
const PULL_COLOR: Color = Color("74b84a")
const STRAIN_COLOR: Color = Color("ffd860")
const ALERT_COLOR: Color = Color("ffd860")
const BAR: Vector2 = Vector2(30, 3)
const STEPS: int = 8
const SAG: float = 9.0

## Rod tip and float, in global pixels.
var tip: Vector2 = Vector2.ZERO
var bob: Vector2 = Vector2.ZERO
var dipped: bool = false
## 0 = hangs loose, 1 = straight.
var tight: float = 0.0
## Above the hero's head: the "!" of a bite and the bars of a fight.
var head: Vector2 = Vector2.ZERO
var alert: bool = false
var fight: FishFight


func _ready() -> void:
	z_index = 5
	CaveLighting.unshaded(self)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var from: Vector2 = to_local(tip)
	var to: Vector2 = to_local(bob)
	var points: PackedVector2Array = []
	for i: int in STEPS + 1:
		var t: float = float(i) / STEPS
		var at: Vector2 = from.lerp(to, t)
		at.y += sin(t * PI) * SAG * (1.0 - tight)
		points.append(at)
	var color: Color = LINE_COLOR
	if fight != null:
		color = LINE_COLOR.lerp(TIGHT_COLOR, fight.strain)
	draw_polyline(points, color, 1.0)
	var region: Rect2 = DIPPED_REGION if dipped else FLOAT_REGION
	draw_texture_rect_region(TEXTURE, Rect2(to.round() - Vector2(8, 9), region.size), region)
	var over: Vector2 = to_local(head).round()
	if alert:
		PixelText.draw(self, over, "!", ALERT_COLOR, PixelText.Align.CENTER)
	if fight != null:
		var hot: Color = STRAIN_COLOR.lerp(TIGHT_COLOR, clampf(fight.strain * 1.4, 0.0, 1.0))
		_bar(over + Vector2(0, -6), fight.pulled, PULL_COLOR)
		_bar(over + Vector2(0, -1), fight.strain, hot)


func _bar(middle: Vector2, ratio: float, color: Color) -> void:
	var box: Rect2 = Rect2(middle - Vector2(BAR.x / 2.0, 0), BAR)
	draw_rect(box.grow(1), PixelText.INK)
	draw_rect(Rect2(box.position, Vector2(roundf(BAR.x * ratio), BAR.y)), color)
