extends RefCounted
## The Burrows' bosses as solids (see boss_canvas.gd for the space they are in):
## Gnawjaw, the Rootknot and the Overburden.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")
const FRONT: int = HeroPieces.FRONT
const BACK: int = HeroPieces.BACK
const SIDE: int = HeroPieces.SIDE
## How far the widest boss turns toward the viewer when seen from the side.
const SIDE_TURN: float = 0.6

const FUR: String = "6789"
const PINK: String = "seE"
const TUSK: String = "0aA"
const BARK: String = "nmdl"
const LEAF: String = "gGGhH"
const ROCK: String = "112345"
const WOOD: String = "nmlj"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"gnawjaw":
			_gnawjaw(c, o)
		&"rootknot":
			_rootknot(c, o)
		&"overburden":
			_overburden(c, o)
		_:
			return false
	return true


## A mole as big as a cart: tusks in front, a miner's lamp strapped on its back.
func _gnawjaw(c: BossCanvas, o: BossPose) -> void:
	c.grow = 1.25
	var rear: float = o.raise * 9.0 + o.cast * 5.0  # stands up on its hind legs
	var head: Vector3 = Vector3(0, 12.0 + rear - o.smash * 3.0 - o.rush * 2.0, 10.0 - rear * 0.4)
	head.z += o.smash * 4.0 + o.rush * 3.0 + o.thrust * 2.0
	c.bob = o.bob * 0.6
	c.shift = Vector3(0, 0, -3.0 - o.hurt * 2.0)
	c.ball(Vector3(0, 13, -7), Vector3(14, 12, 13), FUR)
	c.ball(Vector3(0, 13 + rear * 0.5, 2), Vector3(12, 10, 10), FUR)
	c.ball(head, Vector3(9, 8, 9), "789F0")
	# Snout, tusks and the red mouth behind them.
	c.ball(head + Vector3(0, 0, 8), Vector3(4.2, 3.4, 3.6), PINK)
	c.ball(head + Vector3(0, 1, 11), Vector3(1.8, 1.4, 1.2), "rR")
	c.ball(
		head + Vector3(0, -4.5 - o.mouth * 1.5, 5.5), Vector3(4.5, 2.0 + o.mouth * 2.0, 3.5), "Kr"
	)
	for side: int in [-1, 1]:
		var tusk: Vector3 = head + Vector3(side * 2.4, -2.5, 8.5)
		c.limb(tusk, tusk + Vector3(side * 0.4, -6.0, 1.0), 1.5, 1.1, TUSK)
		c.ball(head + Vector3(side * 7.0, 6.5, -3.0), Vector3(2.6, 2.6, 1.6), PINK)
		var eye: Vector3 = head + Vector3(side * 5.8, 2.6, 5.8)
		c.ball(eye, Vector3(1.9, 1.7, 1.9), "KR" if o.hurt == 0.0 else "K")
		# Front paws dig with three claws; hind feet push.
		var step: Vector3 = o.foot(side)
		var paw: Vector3 = Vector3(side * 9.0, 2.0, 9.0) + step
		paw = paw.lerp(Vector3(side * 8.0, 20.0, 11.0), maxf(o.raise, o.cast * 0.8))
		paw = paw.lerp(Vector3(side * 7.0, 2.0, 19.0), maxf(o.smash, o.thrust))
		c.limb(Vector3(side * 9.0, 12.0 + rear * 0.5, 3.0), paw, 4.5, 3.6, "6789")
		for claw: int in [-1, 0, 1]:
			var tip: Vector3 = Vector3(claw * 2.2, -1.0, 5.0)
			c.limb(paw + Vector3(claw * 1.8, 0, 2.0), paw + tip, 1.1, 0.8, TUSK)
		var hind: Vector3 = Vector3(side * 9.0, 2.0, -12.0) + o.foot(-side)
		c.limb(Vector3(side * 8.0, 9.0, -10.0), hind, 5.0, 3.0, "678")
		c.ball(hind + Vector3(0, -0.5, 2.0), Vector3(2.8, 1.8, 3.6), PINK)
	# Bristles, the strap and the lamp.
	for i: int in 5:
		var z: float = -16.0 + i * 4.0
		var up: float = 23.5 + rear * 0.4 - absf(i - 2.5) * 1.2
		c.limb(
			Vector3(4 - i % 2 * 8, up - 1.0, z),
			Vector3(5 - i % 2 * 10, up + 1.6, z - 1.5),
			0.9,
			0.5,
			"67"
		)
	for i: int in 9:
		var turn: float = -1.4 + i * 0.35
		var rim: Vector3 = Vector3(sin(turn) * 14.4, 13.0 + cos(turn) * 12.4, -7.0)
		c.ball(rim, Vector3(1.3, 1.3, 1.3), "ylj")
	var lamp: Vector3 = Vector3(sin(o.phase) * 0.6, 28.0, -7.0)
	c.box(lamp, Vector3(2.6, 3.2, 2.6), "nyY")
	c.ball(lamp + Vector3(0, -0.2, 1.4), Vector3(2.0, 2.0, 2.4), "Yzw", true)
	c.limb(lamp + Vector3(0, 3, 0), lamp + Vector3(0, 4.6, 0), 1.0, 1.0, "yY")
	var wag: float = sin(o.phase) * 3.0
	c.limb(Vector3(0, 8, -19), Vector3(wag * 0.5, 5, -23), 1.6, 1.2, PINK)
	c.limb(Vector3(wag * 0.5, 5, -23), Vector3(wag, 7, -26), 1.2, 0.8, PINK)


## A stump that grew an eye. Its roots walk, its two boughs strike.
func _rootknot(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean * 0.8
	c.sway = sin(o.phase) * (1.5 if o.stride > 0.0 else 0.5)
	for i: int in 7:
		var turn: float = TAU * (i + 0.5) / 7.0
		var way: Vector3 = Vector3(sin(turn), 0, cos(turn))
		var step: Vector3 = o.foot(1 if i % 2 == 0 else -1) * 0.7
		var knee: Vector3 = way * 11.0 + Vector3(0, 6.0, 0) + step * 0.5
		var tip: Vector3 = way * 17.0 + Vector3(0, 0.8, 0) + step
		c.limb(way * 6.0 + Vector3(0, 10, 0), knee, 4.0, 2.8, BARK)
		c.limb(knee, tip, 2.8, 1.2, BARK)
	c.cone(Vector3(0, 5, 0), 26.0, Vector2(12, 11), Vector2(10, 9), BARK, {"folds": 9.0})
	# The crown of leaves, and the knot on its back.
	for leaf: Vector3 in [
		Vector3(0, 35, 0),
		Vector3(-8, 33, 2),
		Vector3(8, 33, 1),
		Vector3(-4, 34, -6),
		Vector3(5, 34, -6),
		Vector3(-3, 38, 1),
		Vector3(4, 38, 0),
		Vector3(0, 33, 6)
	]:
		var stir: Vector3 = Vector3(sin(o.phase + leaf.x) * 0.7, 0, 0)
		c.ball(leaf + stir, Vector3(6, 4.6, 5.5), LEAF)
	for bud: Vector3 in [
		Vector3(-7, 37, 6), Vector3(6, 36, 6), Vector3(2, 41, 3), Vector3(-5, 38, -9)
	]:
		c.ball(bud, Vector3(1.3, 1.3, 1.3), "w")
	c.ball(Vector3(1, 18, -8.2), Vector3(4.6, 5.0, 2.6), "nmd")
	c.ball(Vector3(1, 18, -10.4), Vector3(2.0, 2.4, 1.6), "Kn")
	# The eye: lids of bark, a gold iris that narrows when it hurts.
	var eye: Vector3 = Vector3(0, 20, 9.6)
	c.ball(eye, Vector3(7.6, 7.0, 4.0), "nmdl")
	var open: float = 5.0 * (1.0 - o.hurt * 0.75) + o.mouth * 0.6
	c.ball(eye + Vector3(0, 0, 1.4), Vector3(6.0, open, 4.0), "aAw")
	c.ball(eye + Vector3(0, 0, 2.6), Vector3(3.6, minf(open, 3.8), 3.6), "yYz")
	c.ball(eye + Vector3(0, 0, 3.8), Vector3(1.3, minf(open, 3.0), 2.8), "k")
	# Boughs.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 9.0, 27, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 17.0, 31, 3), 17.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 5.0, -3.0, 0)
		c.limb(shoulder, elbow, 3.0, 2.4, BARK)
		c.limb(elbow, hand, 2.4, 1.9, BARK)
		var out: Vector3 = (hand - elbow).normalized()
		for twig: float in [-0.9, 0.0, 0.9]:
			var way: Vector3 = (out + Vector3(twig * 0.7, 0.1, twig * side * 0.4)).normalized()
			c.limb(hand, hand + way * 5.0, 1.4, 0.7, BARK)
		c.ball(hand + out * 2.0 + Vector3(side, 1.5, 0), Vector3(2.4, 1.8, 2.0), LEAF)
	if o.glow > 0.0:
		for i: int in 6:
			var turn: float = TAU * i / 6.0 + o.phase / 6.0
			var at: Vector3 = Vector3(
				sin(turn) * 19.0, 6.0 + fmod(i * 5.0 + o.phase * 3.0, 20.0), cos(turn) * 14.0
			)
			c.spark(at, "H" if i % 2 else "z", 2)


## The mine itself, risen: boulders, broken props and veins of ore.
func _overburden(c: BossCanvas, o: BossPose) -> void:
	c.turn = SIDE_TURN
	c.bob = o.bob
	c.lean = o.lean
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 7.5, 3.0, -side * 3.0) + o.foot(side)
		c.limb(Vector3(side * 6.5, 14, -1), foot + Vector3(0, 1, 0), 6.0, 5.0, ROCK)
		c.ball(foot + Vector3(0, -0.5, 1.5), Vector3(6.0, 3.6, 7.0), "1234")
	c.ball(Vector3(0, 17, -1), Vector3(11, 8, 8), "1234")
	c.ball(Vector3(0, 28, -1), Vector3(15.5, 12, 13), ROCK)
	c.ball(Vector3(-6, 33, -7), Vector3(8, 7, 6), "1234")
	c.ball(Vector3(7, 31, -8), Vector3(7, 6, 6), ROCK)
	# Head: sunk between the shoulders, two lights in a slit.
	var head: Vector3 = Vector3(0, 37, 6)
	c.ball(head, Vector3(8.5, 6.5, 7), ROCK)
	c.ball(head + Vector3(0, -1, 4.2), Vector3(6.8, 2.6, 3.6), "kK")
	for side: int in [-1, 1]:
		if o.hurt == 0.0:
			c.ball(head + Vector3(side * 3.2, -1, 7.0), Vector3(1.9, 1.4, 1.2), "Yzz", true)
	# A crate stove into its chest, props through its back.
	c.box(Vector3(0, 25, 11.0), Vector3(5.5, 4.5, 2.6), WOOD)
	c.limb(Vector3(-5, 25, 14.6), Vector3(5, 25, 14.6), 0.8, 0.8, "nn")
	c.limb(Vector3(-9, 27, -8), Vector3(-15, 47, -11), 2.0, 2.0, WOOD)
	c.limb(Vector3(8, 28, -9), Vector3(14, 49, -7), 2.2, 2.2, WOOD)
	c.limb(Vector3(-11, 40, -10), Vector3(13, 42, -9), 1.7, 1.7, WOOD)
	for vein: Array in [
		[Vector3(-9, 34, 7.5), Vector3(-11, 28, 7.4)],
		[Vector3(-11, 28, 7.4), Vector3(-8, 21, 8)],
		[Vector3(10, 33, 7.2), Vector3(8, 21, 7.6)],
		[Vector3(-4, 34, -12.6), Vector3(-7, 27, -11)],
		[Vector3(5, 31, -14), Vector3(8, 24, -10)],
		[Vector3(-15.6, 32, 0), Vector3(-14.6, 25, 2)],
		[Vector3(0, 41, 0), Vector3(2, 35, -13)]
	]:
		c.limb(vein[0], vein[1], 1.0, 0.8, "Yz" if o.glow == 0.0 else "zw")
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 15.0, 32, 0)
		var rest: Vector3 = Vector3(side * 19.0, 10, 3.0 - side * 6.0)
		var hand: Vector3 = o.hand(side, shoulder, rest, 18.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, 0, -2.0)
		c.ball(shoulder, Vector3(7.0, 7.0, 7.0), ROCK)
		c.limb(shoulder, elbow, 5.0, 4.4, ROCK)
		c.limb(elbow, hand, 4.4, 5.4, ROCK)
		c.ball(hand, Vector3(7.0, 6.6, 7.0), ROCK)
		c.ball(hand + Vector3(side * 2.0, -2.5, 4.0), Vector3(3.6, 3.2, 3.2), "2345")
		c.limb(elbow + Vector3(side * 4.2, 2, 2), hand + Vector3(side * 5, 3, 3), 0.9, 0.7, "Yz")
	if o.glow > 0.0 or o.smash > 0.9:
		for i: int in 7:
			var turn: float = TAU * i / 7.0 + o.phase / 7.0
			var up: float = 2.0 + fmod(i * 7.0 + o.phase * 4.0, 26.0)
			c.ball(Vector3(sin(turn) * 24.0, up, cos(turn) * 17.0), Vector3(1.6, 1.4, 1.6), "234")
