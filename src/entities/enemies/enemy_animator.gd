class_name EnemyAnimator
extends FrameAnimator
## Animates an Enemy or Boss from what it does: `Enemy.acted` starts a wind-up,
## strike, cast or flinch; between those it walks or stands by its velocity and
## looks along `Enemy.facing`. Sheets: EnemySheet (bosses have one view, so they
## only turn left and right).

## Slower than this (px/s) it stands.
const MOVING: float = 6.0
## Speed at which the walk plays at its normal pace.
const PACE_SPEED: float = 55.0
const CAST_FPS: float = 9.0
## A held pose lets go by itself this long after it should have ended.
const GRACE: float = 0.3

## Time left of a pose that lasts until the next action (wind-up, cast).
var _held: float = 0.0

@onready var _enemy: Enemy = get_parent() as Enemy


func _ready() -> void:
	super._ready()
	_enemy.acted.connect(act)
	_time = randf() * IDLE_FPS  # a camp doesn't breathe in step
	_turn()


## Shows `action` (windup, strike, cast, hurt; anything else = stop acting)
## for `seconds`.
func act(action: StringName, seconds: float) -> void:
	_held = 0.0
	_hold = 0.0
	match action:
		&"windup":
			_held = seconds + GRACE
			play(HeroMotion.ATTACK_FIRST, 1, 1.0)
		&"strike":
			_play_once(HeroMotion.ATTACK_FIRST + 1, HeroMotion.ATTACK_COUNT - 1, seconds)
		&"cast":
			_held = seconds + GRACE
			play(EnemySheet.CAST_FIRST, EnemySheet.CAST_COUNT, CAST_FPS)
		&"hurt":
			play_hurt(seconds)


func _process(delta: float) -> void:
	_turn()
	_held = maxf(0.0, _held - delta)
	if _held <= 0.0:
		var speed: float = _enemy.velocity.length()
		if speed > MOVING:
			play_walk(clampf(speed / PACE_SPEED, 0.5, 1.6))
		else:
			play_idle()
	super._process(delta)


func _turn() -> void:
	if sprite == null:
		return
	if sprite.hframes == HERO_FRAMES:
		face(_enemy.facing)
	elif absf(_enemy.facing.x) > 0.01:
		sprite.flip_h = _enemy.facing.x < 0.0
