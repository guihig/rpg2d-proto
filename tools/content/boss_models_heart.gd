extends RefCounted
## The raid's bosses as solids (see boss_canvas.gd for the space they are in):
## the Cinder Maw, the Ashen Vow, the Marrow Choir and the Hollow Warden.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")
const FRONT: int = HeroPieces.FRONT
const BACK: int = HeroPieces.BACK
const SIDE: int = HeroPieces.SIDE
## How far the widest boss turns toward the viewer when seen from the side.
const SIDE_TURN: float = 0.75

const SLAG: String = "kK123"
const STEEL: String = "112334"
const PLATE: String = "12345"
const LAVA: String = "rRqYz"
const CLOTH: String = "krrR"
const BONE: String = "iaAw"
const SHROUD: String = "KKppP"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"cinder_maw":
			_maw(c, o)
		&"ashen_vow":
			_vow(c, o)
		&"marrow_choir":
			_choir(c, o)
		&"hollow_warden":
			_warden(c, o)
		_:
			return false
	return true


## A worm of slag that rises out of its own pool; the furnace is in its mouth.
func _maw(c: BossCanvas, o: BossPose) -> void:
	c.sway = sin(o.phase) * (2.4 if o.stride > 0.0 else 1.0)
	var swell: float = sin(o.phase) * 0.8
	c.disc(Vector2(21.0 + swell, 17.0 + swell), "rRqqYY")
	# The body: rings from the pool up to the head.
	var head: Vector3 = Vector3(0, 33.0 + o.bob, 5.0 + o.lean * 0.4)
	head = head.lerp(Vector3(0, 41, -5), o.raise)
	head = head.lerp(Vector3(0, 13, 17), o.smash)
	head = head.lerp(Vector3(0, 27, 13), maxf(o.thrust, o.rush))
	head = head.lerp(Vector3(0, 40.0 + sin(o.phase), 1), o.cast)
	head = head.lerp(Vector3(0, 28, -5), o.hurt)
	var low: Vector3 = Vector3(0, 6, -5)
	var bend: Vector3 = Vector3(0, maxf(22.0, head.y * 0.8), -13)
	for i: int in 12:
		var t: float = i / 11.0
		var at: Vector3 = low.lerp(bend, t).lerp(bend.lerp(head + Vector3(0, 0, -6), t), t)
		var r: float = lerpf(11.0, 9.0, t) + (0.0 if i % 2 else 0.5)
		c.ball(at, Vector3(r, r * 0.8, r), "RqqYz" if i % 2 else SLAG)
	# The head: a ring of slag round the mouth, spikes behind it.
	c.ball(head + Vector3(0, 0, -4), Vector3(12, 12, 9), SLAG)
	for i: int in 10:
		var turn: float = TAU * i / 10.0
		var way: Vector3 = Vector3(sin(turn), cos(turn), 0)
		c.ball(head + way * 10.0 + Vector3(0, 0, 1), Vector3(4.2, 4.2, 4.2), "K1234")
		if i % 2 == 0:
			var root: Vector3 = head + way * 12.0
			c.limb(root, root + way * 5.0 + Vector3(0, 0, -4), 2.0, 0.7, "123")
	for i: int in 5:
		var crack: float = (i - 2) * 0.6
		var root: Vector3 = head + Vector3(sin(crack) * 8.0, cos(crack) * 8.0, -11)
		c.limb(root, head + Vector3(sin(crack) * 2.0, -2, -13), 0.9, 0.9, "RqY")
	var open: float = 6.6 + o.mouth * 1.8
	c.ball(head + Vector3(0, 0, 1.6), Vector3(open + 1.2, open + 1.2, 4.0), "kr")
	c.ball(head + Vector3(0, 0, 2.2), Vector3(open, open, 4.4), "RqYzzw", true)
	for i: int in 9:
		var turn: float = TAU * i / 9.0 + 0.2
		var way: Vector3 = Vector3(sin(turn), cos(turn), 0)
		var tooth: Vector3 = head + way * (open + 1.0) + Vector3(0, 0, 5.0)
		c.limb(tooth, tooth - way * 3.4 + Vector3(0, 0, 1.0), 1.5, 0.6, "aAw")
	for i: int in 6:
		var turn: float = TAU * i / 6.0
		var rise: float = fmod(i * 7.0 + o.phase * 3.0, 19.0)
		var out: float = 15.0 + o.glow * 4.0
		c.spark(
			Vector3(sin(turn) * out, 3.0 + rise * (1.0 + o.glow * 0.6), cos(turn) * 11.0),
			"Y" if i % 2 else "q",
			2
		)


## The oathkeeper: grey plate, a red cloak, a sword still hot from the pyre.
func _vow(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 4.5, 2.0, 0) + o.foot(side)
		var knee: Vector3 = Vector3(side * 5.0, 9, 2.0) + o.foot(side) * 0.5
		c.limb(Vector3(side * 4.0, 16, 0), knee, 4.0, 3.4, "1234")
		c.limb(knee, foot, 3.4, 3.0, PLATE)
		c.ball(foot + Vector3(0, -0.6, 1.6), Vector3(3.2, 2.0, 4.6), "1234")
	# Skirt of the tabard, breastplate with the sun-cross, belt.
	c.cone(
		Vector3(0, 9, 0),
		10.0,
		Vector2(8.5, 6.5),
		Vector2(7, 5.5),
		"rRRq",
		{"folds": 6.0, "hem": 3.0}
	)
	c.ball(Vector3(0, 24, 0), Vector3(9.0, 9.0, 6.8), PLATE)
	c.cone(Vector3(0, 17, 0), 2.6, Vector2(7.6, 6.2), Vector2(7.6, 6.2), "myYz")
	c.limb(Vector3(0, 29, 5.9), Vector3(0, 20.5, 6.4), 1.0, 1.0, "qY")
	c.limb(Vector3(-3.4, 26, 6.0), Vector3(3.4, 26, 6.0), 1.0, 1.0, "qY")
	# Cloak: hangs behind, streams when he runs.
	var fly: float = 4.0 + o.rush * 12.0 + o.stride * 0.6 + sin(o.phase) * 1.4 - o.smash * 2.0
	for i: int in 7:
		var x: float = (i - 3) * 2.7
		var root: Vector3 = Vector3(x * 0.75, 31, -4.6)
		var tail: Vector3 = Vector3(
			x * 1.35, 3.0 + o.rush * 7.0, -5.0 - fly - sin(o.phase + i) * 0.8
		)
		c.limb(
			root,
			(root + tail) * 0.5 + Vector3(0, 0, -1.6),
			2.4,
			2.8,
			CLOTH + "q" if i % 2 else CLOTH
		)
		c.limb(
			(root + tail) * 0.5 + Vector3(0, 0, -1.6),
			tail,
			2.8,
			2.4,
			CLOTH + "q" if i % 2 else CLOTH
		)
	# Helm: a slit with two coals, a plume.
	var head: Vector3 = Vector3(0, 38, 0.6)
	c.ball(head, Vector3(6.6, 7.2, 6.8), PLATE)
	c.ball(head + Vector3(0, -0.4, 4.4), Vector3(5.4, 1.5, 2.9), "kK")
	c.limb(head + Vector3(0, 6, 5), head + Vector3(0, -5.5, 6.0), 1.0, 0.9, "345")
	for side: int in [-1, 1]:
		if o.hurt == 0.0:
			c.ball(head + Vector3(side * 2.9, -0.4, 6.6), Vector3(1.3, 0.9, 1.0), "z")
	var wind: float = sin(o.phase) * 1.2 + o.rush * 3.0
	c.limb(head + Vector3(0, 6.5, 1), head + Vector3(0, 11.5, -2.5), 1.8, 2.6, "rRqq")
	c.limb(head + Vector3(0, 11.5, -2.5), head + Vector3(0, 7.0, -9.5 - wind), 2.6, 1.6, "rRqq")
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 10.0, 29, 0)
		var rest: Vector3 = Vector3(side * 13.0, 15, 4)
		var hand: Vector3 = o.hand(side, shoulder, rest, 15.0)
		var grip: Vector3 = o.hand(-1, Vector3(-10, 29, 0), Vector3(-13, 15, 4), 15.0)
		if side == 1:  # both hands on the sword for the big swings
			hand = hand.lerp(
				grip + Vector3(2.5, -1.5, 0), maxf(o.raise * 0.9, maxf(o.smash, o.thrust))
			)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 2.5, -1.5, -1.5)
		c.limb(shoulder, elbow, 3.2, 2.8, "1234")
		c.limb(elbow, hand, 2.8, 2.8, PLATE)
		c.ball(shoulder + Vector3(side * 0.5, 1.0, 0), Vector3(5.0, 4.4, 5.0), PLATE)
		c.ball(hand, Vector3(2.7, 2.7, 2.7), "1234")
		if side == -1:
			_vow_sword(c, o, hand)
	if o.glow > 0.0:
		for i: int in 8:
			var turn: float = TAU * i / 8.0 + o.phase / 8.0
			c.spark(
				Vector3(
					sin(turn) * 18.0, 4.0 + fmod(i * 5.0 + o.phase * 3.0, 24.0), cos(turn) * 13.0
				),
				"z" if i % 2 else "q",
				2
			)


func _vow_sword(c: BossCanvas, o: BossPose, hand: Vector3) -> void:
	var way: Vector3 = Vector3(-0.15, 0.95, 0.2)
	way = way.lerp(Vector3(0.25, 0.75, -0.7), o.raise)
	way = way.lerp(Vector3(0.1, -0.12, 1.0), maxf(o.smash, maxf(o.thrust, o.rush * 0.95)))
	way = way.lerp(Vector3(0, 1, 0), o.cast)
	way = way.lerp(Vector3(-0.7, 0.2, 0.5), o.hurt).normalized()
	var across: Vector3 = (
		way.cross(Vector3(0, 0.3, 1.0) if absf(way.z) < 0.8 else Vector3.UP).normalized()
	)
	c.limb(hand - way * 3.5, hand + way * 2.5, 1.2, 1.2, "nm")
	c.limb(hand + way * 3.0 - across * 4.0, hand + way * 3.0 + across * 4.0, 1.3, 1.3, "yYz")
	c.limb(hand + way * 4.0, hand + way * 21.0, 2.1, 1.7, "qYzw", true)
	c.limb(hand + way * 21.0, hand + way * 24.0, 1.7, 0.6, "Yzw", true)


## One robe, many mouths. The big skull leads, the small ones answer.
func _choir(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean
	var drift: float = o.phase if o.stride > 0.0 else sin(o.phase) * 0.4
	c.cone(
		Vector3.ZERO,
		24.0,
		Vector2(19, 14),
		Vector2(10, 8),
		SHROUD,
		{"folds": 11.0, "hem": 3.0, "phase": drift}
	)
	c.ball(Vector3(0, 23, -1), Vector3(12, 7, 9), SHROUD)
	# Arms of bone stand up behind the crown and beat time.
	for i: int in 4:
		var side: int = -1 if i < 2 else 1
		var inner: bool = i == 1 or i == 2
		var beat: float = sin(o.phase + i * 1.6) * (2.0 + o.cast * 1.5)
		var root: Vector3 = Vector3(side * (6.0 if inner else 11.0), 24, -4)
		var hand: Vector3 = Vector3(
			side * (9.0 if inner else 18.0), (46.0 if inner else 38.0) + beat, -3
		)
		hand = hand.lerp(Vector3(side * (6.0 if inner else 15.0), 50, 0), o.raise)
		hand = hand.lerp(Vector3(side * (5.0 if inner else 14.0), 4, 20), o.smash)
		hand = hand.lerp(Vector3(side * (6.0 if inner else 15.0), 26, 19), o.thrust)
		hand.y -= o.hurt * 9.0
		var elbow: Vector3 = (root + hand) * 0.5 + Vector3(side * 3.5, 0, 0)
		c.limb(root, elbow, 1.8, 1.4, BONE)
		c.limb(elbow, hand, 1.4, 1.5, BONE)
		c.ball(elbow, Vector3(2.0, 2.0, 2.0), BONE)
		var way: Vector3 = (hand - elbow).normalized()
		c.ball(hand, Vector3(2.4, 2.2, 1.8), BONE)
		for finger: int in [-1, 0, 1]:
			var tip: Vector3 = hand + way * 4.6 + Vector3(finger * 2.0, 0, 0)
			c.limb(hand + Vector3(finger * 1.4, 0, 0), tip, 0.9, 0.7, "aAw")
	_skull(c, Vector3(0, 32, 3), 8.4, o.mouth, o, "u")
	var crown: Vector3 = Vector3(0, 38, 2.4)
	c.cone(crown, 2.4, Vector2(7.4, 7.0), Vector2(7.6, 7.2), "yYz")
	for i: int in 8:
		var turn: float = TAU * i / 8.0
		var root: Vector3 = crown + Vector3(sin(turn) * 7.0, 2.0, cos(turn) * 6.6)
		c.limb(root, root + Vector3(0, 3.6, 0), 1.2, 0.6, "yYz")
	var places: Array[Vector3] = [
		Vector3(-13, 22, 5),
		Vector3(13, 22, 5),
		Vector3(-7, 14.5, 11),
		Vector3(7, 14.5, 11),
		Vector3(0, 8.5, 13.5),
		Vector3(-9, 18, -9),
		Vector3(9, 13, -11),
		Vector3(16, 11, 0),
		Vector3(-16, 11, 0)
	]
	for i: int in places.size():
		var sing: float = clampf(0.5 + 0.5 * sin(o.phase + i * 2.1), 0.0, 1.0) * (0.3 + o.mouth)
		var behind: bool = places[i].z < -5.0
		_skull(c, places[i], 4.4 if i < 4 else 3.8, sing, o, "v" if i % 2 else "u", behind)
	if o.glow > 0.0:
		for i: int in 8:
			var turn: float = TAU * i / 8.0 + o.phase / 8.0
			c.spark(
				Vector3(sin(turn) * 22.0, 20.0 + (i % 3) * 9.0, cos(turn) * 15.0),
				"u" if i % 2 else "v",
				2
			)


func _skull(
	c: BossCanvas,
	at: Vector3,
	r: float,
	open: float,
	o: BossPose,
	light: String,
	back: bool = false
) -> void:
	var way: float = -1.0 if back else 1.0
	c.ball(at + Vector3(0, r * 0.15, 0), Vector3(r, r * 0.9, r * 0.95), BONE)
	var jaw: Vector3 = at + Vector3(0, -r * (0.62 + open * 0.3), r * 0.3 * way)
	c.ball(jaw, Vector3(r * 0.62, r * 0.36, r * 0.58), "iaA")
	c.ball(
		at + Vector3(0, -r * (0.42 + open * 0.14), r * 0.62 * way),
		Vector3(r * 0.5, r * (0.1 + open * 0.24), r * 0.4),
		"k"
	)
	for side: int in [-1, 1]:
		var eye: Vector3 = at + Vector3(side * r * 0.42, 0, r * 0.8 * way)
		c.ball(eye, Vector3(r * 0.27, r * 0.25, r * 0.3), "K")
		if o.hurt == 0.0:
			c.ball(eye + Vector3(0, 0, r * 0.24 * way), Vector3(0.8, 0.8, 0.8), light)


## The Warden: a suit of stone with a cage for a chest and a soul inside.
func _warden(c: BossCanvas, o: BossPose) -> void:
	c.turn = SIDE_TURN
	c.bob = o.bob
	c.lean = o.lean
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 7.0, 3.0, -side * 3.0) + o.foot(side)
		c.limb(Vector3(side * 6.0, 15, 0), foot + Vector3(0, 1.5, 0), 5.4, 5.4, "1234")
		c.ball(foot + Vector3(0, -0.4, 1.8), Vector3(5.8, 3.4, 7.0), STEEL)
		c.ball(
			Vector3(side * 6.4, 9, 4.4 - side * 1.5) + o.foot(side) * 0.6,
			Vector3(3.2, 3.0, 2.6),
			"2345"
		)
	c.ball(Vector3(0, 17, 0), Vector3(10.5, 6, 7.5), "1234")
	c.ball(Vector3(0, 28, -2.5), Vector3(14, 11.5, 11.5), STEEL)
	# The cage: a dark hollow, the soul, four bars.
	var beat: float = 0.5 + 0.5 * sin(o.phase)
	c.ball(Vector3(0, 26, 4.6), Vector3(7.4, 8.0, 5.0), "kK")
	# Seen from the side it sits nearer, or the hollow would cover it.
	var near: float = -3.0 if c.view == SIDE else 0.0
	c.ball(
		Vector3(near, 26, 6.0),
		Vector3(4.6 + beat * 0.6 + o.glow, 5.6 + beat * 0.6 + o.glow, 4.4),
		"pPvvw",
		true
	)
	for i: int in 4:
		var x: float = (i - 1.5) * 3.6
		c.limb(Vector3(x, 33, 7.8), Vector3(x, 19, 8.2), 0.9, 0.9, "345")
	c.limb(Vector3(-7.5, 33.4, 7.4), Vector3(7.5, 33.4, 7.4), 1.5, 1.5, "2345")
	c.limb(Vector3(-7, 18.8, 7.6), Vector3(7, 18.8, 7.6), 1.5, 1.5, "2345")
	# Its back: a spine of plates and a rune.
	for i: int in 4:
		c.ball(
			Vector3(0, 20.0 + i * 5.0, -13.4 + absf(i - 1.5) * 0.8), Vector3(3.0, 2.4, 2.0), "2345"
		)
	for side: int in [-1, 1]:
		c.limb(Vector3(side * 5.0, 33, -12.6), Vector3(side * 7.0, 27, -13.2), 0.9, 0.9, "Pv")
		c.limb(Vector3(side * 7.0, 27, -13.2), Vector3(side * 5.0, 21, -12.4), 0.9, 0.9, "Pv")
	var head: Vector3 = Vector3(0, 39, 3)
	c.ball(head, Vector3(7.6, 6.4, 7.0), STEEL)
	c.ball(head + Vector3(0, -1.2, 4.6), Vector3(5.8, 1.9, 3.2), "kK")
	c.ball(head + Vector3(0, -4.8, 3.4), Vector3(4.6, 2.2, 3.4), "1234")
	for side: int in [-1, 1]:
		if o.hurt == 0.0:
			c.ball(head + Vector3(side * 2.9, -1.2, 7.2), Vector3(1.8, 1.1, 1.0), "vw", true)
		var horn: Vector3 = head + Vector3(side * 6.5, 3.0, 0)
		c.limb(horn, horn + Vector3(side * 6.0, 2.0, 1.0), 2.4, 2.0, BONE)
		c.limb(
			horn + Vector3(side * 6.0, 2.0, 1.0),
			horn + Vector3(side * 8.0, 8.0, 3.0),
			2.0,
			0.7,
			BONE
		)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 15.5, 32, 0)
		var rest: Vector3 = Vector3(side * 19.0, 11, 3.0 - side * 6.0)
		var hand: Vector3 = o.hand(side, shoulder, rest, 17.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 3.5, 0, -2.0)
		c.limb(shoulder, elbow, 4.6, 4.2, "1234")
		c.limb(elbow, hand, 5.0, 5.4, STEEL)
		c.ball(shoulder + Vector3(0, 1, 0), Vector3(7.0, 6.2, 7.0), STEEL)
		for i: int in 3:  # crystals grown through the pauldron
			var root: Vector3 = (
				shoulder + Vector3(side * (i * 3.0 - 2.0), 5.0 - i * 0.8, -1.0 + i % 2 * 2.0)
			)
			c.limb(root, root + Vector3(side * (0.6 + i * 0.8), 7.0 - i * 1.6, 0), 1.7, 0.7, "pPv")
		c.ball(hand, Vector3(5.6, 5.2, 5.6), STEEL)
		var way: Vector3 = (hand - elbow).normalized()
		for finger: int in 3:
			var base: Vector3 = hand + Vector3(side * (finger - 1) * 3.0, 0, 2.6)
			c.limb(base, base + way * 6.4, 1.7, 1.3, "2345")
	if o.glow > 0.0:
		for i: int in 8:
			var turn: float = TAU * i / 8.0 + o.phase / 8.0
			c.spark(
				Vector3(
					sin(turn) * 24.0, 8.0 + fmod(i * 6.0 + o.phase * 3.0, 32.0), cos(turn) * 15.0
				),
				"v" if i % 2 else "w",
				2
			)
