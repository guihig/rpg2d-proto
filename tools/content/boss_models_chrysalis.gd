extends RefCounted
## The Chrysalis's bosses as solids (see boss_canvas.gd for the space they are in): Dame
## Dustwing, the Candle Thief and the Unhatched.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const FUR: String = "2345w"
const WING: String = "p3345"
const WING_DARK: String = "pP34"
const EYE: String = "Kp"
const COAT: String = "K122"
const MASK: String = "45ww"
const WAX: String = "iaAw"
const FLAME: String = "RqYzw"
const SILK: String = "p3345Aw"
const SUN: String = "yYzww"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"dame_dustwing":
			_dustwing(c, o)
		&"candle_thief":
			_thief(c, o)
		&"the_unhatched":
			_unhatched(c, o)
		_:
			return false
	return true


## The oldest moth in the wood. She hangs in the air as if somebody held her up.
func _dustwing(c: BossCanvas, o: BossPose) -> void:
	c.bob = 6.0 + o.bob * 1.2 + sin(o.phase) * 2.0 + o.raise * 4.0 - o.smash * 6.0
	c.lean = o.lean * 0.5
	c.turn = 0.45
	c.disc(Vector2(20.0, 12.0), "Kp")
	var flap: float = sin(o.phase * 2.0) * 0.5 + o.raise * 0.6 - o.smash * 0.4
	# Wings first, behind the body: a big pair and a smaller one under it.
	for side: int in [-1, 1]:
		_wing(c, Vector3(side * 5.0, 30, -3), side, 24.0, flap, WING)
		_wing(c, Vector3(side * 4.0, 22, -4), side, 15.0, flap * 0.7 - 0.3, WING_DARK)
	# Abdomen, in rings, hanging down.
	for i: int in 4:
		var ring: float = 7.0 - i * 1.3
		c.ball(Vector3(0, 21.0 - i * 4.4, -3.0 - i * 1.4), Vector3(ring, 3.4, ring), FUR)
	c.ball(Vector3(0, 30, 0), Vector3(9.0, 8.0, 8.0), FUR)
	# A collar of fur, then the head with its great eyes.
	c.ball(Vector3(0, 35, 2), Vector3(10.0, 4.0, 8.0), "345ww")
	var head: Vector3 = Vector3(0, 40.0 - o.hurt * 2.0, 4.0 + o.thrust * 2.0)
	c.ball(head, Vector3(6.4, 5.6, 5.4), FUR)
	for side: int in [-1, 1]:
		c.ball(head + Vector3(side * 4.2, 0.6, 3.0), Vector3(2.8, 3.2, 2.4), EYE)
		if o.hurt == 0.0:
			c.ball(head + Vector3(side * 4.6, 1.8, 4.6), Vector3(0.8, 0.8, 0.6), "w", true)
		# Feathered feelers.
		var root: Vector3 = head + Vector3(side * 2.0, 4.6, 1.0)
		var tip: Vector3 = root + Vector3(side * 9.0, 8.0 + o.cast * 2.0, 3.0)
		c.limb(root, tip, 0.9, 0.6, "34")
		for j: int in 4:
			var at: Vector3 = root.lerp(tip, 0.3 + j * 0.18)
			c.limb(at, at + Vector3(side * 2.4, -1.4, 0.6), 0.6, 0.4, "45")
	if o.mouth > 0.2:
		c.ball(head + Vector3(0, -3.0, 4.6), Vector3(1.6, o.mouth * 1.8, 1.2), "K")
	# Little legs, tucked.
	for side: int in [-1, 1]:
		for j: int in 3:
			var hip: Vector3 = Vector3(side * 5.0, 28.0 - j * 2.0, 5.0)
			c.limb(hip, hip + Vector3(side * 4.0, -6.0, 3.0), 1.0, 0.7, "234")
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 14:
			var turn: float = TAU * i / 14.0 + o.phase
			var reach: float = 16.0 + (i % 3) * 6.0
			c.spark(
				Vector3(cos(turn) * reach, 28.0 + sin(turn * 2.0) * 10.0, sin(turn) * reach),
				"v" if i % 2 else "z"
			)


## A wing out to `side`: lobes, darker toward the tip, an eye spot in the middle.
func _wing(c: BossCanvas, root: Vector3, side: int, span: float, flap: float, ramp: String) -> void:
	var way: Vector3 = Vector3(side * cos(flap), sin(flap) + 0.25, -0.3).normalized()
	for i: int in 5:
		var t: float = (i + 0.5) / 5.0
		var at: Vector3 = root + way * span * t + Vector3(0, -i * 0.6, -i * 0.4)
		var size: float = span * (0.34 - t * 0.12)
		c.ball(at, Vector3(size, size * 1.15, 1.4), ramp)
	var spot: Vector3 = root + way * span * 0.55 + Vector3(0, 0, 1.2)
	c.ball(spot, Vector3(2.6, 2.6, 0.6), "yYz", true)
	c.ball(spot + Vector3(0, 0, 0.4), Vector3(1.2, 1.2, 0.4), "K")


## Long fingers, soft shoes, and a coat lined with every light anybody left alone.
func _thief(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean * 1.2 + o.rush * 4.0
	c.turn = 0.4
	c.disc(Vector2(15.0, 10.0), "Kp")
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 5.0, 1.5, 0) + o.foot(side)
		c.limb(Vector3(side * 4.0, 18, 0), foot + Vector3(0, 3, 0), 2.6, 2.2, "K12")
		c.ball(foot + Vector3(0, 0.4, 2.0), Vector3(3.0, 2.0, 5.0), "K1")
	c.cone(
		Vector3(0, 7, 0),
		26.0,
		Vector2(13.0, 9.0),
		Vector2(8.0, 6.0),
		COAT,
		{"folds": 7.0, "phase": o.phase * 0.6, "hem": 3.0, "panel": "yYz", "panel_width": 0.12}
	)
	# The coat's lining: stolen lights, winking.
	for i: int in 9:
		var turn: float = PI * 0.75 + i * 0.2
		var lit: String = "z" if (i + int(o.phase * 2.0)) % 3 else "Y"
		c.spark(Vector3(cos(turn) * 11.0, 10.0 + (i % 4) * 4.0, sin(turn) * 8.0), lit)
	c.ball(Vector3(0, 35, 0), Vector3(9.0, 7.0, 6.6), COAT)
	# Hood and mask.
	var head: Vector3 = Vector3(0, 45.0 - o.hurt * 2.0, 1.0 + o.thrust * 2.0)
	c.ball(head + Vector3(0, 1.0, -1.0), Vector3(7.4, 8.0, 7.0), COAT)
	c.limb(head + Vector3(0, 6.0, -3.0), head + Vector3(0, 13.0, -9.0), 3.6, 0.6, COAT)
	c.ball(head + Vector3(0, -0.6, 3.8), Vector3(4.8, 4.6, 3.2), MASK)
	for side: int in [-1, 1]:
		c.ball(head + Vector3(side * 2.0, 0.4, 6.4), Vector3(1.2, 0.9, 0.6), "K")
		if o.hurt == 0.0:
			c.ball(head + Vector3(side * 2.0, 0.4, 6.9), Vector3(0.6, 0.5, 0.4), "z", true)
	if o.mouth > 0.2:
		c.ball(head + Vector3(0, -2.6, 6.4), Vector3(1.4, o.mouth * 1.4, 0.8), "K")
	# Arms long enough for any pocket. The right hand has a candle; the left reaches.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 9.0, 38, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 14.0, 20, 7), 20.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, -1.0, -2.0)
		c.limb(shoulder, elbow, 3.0, 2.4, COAT)
		c.limb(elbow, hand, 2.4, 1.6, COAT)
		c.ball(hand, Vector3(2.2, 2.2, 2.2), "eE")
		if side > 0:
			_candle(c, o, hand + Vector3(0, 2.0, 1.0))
		else:
			for f: int in 4:
				var finger: Vector3 = hand + Vector3(-1.0 - f * 0.4, -1.0, 1.0 + f * 0.8)
				c.limb(finger, finger + Vector3(-2.0, -3.4, 1.0), 0.6, 0.4, "eE")


func _candle(c: BossCanvas, o: BossPose, at: Vector3) -> void:
	c.limb(at, at + Vector3(0, 9, 0), 1.6, 1.4, WAX)
	var lit: float = 1.0 + o.glow * 1.5 + o.cast
	c.ball(at + Vector3(0, 12.0, 0), Vector3(1.6, 2.4 * lit, 1.6), FLAME, true)
	c.ball(at + Vector3(0, -0.4, 0), Vector3(3.0, 1.0, 3.0), "yY")


## A cocoon as tall as a house, wet silk on the outside and a sun on the inside.
func _unhatched(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.6 + o.raise * 3.0 - o.smash * 5.0
	c.lean = o.lean * 0.4
	c.turn = 0.3
	c.disc(Vector2(22.0, 14.0), "Kp")
	# Silk ropes that tie it to the floor.
	for i: int in 6:
		var turn: float = TAU * i / 6.0 + 0.3
		var low: Vector3 = Vector3(cos(turn) * 22.0, 0.5, sin(turn) * 16.0)
		c.limb(low, Vector3(cos(turn) * 10.0, 16.0, sin(turn) * 8.0), 1.0, 2.2, "345A")
	var open: float = clampf(0.35 + o.raise * 0.4 + o.cast * 0.3 + o.glow * 0.3, 0.0, 1.0)
	var breathe: float = 1.0 + sin(o.phase) * 0.03
	# The husk, in two halves that part at the front.
	for side: int in [-1, 1]:
		var half: Vector3 = Vector3(side * (4.0 + open * 4.0), 30, -1.0)
		c.ball(half, Vector3(12.0 * breathe, 26.0, 14.0), SILK)
	# Bands of silk around it.
	for i: int in 5:
		var y: float = 12.0 + i * 9.0
		var wide: float = 16.0 - absf(i - 2.0) * 2.6
		c.ball(Vector3(0, y, -2.0), Vector3(wide, 1.6, 13.5), "345A")
	# The sun inside, showing through the split.
	var core: Vector3 = Vector3(0, 30 + sin(o.phase) * 1.0, 6.0 + open * 3.0)
	c.ball(core, Vector3(4.0 + open * 6.0, 16.0, 4.0), SUN, true)
	c.ball(core + Vector3(0, 2.0, 2.0), Vector3(2.4 + open * 3.0, 6.0, 2.0), "zww", true)
	if o.hurt == 0.0:
		c.ball(core + Vector3(0, 6.0, 3.6), Vector3(2.4, 1.4, 0.6), "K")
		c.ball(core + Vector3(0, 6.0, 4.2), Vector3(1.0, 1.0, 0.4), "w", true)
	# Wings not yet ready, crumpled on its back.
	for side: int in [-1, 1]:
		var root: Vector3 = Vector3(side * 8.0, 42, -10)
		c.ball(root + Vector3(side * 6.0, 2.0 + o.raise * 4.0, -2.0), Vector3(7.0, 9.0, 1.6), "pP3")
		c.ball(root + Vector3(side * 10.0, -4.0, -3.0), Vector3(4.0, 6.0, 1.2), "pP")
	c.ball(Vector3(0, 57, -1), Vector3(7.0, 5.0, 7.0), SILK)
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 12:
			var turn: float = TAU * i / 12.0 + o.phase * 0.5
			c.spark(Vector3(cos(turn) * 24.0, 30.0 + sin(turn) * 22.0, sin(turn) * 10.0), "z")
