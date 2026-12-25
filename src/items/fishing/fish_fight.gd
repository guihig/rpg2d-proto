class_name FishFight
extends RefCounted
## A big fish on the line: hold to pull it in, let go when the line strains. The
## fish bolts now and then, and pulling against that strains the line fast. Pure;
## the player's Fish state feeds it time and whether the key is held.

enum Result { ON, LANDED, SNAPPED }

## Seconds of pulling to land a fish of strength 1.
const PULL_TIME: float = 2.4
## Share of the way it swims back out each second you let go.
const SLIP: float = 0.1
## Line strain a second while pulling, while it bolts, and what letting go eases.
const STRAIN: float = 0.36
const BOLT_STRAIN: float = 1.5
const EASE: float = 1.1
const CALM: Vector2 = Vector2(0.9, 1.7)
const BOLT: Vector2 = Vector2(0.45, 0.8)
const START: float = 0.15

## 0 = far out, 1 = landed.
var pulled: float = START
## 1 = the line snaps.
var strain: float = 0.0
var bolting: bool = false
var _strength: float = 1.0
var _until_change: float = 0.0
var _rng: RandomNumberGenerator


func _init(strength: float, rng: RandomNumberGenerator) -> void:
	_strength = maxf(strength, 0.2)
	_rng = rng
	_until_change = _rng.randf_range(CALM.x, CALM.y)


func step(delta: float, held: bool) -> Result:
	_until_change -= delta
	if _until_change <= 0.0:
		bolting = not bolting
		var span: Vector2 = BOLT if bolting else CALM
		_until_change = _rng.randf_range(span.x, span.y)
	if held:
		strain += (BOLT_STRAIN if bolting else STRAIN) * delta
		if not bolting:
			pulled += delta / (PULL_TIME * _strength)
	else:
		strain -= EASE * delta
		pulled -= SLIP * _strength * delta
	strain = maxf(strain, 0.0)
	pulled = clampf(pulled, 0.0, 1.0)
	if strain >= 1.0:
		return Result.SNAPPED
	return Result.LANDED if pulled >= 1.0 else Result.ON
