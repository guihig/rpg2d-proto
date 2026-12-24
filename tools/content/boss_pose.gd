extends RefCounted
## One frame of a boss animation as numbers (0 to 1 unless noted) that every
## boss model reads its own way. The rhythm is the same for all: a slow wind-up,
## a fast strike held for a moment, a settle.

## Breathing or a step: px up.
var bob: float = 0.0
## Px the top leans forward.
var lean: float = 0.0
## Limbs lifted to strike; limbs down in front (the slam's impact).
var raise: float = 0.0
var smash: float = 0.0
## Arms spread for a spell; arms thrown forward (it goes off).
var cast: float = 0.0
var thrust: float = 0.0
## Low and stretched, running (the charge).
var rush: float = 0.0
## Mouth or cage open; inner light.
var mouth: float = 0.0
var glow: float = 0.0
var hurt: float = 0.0
## Where in the loop it is, in radians, for cloth, tails and sparks.
var phase: float = 0.0
## Length of a step in px (0 = both feet down).
var stride: float = 0.0


static func of(anim: StringName, i: int) -> RefCounted:
	var o: RefCounted = new()
	o.phase = TAU * i / BossSheet.ANIMS[anim].y
	match anim:
		&"idle":
			o.bob = -0.8 + 0.8 * cos(o.phase)
		&"walk":
			o.stride = 5.0
			o.bob = 0.6 - cos(o.phase * 2.0) * 1.0
			o.lean = 2.0
		&"windup":
			o.raise = [0.45, 0.85, 1.0][i]
			o.lean = [-1.0, -3.0, -4.0][i]
			o.bob = [-1.0, 0.0, 1.0][i]
			o.mouth = 0.3
		&"slam":
			o.smash = [1.0, 1.0, 0.75, 0.3][i]
			o.lean = [8.0, 7.0, 5.0, 2.0][i]
			o.bob = [-4.0, -4.0, -2.0, -1.0][i]
			o.mouth = [1.0, 0.8, 0.4, 0.0][i]
		&"rear":
			o.lean = [-4.0, -5.0][i]
			o.bob = [-2.0, -3.0][i]
			o.raise = 0.25
			o.mouth = 0.3
		&"charge":
			o.rush = 1.0
			o.stride = 8.0
			o.lean = 7.0
			o.bob = -2.0 + cos(o.phase * 2.0)
			o.mouth = 0.7
		&"cast":
			o.cast = 1.0
			o.glow = 1.0
			o.bob = 1.0 + sin(o.phase)
			o.mouth = 0.4 + 0.2 * sin(o.phase)
		&"release":
			o.thrust = [1.0, 0.8, 0.35][i]
			o.lean = [6.0, 4.0, 2.0][i]
			o.mouth = [1.0, 0.7, 0.3][i]
			o.glow = [1.0, 0.4, 0.0][i]
		&"roar":
			o.cast = 0.75
			o.lean = [-3.0, -2.0][i]
			o.bob = [1.0, 2.0][i]
			o.mouth = 1.0
		&"hurt":
			o.hurt = 1.0
			o.lean = -5.0
			o.bob = -3.0
			o.mouth = 0.6
	return o


## Offset of the foot on `side` (1 = its left) from where it stands.
func foot(side: int, late: float = 0.0) -> Vector3:
	if stride == 0.0:
		return Vector3(0, 0, -2.0 * hurt)
	var turn: float = phase + late + (0.0 if side > 0 else PI)
	return Vector3(0, maxf(0.0, -sin(turn)) * stride * 0.6, cos(turn) * stride)


## Where the hand on `side` is, for a body with its shoulder at `shoulder` and
## the hand hanging at `rest`. `reach`: how far the arm goes.
func hand(side: int, shoulder: Vector3, rest: Vector3, reach: float) -> Vector3:
	var swing: Vector3 = Vector3(0, 0, -foot(side).z * 0.6)
	var at: Vector3 = rest + swing
	at = at.lerp(shoulder + Vector3(-side * 3.0, reach, 3.0), raise)
	at = at.lerp(Vector3(side * reach * 0.3, 5.0, reach), smash)
	at = at.lerp(shoulder + Vector3(side * reach * 0.55, reach * 0.6 + sin(phase) * 1.5, 4.0), cast)
	at = at.lerp(shoulder + Vector3(-side * 1.0, -2.0, reach), thrust)
	return at.lerp(rest + Vector3(side * 4.0, 5.0, 2.0), hurt * 0.7)
