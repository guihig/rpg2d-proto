extends RefCounted
## The Sunken Cistern's bosses as solids (see boss_canvas.gd for the space they are
## in): Old Brassback, the Lotus Matron and the Cupbearer.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")
const FRONT: int = HeroPieces.FRONT
const SIDE: int = HeroPieces.SIDE

const BRASS: String = "nyYz"
const PATINA: String = "btTT"
const HIDE: String = "gGGh"
const TOAD: String = "gGhh"
const BELLY: String = "9iaA"
const PETAL: String = "PvEE"
const CLAY: String = "fdsD"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"brassback":
			_brassback(c, o)
		&"lotus_matron":
			_matron(c, o)
		&"cupbearer":
			_cupbearer(c, o)
		_:
			return false
	return true


## A turtle older than the cistern: the builders bolted the sluice wheel to its shell.
func _brassback(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5
	var rear: float = o.raise * 8.0 + o.cast * 4.0
	var shell: Vector3 = Vector3(0, 15.0 + rear * 0.4 - o.smash * 2.0, -4.0)
	# The rim, the plates and the moss that grew over them.
	c.ball(shell + Vector3(0, -4.5, 0), Vector3(20, 5.0, 19), "nmmy")
	c.ball(shell, Vector3(17.5, 13, 17), "gttTT")
	for plate: Vector2 in [
		Vector2(0.0, 0.0),
		Vector2(-0.62, 0.45),
		Vector2(0.62, 0.45),
		Vector2(-0.62, -0.5),
		Vector2(0.62, -0.5),
		Vector2(0.0, 0.8),
		Vector2(0.0, -0.8)
	]:
		var up: float = sqrt(maxf(0.05, 1.0 - plate.length_squared()))
		var at: Vector3 = shell + Vector3(plate.x * 16.0, up * 11.6, plate.y * 15.6)
		c.ball(at, Vector3(5.6, 3.6, 5.4), BRASS)
	for moss: Vector3 in [Vector3(-13, 5, 7), Vector3(12, 6, -8), Vector3(-9, 7, -11)]:
		c.ball(shell + moss, Vector3(4.4, 3.0, 4.0), "gGhH")
	# The sluice wheel on top turns as it walks and spins as it charges.
	var hub: Vector3 = shell + Vector3(0, 16.0, 0)
	var spin: float = o.phase / 6.0 + o.rush * o.phase
	c.limb(shell + Vector3(0, 11, 0), hub, 2.2, 1.8, "123")
	for i: int in 18:
		var turn: float = TAU * i / 18.0 + spin
		c.ball(hub + Vector3(sin(turn) * 9.0, 0, cos(turn) * 9.0), Vector3(1.6, 1.5, 1.6), "rRqY")
	for i: int in 3:
		var turn: float = PI * i / 3.0 + spin
		var arm: Vector3 = Vector3(sin(turn), 0, cos(turn)) * 8.6
		c.limb(hub - arm, hub + arm, 1.0, 1.0, "rRq")
	c.ball(hub + Vector3(0, 0.6, 0), Vector3(2.6, 1.8, 2.6), BRASS)
	# Neck and head: a hooked beak that opens wide.
	var reach: float = 4.0 + o.thrust * 5.0 + o.smash * 5.0 + o.rush * 3.0 - o.hurt * 5.0
	var head: Vector3 = Vector3(0, 15.5 + rear - o.smash * 6.0, 16.0 + reach)
	c.limb(shell + Vector3(0, -3, 11), head + Vector3(0, -1, -3), 6.0, 5.0, HIDE)
	c.ball(head, Vector3(8.2, 6.8, 7.4), HIDE)
	c.ball(head + Vector3(0, 3.6, 1.0), Vector3(6.4, 2.6, 5.4), BRASS)
	var gape: float = o.mouth * 3.0
	c.ball(head + Vector3(0, -2.4, 4.0), Vector3(5.0, 1.6 + gape, 4.8), "krR")
	c.limb(head + Vector3(0, 0.6, 5.0), head + Vector3(0, -1.6, 9.2), 3.4, 1.2, "0aAw")
	c.ball(head + Vector3(0, -4.2 - gape, 3.4), Vector3(4.6, 1.9, 4.6), "9iaA")
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 6.0, 1.6, 4.4)
		c.ball(eye, Vector3(2.0, 1.9, 2.0), "nz" if o.hurt == 0.0 else "n", o.hurt == 0.0)
		if o.hurt == 0.0:
			c.ball(eye + Vector3(side * 0.7, 0, 1.2), Vector3(0.7, 1.4, 0.9), "k")
		# Legs like pillars; the front pair stamps.
		var front: Vector3 = Vector3(side * 14.0, 2.4, 10.0) + o.foot(side)
		front = front.lerp(Vector3(side * 11.0, 14.0, 17.0), maxf(o.raise, o.cast * 0.6))
		front = front.lerp(Vector3(side * 10.0, 2.0, 19.0), o.smash)
		c.limb(Vector3(side * 12.0, 11.0 + rear * 0.3, 6.0), front, 5.2, 4.4, HIDE)
		var hind: Vector3 = Vector3(side * 13.0, 2.4, -15.0) + o.foot(-side)
		c.limb(Vector3(side * 11.0, 10, -11), hind, 5.0, 4.2, HIDE)
		for claw: int in [-1, 0, 1]:
			c.ball(front + Vector3(claw * 2.4, -1.2, 4.0), Vector3(1.1, 1.0, 1.4), "aAw")
			c.ball(hind + Vector3(claw * 2.2, -1.2, 3.6), Vector3(1.0, 1.0, 1.2), "aAw")
	var wag: float = sin(o.phase) * 2.0
	c.limb(Vector3(0, 8, -20), Vector3(wag, 4, -28), 2.8, 0.9, HIDE)
	if o.glow > 0.0:
		_droplets(c, o, 24.0, 7)


## A toad as wide as the pool she sits in, under a crown of lotus.
func _matron(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	var puff: float = o.cast * 2.5 + sin(o.phase) * 0.5
	var body: Vector3 = Vector3(0, 14.0 + o.raise * 6.0 - o.smash * 3.0, -3.0 + o.rush * 2.0)
	c.ball(body, Vector3(18, 13, 15), TOAD)
	c.ball(body + Vector3(0, -3, 5.0), Vector3(14.5, 10, 11.5), BELLY)
	for wart: Vector3 in [
		Vector3(-13, 7, -6),
		Vector3(12, 8, -5),
		Vector3(-6, 9, -11),
		Vector3(7, 7, -12),
		Vector3(1, 4, -15),
		Vector3(-15, 1, -5),
		Vector3(16, 1, -2)
	]:
		c.ball(body + wart, Vector3(2.4, 2.0, 2.2), "GhHH")
	var head: Vector3 = body + Vector3(0, 9.0 - o.hurt * 3.0, 5.0 + o.thrust * 3.0 + o.smash * 4.0)
	c.ball(head, Vector3(14.5, 8.0, 10.5), TOAD)
	# The mouth runs from ear to ear; the throat swells and glows before a spell.
	var gape: float = 0.9 + o.mouth * 4.0
	c.ball(head + Vector3(0, -3.0, 3.6), Vector3(12.6, gape, 8.6), "krR")
	if o.mouth > 0.5:
		c.ball(head + Vector3(0, -4.6, 7.0), Vector3(5.0, 1.8, 6.6), "RqqE")
	c.ball(head + Vector3(0, -7.0 - o.mouth * 2.5, 2.8), Vector3(12.0, 3.4, 8.4), BELLY)
	c.ball(
		head + Vector3(0, -9.5 - o.mouth, 5.0),
		Vector3(6.5 + puff, 4.0 + puff, 4.4 + puff),
		"tTuw" if o.glow > 0.0 else "iaAA",
		o.glow > 0.0
	)
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 9.0, 7.0, 2.6)
		c.ball(eye, Vector3(4.4, 4.2, 4.2), TOAD)
		if o.hurt == 0.0:
			c.ball(eye + Vector3(side * 0.7, 0.4, 1.8), Vector3(3.2, 2.9, 3.0), "yYzz")
			c.ball(eye + Vector3(side * 0.9, 0.4, 4.0), Vector3(2.0, 0.9, 1.2), "k")
		else:
			c.limb(eye + Vector3(-2.4, 0, 4.0), eye + Vector3(2.4, 0, 4.0), 0.8, 0.8, "k")
		# Hind legs folded like a frog's; the front ones slap.
		var knee: Vector3 = Vector3(side * 19.0, 9.0 + o.rush * 3.0, -7.0) + o.foot(-side) * 0.5
		c.limb(Vector3(side * 13.0, 9, -10), knee, 6.0, 5.0, TOAD)
		c.limb(knee, Vector3(side * 17.0, 2.0, 1.0) + o.foot(-side), 4.4, 3.0, TOAD)
		var hand: Vector3 = Vector3(side * 13.0, 1.6, 13.0) + o.foot(side) * 0.7
		hand = hand.lerp(Vector3(side * 18.0, 32.0, 12.0), maxf(o.raise, o.cast))
		hand = hand.lerp(Vector3(side * 8.0, 1.6, 22.0), maxf(o.smash, o.thrust))
		c.limb(body + Vector3(side * 13.0, -2, 8), hand, 4.2, 2.8, TOAD)
		for toe: int in [-1, 0, 1]:
			c.ball(hand + Vector3(toe * 2.6, -0.2, 2.6), Vector3(1.5, 1.2, 1.7), "hHHu")
	# Lotus crown: two rings of petals around a gold heart; pads down her back.
	var crown: Vector3 = head + Vector3(0, 7.0, -3.0)
	for ring: int in 2:
		for i: int in 8:
			var turn: float = TAU * (i + ring * 0.5) / 8.0
			var out: Vector3 = Vector3(sin(turn), 0, cos(turn))
			var open: float = 7.5 - ring * 3.0 + o.cast * 1.5
			c.limb(
				crown + out * 2.5,
				crown + out * open + Vector3(0, 4.0 + ring * 3.5, 0),
				2.2,
				0.9,
				PETAL if ring == 0 else "vEww"
			)
	c.ball(crown + Vector3(0, 4.5, 0), Vector3(2.6, 2.4, 2.6), "Yzzw", true)
	for pad: Vector3 in [Vector3(-6, 3, -13), Vector3(8, 9, -9)]:
		c.ball(body + pad, Vector3(5.0, 1.8, 4.6), "gGhh")
	if o.glow > 0.0:
		_droplets(c, o, 22.0, 8)


## The statue that filled the cups of kings. Nobody told it to stop pouring.
func _cupbearer(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.6
	c.lean = o.lean
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 5.5, 2.0, 2.0) + o.foot(side)
		c.box(foot, Vector3(4.0, 2.0, 5.5), PATINA)
	# A pleated robe of bronze gone green, a gold hem and girdle.
	c.cone(
		Vector3(0, 3, 0),
		24.0,
		Vector2(13, 10),
		Vector2(8, 6.5),
		"bttTT",
		{"folds": 10.0, "phase": o.stride * 0.1, "panel": "yYYz", "panel_width": 0.22}
	)
	c.cone(Vector3(0, 3, 0), 3.0, Vector2(13.6, 10.6), Vector2(13.2, 10.2), BRASS)
	c.cone(Vector3(0, 25, 0), 3.4, Vector2(8.8, 7.2), Vector2(8.8, 7.2), BRASS)
	c.ball(Vector3(0, 34, 0), Vector3(11.5, 9.0, 7.6), PATINA)
	c.ball(Vector3(0, 39.5, 1.0), Vector3(9.0, 3.2, 7.0), BRASS)
	# A calm gold mask; water runs from its eyes.
	var head: Vector3 = Vector3(0, 48.0 - o.hurt * 2.0, 1.0)
	c.limb(Vector3(0, 39, 0), head, 3.6, 3.6, PATINA)
	c.ball(head, Vector3(6.6, 7.4, 6.6), "gttT")
	c.ball(head + Vector3(0, -0.4, 1.8), Vector3(5.6, 6.6, 5.8), BRASS)
	c.cone(head + Vector3(0, 4.6, 0), 4.4, Vector2(7.6, 7.4), Vector2(9.0, 8.8), "nyYz")
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 2.6, 0.4, 6.6)
		c.limb(eye + Vector3(-1.2, 0, 0), eye + Vector3(1.2, 0, 0), 0.9, 0.9, "k")
		c.limb(eye + Vector3(0, -1, 0.4), eye + Vector3(side * 0.4, -7.0, -0.6), 0.8, 0.8, "cu")
	c.limb(head + Vector3(-1.2, -3.8, 6.8), head + Vector3(1.2, -3.8, 6.8), 0.6, 0.6, "n")
	# The great jar: on the left shoulder, lifted for a blow, tipped to pour.
	var lift: float = maxf(o.raise, o.cast)
	var down: float = maxf(o.smash, o.thrust * 0.7)
	var jar: Vector3 = Vector3(15.0, 40.0, 1.0)
	jar = jar.lerp(Vector3(0, 55.0, 5.0), lift * 0.75)
	jar = jar.lerp(Vector3(3.0, 16.0, 20.0), down)
	var mouth: Vector3 = Vector3(0.1, 1.0, 0.1).lerp(Vector3(0.0, -0.35, 1.0), down).normalized()
	c.ball(jar, Vector3(8.4, 8.4, 8.0), CLAY)
	c.limb(jar + mouth * 5.0, jar + mouth * 10.0, 5.0, 3.4, CLAY)
	c.limb(jar + mouth * 10.0, jar + mouth * 11.6, 4.6, 4.8, "yYzz")
	for i: int in 12:
		var turn: float = TAU * i / 12.0
		c.ball(jar + Vector3(sin(turn) * 7.6, 0.6, cos(turn) * 7.4), Vector3(1.6, 1.2, 1.6), "BcB")
	if down > 0.4 or o.glow > 0.0:
		var from: Vector3 = jar + mouth * 12.0
		c.ball(from, Vector3(3.4, 2.4, 3.4), "cuww", true)
		c.limb(from, Vector3(from.x * 1.1, 1.5, from.z + 4.0 * down + 5.0), 2.6, 3.8, "Bccu")
		c.ball(Vector3(from.x, 1.2, from.z + 5.0), Vector3(8.0, 1.8, 5.0), "Bcuw")
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 11.5, 37, 0)
		var hand: Vector3 = Vector3(-16.0, 20, 5) - Vector3(0, 0, o.foot(-1).z * 0.5)
		if side > 0:
			hand = jar + Vector3(3.0, -7.0, 3.0)
		else:
			hand = hand.lerp(jar + Vector3(-7.5, -3.0, 2.0), maxf(lift, down))
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 5.0, -3.0, -2.0)
		c.ball(shoulder, Vector3(5.0, 4.8, 5.0), BRASS)
		c.limb(shoulder, elbow, 3.6, 3.0, PATINA)
		c.limb(elbow, hand, 3.0, 2.6, PATINA)
		c.ball(elbow.lerp(hand, 0.55), Vector3(3.4, 2.6, 3.4), BRASS)
		c.ball(hand, Vector3(3.0, 3.0, 3.0), "tTT")
	if o.glow > 0.0:
		_droplets(c, o, 20.0, 9)


## Water that rises around a caster.
func _droplets(c: BossCanvas, o: BossPose, wide: float, count: int) -> void:
	for i: int in count:
		var turn: float = TAU * i / count + o.phase / count
		var up: float = 5.0 + fmod(i * 9.0 + o.phase * 4.0, 30.0)
		c.spark(Vector3(sin(turn) * wide, up, cos(turn) * wide * 0.7), "u" if i % 2 else "c", 2)
