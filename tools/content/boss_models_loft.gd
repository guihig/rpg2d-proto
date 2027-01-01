extends RefCounted
## The Stormloft's bosses as solids (see boss_canvas.gd for the space they are in): the Jarred
## Gale, the Thunder Ram and the Bolt That Stayed.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const COPPER: String = "nmlj"
const GLASS: String = "b2Bcu"
const STORM: String = "b2B"
const WIND: String = "cuw"
const CLOUD: String = "345w"
const DARK_CLOUD: String = "1234"
const BOLT: String = "Yzw"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"jarred_gale":
			_gale(c, o)
		&"thunder_ram":
			_ram(c, o)
		&"the_bolt":
			_bolt(c, o)
		_:
			return false
	return true


## The biggest storm jar the rodkeepers ever blew, cracked down the front. The storm inside
## has a face now; it pushes its arms of wind out through the neck, and puffs up before it
## blows.
func _gale(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.4
	c.lean = o.lean * 0.3 + o.smash * 1.5
	c.turn = 0.4
	c.disc(Vector2(17.0, 10.0), "K1")
	var swell: float = 1.0 + o.raise * 0.12 + o.cast * 0.1 - o.smash * 0.08
	# The foot and the body of the jar, glass over storm, with copper bands round it.
	c.ball(Vector3(0, 4.0, 0), Vector3(14.0, 4.0, 10.0), "123")
	var body: Vector3 = Vector3(0, 22.0, 0)
	c.ball(body, Vector3(16.0, 17.0, 12.0) * swell, GLASS)
	# Storm clouds pressed against the glass from inside.
	for i: int in 5:
		var t: float = -1.1 + i * 0.55 + sin(o.phase * 0.7) * 0.15
		var at: Vector3 = body + Vector3(sin(t) * 9.0, -6.0 + (i % 2) * 3.0, cos(t) * 9.6) * swell
		c.ball(at, Vector3(4.0, 3.0, 2.6), STORM)
	for y: float in [-9.0, 9.0]:
		c.ball(body + Vector3(0, y, 0), Vector3(16.4, 1.6, 12.4) * swell, COPPER)
	# The neck, the lid knocked askew, and the wind's arms coming out round it.
	var neck: Vector3 = body + Vector3(0, 17.0 * swell, 0)
	c.ball(neck, Vector3(8.0, 3.0, 6.0), GLASS)
	c.box(neck + Vector3(2.0, 3.6, 0), Vector3(8.0, 1.6, 6.0), COPPER)
	for side: int in [-1, 1]:
		var rest: Vector3 = Vector3(side * 22.0, 30.0 + o.cast * 10.0, 6.0)
		var hand: Vector3 = o.hand(side, neck, rest, 24.0)
		var mid: Vector3 = neck.lerp(hand, 0.5) + Vector3(0, 6.0, 2.0)
		c.limb(neck, mid, 3.0, 2.4, WIND)
		c.limb(mid, hand, 2.4, 1.6, WIND)
		c.ball(hand, Vector3(3.2, 2.6, 3.0), WIND)
	# The face in the storm, behind the glass, and the crack it looks out of.
	var face: Vector3 = body + Vector3(0, 4.0 - o.hurt * 2.0, 12.4 * swell)
	c.ball(face + Vector3(0, -1.0, -0.6), Vector3(8.0, 7.0, 1.2), "bB")
	if o.hurt == 0.0:
		for side: int in [-1, 1]:
			c.ball(face + Vector3(side * 3.6, 1.6, 0.6), Vector3(2.0, 1.2, 0.6), "uw", true)
	var mouth: float = 1.0 + o.mouth * 2.4 + o.cast * 1.4
	c.ball(face + Vector3(0, -3.6, 0.8), Vector3(3.4, mouth, 0.6), "Kb", false)
	for i: int in 6:
		var t: float = i / 5.0
		var x: float = 7.0 - t * 5.0 + (2.0 if i % 2 == 0 else -1.0)
		c.spark(body + Vector3(x, 12.0 - t * 22.0, 12.8 * swell), "w")
	# The gale getting out through the crack.
	for i: int in 7:
		var t: float = o.phase * 1.6 + i * 0.9
		var r: float = 18.0 + fposmod(t * 4.0, 10.0)
		c.spark(
			body + Vector3(cos(t) * r, sin(t * 1.7) * 10.0, 8.0 + sin(t) * 4.0),
			"c" if i % 2 else "u"
		)
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 10:
			var t: float = TAU * i / 10.0 + o.phase
			c.spark(body + Vector3(cos(t) * 24.0, sin(t) * 14.0, 6.0), "w")


## A storm goat that took a bolt between the horns and came down the stair made of cloud. Its
## horns are curls of lightning; it paws the boards and lowers its head before it charges.
func _ram(c: BossCanvas, o: BossPose) -> void:
	c.grow = 1.3
	c.bob = o.bob * 0.5
	c.lean = o.lean * 0.5 + o.rush * 3.0 + o.thrust * 1.5
	c.turn = 0.5
	c.disc(Vector2(20.0, 11.0), "K1")
	var low: float = o.rush * 4.0 + o.smash * 3.0 - o.raise * 4.0
	var body: Vector3 = Vector3(0, 18.0 + o.raise * 3.0, -2.0)
	# Legs: dark storm cloud, hooves of slate.
	for side: int in [-1, 1]:
		for end: float in [-1.0, 1.0]:
			var hip: Vector3 = body + Vector3(side * 8.0, -6.0, end * 7.0)
			var paw: float = sin(o.phase * 3.0 + side + end) * 2.0 * o.rush
			var foot: Vector3 = Vector3(side * 9.0, 2.0, end * 8.0 + paw)
			c.limb(hip, foot, 3.2, 2.4, DARK_CLOUD)
			c.ball(foot + Vector3(0, -0.6, 0.6), Vector3(2.6, 1.6, 2.8), "12")
	# The fleece: puffs of cloud, darker underneath.
	c.ball(body + Vector3(0, -3.0, 0), Vector3(14.0, 7.0, 15.0), DARK_CLOUD)
	var puffs: Array[Vector3] = [
		Vector3(-8, 3, -8),
		Vector3(8, 3, -8),
		Vector3(-9, 4, 2),
		Vector3(9, 4, 2),
		Vector3(0, 7, -4),
		Vector3(0, 5, 6),
		Vector3(-5, 7, 8),
		Vector3(5, 7, 8),
	]
	for i: int in puffs.size():
		var grow: float = 1.0 + 0.08 * sin(o.phase * 1.3 + i)
		c.ball(body + puffs[i], Vector3(7.0, 6.0, 7.0) * grow, CLOUD)
	# The head, lowered when it charges, and the horns: curls of lightning.
	var head: Vector3 = body + Vector3(0, 4.0 - low - o.hurt * 2.0, 19.0 + o.thrust * 4.0)
	c.ball(head, Vector3(7.0, 7.4, 7.0), "2345")
	c.ball(head + Vector3(0, -3.4, 6.0), Vector3(4.4, 3.6, 3.0), "234")
	c.ball(head + Vector3(0, 4.6, -1.0), Vector3(5.6, 3.0, 4.6), CLOUD)
	for side: int in [-1, 1]:
		var root: Vector3 = head + Vector3(side * 4.4, 4.0, -1.0)
		var points: Array[Vector3] = []
		for i: int in 7:
			var t: float = i * 0.8
			var r: float = 3.6 + i * 1.3
			points.append(root + Vector3(side * (r * cos(t) + 4.0), r * sin(t) * 0.9, -r * 0.4))
		for i: int in points.size() - 1:
			c.limb(points[i], points[i + 1], 2.2 - i * 0.2, 2.0 - i * 0.2, BOLT, true)
	if o.hurt == 0.0:
		var lit: String = "zw" if o.rush > 0.0 or o.cast > 0.0 else "Yz"
		for side: int in [-1, 1]:
			c.ball(head + Vector3(side * 3.8, 1.8, 6.4), Vector3(1.2, 1.0, 0.5), lit, true)
	# Sparks between the horns, more when it is about to charge.
	var sparks: int = 3 + int(o.raise * 4.0 + o.rush * 4.0 + o.glow * 4.0)
	for i: int in sparks:
		var t: float = o.phase * 2.2 + i * 1.7
		c.spark(
			head + Vector3(sin(t) * 7.0, 9.0 + cos(t * 1.3) * 3.0, sin(t * 0.7) * 3.0), "zw"[i % 2]
		)
	# A rain of little drops under it.
	for i: int in 5:
		var t: float = o.phase * 1.4 + i * 1.3
		c.spark(body + Vector3(-10.0 + i * 5.0, -8.0 - fposmod(t * 5.0, 8.0), 8.0), "c")


## A bolt that struck the rod and never went down it: a jagged figure of white-gold light that
## stands in the cage of copper coils the rodkeepers built round it, thinking.
func _bolt(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5 + sin(o.phase * 0.9) * 1.0
	c.lean = o.lean * 0.4 + o.rush * 2.0
	c.turn = 0.45
	c.disc(Vector2(18.0, 11.0), "K1")
	# The cage: a copper ring on the floor and one overhead, coils between.
	for y: float in [3.0, 52.0]:
		for i: int in 12:
			var t: float = TAU * i / 12.0
			c.ball(Vector3(cos(t) * 20.0, y, sin(t) * 13.0), Vector3(3.0, 1.6, 2.4), COPPER)
	for i: int in 4:
		var t: float = PI * 0.75 + PI * 1.5 * i / 3.0
		var foot: Vector3 = Vector3(cos(t) * 20.0, 3.0, sin(t) * 13.0)
		c.limb(foot, foot + Vector3(0, 47.0, 0), 1.0, 1.0, COPPER)
		for k: int in 3:
			c.ball(foot + Vector3(0, 14.0 + k * 10.0, 0), Vector3(1.8, 1.2, 1.8), "lj")
	# The figure: a body of zigzags, brighter at the core.
	var flash: float = o.cast * 0.15 + o.glow * 0.1
	var hip: Vector3 = Vector3(sin(o.phase) * 1.5, 20.0 - o.smash * 4.0, 2.0)
	var chest: Vector3 = hip + Vector3(-3.0, 12.0 + o.raise * 2.0, 1.0)
	var head: Vector3 = chest + Vector3(3.0, 10.0 - o.hurt * 2.0, 1.0)
	c.limb(hip, hip.lerp(chest, 0.5) + Vector3(4.0, 0, 0), 3.6, 3.2, BOLT, true)
	c.limb(hip.lerp(chest, 0.5) + Vector3(4.0, 0, 0), chest, 3.2, 3.8, BOLT, true)
	c.ball(chest, Vector3(6.0, 5.0, 4.4) * (1.0 + flash), "zw", true)
	c.limb(chest, head, 2.2, 2.2, BOLT, true)
	c.ball(head, Vector3(4.6, 5.0, 4.0), "zw", true)
	if o.hurt == 0.0:
		for side: int in [-1, 1]:
			c.ball(head + Vector3(side * 1.4, 0.4, 3.0), Vector3(0.7, 0.5, 0.4), "B", false)
	# Arms forked like lightning, flung out when it casts.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = chest + Vector3(side * 4.0, 2.0, 0)
		var rest: Vector3 = Vector3(side * 16.0, 26.0 + o.cast * 12.0, 6.0)
		var hand: Vector3 = o.hand(side, shoulder, rest, 18.0)
		var elbow: Vector3 = shoulder.lerp(hand, 0.5) + Vector3(0, -4.0, 2.0)
		c.limb(shoulder, elbow, 2.0, 1.6, BOLT, true)
		c.limb(elbow, hand, 1.6, 1.0, BOLT, true)
		for f: int in 2:
			c.limb(hand, hand + Vector3(side * (2.0 + f * 2.0), 3.0 - f * 5.0, 1.0), 0.6, 0.3, "zw")
		var knee: Vector3 = hip + Vector3(side * 4.0, -8.0, 2.0)
		c.limb(hip, knee, 2.4, 1.8, BOLT, true)
		c.limb(knee, Vector3(side * 3.0, 4.0, 2.0), 1.8, 1.2, BOLT, true)
	# Arcs to the bars of the cage.
	var arcs: int = 3 + int(o.cast * 5.0 + o.glow * 5.0)
	for i: int in arcs:
		var t: float = o.phase * 1.7 + i * 2.3
		var bar: Vector3 = Vector3(cos(t) * 16.0, 14.0 + fposmod(t * 9.0, 30.0), sin(t) * 10.0)
		var from: Vector3 = chest.lerp(bar, 0.5) + Vector3(0, 2.0, 0)
		c.spark(from, "w")
		c.spark(from.lerp(bar, 0.5), "z")
