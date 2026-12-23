class_name BossPlaque
extends Control
## The wooden plaque across the top while a boss is awake: its name, its life
## and a notch at each phase threshold.

const AT: Vector2 = Vector2(129, 5)
const BAR: Rect2 = Rect2(144, 24, 192, 3)
const FIRST_PHASE: Color = Color("d63f4b")
const LAST_PHASE: Color = Color("a24fd0")

var _boss: Boss


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	_boss = get_tree().get_first_node_in_group(Boss.BOSS_GROUP) as Boss
	visible = is_shown_for(_boss)
	var player: Node2D = get_tree().get_first_node_in_group(Player.GROUP) as Node2D
	HudArt.fade_over_hero(self, Rect2(AT, HudSheet.PLAQUE.size), player, delta)
	queue_redraw()


static func is_shown_for(boss: Boss) -> bool:
	return boss != null and boss.awake and not boss.health.is_dead()


func _draw() -> void:
	if not is_shown_for(_boss):
		return
	HudArt.piece(self, HudSheet.PLAQUE, AT)
	PixelText.draw_title(self, Vector2(240, 19), _boss.boss_data().title)
	draw_rect(BAR.grow(1), PixelText.INK)
	draw_rect(BAR, HeroBar.HOLLOW)
	var color: Color = FIRST_PHASE.lerp(LAST_PHASE, clampf(_boss.phase / 2.0, 0.0, 1.0))
	var width: float = roundf(BAR.size.x * clampf(_boss.health_ratio(), 0.0, 1.0))
	draw_rect(Rect2(BAR.position, Vector2(width, BAR.size.y)), color)
	draw_rect(Rect2(BAR.position, Vector2(width, 1)), color.lightened(0.45))
	for threshold: float in _boss.boss_data().phase_thresholds:
		var x: float = BAR.position.x + roundf(BAR.size.x * threshold)
		draw_rect(Rect2(x, BAR.position.y - 1.0, 1, BAR.size.y + 2.0), PixelText.CREAM)
