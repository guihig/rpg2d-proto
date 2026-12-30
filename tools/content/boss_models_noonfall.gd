extends RefCounted
## Noonfall's bosses as solids (see boss_canvas.gd for the space they are in): the
## Glassblower, Lady Facet, the Last Spark and High Noon.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const LEATHER: String = "0987"
const APRON: String = "K0987"
const SKIN: String = "dDE"
const GLASS: String = "K12P5"
const BRIGHT: String = "qYzw"
const PRISM: String = "tTuw"
const COAL: String = "K1q"
const FLAME: String = "RqYzw"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"the_gaffer":
			_gaffer(c, o)
		&"lady_facet":
			_facet(c, o)
		&"the_last_spark":
			_spark(c, o)
		&"high_noon":
			_noon(c, o)
		_:
			return false
	return true


## A barrel of a man in a hide apron, goggles on, and the longest pipe in the crater.
func _gaffer(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean + o.smash * 3.0
	c.turn = 0.4
	c.disc(Vector2(17.0, 11.0), "Kp")
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 6.0, 1.5, 0) + o.foot(side)
		c.limb(Vector3(side * 5.0, 16, 0), foot + Vector3(0, 3, 0), 4.0, 3.4, LEATHER)
		c.ball(foot + Vector3(0, 0.6, 2.0), Vector3(4.0, 2.4, 5.4), "K1")
	# The belly, then the apron over it.
	c.ball(Vector3(0, 26, 0), Vector3(13.0, 12.0, 11.0), SKIN)
	c.cone(Vector3(0, 12, 2), 22.0, Vector2(12.0, 10.0), Vector2(10.0, 9.0), APRON, {"hem": 2.0})
	c.ball(Vector3(0, 38, 0), Vector3(12.0, 6.0, 9.0), SKIN)
	var head: Vector3 = Vector3(0, 46.0 - o.hurt * 2.0, 2.0 + o.thrust * 2.0)
	c.ball(head, Vector3(6.6, 6.4, 6.0), SKIN)
	c.ball(head + Vector3(0, -3.0, 2.0), Vector3(6.0, 3.6, 5.0), "nml")
	for side: int in [-1, 1]:
		c.ball(head + Vector3(side * 2.6, 1.4, 5.0), Vector3(2.2, 2.2, 1.4), "yY")
		var lens: String = "Yzw" if o.hurt == 0.0 else "K"
		c.ball(head + Vector3(side * 2.6, 1.4, 5.8), Vector3(1.4, 1.4, 0.8), lens, true)
	c.ball(head + Vector3(0, 1.4, -1.0), Vector3(7.2, 1.0, 6.4), "K1")
	# Arms: both on the pipe, which points where he means to blow.
	var reach: float = 18.0 + o.thrust * 6.0 + o.cast * 4.0
	var grip: Vector3 = Vector3(4.0, 34, 10.0)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 12.0, 38, 0)
		var hand: Vector3 = o.hand(side, shoulder, grip + Vector3(side * 2.0, 0, side * 3.0), 18.0)
		c.limb(shoulder, hand, 4.0, 3.2, SKIN)
		c.ball(hand, Vector3(3.0, 3.0, 3.0), "dD")
	var mouth: Vector3 = head + Vector3(0, -2.0, 6.0)
	var bulb: Vector3 = mouth + Vector3(8.0, -6.0 - o.smash * 6.0, reach)
	c.limb(mouth, bulb, 1.0, 1.0, "12")
	var swell: float = 4.0 + o.glow * 3.0 + o.cast * 3.0 + o.raise * 2.0
	c.ball(bulb, Vector3(swell, swell, swell), BRIGHT, true)
	c.ball(
		bulb + Vector3(-1.0, 1.0, 1.0), Vector3(swell * 0.4, swell * 0.4, swell * 0.4), "w", true
	)


## Tall and faceted, in a gown of split light; whatever you throw at her comes back in colors.
func _facet(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob + sin(o.phase) * 1.0
	c.lean = o.lean * 0.6 + o.rush * 3.0
	c.turn = 0.35
	c.disc(Vector2(15.0, 10.0), "Kp")
	c.cone(
		Vector3(0, 1, 0),
		32.0,
		Vector2(15.0, 11.0),
		Vector2(6.0, 5.0),
		GLASS,
		{"folds": 6.0, "phase": 0.0, "panel": PRISM, "panel_width": 0.25}
	)
	c.ball(Vector3(0, 36, 0), Vector3(7.0, 5.0, 5.0), GLASS)
	# A collar of shards standing up behind the head.
	for i: int in 7:
		var turn: float = PI * (0.15 + i * 0.117)
		var root: Vector3 = Vector3(cos(turn) * 6.0, 40, -3.0 + sin(turn) * 1.0)
		var tip: Vector3 = root + Vector3(cos(turn) * 9.0, 8.0 + (i % 2) * 5.0, -2.0)
		c.limb(root, tip, 1.8, 0.3, PRISM if i % 2 else GLASS)
	var head: Vector3 = Vector3(0, 46.0 - o.hurt * 2.0, 1.0 + o.thrust * 2.0)
	c.ball(head, Vector3(5.0, 6.4, 4.6), "P5w")
	c.ball(head + Vector3(0, 0, 4.2), Vector3(3.0, 1.2, 0.8), "K")
	if o.hurt == 0.0:
		c.ball(head + Vector3(0, 0, 4.8), Vector3(2.0, 0.6, 0.4), "u", true)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 7.0, 36, 0)
		var rest: Vector3 = Vector3(side * 13.0, 26 + o.cast * 10.0, 6)
		var hand: Vector3 = o.hand(side, shoulder, rest, 16.0)
		c.limb(shoulder, hand, 1.8, 1.2, "P5")
		if o.cast > 0.0 or o.glow > 0.0:
			c.ball(hand, Vector3(2.4, 2.4, 2.4), PRISM, true)
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 10:
			var turn: float = TAU * i / 10.0 + o.phase
			c.spark(Vector3(cos(turn) * 18.0, 28.0 + sin(turn * 3.0) * 8.0, sin(turn) * 12.0), "u")


## A hound made of the last coal of the fire that fell. It has never once sat down.
func _spark(c: BossCanvas, o: BossPose) -> void:
	c.grow = 1.25
	c.bob = o.bob + absf(sin(o.phase * 2.0)) * 0.4 * o.stride + o.raise * 4.0
	c.lean = o.lean + o.rush * 3.0
	c.turn = 0.5
	c.disc(Vector2(20.0, 10.0), "Kp")
	var stride: float = sin(o.phase * 2.0) * (o.stride + o.rush * 6.0)
	for front: int in [-1, 1]:
		for side: int in [-1, 1]:
			var hip: Vector3 = Vector3(side * 6.0, 16, front * 11.0)
			var swing: float = stride * side * front
			var paw: Vector3 = Vector3(side * 7.0, 2.0, front * 12.0 + swing)
			var knee: Vector3 = (hip + paw) * 0.5 + Vector3(0, 1.0, -front * 2.0)
			c.limb(hip, knee, 3.4, 2.6, COAL)
			c.limb(knee, paw, 2.6, 2.0, COAL)
			c.ball(paw, Vector3(2.8, 1.8, 3.4), "K1")
	# The body, cracked and glowing in the cracks.
	c.ball(Vector3(0, 20, 0), Vector3(10.0, 8.0, 17.0), COAL)
	for i: int in 5:
		c.ball(
			Vector3(0, 21.0 + (i % 2) * 2.0, -12.0 + i * 6.0), Vector3(9.0, 1.0, 1.0), "qY", true
		)
	var head: Vector3 = Vector3(0, 27.0 + o.raise * 4.0 - o.smash * 6.0, 18.0 + o.thrust * 4.0)
	c.limb(Vector3(0, 22, 12), head, 6.0, 5.0, COAL)
	c.ball(head, Vector3(6.0, 5.4, 6.6), COAL)
	c.ball(head + Vector3(0, -1.6, 6.0), Vector3(3.6, 3.0, 4.0), COAL)
	var open: float = o.mouth * 2.0 + o.cast * 1.6
	if open > 0.3:
		c.ball(head + Vector3(0, -3.0, 8.4), Vector3(2.6, open, 1.6), FLAME, true)
	for side: int in [-1, 1]:
		c.limb(
			head + Vector3(side * 3.6, 4.0, -1.0),
			head + Vector3(side * 5.0, 10.0, -3.0),
			2.0,
			0.4,
			COAL
		)
		if o.hurt == 0.0:
			c.ball(head + Vector3(side * 2.8, 1.6, 4.8), Vector3(1.4, 1.0, 0.8), "Yz", true)
	# Mane and tail of fire.
	var flicker: float = sin(o.phase * 3.0)
	for i: int in 6:
		var at: Vector3 = Vector3(0, 26.0 + i * 0.6, 10.0 - i * 3.0)
		var tip: Vector3 = at + Vector3(flicker * (i % 2 * 2 - 1), 6.0 + (i % 3) * 2.0, -3.0)
		c.limb(at, tip, 3.0, 0.4, FLAME, true)
	var tail: Vector3 = Vector3(0, 30.0 + flicker * 2.0, -24.0)
	c.limb(Vector3(0, 22, -16), tail, 2.6, 0.6, FLAME, true)


## The splinter of the sun that fell here: a shard as big as a house, and it looks at you.
func _noon(c: BossCanvas, o: BossPose) -> void:
	c.bob = 8.0 + o.bob + sin(o.phase) * 2.0 + o.raise * 4.0 - o.smash * 6.0
	c.lean = o.lean * 0.3
	c.turn = 0.25
	c.disc(Vector2(18.0, 11.0), "Kp")
	var burn: float = 1.0 + o.glow * 0.2 + o.cast * 0.2
	# The shard: two cones point to point, lit from inside.
	c.cone(Vector3(0, 4, 0), 22.0, Vector2(1.0, 1.0), Vector2(11.0 * burn, 9.0), "qYzw")
	c.cone(Vector3(0, 26, 0), 26.0, Vector2(11.0 * burn, 9.0), Vector2(0.6, 0.6), "qYzw")
	c.ball(Vector3(0, 27, 4.0), Vector3(7.0, 9.0, 3.0), "zww", true)
	# The eye.
	if o.hurt == 0.0:
		c.ball(Vector3(0, 28, 8.4), Vector3(4.0, 2.0 + o.cast * 1.4, 0.8), "K")
		c.ball(Vector3(0, 28, 9.0), Vector3(1.4, 1.4, 0.5), "w", true)
	# Black glass that set around it as it cooled, cracking off.
	for i: int in 4:
		var turn: float = TAU * i / 4.0 + 0.4
		var at: Vector3 = Vector3(cos(turn) * 9.0, 14.0 + (i % 2) * 22.0, sin(turn) * 7.0)
		c.ball(at, Vector3(4.0, 5.0, 3.6), GLASS)
	# A ring of little shards going round.
	for i: int in 8:
		var turn: float = TAU * i / 8.0 + o.phase * 0.6
		var at: Vector3 = Vector3(cos(turn) * 20.0, 26.0 + sin(turn * 2.0) * 3.0, sin(turn) * 14.0)
		c.limb(at, at + Vector3(0, 5.0, 0), 1.6, 0.3, BRIGHT, true)
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 14:
			var turn: float = TAU * i / 14.0 - o.phase
			c.spark(Vector3(cos(turn) * 26.0, 26.0 + sin(turn) * 20.0, sin(turn) * 8.0), "z")
