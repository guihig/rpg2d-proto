extends RefCounted
## The Kiln's bosses as solids (see boss_canvas.gd for the space they are in): Old
## Bellows, Sister Vitrine, the Twelfth Attempt and the Caught Noon.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const CLAY: String = "nmFsj"
const LEATHER: String = "KnrR"
const IRON: String = "K123"
const GLASS: String = "gtTu"
const FIRE: String = "RqYzw"
const GILT: String = "nyYz"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"old_bellows":
			_bellows(c, o)
		&"sister_vitrine":
			_vitrine(c, o)
		&"twelfth_attempt":
			_attempt(c, o)
		&"caught_noon":
			_noon(c, o)
		_:
			return false
	return true


## It blew on the fire for a hundred years. Somebody forgot to tell it that it was a tool.
func _bellows(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5
	c.lean = o.lean * 0.5
	c.turn = 0.35
	# How full of air it is: it fills to strike, and is flat when it has blown.
	var air: float = 1.0 + o.raise * 0.22 + o.cast * 0.26 - o.smash * 0.26 - o.thrust * 0.2
	air += sin(o.phase) * 0.03
	var long: float = 13.0 * air + o.rush * 3.0
	var y: float = 21.0 - o.smash * 3.0 + o.raise * 3.0
	for side: int in [-1, 1]:
		for end: int in [-1, 1]:
			var step: Vector3 = o.foot(side * end)
			var foot: Vector3 = Vector3(side * 14.0, 2.6, end * 10.0) + step
			c.limb(
				Vector3(side * 12.0, y - 6.0, end * 9.0), foot + Vector3(0, 3, 0), 4.4, 3.4, IRON
			)
			c.ball(foot, Vector3(5.0, 2.8, 5.4), "K12")
	# The skin: folds of leather between two boards, with iron at every crease.
	for i: int in 7:
		var t: float = i / 6.0 * 2.0 - 1.0
		var out: float = 1.0 if i % 2 else 0.86
		var wide: float = (19.0 + 1.5 * cos(t * 1.4)) * out
		c.ball(Vector3(0, y + 2.0, t * long), Vector3(wide, 15.6 * out * air, 4.4), LEATHER)
	for i: int in 3:
		var z: float = (i - 1) * long * 0.62
		for k: int in 9:
			var turn: float = lerpf(-1.5, 1.5, k / 8.0)
			var at: Vector3 = Vector3(sin(turn) * 18.4, y + 2.0 + cos(turn) * 14.4 * air, z)
			c.ball(at, Vector3(1.3, 1.3, 1.1), GILT)
	# The back board, with the two handles it was worked by.
	c.ball(Vector3(0, y + 3.0, -long - 4.0), Vector3(20.0, 17.0, 3.4), "nmlj")
	for side: int in [-1, 1]:
		var root: Vector3 = Vector3(side * 9.0, y + 16.0, -long - 3.0)
		var end: Vector3 = root + Vector3(side * 6.0, 12.0 - o.smash * 5.0, -4.0)
		c.limb(root, end, 2.4, 2.0, "nmlj")
		c.ball(end, Vector3(3.0, 2.6, 3.0), GILT)
	# The front board is its face: two draft holes for eyes, and the nozzle.
	var face: Vector3 = Vector3(0, y + 2.0 - o.hurt * 2.0, long + 4.0)
	c.ball(face, Vector3(17.4, 15.4, 3.6), "nmlj")
	for i: int in 10:
		var turn: float = TAU * i / 10.0 + 0.3
		var at: Vector3 = face + Vector3(sin(turn) * 14.6, cos(turn) * 12.8, 3.0)
		c.ball(at, Vector3(1.2, 1.2, 0.8), IRON)
	for side: int in [-1, 1]:
		var eye: Vector3 = face + Vector3(side * 7.0, 5.6, 3.2)
		c.ball(eye, Vector3(4.0, 3.4 if o.hurt == 0.0 else 1.4, 1.6), "kK")
		if o.hurt == 0.0:
			c.ball(eye + Vector3(0, -0.4, 1.0), Vector3(2.4, 2.0, 1.0), FIRE, true)
		c.limb(
			eye + Vector3(-side * 4.4, 2.6, 1.6),
			eye + Vector3(side * 4.4, 5.4, 1.0),
			1.3,
			1.3,
			"nm"
		)
	var snout: Vector3 = face + Vector3(0, -3.6, 3.0)
	var tip: Vector3 = snout + Vector3(0, -1.6 + o.cast * 2.0, 10.0 + o.thrust * 3.0)
	c.limb(snout, tip, 6.0, 4.4, IRON)
	c.ball(snout, Vector3(7.0, 6.4, 2.4), GILT)
	c.ball(tip + Vector3(0, 0, 1.4), Vector3(5.0, 4.6, 2.0), "123")
	c.ball(tip + Vector3(0, 0, 3.0), Vector3(3.4, 3.0, 1.2), "krR")
	if o.mouth > 0.2 or o.glow > 0.0:
		c.ball(tip + Vector3(0, 0, 4.0), Vector3(2.8, 2.4, 1.6), FIRE, true)
	if o.thrust > 0.3 or o.smash > 0.3:
		for i: int in 6:
			var turn: float = TAU * i / 6.0 + o.phase
			c.spark(tip + Vector3(sin(turn) * 6.0, cos(turn) * 4.0 - 3.0, 9.0), "z", 2)
	if o.glow > 0.0:
		_embers(c, o, 25.0, 10)


## She stood too close on the day of the glazing, and has not moved her face since.
func _vitrine(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 1.2 + 1.0
	c.lean = o.lean
	c.disc(Vector2(13.0, 9.0), "gt")
	# A robe set hard in the middle of a turn, fired to a shine.
	c.cone(
		Vector3(0, 3, 0),
		25.0,
		Vector2(13.0, 10.0),
		Vector2(6.4, 5.0),
		GLASS,
		{"folds": 7.0, "phase": o.phase * 0.4, "hem": 3.0, "panel": "rRqq", "panel_width": 0.3}
	)
	for i: int in 9:
		var turn: float = TAU * i / 9.0
		var at: Vector3 = Vector3(sin(turn) * 12.4, 4.0 + (i * 7) % 4, cos(turn) * 9.4)
		c.limb(at, at + Vector3(0, -3.0, 0), 1.5, 1.0, "Tuw")
	c.ball(Vector3(0, 32, 0), Vector3(8.6, 7.4, 6.0), GLASS)
	c.limb(Vector3(-7, 28, 3), Vector3(7, 28, 3), 1.6, 1.6, GILT)
	for crack: Array in [[-4, 36, -1, 31], [-1, 31, -5, 24], [-1, 31, 4, 27], [4, 27, 3, 18]]:
		c.limb(Vector3(crack[0], crack[1], 7.0), Vector3(crack[2], crack[3], 8.6), 0.7, 0.7, "Yzw")
	# Head: a hood of glass, a clay face in it, one eye still hers.
	var head: Vector3 = Vector3(0, 44.0 - o.hurt * 2.0, 1.6 + o.thrust * 2.0)
	c.ball(head, Vector3(8.0, 8.4, 7.4), GLASS)
	c.cone(head + Vector3(0, 5, -2), 11.0, Vector2(6.0, 5.6), Vector2(0.8, 0.8), GLASS, {})
	c.ball(head + Vector3(-3.4, 5, 4.6), Vector3(1.6, 2.0, 1.4), "uw")
	c.ball(head + Vector3(0, -0.8, 3.4), Vector3(5.4, 6.4, 5.0), "9iaA")
	c.ball(head + Vector3(2.8, -0.6, 4.4), Vector3(3.2, 5.8, 4.4), CLAY)
	if o.hurt == 0.0:
		c.ball(head + Vector3(-2.4, 0.4, 8.2), Vector3(1.5, 1.7, 0.8), "k")
		c.ball(head + Vector3(2.6, 0.4, 8.4), Vector3(1.6, 1.8, 0.9), "Yzw", true)
	else:
		c.limb(head + Vector3(-4, 0.4, 8.4), head + Vector3(4.4, 0.4, 8.4), 0.6, 0.6, "k")
	c.ball(head + Vector3(0, -4.4, 7.4), Vector3(1.8, 0.6 + o.mouth * 2.0, 0.9), "k")
	c.limb(head + Vector3(0.6, 5, 7), head + Vector3(1.4, -5, 7.6), 0.5, 0.5, "n")
	# Panes hang in the air behind her like a fan nobody is holding.
	for i: int in 7:
		var u: float = (i - 3) / 3.0
		var spread: float = 1.0 + o.cast * 0.3
		var foot: Vector3 = Vector3(u * 10.0, 40.0, -7.0)
		var top: Vector3 = Vector3(
			u * 23.0 * spread, 57.0 - absf(u) * 14.0 + sin(o.phase + i) * 1.2 + o.cast * 2.0, -9.0
		)
		var ramp: String = ["tTuw", "rRqw", "bBcw", "yYzw"][i % 4]
		c.limb(foot.lerp(top, 0.42), top, 2.8, 1.2, ramp)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 8.0, 35, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 15.0, 23, 7), 14.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 3.4, -1.6, -1.6)
		c.limb(shoulder, elbow, 3.6, 3.8, GLASS)
		c.limb(elbow, hand, 4.0, 5.0, GLASS)
		c.ball(hand, Vector3(2.8, 2.8, 2.8), "9iA")
		if side > 0:
			c.ball(hand + Vector3(0, 4.0, 2.0), Vector3(3.0, 3.0, 3.0), FIRE, true)
			continue
		# The blowpipe, with a gather of glass that never cools.
		var way: Vector3 = Vector3(-0.12, 1.0, 0.1)
		way = way.lerp(Vector3(0.0, 0.1, 1.0), maxf(o.smash, o.thrust)).normalized()
		c.limb(hand - way * 16.0, hand + way * 15.0, 1.3, 1.3, IRON)
		c.ball(hand + way * 18.0, Vector3(5.0, 5.4, 5.0), "Tuw")
		c.ball(hand + way * 17.6, Vector3(3.4, 3.6, 5.2), FIRE, true)
	if o.glow > 0.0:
		_embers(c, o, 22.0, 12, "u")


## Eleven others cracked in the fire. This one is made out of them.
func _attempt(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.7
	c.lean = o.lean
	c.turn = 0.35
	var glow: String = "Yzw" if o.glow > 0.0 else "rqY"
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 10.0, 2.6, 0) + o.foot(side)
		c.limb(Vector3(side * 8.0, 20, -1), foot + Vector3(0, 5, 0), 6.4, 6.0, CLAY)
		c.ball(foot + Vector3(0, 0.4, 1.8), Vector3(7.0, 3.6, 7.6), CLAY)
		c.limb(
			foot + Vector3(-5, 7, 3), foot + Vector3(5, 7, 3), 1.6, 1.6, "tT" if side > 0 else "rR"
		)
	c.ball(Vector3(0, 21, 0), Vector3(12.0, 6.4, 9.0), "nmF")
	c.ball(Vector3(0, 34, -1), Vector3(18.6, 14.6, 12.4), CLAY)
	# Pieces of the others, each fired to its own color.
	for patch: Array in [
		[Vector3(-10, 40, 7.6), Vector3(6.0, 5.0, 4.0), "9iaA"],
		[Vector3(11, 31, 7.4), Vector3(6.4, 5.6, 4.0), "nrRR"],
		[Vector3(-9, 27, 7.4), Vector3(6.0, 4.4, 4.0), "6789"],
		[Vector3(3, 44, 6.4), Vector3(6.0, 4.0, 4.4), "gtTT"],
		[Vector3(-8, 36, -10.0), Vector3(7.0, 7.0, 4.0), "9iaA"],
		[Vector3(9, 31, -10.0), Vector3(6.6, 6.0, 4.0), "nrRR"],
	]:
		c.ball(patch[0], patch[1], patch[2])
	# The fire shows where they were joined.
	for seam: Array in [
		[-4, 45, -3, 37], [-3, 37, 4, 34], [4, 34, 3, 26], [-3, 37, -14, 33], [4, 34, 5, 40]
	]:
		var from: Vector3 = Vector3(seam[0], seam[1], 11.6)
		c.limb(from, Vector3(seam[2], seam[3], 11.8), 0.9, 0.9, glow, true)
	# Twelve strokes, scratched in the wet clay by whoever was counting.
	for i: int in 4:
		c.limb(Vector3(7.0 + i * 2.0, 33, 11.4), Vector3(7.0 + i * 2.0, 28.6, 11.4), 0.4, 0.4, "k")
	c.limb(Vector3(6.0, 29.4, 11.6), Vector3(14.0, 32.4, 11.0), 0.4, 0.4, "k")
	# Three faces: its own in the middle, two that never made it.
	var head: Vector3 = Vector3(0, 52.0 - o.hurt * 2.0, 3.0)
	c.ball(head, Vector3(9.0, 9.4, 8.4), CLAY)
	c.ball(head + Vector3(0, 7.0, -1.6), Vector3(6.4, 3.4, 6.0), "nmF")
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 3.6, 1.0, 7.4)
		c.ball(eye, Vector3(2.4, 2.8 if o.hurt == 0.0 else 0.8, 1.2), "k")
		if o.hurt == 0.0:
			c.ball(eye + Vector3(0, 0, 0.8), Vector3(1.2, 1.4, 0.8), glow, true)
		var other: Vector3 = Vector3(side * 13.0, 48.0 + sin(o.phase + side) * 0.6, 4.0)
		c.ball(other, Vector3(5.4, 5.6, 5.0), "9iaA" if side < 0 else "nrRR")
		for k: int in [-1, 1]:
			c.ball(other + Vector3(k * 2.0, 0.6, 4.6), Vector3(1.1, 1.4, 0.8), "k")
		c.ball(other + Vector3(0, -2.6, 4.6), Vector3(1.2, 1.4, 0.8), "k")
	c.ball(head + Vector3(0, -4.4, 7.4), Vector3(4.0, 1.0 + o.mouth * 2.6, 1.4), "kK")
	if o.mouth > 0.3:
		c.ball(head + Vector3(0, -4.8, 8.0), Vector3(2.6, o.mouth * 1.8, 1.2), FIRE, true)
	# One arm is twice the arm it should be. The other has too many hands.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 17.0, 40, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 23.0, 16, 6), 16.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, 1.0, -2.0)
		c.ball(shoulder, Vector3(7.6, 7.0, 7.0), CLAY if side > 0 else "6789")
		if side > 0:
			c.limb(shoulder, elbow, 5.0, 5.4, CLAY)
			c.limb(elbow, hand, 6.0, 7.4, CLAY)
			c.limb(elbow + Vector3(-5, 0, 3), elbow + Vector3(5, 0, 3), 1.8, 1.8, "tTu")
			c.ball(hand, Vector3(8.4, 7.4, 8.0), CLAY)
			for k: int in 3:
				c.ball(hand + Vector3(k * 4.4 - 4.4, -3.4, 5.6), Vector3(2.6, 3.0, 2.6), "nmF")
			continue
		c.limb(shoulder, elbow, 4.4, 4.0, "nrRR")
		c.limb(elbow, hand, 4.2, 4.4, CLAY)
		for k: int in 3:
			var turn: float = (k - 1) * 0.9
			var out: Vector3 = Vector3(sin(turn) * 6.0, -cos(turn) * 4.0 + o.raise * 8.0, 3.0)
			c.limb(hand, hand + out, 2.6, 2.2, ["9iaA", "nmFs", "6789"][k])
			c.ball(hand + out, Vector3(3.0, 2.6, 3.0), ["9iaA", "nmFs", "6789"][k])
	if o.glow > 0.0:
		_embers(c, o, 27.0, 10)


## The acolytes wanted one hour of the day to keep. They got it, and it wants out.
func _noon(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 1.4 + 2.0
	c.lean = o.lean * 0.6
	var up: float = o.raise * 3.0 + o.cast * 3.0 - o.smash * 6.0
	var at: Vector3 = Vector3(0, 36.0 + up - o.hurt * 2.0, 0)
	c.disc(Vector2(17.0, 12.0), "rq")
	# It stands on its own heat: a column of flame that never quite touches.
	c.cone(
		Vector3(0, 3, 0),
		24.0 + up,
		Vector2(4.0, 3.4),
		Vector2(11.0, 9.4),
		"RqYz",
		{"folds": 6.0, "phase": o.phase * 1.6, "hem": 4.0, "panel": "Yzww", "panel_width": 0.5}
	)
	for i: int in 6:
		var turn: float = TAU * i / 6.0 + o.phase * 0.5
		var foot: Vector3 = Vector3(sin(turn) * 9.0, 8.0 + (i % 3) * 4.0, cos(turn) * 7.0)
		c.limb(foot, foot + Vector3(sin(turn) * 3.0, 7.0, 0), 2.6, 0.6, "Rqz")
	# Rays behind it, long and short, turning slowly.
	for i: int in 14:
		var turn: float = TAU * i / 14.0 + sin(o.phase) * 0.06 + 0.11
		var far: float = (27.0 if i % 2 else 22.0) + o.cast * 4.0 + sin(o.phase + i) * 1.0
		var way: Vector3 = Vector3(sin(turn), cos(turn), 0)
		c.limb(
			at + way * 14.0 + Vector3(0, 0, -5),
			at + way * far + Vector3(0, 0, -6),
			3.0,
			0.7,
			"RqYz" if i % 2 else "qYzw"
		)
	c.ball(at, Vector3(16.4, 16.0, 13.0), "qYYzzw", true)
	# What is left of the kiln it was fired in: brick, and iron hoops round it.
	for i: int in 9:
		var turn: float = lerpf(-1.9, 1.9, i / 8.0)
		var low: Vector3 = at + Vector3(sin(turn) * 14.6, -8.0 - (i * 5) % 4, cos(turn) * 11.0)
		c.box(low, Vector3(3.2, 3.4, 2.6), "nmFs" if i % 2 else "KnmF")
	for i: int in 26:
		var turn: float = TAU * i / 26.0
		var ring: Vector3 = Vector3(sin(turn) * 17.0, -2.4, cos(turn) * 13.6)
		c.ball(at + ring, Vector3(2.2, 1.4, 1.6), IRON)
	for side: int in [-1, 1]:
		# Broken chains, still hot.
		for k: int in 4:
			var link: Vector3 = at + Vector3(side * (15.0 + k * 1.6), -6.0 - k * 4.4, 4.0)
			link.x += sin(o.phase + k * 0.7) * k * 0.5
			c.ball(link, Vector3(1.8, 2.4, 1.4), "123" if k < 3 else "rqz")
	# The mask they gave it, so that somebody could look at it.
	var face: Vector3 = at + Vector3(0, 2.6, 11.0 + o.thrust * 2.0)
	c.ball(face, Vector3(10.4, 11.4, 4.6), CLAY)
	c.ball(face + Vector3(0, 0.4, 1.4), Vector3(8.6, 9.6, 4.0), "9iaA")
	for side: int in [-1, 1]:
		var eye: Vector3 = face + Vector3(side * 4.0, 2.0, 4.6)
		c.ball(eye, Vector3(2.6, 1.9 if o.hurt == 0.0 else 0.7, 1.2), "Yzw", true)
		c.limb(eye + Vector3(-side * 2.4, 3.0, 0), eye + Vector3(side * 2.8, 4.2, 0), 0.8, 0.8, "m")
		c.ball(face + Vector3(side * 5.6, -2.6, 4.2), Vector3(1.7, 1.4, 0.8), "Rq")
	c.limb(face + Vector3(0, 2.6, 5.4), face + Vector3(0, -1.6, 6.0), 1.1, 1.4, "iaA")
	c.ball(face + Vector3(0, -5.2, 4.8), Vector3(3.6, 0.9 + o.mouth * 2.6, 1.2), "Yzw", true)
	for crack: Array in [[1, 10, 3, 5], [3, 5, 2, 1], [6, -2, 8, -6], [-7, 6, -4, 5]]:
		var from: Vector3 = face + Vector3(crack[0], crack[1], 5.4)
		c.limb(from, face + Vector3(crack[2], crack[3], 5.8), 0.7, 0.6, "Yzw", true)
	# Two arms of plain fire with clay gloves on.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = at + Vector3(side * 15.0, 1.0, 3.0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 25.0, 19.0, 9.0), 16.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.4, 2.0, -2.0)
		c.limb(shoulder, elbow, 3.6, 3.2, "RqYz", true)
		c.limb(elbow, hand, 3.2, 3.0, "qYzw", true)
		c.ball(hand - Vector3(0, 0, 0.6), Vector3(4.8, 4.4, 4.6), CLAY)
		for claw: int in 3:
			var out: Vector3 = Vector3((claw - 1) * 3.6, -2.0 + (o.raise + o.cast) * 6.0, 5.0)
			c.limb(hand, hand + out, 2.2, 1.0, CLAY)
	if o.glow > 0.0:
		_embers(c, o, 28.0, 14)


## Sparks that stand in the air around a caster.
func _embers(c: BossCanvas, o: BossPose, wide: float, count: int, key: String = "z") -> void:
	for i: int in count:
		var turn: float = TAU * i / count + o.phase / count
		var up: float = 5.0 + fmod(i * 9.0 + o.phase * 4.0, 36.0)
		c.spark(Vector3(sin(turn) * wide, up, cos(turn) * wide * 0.7), key if i % 2 else "w", 2)
