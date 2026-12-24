class_name HeroMotion
extends RefCounted
## The hero animations as poses: for every frame of a view, how far the body,
## head, hands and feet are from their rest places (whole pixels). The head
## and cloth follow the body one frame late, which is what makes such small
## sprites look smooth. `right` is the character's own right side: the weapon
## hand, on screen left when they face the camera.
## A view's frames, in order: idle, blink, walk, attack, hurt, roll.

const IDLE_FIRST: int = 0
const IDLE_COUNT: int = 6
const BLINK: int = 6
const WALK_FIRST: int = 7
const WALK_COUNT: int = 8
const ATTACK_FIRST: int = 15
const ATTACK_COUNT: int = 5
const HURT: int = 20
const ROLL_FIRST: int = 21
const ROLL_COUNT: int = 4
const FRAMES: int = 25

## Walk cycle of one foot (the other is half a cycle later). Frames 0-3 it is
## on the ground and slides back under the body, 4-7 it swings forward.
const STEP_X: Array[int] = [3, 2, 0, -2, -3, -2, 0, 2]
const STEP_LIFT: Array[int] = [0, 0, 0, 0, -1, -2, -2, -1]
const BOB: Array[int] = [0, 0, -1, -1, 0, 0, -1, -1]
const ARM_X: Array[int] = [-2, -2, 0, 2, 2, 2, 0, -2]
const ARM_Y: Array[int] = [0, 0, 0, 0, -1, 0, 0, 0]
## Facing the camera or away, limbs swing toward and away from us instead.
const ARM_LIFT: Array[int] = [-1, -1, 0, 0, 1, 1, 0, 0]
const CLOTH: Array[int] = [0, 1, 1, 0, 0, -1, -1, 0]
const TRAIL: Array[int] = [-1, -1, -2, -2, -1, -1, -2, -2]


## One frame.
class Pose:
	extends RefCounted
	var body: Vector2i = Vector2i.ZERO
	var head: Vector2i = Vector2i.ZERO
	var hand_right: Vector2i = Vector2i.ZERO
	var hand_left: Vector2i = Vector2i.ZERO
	var foot_right: Vector2i = Vector2i.ZERO
	var foot_left: Vector2i = Vector2i.ZERO
	## Sideways push on the loose end of cloaks and long hair.
	var sway: int = 0
	var eyes_closed: bool = false
	## Quarter turns clockwise (the roll).
	var turns: int = 0


static func poses(view: int) -> Array[Pose]:
	var out: Array[Pose] = []
	for i: int in IDLE_COUNT:
		out.append(_idle(i))
	out.append(_idle(0))
	out[BLINK].eyes_closed = true
	for i: int in WALK_COUNT:
		out.append(_walk_side(i) if view == HeroPieces.SIDE else _walk(i, view))
	for i: int in ATTACK_COUNT:
		out.append(_attack(i, view))
	out.append(_hurt(view))
	for i: int in ROLL_COUNT:
		out.append(_roll(i, view))
	return out


static func _idle(i: int) -> Pose:
	var pose: Pose = Pose.new()
	pose.body.y = [0, 0, 1, 1, 0, 0][i]
	pose.head.y = [0, 0, 0, 1, 1, 0][i]
	return pose


static func _walk_side(i: int) -> Pose:
	var other: int = (i + WALK_COUNT / 2) % WALK_COUNT
	var pose: Pose = Pose.new()
	pose.body.y = BOB[i]
	pose.head = Vector2i(1, BOB[posmod(i - 1, WALK_COUNT)])
	pose.foot_right = Vector2i(STEP_X[i], STEP_LIFT[i])
	pose.foot_left = Vector2i(STEP_X[other], STEP_LIFT[other])
	pose.hand_right = Vector2i(ARM_X[i], ARM_Y[i])
	pose.hand_left = Vector2i(ARM_X[other], ARM_Y[other])
	pose.sway = TRAIL[i]
	return pose


static func _walk(i: int, view: int) -> Pose:
	var other: int = (i + WALK_COUNT / 2) % WALK_COUNT
	var pose: Pose = Pose.new()
	pose.body.y = BOB[i]
	pose.head.y = BOB[posmod(i - 1, WALK_COUNT)]
	pose.foot_right.y = STEP_LIFT[i]
	pose.foot_left.y = STEP_LIFT[other]
	var toward: int = 1 if view == HeroPieces.FRONT else -1
	pose.hand_right.y = ARM_LIFT[i] * toward
	pose.hand_left.y = ARM_LIFT[other] * toward
	pose.sway = CLOTH[i]
	return pose


## Wind up, strike (held for two frames), settle. The weapon hand goes where
## the character looks.
static func _attack(i: int, view: int) -> Pose:
	var pose: Pose = Pose.new()
	match view:
		HeroPieces.SIDE:
			pose.body = Vector2i([-1, 2, 2, 1, 0][i], [1, 0, 0, 1, 0][i])
			pose.head = Vector2i([-1, 2, 3, 2, 1][i], [1, 0, 1, 1, 0][i])
			pose.hand_right = Vector2i([-4, 7, 6, 3, 1][i], [-1, -1, -1, 0, 0][i])
			pose.hand_left = Vector2i([1, -3, -3, -1, 0][i], 0)
			pose.foot_right = Vector2i([-1, 3, 3, 2, 0][i], 0)
			pose.foot_left = Vector2i([0, -2, -2, -1, 0][i], 0)
			pose.sway = [1, -2, -2, -1, 0][i]
		HeroPieces.FRONT:
			pose.body.y = [-1, 1, 1, 1, 0][i]
			pose.head.y = [-1, 0, 1, 1, 0][i]
			pose.hand_right = Vector2i([-1, 3, 3, 2, 0][i], [-2, 0, 0, 0, 0][i])
			pose.hand_left = Vector2i([0, 1, 1, 0, 0][i], [0, -1, -1, 0, 0][i])
			pose.sway = [1, -1, -1, 0, 0][i]
		_:
			pose.body.y = [1, -1, -1, 0, 0][i]
			pose.head.y = [1, -1, -1, -1, 0][i]
			pose.hand_right = Vector2i([1, 2, 2, 1, 0][i], [0, -5, -5, -2, 0][i])
			pose.hand_left = Vector2i([0, -1, -1, 0, 0][i], [0, 1, 1, 0, 0][i])
			pose.sway = [-1, 1, 1, 0, 0][i]
	return pose


static func _hurt(view: int) -> Pose:
	var pose: Pose = Pose.new()
	pose.eyes_closed = true
	pose.body.y = 1
	pose.head.y = 2
	pose.hand_right = Vector2i(-1, -2)
	pose.hand_left = Vector2i(1, -2)
	if view == HeroPieces.SIDE:
		pose.body.x = -1
		pose.head.x = -2
		pose.hand_right = Vector2i(3, -1)
		pose.foot_right.x = 1
		pose.sway = 1
	return pose


## Curled up small. From the side the whole frame turns (HeroSheet); toward or
## away from the camera it is a low dive.
static func _roll(i: int, view: int) -> Pose:
	var pose: Pose = Pose.new()
	pose.eyes_closed = i == 1 or i == 2
	pose.body.y = 2
	pose.head.y = 4
	pose.foot_right.y = -1
	pose.foot_left.y = -1
	if view == HeroPieces.SIDE:
		pose.turns = i
	else:
		pose.body.y = [2, 3, 3, 1][i]
		pose.head.y = [2, 5, 4, 1][i]
	return pose
