extends RefCounted
## The Firebox's bosses as solids (see boss_canvas.gd for the space they are in): the Bellows,
## Sister Valve, the Flue Wyrm and the Mainspring.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const IRON: String = "K123"
const SOOT: String = "K12"
const BRASS: String = "nyYz"
const COPPER: String = "rRqY"
const LEATHER: String = "lmn"
const FIRE: String = "RqYz"
const HOT: String = "qYzw"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"the_bellows":
			_bellows(c, o)
		&"sister_valve":
			_valve(c, o)
		&"flue_wyrm":
			_wyrm(c, o)
		&"the_mainspring":
			_mainspring(c, o)
		_:
			return false
	return true


## Two boards of oak the size of doors with a hide of leather between them, walking on
## iron legs. It breathes in (the leather fills) before it blows.
func _bellows(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.6
	c.lean = o.lean * 0.5 + o.smash * 2.0
	c.turn = 0.4
	c.disc(Vector2(19.0, 12.0), "Kp")
	for side: int in [-1, 1]:
		for front: int in [-1, 1]:
			var foot: Vector3 = Vector3(side * 11.0, 2.0, front * 7.0) + o.foot(side * front) * 0.6
			c.limb(Vector3(side * 9.0, 18, front * 5.0), foot + Vector3(0, 2, 0), 2.6, 2.2, IRON)
			c.ball(foot, Vector3(3.4, 1.8, 3.4), "K1")
	# How full it is: in when gathering, out when it blows.
	var breath: float = 1.0 + o.raise * 0.45 + o.cast * 0.3 - o.smash * 0.35
	c.ball(Vector3(0, 30, 0), Vector3(15.0, 9.0 * breath, 11.0), LEATHER)
	for i: int in 3:
		var y: float = 24.0 + i * 6.0 * breath
		c.ball(Vector3(0, y, 0), Vector3(15.6, 1.0, 11.6), "lm")
	c.box(Vector3(0, 22.0 - 2.0 * breath, 0), Vector3(17.0, 1.8, 12.0), "jmn")
	c.box(Vector3(0, 38.0 + 6.0 * breath, 0), Vector3(17.0, 1.8, 12.0), "jmn")
	for side: int in [-1, 1]:
		c.box(Vector3(side * 15.0, 30, 11.6), Vector3(1.0, 10.0 * breath, 0.6), BRASS)
	# The nozzle, glowing at the mouth, and two handles like horns.
	var nozzle: Vector3 = Vector3(0, 28, 13.0)
	c.cone(nozzle, 2.0, Vector2(4.2, 4.2), Vector2(2.0, 2.0), BRASS, {"tip": Vector3(0, 0, 7.0)})
	c.ball(nozzle + Vector3(0, 1.0, 8.6), Vector3(2.0, 2.0, 1.0), FIRE, true)
	for side: int in [-1, 1]:
		c.limb(Vector3(side * 12.0, 45, -6.0), Vector3(side * 18.0, 54, -10.0), 1.6, 1.2, "jm")
		c.ball(Vector3(side * 18.0, 55, -10.0), Vector3(2.0, 2.0, 2.0), BRASS)
	# Two eyes, burned into the top board.
	if o.hurt == 0.0:
		var lit: String = HOT if o.cast > 0.0 or o.raise > 0.0 else FIRE
		for side: int in [-1, 1]:
			c.ball(
				Vector3(side * 6.0, 38.0 + 6.0 * breath, 12.4), Vector3(2.2, 1.4, 0.6), lit, true
			)
	if o.smash > 0.0 or o.glow > 0.0:
		for i: int in 8:
			c.spark(nozzle + Vector3(-6.0 + i * 1.6, sin(i + o.phase) * 3.0, 12.0 + i * 1.4), "q")


## The safety valve, upright as a nun: a tall copper cylinder in a dark iron coif, a valve
## wheel at her breast, a whistle for a head that screams when she is full.
func _valve(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob + sin(o.phase) * 0.6
	c.lean = o.lean + o.rush * 2.0
	c.turn = 0.3
	c.disc(Vector2(14.0, 9.0), "Kp")
	# The habit: iron, to the floor, over a copper body.
	c.cone(
		Vector3(0, 2, 0),
		34.0,
		Vector2(12.0, 9.0),
		Vector2(7.0, 6.0),
		SOOT,
		{"folds": 6.0, "hem": 2.0}
	)
	c.cone(Vector3(0, 10, 2.0), 24.0, Vector2(6.0, 6.0), Vector2(5.0, 5.0), COPPER)
	for i: int in 4:
		c.ball(Vector3(0, 14 + i * 5.0, 7.6), Vector3(5.4, 0.8, 0.6), "yY")
	# The wheel at her breast turns as she lets steam go.
	var wheel: Vector3 = Vector3(0, 30, 8.0)
	c.ball(wheel, Vector3(6.0, 6.0, 1.0), BRASS)
	c.ball(wheel + Vector3(0, 0, 0.8), Vector3(4.2, 4.2, 0.6), "K")
	for i: int in 4:
		var t: float = TAU * i / 4.0 + o.phase * (2.0 if o.cast > 0.0 else 0.5)
		c.limb(wheel, wheel + Vector3(cos(t) * 5.0, sin(t) * 5.0, 0.8), 0.6, 0.6, "Yz")
	# The arms, folded or flung out wide.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 8.0, 36, 0)
		var rest: Vector3 = Vector3(side * 6.0, 26 + o.cast * 14.0, 8)
		var hand: Vector3 = o.hand(side, shoulder, rest, 18.0)
		c.limb(shoulder, hand, 2.4, 1.8, SOOT)
		c.ball(hand, Vector3(2.2, 2.2, 2.2), COPPER)
	# The coif and the whistle.
	var head: Vector3 = Vector3(0, 44.0 - o.hurt * 2.0, 0.5)
	c.ball(head, Vector3(7.4, 7.0, 6.4), SOOT)
	c.ball(head + Vector3(0, 0, 4.6), Vector3(4.4, 4.8, 2.0), COPPER)
	c.cone(head + Vector3(0, 5.0, 0), 8.0, Vector2(2.6, 2.6), Vector2(1.6, 1.6), BRASS)
	if o.hurt == 0.0:
		c.ball(head + Vector3(0, 0.6, 6.6), Vector3(2.4, 0.8, 0.6), HOT, true)
	# Steam out of the whistle, more when she screams.
	var puffs: int = 3 + (6 if o.cast > 0.0 or o.glow > 0.0 else 0)
	for i: int in puffs:
		var t: float = o.phase + i * 1.3
		c.spark(
			head + Vector3(sin(t) * (2.0 + i), 15.0 + i * 1.8, cos(t) * 2.0), "4" if i % 2 else "w"
		)


## A serpent of stovepipe: rings of sooty iron, a damper for a jaw, coals for eyes. It
## rears from its coils and the smoke comes out between the rings.
func _wyrm(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.4
	c.lean = o.lean * 0.4
	c.turn = 0.5
	c.disc(Vector2(20.0, 12.0), "Kp")
	# The coils on the floor.
	for i: int in 9:
		var t: float = TAU * i / 9.0 + o.phase * 0.25
		var at: Vector3 = Vector3(cos(t) * 13.0, 4.0, sin(t) * 8.0 - 2.0)
		c.ball(at, Vector3(5.0, 4.0, 5.0), IRON)
		c.ball(at + Vector3(0, 0.6, 0), Vector3(5.4, 1.0, 5.4), BRASS)
	# The neck: a rising run of rings.
	var rear: float = o.raise * 8.0 + o.cast * 4.0 - o.smash * 10.0
	var head: Vector3 = Vector3(0, 44.0 + rear - o.hurt * 3.0, 6.0 + o.thrust * 6.0 + o.smash * 8.0)
	var base: Vector3 = Vector3(0, 8, -2.0)
	var bend: Vector3 = Vector3(sin(o.phase) * 3.0, 0, 0)
	for i: int in 8:
		var t: float = i / 7.0
		var at: Vector3 = base.lerp(head, t) + bend * sin(t * PI)
		var r: float = 5.4 - t * 1.4
		c.ball(at, Vector3(r, 2.8, r), IRON)
		c.ball(at + Vector3(0, 2.0, 0), Vector3(r + 0.4, 0.8, r + 0.4), "1")
	# The head: a damper box with a hinged jaw.
	c.box(head + Vector3(0, 2.0, 1.0), Vector3(6.0, 3.6, 6.4), IRON)
	var jaw: float = 1.6 + o.mouth * 3.0 + o.cast * 2.0
	c.box(head + Vector3(0, -2.0 - jaw, 2.0), Vector3(5.4, 1.2, 6.0), SOOT)
	c.ball(head + Vector3(0, -jaw * 0.5, 6.6), Vector3(4.0, jaw * 0.7, 1.6), FIRE, true)
	if o.hurt == 0.0:
		for side: int in [-1, 1]:
			c.ball(head + Vector3(side * 3.0, 3.4, 7.6), Vector3(1.4, 1.2, 0.8), HOT, true)
	for i: int in 5:
		var t: float = o.phase * 0.7 + i * 1.6
		c.spark(
			head + Vector3(sin(t) * 5.0, 8.0 + i * 2.4, -2.0 + cos(t) * 2.0), "2" if i % 2 else "3"
		)
	if o.glow > 0.0 or o.smash > 0.0:
		for i: int in 8:
			c.spark(head + Vector3(-4.0 + i, -6.0, 9.0 + (i % 3) * 2.0), "q")


## The great spring of the city: a coil of blued steel as tall as a house, wound so tight it
## glows, in a brass cage on four legs; a winding key turns in its back. A gauge for a face.
func _mainspring(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5 + o.raise * 2.0
	c.lean = o.lean * 0.4 + o.rush * 2.0
	c.turn = 0.45
	c.disc(Vector2(20.0, 13.0), "Kp")
	for front: int in [-1, 1]:
		for side: int in [-1, 1]:
			var foot: Vector3 = Vector3(side * 12.0, 2.0, front * 8.0) + o.foot(side * front) * 0.5
			c.limb(Vector3(side * 11.0, 16, front * 6.0), foot + Vector3(0, 2, 0), 3.0, 2.4, BRASS)
			c.ball(foot, Vector3(3.6, 1.8, 3.6), "K1")
	c.box(Vector3(0, 16, 0), Vector3(15.0, 3.0, 10.0), IRON)
	c.box(Vector3(0, 56, 0), Vector3(15.0, 2.4, 10.0), BRASS)
	for side: int in [-1, 1]:
		for front: int in [-1, 1]:
			c.limb(
				Vector3(side * 13.0, 18, front * 8.0),
				Vector3(side * 13.0, 54, front * 8.0),
				1.2,
				1.2,
				BRASS
			)
	# The coil: rings that wind tighter as it gathers and spring out when it strikes.
	var wind: float = 1.0 - o.raise * 0.2 - o.cast * 0.15 + o.smash * 0.25
	var spin: float = o.phase * 1.5
	for i: int in 22:
		var t: float = i / 21.0
		var r: float = (2.0 + t * 10.0) * wind
		var a: float = spin + t * TAU * 3.0
		var tone: String = HOT if t < 0.35 else ("qY" if t < 0.6 else "bBc")
		c.ball(
			Vector3(cos(a) * r, 36.0 + sin(a) * r * 0.9, 1.0), Vector3(2.0, 2.0, 2.6), tone, t < 0.6
		)
	# The key on its back, turning.
	var key: Vector3 = Vector3(0, 36, -11.0)
	c.limb(Vector3(0, 36, -3.0), key, 1.4, 1.4, BRASS)
	var k: float = o.phase * 0.8
	c.limb(
		key + Vector3(cos(k) * 7.0, sin(k) * 7.0, 0),
		key - Vector3(cos(k) * 7.0, sin(k) * 7.0, 0),
		1.8,
		1.8,
		BRASS
	)
	# The gauge face on top.
	var face: Vector3 = Vector3(0, 64.0 - o.hurt * 2.0, 2.0)
	c.ball(face, Vector3(6.4, 6.0, 3.6), BRASS)
	c.ball(face + Vector3(0, 0, 3.0), Vector3(5.0, 4.6, 1.0), "45w")
	if o.hurt == 0.0:
		var needle: float = 0.6 + o.raise * 0.6 + o.cast * 0.4
		var tip: Vector3 = face + Vector3(sin(needle) * 4.0, cos(needle) * 4.0, 4.2)
		c.limb(face + Vector3(0, 0, 4.2), tip, 0.5, 0.4, "R")
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 10:
			var t: float = TAU * i / 10.0 + o.phase
			c.spark(Vector3(cos(t) * 22.0, 36.0 + sin(t) * 20.0, 6.0), "z")
