class_name Carcass
extends GatherNode
## The body a beast leaves (EnemyData.carcass): it lies on its back until it is
## skinned with the knife or its time is up (GatherData.respawn_time). Drawn from
## the beast's own sheet, side view, upside down.

const FADE_TIME: float = 0.6
const SKINNED_FADE: float = 0.35
const SHADE: Color = Color(0.82, 0.78, 0.8)
const FALL_FROM: float = -5.0
const FALL_TIME: float = 0.16

## Seconds until it is gone.
var time_left: float = 0.0
var _texture: Texture2D
var _frames: Vector2i = Vector2i.ONE
var _frame: int = 0
var _lie_at: Vector2 = Vector2.ZERO
var _flip: bool = false


## Leaves the body of `enemy` where it stands.
static func leave(enemy: Enemy) -> Carcass:
	var body: Carcass = Carcass.new()
	body.data = enemy.data.carcass
	body.once = true
	body.time_left = body.data.respawn_time
	body.position = enemy.position
	body._look_like(enemy)
	enemy.get_parent().add_child.call_deferred(body)
	return body


func _ready() -> void:
	super._ready()
	_sprite.texture = _texture
	_sprite.hframes = _frames.x
	_sprite.vframes = _frames.y
	_sprite.frame = _frame
	_sprite.flip_v = true
	_sprite.flip_h = _flip
	_sprite.offset = _lie_at
	_sprite.modulate = SHADE
	_sprite.position.y = FALL_FROM
	create_tween().tween_property(_sprite, "position:y", 0.0, FALL_TIME).set_ease(Tween.EASE_IN)


func exhaust() -> void:
	super.exhaust()
	_vanish(SKINNED_FADE)


func _process(delta: float) -> void:
	if not is_ready() or _progress > 0.0:
		return
	time_left -= delta
	if time_left <= 0.0:
		regrow_left = INF
		_show_state()
		_vanish(FADE_TIME)


func _show_state() -> void:
	_interactable.enabled = is_ready()


func _vanish(seconds: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, seconds)
	tween.tween_callback(queue_free)


## Takes the picture: the beast hurt, from the side, its back on the ground.
func _look_like(enemy: Enemy) -> void:
	var from: Sprite2D = enemy.sprite
	_texture = from.texture
	_frames = Vector2i(from.hframes, from.vframes)
	_flip = enemy.facing.x < 0.0
	var row: int = from.frame / from.hframes
	var middle: float = from.position.y + from.offset.y
	var ground: float = middle + EnemySheet.FOOT - EnemySheet.CELL / 2.0
	var cell: int = EnemySheet.CELL
	var top: int = 0
	if enemy is Boss:
		var boss: int = row / BossSheet.VIEWS
		row = boss * BossSheet.VIEWS + HeroPieces.SIDE
		_frame = row * from.hframes + BossSheet.ANIMS[&"hurt"].x
		ground = BossSheet.GROUND[boss]
		cell = BossSheet.CELL
		top = BossSheet.TOPS[boss]
	else:
		_frame = row * from.hframes + EnemySheet.FRAMES * HeroPieces.SIDE + HeroMotion.HURT
		top = EnemySheet.TOPS[row]
	_lie_at = Vector2(from.offset.x, ground - cell / 2.0 + top)
