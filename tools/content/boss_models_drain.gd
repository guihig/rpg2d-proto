extends RefCounted
## The Drain's bosses as solids (see boss_canvas.gd for the space they are in): the
## Stopper, Mother Limescale, the Tangle and the Long Thirst.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const STONE: String = "12345"
const IRON: String = "K1234"
const BRASS: String = "nyYz"
const VERDIGRIS: String = "gtTu"
const COPPER: String = "fdDS"
const LIME: String = "9iaAw"
const CHALK: String = "45ww"
const HAIR: String = "Knml"
const PORCELAIN: String = "345ww"
const ENAMEL: String = "bBBc"
const CRACKS: Array[Array] = [
	[Vector3(-9, 48, 6.6), Vector3(-5, 44, 7.6)],
	[Vector3(-5, 44, 7.6), Vector3(-8, 41, 7.4)],
	[Vector3(9, 49, 6), Vector3(6, 45, 7.6)],
	[Vector3(-8, 46, -8.6), Vector3(-3, 42, -9)],
	[Vector3(-3, 42, -9), Vector3(-6, 36, -9)],
	[Vector3(7, 45, -8.8), Vector3(4, 39, -9.4)],
]
const WATER: String = "bBcu"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"the_stopper":
			_stopper(c, o)
		&"mother_limescale":
			_limescale(c, o)
		&"the_tangle":
			_tangle(c, o)
		&"long_thirst":
			_thirst(c, o)
		_:
			return false
	return true


## It was put there to keep something down. Then somebody pulled the chain.
func _stopper(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.8 + o.raise * 3.0
	c.lean = o.lean * 0.8
	c.turn = 0.35
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 9.0, 2.0, 0) + o.foot(side) * 0.7
		c.ball(foot + Vector3(0, 1.4, 1.6), Vector3(6.0, 4.6, 7.0), STONE)
	# A plug: narrow at the foot, broad at the shoulder, with a worn rubber lip.
	c.cone(
		Vector3(0, 6, 0),
		34.0,
		Vector2(14.6, 12.6),
		Vector2(20.0, 17.0),
		STONE,
		{"folds": 3.0, "phase": 1.0}
	)
	for i: int in 26:
		var turn: float = TAU * i / 26.0
		c.ball(
			Vector3(sin(turn) * 19.6, 36.0 + sin(turn * 3.0) * 0.6, cos(turn) * 16.6),
			Vector3(3.2, 3.0, 3.2),
			"K12"
		)
	c.ball(Vector3(0, 41, 0), Vector3(19.4, 5.4, 16.4), STONE)
	for i: int in 9:
		var turn: float = i * 0.7 + 0.4
		var at: Vector3 = Vector3(sin(turn) * 16.6, 12.0 + (i * 7) % 18, cos(turn) * 14.4)
		c.ball(at, Vector3(3.0, 2.0 + i % 2, 2.4), "gGh" if i % 3 else VERDIGRIS)
	# The face somebody carved on it, so that people would leave it alone.
	var face: Vector3 = Vector3(0, 25.0 - o.hurt * 1.6, 15.4)
	for side: int in [-1, 1]:
		c.limb(
			face + Vector3(side * 2.4, 5.4 - o.raise, 1.4),
			face + Vector3(side * 9.8, 7.4 + o.raise * 1.6, -1.4),
			2.2,
			1.7,
			STONE
		)
		c.ball(face + Vector3(side * 6.0, 2.0, 0.2), Vector3(3.6, 3.0, 2.0), "K1")
		c.ball(
			face + Vector3(side * 6.0, 2.0, 1.8), Vector3(1.9, 1.9 - o.hurt * 1.3, 1.0), "Tuw", true
		)
	c.ball(face + Vector3(0, -0.6, 2.0), Vector3(2.4, 3.6, 2.2), STONE)
	var gape: float = 1.6 + o.mouth * 4.0
	c.ball(face + Vector3(0, -8.0, 0.0), Vector3(8.4, gape, 2.0), "k1")
	for i: int in 4:
		c.box(
			face + Vector3((i - 1.5) * 3.8, -8.0 + gape - 0.4, 1.4), Vector3(1.5, 1.5, 0.8), "45w"
		)
	# The ring in its head, and the chain nobody should have pulled.
	var ring: Vector3 = Vector3(0, 53, 0)
	for i: int in 14:
		var turn: float = TAU * i / 14.0
		c.ball(ring + Vector3(cos(turn) * 6.6, sin(turn) * 6.6, 0), Vector3(2.2, 2.2, 2.2), BRASS)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 19.0, 37, 1)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 25.0, 15, 9), 19.0)
		for i: int in 8:
			var t: float = i / 7.0
			var link: Vector3 = shoulder.lerp(hand, t) + Vector3(side * sin(t * PI) * 3.4, 0, 0)
			c.ball(link, Vector3(2.5, 2.9, 2.5) if i % 2 else Vector3(1.8, 2.4, 1.8), IRON)
		c.ball(hand, Vector3(6.6, 6.0, 6.6), STONE)
		c.ball(hand + Vector3(0, 3.6, 0), Vector3(3.4, 1.6, 3.4), BRASS)
	if o.glow > 0.0:
		_drops(c, o, 27.0, 16, "u", "c")


## Drop by drop. She has never once been in a hurry.
func _limescale(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.8
	c.lean = o.lean * 0.7
	c.turn = 0.3
	c.disc(Vector2(24.0, 18.0), "iaAw")
	# Terraces, each with a rim and a little water in it.
	for step: int in 4:
		var wide: float = 20.0 - step * 3.6
		var high: float = 4.0 + step * 7.0
		c.cone(
			Vector3(0, high - 4.0, 0),
			8.0,
			Vector2(wide, wide * 0.8),
			Vector2(wide - 2.4, (wide - 2.4) * 0.8),
			LIME,
			{"folds": 11.0 + step, "phase": step * 1.3}
		)
		for i: int in 18:
			var turn: float = TAU * i / 18.0 + step * 0.4
			var at: Vector3 = Vector3(sin(turn) * wide, high, cos(turn) * wide * 0.8)
			c.ball(at, Vector3(2.5, 1.7, 2.5), LIME)
			if i % 3 == 0:
				c.limb(at, at - Vector3(0, 3.6 + (i * 5) % 4, 0), 1.4, 0.4, CHALK)
			if i % 3 == 1:
				c.ball(at + Vector3(0, 0.9, 0), Vector3(1.9, 1.0, 1.9), "Tuw")
	c.ball(Vector3(0, 35, 0), Vector3(10.6, 7.6, 8.4), LIME)
	# Her head is the kettle it all began in, furred up to the lid.
	var head: Vector3 = Vector3(0, 48.0 - o.hurt * 2.0, 2.0 + o.thrust * 2.4)
	c.ball(head, Vector3(11.4, 9.6, 10.0), ENAMEL)
	c.ball(head + Vector3(0, -5.6, 0), Vector3(11.8, 4.2, 10.2), LIME)
	c.ball(head + Vector3(0, 7.4 + o.mouth * 1.4, 0), Vector3(7.4, 2.4, 6.4), VERDIGRIS)
	c.ball(head + Vector3(0, 10.4 + o.mouth * 1.4, 0), Vector3(2.0, 2.0, 2.0), BRASS)
	for i: int in 8:
		var from: float = (i - 4) * 0.42
		var to: float = (i - 3) * 0.42
		c.limb(
			head + Vector3(sin(from) * 13.0, 4.0 + cos(from) * 12.0, -1.6),
			head + Vector3(sin(to) * 13.0, 4.0 + cos(to) * 12.0, -1.6),
			2.0,
			2.0,
			COPPER
		)
	c.limb(head + Vector3(9, -2, 3), head + Vector3(16, 2, 7), 3.4, 2.4, ENAMEL)
	c.limb(head + Vector3(16, 2, 7), head + Vector3(18.4, 6.4, 8.4), 2.3, 2.7, BRASS)
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 4.2, 1.4, 8.6)
		c.ball(eye, Vector3(2.6, 2.6, 1.6), "K1")
		c.ball(eye + Vector3(0, -0.2, 1.3), Vector3(1.5, 1.6 - o.hurt, 0.9), "Tuw", true)
		c.limb(
			eye + Vector3(-side * 1.8, 3.4, 0.4), eye + Vector3(side * 3.0, 2.6, 0), 1.3, 0.8, CHALK
		)
	c.ball(head + Vector3(0, -4.0, 10.0), Vector3(3.4, 0.9 + o.mouth * 2.2, 1.4), "kr")
	for side: int in [-1, 1]:
		for i: int in 3:
			var at: Vector3 = head + Vector3(side * (6.4 + i * 2.4), -5.0 + i * 0.8, 7.4 - i * 2.6)
			c.limb(at, at - Vector3(0, 4.0 + (i * 2) % 3, 0), 1.7, 0.4, CHALK)
	for i: int in 4:
		var up: float = fmod(i * 3.4 + o.phase * 2.2, 13.0)
		var puff: Vector3 = head + Vector3(18.6 + sin(up) * 1.6, 9.0 + up * 0.8, 8.4)
		c.ball(puff, Vector3.ONE * (1.4 + up * 0.14 + o.glow), "5ww")
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 10.0, 36, 1)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 21.0, 26, 11), 17.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 3.0, -3.0, 0)
		c.limb(shoulder, elbow, 4.2, 3.6, LIME)
		c.limb(elbow, hand, 3.8, 4.4, LIME)
		for i: int in 4:
			var tip: Vector3 = Vector3((i - 1.5) * 2.4, -7.0 + o.raise * 14.0 + o.cast * 12.0, 4.0)
			c.limb(hand + Vector3(0, 0, 1), hand + Vector3(0, 0, 1) + tip, 1.9, 0.4, CHALK)
	if o.glow > 0.0:
		_drops(c, o, 27.0, 16, "w", "A")


## Everything that ever went down a plughole, and all of it holding on.
func _tangle(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob + sin(o.phase) * 0.6
	c.lean = o.lean
	c.turn = 0.3
	var middle: Vector3 = Vector3(0, 27.0 + o.raise * 3.0 - o.smash * 4.0, 0)
	for i: int in 7:
		var turn: float = TAU * i / 7.0 + 0.3
		var step: float = sin(o.phase + i * 2.0) * (1.0 + o.stride * 0.5)
		var foot: Vector3 = Vector3(sin(turn) * (18.0 + step), 1.6, cos(turn) * (15.0 + step))
		var knee: Vector3 = Vector3(sin(turn) * 16.0, 11.0 + step, cos(turn) * 13.0)
		c.limb(middle + Vector3(sin(turn) * 9.0, -8, cos(turn) * 8.0), knee, 4.6, 3.4, HAIR)
		c.limb(knee, foot, 3.4, 1.2, HAIR)
	c.ball(middle, Vector3(18.6, 17.0, 15.6), HAIR)
	# Strands, wound round and round.
	for i: int in 46:
		var t: float = i / 45.0
		var up: float = cos(t * PI)
		var ring: float = sqrt(1.0 - up * up)
		var turn: float = i * 2.4 + sin(o.phase + i) * 0.1
		var at: Vector3 = middle
		at += Vector3(sin(turn) * ring * 18.4, up * 16.6, cos(turn) * ring * 15.4)
		var way: Vector3 = Vector3(cos(turn), 0.5 * sin(i * 1.7), -sin(turn)) * 5.0
		c.limb(at - way, at + way, 1.7, 0.9, ["nmlj", "Knm", "mljj"][i % 3])
	for side: int in [-1, 1]:
		var eye: Vector3 = middle + Vector3(side * 6.4, 4.0 - o.hurt * 2.0, 14.0)
		c.ball(eye, Vector3(4.4, 4.6, 3.0), "k")
		c.ball(eye + Vector3(0, 0, 2.2), Vector3(3.0, 3.2 - o.hurt * 2.0, 1.4), "yzw", true)
		c.ball(eye + Vector3(-side * 0.6, -0.3, 3.4), Vector3(1.1, 1.8 - o.hurt, 0.7), "k")
	var gape: float = 1.4 + o.mouth * 5.0
	c.ball(middle + Vector3(0, -6.6, 13.6), Vector3(8.0, gape, 3.0), "kr")
	for i: int in 5:
		# The teeth are combs. Most of a comb, anyway.
		var tooth: Vector3 = middle + Vector3((i - 2) * 2.8, -6.6 + gape, 15.4)
		c.limb(tooth, tooth - Vector3(0, 2.4 + o.mouth * 1.6, 0), 0.9, 0.6, "Eww")
	# What it caught: a ring, a spoon, a brush, a key, and somebody's duck.
	c.ball(middle + Vector3(-11, 10, 9), Vector3(3.2, 3.2, 1.4), "yYz")
	c.ball(middle + Vector3(-11, 10, 10.2), Vector3(1.8, 1.8, 1.0), HAIR)
	c.ball(middle + Vector3(-11, 13.4, 10), Vector3(1.4, 1.4, 1.2), "Tuw")
	c.limb(middle + Vector3(12, -4, 10), middle + Vector3(17, 5, 9), 1.0, 1.0, "345w")
	c.ball(middle + Vector3(17.6, 6.6, 9), Vector3(2.6, 3.4, 1.6), "345w")
	c.limb(middle + Vector3(-14, -6, 9), middle + Vector3(-19, 1, 6), 1.3, 1.3, "rRq")
	c.limb(middle + Vector3(-19, 1, 6), middle + Vector3(-21, 4, 5), 2.2, 2.2, "5ww")
	c.limb(middle + Vector3(9, 13, -9), middle + Vector3(13, 18, -9), 1.2, 1.2, BRASS)
	c.ball(middle + Vector3(14, 20, -9), Vector3(2.8, 2.8, 1.4), BRASS)
	var duck: Vector3 = middle + Vector3(2.0, 18.6 + absf(sin(o.phase)) * 0.8, 3.0)
	c.ball(duck, Vector3(5.6, 3.8, 5.4), "yYzz")
	c.ball(duck + Vector3(0, 5.0, 2.6), Vector3(3.6, 3.4, 3.4), "Yzz")
	c.limb(duck + Vector3(0, 4.4, 5.4), duck + Vector3(0, 4.2, 8.0), 1.4, 0.8, "qY")
	for side: int in [-1, 1]:
		c.ball(duck + Vector3(side * 1.9, 5.8, 5.2), Vector3(0.8, 0.9, 0.6), "k")
		var shoulder: Vector3 = middle + Vector3(side * 15.0, 5, 3)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 26.0, 17, 12), 20.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, 3.0, 0)
		c.limb(shoulder, elbow, 4.6, 3.8, HAIR)
		c.limb(elbow, hand, 3.8, 3.0, HAIR)
		for i: int in 5:
			var out: Vector3 = Vector3((i - 2) * 2.6, -5.0 + o.raise * 11.0 + o.cast * 9.0, 3.4)
			c.limb(hand, hand + out, 1.7, 0.5, "nmlj" if i % 2 else HAIR)
	if o.glow > 0.0:
		_drops(c, o, 27.0, 14, "c", "u")


## It lay down there with its mouth open. This is what the sea ran away from.
func _thirst(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean
	c.turn = 0.35
	c.disc(Vector2(23.0, 16.0), "12345")
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 8.0, 2.0, 0) + o.foot(side)
		var knee: Vector3 = Vector3(side * 9.6, 13, 4) + o.foot(side) * 0.5
		c.limb(Vector3(side * 5.4, 23, 0), knee, 4.2, 3.2, PORCELAIN)
		c.limb(knee, foot + Vector3(0, 2, 0), 3.6, 3.0, PORCELAIN)
		c.ball(foot + Vector3(0, 0.6, 3.0), Vector3(4.8, 2.8, 6.6), PORCELAIN)
	# Ribs, and behind them all the water it has not enjoyed.
	c.ball(Vector3(0, 24, 0), Vector3(9.0, 5.0, 6.8), PORCELAIN)
	c.ball(Vector3(0, 34, 0), Vector3(11.0, 11.0, 7.6), WATER, true)
	for i: int in 4:
		var high: float = 27.0 + i * 4.4
		var wide: float = 11.0 + i * 0.9
		for n: int in 13:
			var turn: float = -2.2 + n * 0.3667
			if absf(turn) < 0.18:
				continue
			c.ball(
				Vector3(sin(turn) * wide, high - absf(turn) * 1.2, cos(turn) * (8.0 + i * 0.4)),
				Vector3(1.9, 1.5, 1.9),
				PORCELAIN
			)
	c.limb(Vector3(0, 24, -8), Vector3(0, 48, -7), 2.8, 2.8, PORCELAIN)
	c.ball(Vector3(0, 46, -1), Vector3(14.6, 5.0, 8.0), PORCELAIN)
	for i: int in 12:
		var turn: float = TAU * i / 12.0
		c.ball(Vector3(sin(turn) * 9.4, 22.4, cos(turn) * 7.4), Vector3(2.4, 1.9, 2.4), VERDIGRIS)
	# Crazed all over, like an old basin.
	for crack: Array in CRACKS:
		c.limb(crack[0], crack[1], 0.7, 0.4, "12")
	# The head tips back into a funnel when it opens.
	var head: Vector3 = Vector3(0, 57.0 - o.hurt * 2.6, 4.0 + o.thrust * 3.0)
	c.limb(Vector3(0, 47, 0), head, 4.0, 4.4, PORCELAIN)
	c.ball(head, Vector3(8.6, 8.4, 8.0), PORCELAIN)
	var gape: float = 2.4 + o.mouth * 4.0 + o.glow * 1.4
	var mouth: Vector3 = head + Vector3(0, -3.4, 7.0)
	for i: int in 14:
		var turn: float = TAU * i / 14.0
		var lip: Vector3 = Vector3(cos(turn) * (gape + 2.6), sin(turn) * (gape + 0.8), 2.6)
		c.limb(mouth, mouth + lip, 2.0, 1.7, COPPER)
	c.ball(mouth + Vector3(0, 0, 3.2), Vector3(gape + 1.2, gape, 1.4), "k1")
	if o.mouth > 0.2 or o.glow > 0.0:
		for i: int in 5:
			var turn: float = o.phase + TAU * i / 5.0
			var near: Vector3 = Vector3(cos(turn), sin(turn) * 0.8, 0.2) * gape * 0.7
			c.ball(mouth + near + Vector3(0, 0, 4.4), Vector3(1.1, 1.1, 0.8), "cuw", true)
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 4.0, 3.2, 6.0)
		c.ball(eye, Vector3(2.5, 2.3, 1.6), "K")
		c.ball(eye + Vector3(0, 0, 1.4), Vector3(1.3, 1.4 - o.hurt, 0.9), "cuw", true)
		c.limb(
			eye + Vector3(-side * 1.6, 2.6, 0.6),
			eye + Vector3(side * 3.0, 3.8, -1),
			1.4,
			0.9,
			PORCELAIN
		)
	# A crown of taps. Every one of them is on.
	for i: int in 7:
		var turn: float = TAU * i / 7.0
		var root: Vector3 = head + Vector3(sin(turn) * 7.0, 6.6, cos(turn) * 6.4)
		var tip: Vector3 = root + Vector3(sin(turn) * 1.6, 6.0, cos(turn) * 1.4)
		c.limb(root, tip, 1.7, 1.7, BRASS)
		c.limb(
			tip + Vector3(-2.6, 1, 0), tip + Vector3(2.6, 1, 0), 1.1, 1.1, "rRq" if i % 2 else "bBc"
		)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 14.0, 46, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 11.0, 25, 16), 22.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 8.0, -4.0, -2.0)
		c.ball(shoulder, Vector3(4.8, 4.4, 4.8), PORCELAIN)
		c.limb(shoulder, elbow, 3.6, 3.0, PORCELAIN)
		c.limb(elbow, hand, 3.4, 3.2, PORCELAIN)
		# Cupped. It has been asking for a very long time.
		c.ball(hand + Vector3(0, 0, 1.6), Vector3(4.8, 3.2, 5.0), PORCELAIN)
		for i: int in 4:
			var root: Vector3 = hand + Vector3((i - 1.5) * 2.6, 0, 5.0)
			c.limb(root, root + Vector3(0, 4.0 - o.smash * 6.0, 2.4), 1.5, 0.9, PORCELAIN)
	if o.glow > 0.0:
		_drops(c, o, 28.0, 20, "c", "u")


## Water, going up and in.
func _drops(c: BossCanvas, o: BossPose, wide: float, count: int, one: String, two: String) -> void:
	for i: int in count:
		var turn: float = TAU * i / count + o.phase / count
		var up: float = 5.0 + fmod(i * 9.0 + o.phase * 4.0, 46.0)
		c.spark(Vector3(sin(turn) * wide, up, cos(turn) * wide * 0.7), one if i % 2 else two, 2)
