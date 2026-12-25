extends RefCounted
## The Rootvault's bosses as solids (see boss_canvas.gd for the space they are in): the
## Lockkeeper, Mother Static, Ashlar the Twice-Struck and the Taproot.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const COPPER: String = "fddDD"
const PATINA: String = "gtTu"
const BARK: String = "Knmml"
const HIDE: String = "KbB"
const BOLT: String = "cuww"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"lockkeeper":
			_lockkeeper(c, o)
		&"mother_static":
			_mother(c, o)
		&"twice_struck":
			_struck(c, o)
		&"taproot":
			_taproot(c, o)
		_:
			return false
	return true


## The vault's own door warden: a strongbox with arms, still holding the key.
func _lockkeeper(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.7
	c.lean = o.lean
	c.turn = 0.4
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 8.0, 2.4, 0) + o.foot(side)
		c.limb(Vector3(side * 7.0, 17, -1), foot + Vector3(0, 5, 0), 5.0, 4.6, COPPER)
		c.ball(Vector3(side * 7.4, 11, 2.4), Vector3(4.6, 3.4, 4.0), PATINA)
		c.box(foot + Vector3(0, 0.4, 1.6), Vector3(5.6, 2.8, 6.4), COPPER)
	# The body is a vault door: round, riveted, its wheel in the middle.
	c.ball(Vector3(0, 18, 0), Vector3(10.0, 5.0, 7.4), "gtT")
	c.ball(Vector3(0, 32, -1), Vector3(17.0, 14.0, 10.6), COPPER)
	for i: int in 14:
		var turn: float = TAU * i / 14.0
		var at: Vector3 = Vector3(sin(turn) * 12.6, 32.0 + cos(turn) * 10.6, 6.2)
		c.ball(at, Vector3(1.4, 1.4, 1.2), "tTu")
	c.ball(Vector3(0, 32, 5.4), Vector3(9.0, 8.4, 5.4), PATINA)
	var spin: float = o.phase * (0.5 if o.glow > 0.0 else 0.1) + o.smash
	for i: int in 3:
		var turn: float = PI * i / 3.0 + spin
		var arm: Vector3 = Vector3(sin(turn) * 7.4, cos(turn) * 7.0, 0)
		c.limb(Vector3(0, 32, 11.6) - arm, Vector3(0, 32, 11.6) + arm, 1.1, 1.1, "yYz")
	c.ball(Vector3(0, 32, 12.4), Vector3(3.0, 3.0, 2.0), "cuw" if o.glow > 0.0 else "nyYz")
	# Roots have come through at the seams.
	for root: Array in [[-13, 24, 5, -6], [12, 40, 5, 5], [-5, 44, 2, -9]]:
		var from: Vector3 = Vector3(root[0], root[1], root[2])
		c.limb(from, from + Vector3(root[3], 7, 1), 1.9, 0.9, BARK)
		c.ball(from + Vector3(root[3], 8, 1), Vector3(1.8, 1.4, 1.6), "GhH")
	# A small helm sunk between the shoulders: one slot, one light in it.
	var head: Vector3 = Vector3(0, 48.0 - o.hurt * 2.0, 3.0)
	c.cone(head + Vector3(0, -5, 0), 9.0, Vector2(7.0, 6.4), Vector2(6.0, 5.6), COPPER)
	c.ball(head + Vector3(0, 4.4, 0), Vector3(6.2, 4.2, 5.8), COPPER)
	c.limb(head + Vector3(0, 7, -4), head + Vector3(0, 9, 3), 1.4, 1.4, PATINA)
	c.box(head + Vector3(0, 0.6, 5.6), Vector3(4.8, 1.8, 1.4), "kK")
	if o.hurt == 0.0:
		c.ball(head + Vector3(sin(o.phase) * 1.6, 0.6, 7.2), Vector3(1.7, 1.3, 1.0), BOLT, true)
	for i: int in 3:
		c.limb(
			head + Vector3(i * 2.4 - 2.4, -2.4, 6.6),
			head + Vector3(i * 2.4 - 2.4, -4.4, 6.6),
			0.6,
			0.6,
			"k"
		)
	# Its right hand holds a key as long as a man; its left is a fist with a lock on it.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 16.0, 38, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 21.0, 18, 6), 15.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 3.6, 0, -2.0)
		c.ball(shoulder, Vector3(7.0, 6.4, 6.6), COPPER)
		c.ball(shoulder + Vector3(0, 3.4, 0), Vector3(6.4, 3.2, 6.0), PATINA)
		c.limb(shoulder, elbow, 4.0, 3.8, "123")
		c.ball(elbow, Vector3(4.6, 4.4, 4.6), PATINA)
		c.limb(elbow, hand, 4.8, 5.4, COPPER)
		c.ball(hand, Vector3(5.2, 4.8, 5.2), COPPER)
		if side > 0:
			c.box(hand + Vector3(0, -1, 4.6), Vector3(3.8, 3.4, 1.8), "nyYz")
			c.ball(hand + Vector3(0, -0.6, 6.8), Vector3(1.0, 1.6, 0.6), "k")
			continue
		_key(c, o, hand)
	if o.glow > 0.0:
		_sparks(c, o, 26.0, 9)


func _key(c: BossCanvas, o: BossPose, hand: Vector3) -> void:
	var way: Vector3 = Vector3(-0.1, 1.0, 0.1)
	way = way.lerp(Vector3(0.15, -0.1, 1.0), maxf(o.smash, o.thrust))
	way = way.lerp(Vector3(-0.2, 0.7, -0.6), o.rush).normalized()
	var across: Vector3 = Vector3(1, 0, 0)
	var top: Vector3 = hand + way * 17.0
	c.limb(hand - way * 9.0, top, 1.8, 1.8, "nyYz")
	for i: int in 8:
		var turn: float = TAU * i / 8.0
		var ring: Vector3 = across * sin(turn) * 4.0 + way * cos(turn) * 4.0
		c.ball(hand - way * 13.0 + ring, Vector3(1.6, 1.6, 1.6), "nyYz")
	for tooth: Array in [[0.0, 7.0], [4.6, 5.0], [9.0, 6.6]]:
		var root: Vector3 = top - way * tooth[0]
		c.limb(root, root - across * tooth[1], 1.7, 1.7, "yYzw")
	c.ball(top + way * 1.6, Vector3(2.4, 2.4, 2.4), BOLT, true)


## She sat in the flooded engine hall until she was the engine.
func _mother(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.6
	var hop: float = o.raise * 5.0 + o.rush * (3.0 + sin(o.phase * 2.0) * 3.0)
	var swell: float = 1.0 + o.cast * 0.08 + sin(o.phase) * 0.015
	var flat: float = 1.0 - o.smash * 0.24
	var y: float = 17.0 * flat + hop
	# A body like a boulder, pale under, with a storm in its throat.
	for side: int in [-1, 1]:
		var hip: Vector3 = Vector3(side * 17.0, 9.0 + hop, -8.0)
		c.ball(hip, Vector3(8.6, 9.0 * flat, 10.4), HIDE)
		c.ball(
			Vector3(side * 21.0, 2.4 + hop * 0.6, 2.0) + o.foot(side) * 0.6,
			Vector3(6, 2.2, 5),
			HIDE
		)
	c.ball(Vector3(0, y, -4), Vector3(21.0 * swell, 16.0 * flat, 17.0), HIDE)
	c.ball(Vector3(0, y - 5.0, 3), Vector3(17.6 * swell, 10.0 * flat, 12.6), "tTTu")
	# Copper coils wound round her back, warts between them that carry the charge.
	for ring: int in 3:
		var z: float = -9.0 + ring * 6.0
		var thin: float = sqrt(1.0 - z * z / 289.0)
		for i: int in 15:
			var turn: float = lerpf(-1.4, 1.4, i / 14.0)
			var out: Vector2 = Vector2(sin(turn) * 21.0 * swell, cos(turn) * 16.4 * flat) * thin
			c.ball(Vector3(out.x, y + out.y, z - 4.0), Vector3(1.7, 1.8, 1.4), COPPER)
	for wart: Vector3 in [
		Vector3(-9, 14, -11),
		Vector3(8, 15, -10),
		Vector3(0, 16.4, -4.6),
		Vector3(-14, 9, -4.6),
		Vector3(14, 9.4, -4)
	]:
		var at: Vector3 = Vector3(wart.x, y + wart.y * flat, wart.z)
		c.ball(at, Vector3(3.0, 2.8, 3.0), "cuw" if o.glow > 0.0 else "Bcu", true)
	# The head is half of her, and the mouth is half of the head.
	var head: Vector3 = Vector3(0, y + 4.0 - o.hurt * 2.0, 9.0 + o.thrust * 2.0)
	c.ball(head, Vector3(15.6, 9.4, 10.4), HIDE)
	var gape: float = o.mouth * 6.0
	c.ball(head + Vector3(0, -4.6 - gape * 0.6, 2.0), Vector3(14.4, 4.4, 9.4), "tTu")
	if gape > 1.0:
		c.ball(head + Vector3(0, -2.4 - gape * 0.3, 5.4), Vector3(12.0, gape * 0.62, 6.6), "krR")
		if o.glow > 0.0 or o.smash > 0.0:
			c.ball(head + Vector3(0, -3.0 - gape * 0.3, 9.0), Vector3(5.0, 1.8, 3.4), BOLT, true)
	else:
		c.limb(head + Vector3(-11, -2, 7.4), head + Vector3(0, -3.4, 11.4), 0.7, 0.7, "K")
		c.limb(head + Vector3(11, -2, 7.4), head + Vector3(0, -3.4, 11.4), 0.7, 0.7, "K")
	for side: int in [-1, 1]:
		c.ball(head + Vector3(side * 1.8, 1.6, 10.4), Vector3(0.8, 0.6, 0.6), "k")
		var eye: Vector3 = head + Vector3(side * 9.6, 8.6, 1.6)
		c.ball(eye, Vector3(5.0, 5.0, 4.8), HIDE)
		if o.hurt > 0.0:
			c.limb(eye + Vector3(-3, 0, 4.4), eye + Vector3(3, 0, 4.4), 0.8, 0.8, "K")
			continue
		c.ball(eye + Vector3(0, 0.6, 2.0), Vector3(3.9, 3.7, 3.4), "Yzw", true)
		c.ball(eye + Vector3(0, 0.6, 4.8), Vector3(2.6, 0.9, 0.9), "k")
		# Two rods someone drove in, long ago, to draw it off.
		c.limb(
			eye + Vector3(side * 1.4, 4, -2), eye + Vector3(side * 5.0, 13, -4), 1.0, 0.8, COPPER
		)
		c.ball(eye + Vector3(side * 5.4, 14, -4), Vector3(1.8, 1.8, 1.8), BOLT, true)
	for side: int in [-1, 1]:
		var hand: Vector3 = Vector3(side * 13.0, 2.0 + hop * 0.6, 15.0) + o.foot(-side) * 0.7
		hand = hand.lerp(Vector3(side * 18.0, 22.0 + hop, 14.0), o.raise * 0.7)
		hand = hand.lerp(Vector3(side * 15.0, 2.0, 22.0), maxf(o.smash, o.thrust))
		var elbow: Vector3 = Vector3(side * 19.0, 9.0 + hop, 8.0)
		c.limb(Vector3(side * 13.0, 12.0 + hop, 5.0), elbow, 4.6, 4.0, HIDE)
		c.limb(elbow, hand, 4.0, 3.2, HIDE)
		for finger: int in [-1, 0, 1]:
			var tip: Vector3 = hand + Vector3(finger * 3.4, -0.6, 4.0)
			c.limb(hand, tip, 1.6, 1.0, HIDE)
			c.ball(tip, Vector3(1.5, 1.2, 1.5), "Tu")
	if o.glow > 0.0:
		_sparks(c, o, 27.0, 13)


## Ashlar built the rods on the roof. The first bolt killed them. The second did not.
func _struck(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 1.4 + 1.0
	c.lean = o.lean
	c.disc(Vector2(11.0, 8.0), "Kb")
	# A mason's long coat, burned off at the hem, nothing much inside it.
	c.cone(
		Vector3(0, 5, 0),
		24.0,
		Vector2(10.5, 8.0),
		Vector2(6.2, 5.0),
		"K112",
		{"folds": 8.0, "phase": o.phase * 0.6, "hem": 5.0, "panel": "Bcuw", "panel_width": 0.26}
	)
	for i: int in 5:
		var turn: float = TAU * i / 5.0 + 0.4
		var at: Vector3 = Vector3(sin(turn) * 10.0, 6.0, cos(turn) * 7.6)
		c.spark(at + Vector3(0, sin(o.phase + i) * 1.4, 0), "q", 1)
	c.ball(Vector3(0, 33, 0), Vector3(9.0, 7.6, 5.8), "K123")
	c.limb(Vector3(-6, 28, 4), Vector3(6, 28, 4), 1.4, 1.4, "nml")
	# Where the bolt went in and has not finished leaving.
	for step: Array in [[-3, 38, 2, 32], [2, 32, -2, 29], [-2, 29, 1, 23]]:
		c.limb(Vector3(step[0], step[1], 6.4), Vector3(step[2], step[3], 6.8), 1.2, 1.0, BOLT, true)
	# Head: half a face, half light, hair straight up.
	var head: Vector3 = Vector3(0, 45.0 - o.hurt * 2.0, 1.6 + o.thrust * 2.0)
	c.ball(head, Vector3(6.4, 7.0, 6.0), "dDSE")
	c.ball(head + Vector3(3.4, 0.4, 0.8), Vector3(4.2, 6.4, 5.8), "Bcuw", true)
	for i: int in 9:
		var u: float = (i - 4) / 4.0
		var sway: float = sin(o.phase + i * 1.3) * 1.0
		var root: Vector3 = head + Vector3(u * 5.4, 5.0 - absf(u) * 2.0, -0.6)
		c.limb(
			root,
			root + Vector3(u * 5.0 + sway, 9.0 - absf(u) * 3.0 + o.cast * 2.0, -1.0),
			1.6,
			0.6,
			"45w" if u < 0.3 else "cuw"
		)
	c.ball(head + Vector3(-2.5, 0.2, 5.4), Vector3(1.4, 1.5 if o.hurt == 0.0 else 0.5, 1.0), "k")
	c.ball(
		head + Vector3(2.5, 0.2, 5.8), Vector3(1.7, 1.7 if o.hurt == 0.0 else 0.6, 1.0), "w", true
	)
	c.ball(head + Vector3(-0.4, -4.0, 5.6), Vector3(2.0, 0.6 + o.mouth * 2.0, 0.9), "k")
	# A forked rod on the back, and one like it in the right hand.
	_fork(c, Vector3(-7, 26, -7), Vector3(-15, 55, -10), 5.0)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 8.0, 36, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 15.0, 23, 6), 14.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 3.6, -1.6, -1.6)
		c.limb(shoulder, elbow, 3.6, 3.2, "K123")
		c.limb(elbow, hand, 3.4, 4.0, "K123")
		c.ball(hand, Vector3(2.8, 2.8, 2.8), "cuw" if side > 0 else "dDS", side > 0)
		if side > 0:
			for finger: int in [-1, 0, 1]:
				var end: Vector3 = hand + Vector3(finger * 3.0, -1.0 + o.cast * 4.0, 4.0)
				c.limb(hand, end, 1.0, 0.5, "uww", true)
			continue
		var way: Vector3 = Vector3(-0.1, 1.0, 0.1)
		way = way.lerp(Vector3(0.0, 0.1, 1.0), maxf(o.smash, o.thrust)).normalized()
		_fork(c, hand - way * 11.0, hand + way * 12.0, 4.4)
	if o.glow > 0.0:
		_sparks(c, o, 22.0, 12)


## A lightning rod with two tines, live at both.
func _fork(c: BossCanvas, foot: Vector3, end: Vector3, wide: float) -> void:
	var way: Vector3 = (end - foot).normalized()
	c.limb(foot, end, 1.4, 1.4, COPPER)
	for side: int in [-1, 1]:
		var bend: Vector3 = end + Vector3(side * wide, 0, 0) + way * 1.6
		c.limb(end, bend, 1.3, 1.2, COPPER)
		c.limb(bend, bend + way * 6.0, 1.2, 0.9, COPPER)
		c.ball(bend + way * 7.0, Vector3(1.6, 1.6, 1.6), BOLT, true)


## The root all the others come from: it drank a thousand storms and grew an eye.
func _taproot(c: BossCanvas, o: BossPose) -> void:
	c.bob = 0.0
	c.lean = o.lean * 0.4
	var rise: float = o.bob * 0.5 + o.raise * 4.0 + o.cast * 3.0 - o.smash * 5.0 - o.hurt * 3.0
	c.disc(Vector2(25.0, 19.0), "Kn")
	# Roots in the ground all around it.
	for i: int in 9:
		var turn: float = TAU * i / 9.0 + 0.2
		var out: Vector3 = Vector3(sin(turn), 0, cos(turn) * 0.8)
		c.limb(out * 11.0 + Vector3(0, 9, 0), out * 20.0 + Vector3(0, 2.4, 0), 4.4, 3.0, BARK)
		c.limb(out * 20.0 + Vector3(0, 2.4, 0), out * 27.0 + Vector3(0, 0.6, 0), 3.0, 1.0, BARK)
	# A trunk twisted like rope, the sap showing between the strands.
	c.cone(Vector3(0, 2, 0), 38.0 + rise, Vector2(12.5, 11.0), Vector2(13.0, 11.0), "Bcu")
	for i: int in 8:
		var last: Vector3 = Vector3.ZERO
		for k: int in 8:
			var t: float = k / 7.0
			var turn: float = TAU * i / 8.0 + t * 1.5
			var wide: float = 13.6 - sin(t * PI) * 3.6 + t * 1.6
			var at: Vector3 = Vector3(
				sin(turn) * wide, 3.0 + t * (38.0 + rise), cos(turn) * wide * 0.86
			)
			if k > 0:
				c.limb(last, at, 3.5, 3.4, BARK if i % 3 else "nmml")
			last = at
	# The heart: a knot split open around one eye of lightning.
	var eye: Vector3 = Vector3(0, 27.0 + rise * 0.8, 11.0)
	c.ball(eye, Vector3(11.4, 10.4, 5.6), "nmml")
	c.ball(eye + Vector3(0, 0, 2.6), Vector3(9.0, 8.0, 4.6), "kK")
	if o.hurt == 0.0:
		c.ball(eye + Vector3(0, 0, 4.4), Vector3(6.6, 6.2, 4.0), "Bcuww", true)
		var look: float = sin(o.phase) * 1.2
		c.ball(eye + Vector3(look, 0, 8.0), Vector3(1.6, 4.0, 1.0), "Kb")
	else:
		c.limb(eye + Vector3(-7, 0, 6), eye + Vector3(7, 0, 6), 1.4, 1.4, "cu")
	for side: int in [-1, 1]:
		c.limb(
			eye + Vector3(-9, side * 6.0, 4),
			eye + Vector3(9, side * (8.4 + o.glow), 4),
			2.2,
			1.8,
			"nml"
		)
	# Under it, a split that opens when it roars.
	c.ball(Vector3(0, 12.0 + rise * 0.3, 11.0), Vector3(6.6, 1.2 + o.mouth * 4.6, 2.6), "kbB")
	for i: int in 5:
		var x: float = (i - 2) * 2.6
		var top: float = 13.4 + rise * 0.3 + o.mouth * 3.4 - absf(x) * 0.3
		c.limb(Vector3(x, top, 12.6), Vector3(x, top - 3.4, 13.6), 1.2, 0.4, "aAw")
	# A crown of broken roots, tipped with light, leaves where one still lives.
	for i: int in 9:
		var turn: float = TAU * i / 9.0 + 0.3
		var root: Vector3 = Vector3(sin(turn) * 11.0, 39.0 + rise, cos(turn) * 9.0)
		var tall: float = 11.0 + (i * 5) % 7
		var sway: float = sin(o.phase + i) * 1.0
		var end: Vector3 = root + Vector3(sin(turn) * 8.0 + sway, tall, cos(turn) * 6.0)
		c.limb(root, (root + end) * 0.5 + Vector3(0, 1.4, 0), 3.4, 2.4, BARK)
		c.limb((root + end) * 0.5 + Vector3(0, 1.4, 0), end, 2.4, 0.9, BARK)
		if i % 3 == 0:
			for leaf: int in 3:
				c.ball(
					end + Vector3(leaf * 3.0 - 3.0, leaf % 2 * 2.0 - 1.0, 0),
					Vector3(2.6, 1.8, 2.4),
					"GhH"
				)
		else:
			c.ball(end, Vector3(1.6, 1.8, 1.6), BOLT, true)
	c.ball(Vector3(0, 40.0 + rise, 0), Vector3(11.6, 4.0, 9.6), "Bcu", true)
	# Two root arms that end in splinters.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 13.0, 32.0 + rise, 3.0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 23.0, 15.0, 9.0), 15.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, 3.0, -2.0)
		c.limb(shoulder, elbow, 4.6, 3.8, BARK)
		c.limb(elbow, hand, 3.8, 3.6, BARK)
		c.limb(elbow + Vector3(0, 0, 3), hand + Vector3(0, 0, 3), 0.9, 0.9, "cuw", true)
		for claw: int in 4:
			var out: Vector3 = Vector3((claw - 1.5) * 3.4, -2.4 + o.raise * 6.0 + o.cast * 6.0, 6.0)
			c.limb(hand, hand + out, 2.0, 0.6, "nml")
	if o.glow > 0.0:
		_sparks(c, o, 27.0, 12)


## Short bolts that stand in the air around a caster.
func _sparks(c: BossCanvas, o: BossPose, wide: float, count: int) -> void:
	for i: int in count:
		var turn: float = TAU * i / count + o.phase / count
		var up: float = 5.0 + fmod(i * 9.0 + o.phase * 4.0, 34.0)
		c.spark(Vector3(sin(turn) * wide, up, cos(turn) * wide * 0.7), "u" if i % 2 else "w", 2)
