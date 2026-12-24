class_name Hound
extends Companion
## The Ranger's hound: always at heel, bites what comes near and, sent with F,
## leaps at a caster's throat. Quick but not tough; a fallen one finds its way
## back after a while (ClassInterrupt).

const RUN_SPEED: float = 150.0
const LEAP_SPEED: float = 420.0
const HEEL: float = 24.0
## Bites enemies this close to the hero.
const GUARD_RANGE: float = 62.0
const BITE_REACH: float = 14.0
const BITE_EVERY: float = 1.3
const BITE_POWER: float = 0.4
const LOST: float = 170.0


func kind() -> StringName:
	return &"hound"


func _strike(_delta: float) -> void:
	var gap: Vector2 = prey.global_position - global_position
	velocity = gap.normalized() * LEAP_SPEED
	if gap.length() > BITE_REACH + prey.body_radius():
		return
	velocity = Vector2.ZERO
	_look(gap)
	_frames.play_attack(0.3)
	_attack_left = BITE_EVERY
	var caught: Enemy = prey
	prey = null
	struck.emit(caught)


func _live(_delta: float) -> void:
	var to_player: Vector2 = player.global_position - global_position
	if to_player.length() > LOST:
		_rejoin()
		return
	var enemy: Enemy = _nearest_enemy(player.global_position, GUARD_RANGE)
	if enemy == null:
		if to_player.length() > HEEL:
			velocity = to_player.normalized() * minf(RUN_SPEED, 30.0 + to_player.length() * 2.0)
		return
	var gap: Vector2 = enemy.global_position - global_position
	if gap.length() > BITE_REACH + enemy.body_radius():
		velocity = gap.normalized() * RUN_SPEED
	elif _attack_left <= 0.0:
		_attack_left = BITE_EVERY
		_look(gap)
		_frames.play_attack(0.35)
		_hit(enemy, BITE_POWER)
