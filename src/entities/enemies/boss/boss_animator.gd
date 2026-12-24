class_name BossAnimator
extends EnemyAnimator
## Animates a Boss (sheet: BossSheet). On top of what enemies do, a boss roars,
## rears up before a charge and runs in it, and lets a spell go (release).

const LOOP_FPS: float = 9.0
const CHARGE_FPS: float = 16.0

## The animation that shows now (a key of BossSheet.ANIMS).
var playing: StringName = &"idle"


func act(action: StringName, seconds: float) -> void:
	_held = 0.0
	_hold = 0.0
	match action:
		&"windup":  # rises, then waits on the last frame
			_held = seconds + GRACE
			_show(&"windup", 0.0)
			fps = count / maxf(seconds * 0.6, 0.05)
		&"strike":
			_show_once(&"slam", seconds)
		&"release":
			_show_once(&"release", seconds)
		&"hurt":
			_show_once(&"hurt", seconds)
		&"rear", &"charge", &"cast", &"roar":
			_held = seconds + GRACE
			_show(action, CHARGE_FPS if action == &"charge" else LOOP_FPS)


func play_idle() -> void:
	if _hold <= 0.0:
		_show(&"idle", IDLE_FPS)


func play_walk(pace: float = 1.0) -> void:
	if _hold <= 0.0:
		_show(&"walk", WALK_FPS * pace)


func _show(anim: StringName, speed: float) -> void:
	playing = anim
	var span: Vector2i = BossSheet.ANIMS[anim]
	play(span.x, span.y, speed)


func _show_once(anim: StringName, seconds: float) -> void:
	playing = anim
	var span: Vector2i = BossSheet.ANIMS[anim]
	_play_once(span.x, span.y, seconds)


func _apply() -> void:
	if sprite == null or count <= 0:
		return
	var step: int = int(_time * fps)
	step = mini(step, count - 1) if playing == &"windup" else step % count
	sprite.frame = row_offset + view * BossSheet.COLUMNS + first + step
