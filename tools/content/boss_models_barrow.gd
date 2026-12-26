extends RefCounted
## The Muster Barrow's bosses as solids (see boss_canvas.gd for the space they are in):
## Sergeant Tally, Both Sides and the Unburied War.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const BONE: String = "9iaAw"
const STEEL: String = "2345w"
const WOOD: String = "nmlj"
const RED: String = "krRq"
const BLUE: String = "KbBc"
const GHOST: String = "tTuw"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"sergeant_tally":
			_sergeant(c, o)
		&"both_sides":
			_both(c, o)
		&"unburied_war":
			_war(c, o)
		_:
			return false
	return true


func _skull(c: BossCanvas, o: BossPose, head: Vector3, r: float) -> void:
	c.ball(head, Vector3(r, r * 1.04, r * 0.96), BONE)
	c.ball(
		head + Vector3(0, -r * 0.8 - o.mouth * 2.4, r * 0.36), Vector3(r * 0.66, r * 0.4, 3), BONE
	)
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * r * 0.42, 0.2, r * 0.8)
		c.ball(eye, Vector3(r * 0.32, r * 0.34, 1.6), "k")
		if o.hurt == 0.0:
			c.ball(eye + Vector3(0, 0, 1.2), Vector3(r * 0.16, r * 0.18, 1.0), GHOST, true)
	c.ball(head + Vector3(0, -r * 0.42, r * 0.92), Vector3(0.9, 1.1, 0.8), "k")
	if o.mouth > 0.2:
		c.ball(head + Vector3(0, -r * 0.72, r * 0.86), Vector3(r * 0.4, o.mouth * 2.2, 1.4), "k")


## He drew up the last roll before the battle, and he will have his numbers right.
func _sergeant(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.9
	c.lean = o.lean
	c.turn = 0.3
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 5.4, 2.0, 0) + o.foot(side)
		c.limb(Vector3(side * 4.0, 19, 0), foot + Vector3(0, 9, 0), 2.4, 2.2, BONE)
		c.limb(foot + Vector3(0, 10, 0), foot + Vector3(0, 1, 0), 3.4, 3.8, "Knm")
		c.ball(foot + Vector3(0, 0, 2.6), Vector3(3.8, 2.4, 5.4), "Knm")
	# A greatcoat cut from one side's cloth, faced with the other's.
	c.cone(
		Vector3(0, 9, 0),
		20.0,
		Vector2(12.0, 9.0),
		Vector2(7.6, 5.8),
		RED,
		{"folds": 7.0, "phase": o.phase * 0.5, "hem": 4.0, "panel": BLUE, "panel_width": 0.42}
	)
	c.ball(Vector3(0, 33, 0), Vector3(10.4, 8.0, 6.6), RED)
	c.limb(Vector3(-8, 28, 4.4), Vector3(8, 28, 4.4), 1.8, 1.8, "Knm")
	c.ball(Vector3(0, 28, 6.4), Vector3(2.2, 2.0, 1.2), "yYz")
	c.limb(Vector3(-7, 39, 4), Vector3(6, 29, 6), 1.5, 1.5, "9iaA")
	for i: int in 4:
		c.ball(Vector3(3.6, 38.0 - i * 2.8, 6.4), Vector3(1.0, 1.0, 0.8), "yYz")
	# The drum on his hip keeps time by itself.
	var drum: Vector3 = Vector3(12.0, 19.0 + sin(o.phase) * 0.8, 4)
	c.cone(drum - Vector3(0, 5, 0), 9.0, Vector2(6.4, 6.4), Vector2(6.4, 6.4), "rRq")
	c.ball(drum + Vector3(0, 4.4, 0), Vector3(6.2, 1.8, 6.2), "aAw")
	c.limb(drum + Vector3(-5, 5, 2), Vector3(-6, 40, 3), 0.8, 0.8, "nm")
	# Head: a skull under a kettle hat with a brim like a table.
	var head: Vector3 = Vector3(0, 46.0 - o.hurt * 2.0, 2.0 + o.thrust * 2.0)
	_skull(c, o, head, 6.6)
	c.ball(head + Vector3(0, 5.0, -0.6), Vector3(7.6, 5.4, 7.4), STEEL)
	c.ball(head + Vector3(0, 3.6, 0), Vector3(12.6, 1.8, 11.4), STEEL)
	c.limb(head + Vector3(-6, 6, 4.6), head + Vector3(6, 6, 4.6), 1.0, 1.0, "rRq")
	for i: int in 3:
		c.limb(
			head + Vector3(-9.0 - i, 5.0, -2),
			head + Vector3(-12.0 - i * 2.0, 10.0 - i * 3.0 + sin(o.phase + i), -5),
			1.5,
			0.6,
			"rRq" if i % 2 else "bBc"
		)
	# Moustache: the only soft thing about him, and long dead as well.
	for side: int in [-1, 1]:
		c.limb(
			head + Vector3(side * 0.8, -3.0, 6.6),
			head + Vector3(side * 6.4, -4.8, 5.4),
			1.5,
			0.6,
			"45w"
		)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 10.0, 37, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 16.0, 23, 8), 15.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 3.6, -1.6, -1.6)
		c.ball(shoulder + Vector3(0, 1.6, 0), Vector3(5.0, 3.6, 5.0), "nyYz")
		c.limb(shoulder, elbow, 3.8, 3.4, RED if side < 0 else BLUE)
		c.limb(elbow, hand, 3.4, 3.8, RED if side < 0 else BLUE)
		c.ball(hand, Vector3(2.8, 2.8, 2.8), BONE)
		if side > 0:
			# The roll: a ledger, open, that he never looks up from for long.
			c.box(hand + Vector3(-3.4, 2.6, 3.6), Vector3(3.6, 5.0, 0.9), "aAw")
			c.box(hand + Vector3(3.8, 2.6, 3.6), Vector3(3.6, 5.0, 0.9), "aAw")
			for i: int in 3:
				c.limb(
					hand + Vector3(-5.4, 0.6 + i * 2.0, 5.0),
					hand + Vector3(5.4, 0.6 + i * 2.0, 5.0),
					0.4,
					0.4,
					"8"
				)
			continue
		var way: Vector3 = Vector3(-0.08, 1.0, 0.08)
		way = way.lerp(Vector3(0.1, -0.1, 1.0), maxf(o.smash, o.thrust))
		way = way.lerp(Vector3(-0.1, 0.5, 0.8), o.rush)
		way = way.lerp(Vector3(-0.7, 0.5, -0.3), maxf(o.raise, o.cast)).normalized()
		_halberd(c, hand - way * 17.0, hand + way * 18.0, way)
	if o.glow > 0.0:
		_lights(c, o, 22.0, 10)


func _halberd(c: BossCanvas, foot: Vector3, end: Vector3, way: Vector3) -> void:
	c.limb(foot, end, 1.2, 1.2, WOOD)
	c.limb(end, end + way * 7.0, 2.0, 0.5, STEEL)
	for i: int in 4:
		var at: Vector3 = end - way * (i * 2.0)
		c.limb(at, at + Vector3(-7.4 + absf(i - 1.5), 0, 0), 1.6, 1.0, STEEL)
	c.limb(end - way * 2.0, end - way * 1.0 + Vector3(5.6, 0, 0), 1.5, 0.4, STEEL)


## The two standard bearers, sewn up in one shroud to save cloth. They still disagree.
func _both(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean
	c.turn = 0.7
	for side: int in [-1, 1]:
		var cloth: String = RED if side < 0 else BLUE
		for inner: int in [0, 1]:
			var x: float = side * (10.5 - inner * 6.0)
			var foot: Vector3 = Vector3(x, 2.0, 0) + o.foot(side if inner else -side) * 0.8
			c.limb(Vector3(x * 0.86, 17, 0), foot + Vector3(0, 3, 0), 2.9, 2.8, cloth)
			c.ball(foot + Vector3(0, 0, 2), Vector3(3.2, 2.4, 4.8), "Knm")
		c.cone(
			Vector3(side * 7.0, 11, 0),
			17.0,
			Vector2(9.4, 8.0),
			Vector2(7.0, 6.0),
			cloth,
			{"folds": 5.0, "phase": o.phase * 0.5 * side, "hem": 3.0}
		)
		c.ball(Vector3(side * 7.0, 32, 0), Vector3(9.0, 8.6, 6.6), cloth)
		c.ball(Vector3(side * 8.0, 33, 5.0), Vector3(3.2, 4.0, 1.8), "yYz")
	# The seam that holds them, with thread as thick as rope.
	for i: int in 9:
		var y: float = 13.0 + i * 3.0
		c.limb(Vector3(-3.0, y, 7.6), Vector3(3.0, y + 1.6, 7.6), 0.9, 0.9, "aAw")
	for side: int in [-1, 1]:
		var nod: float = sin(o.phase + side) * 1.0
		var head: Vector3 = Vector3(side * 8.6, 45.0 + nod - o.hurt * 2.0, 2.0 + o.thrust * 2.0)
		_skull(c, o, head, 6.0)
		var cap: String = "rRq" if side < 0 else "bBc"
		if side < 0:
			c.ball(head + Vector3(0, 4.8, -0.4), Vector3(6.8, 4.6, 6.6), STEEL)
			c.limb(head + Vector3(0, 8, 4), head + Vector3(0, 9, -6), 2.0, 1.6, cap)
		else:
			c.ball(head + Vector3(0, 4.4, 0), Vector3(9.4, 1.8, 9.0), cap)
			c.ball(head + Vector3(0, 6.6, -0.6), Vector3(6.4, 3.8, 6.0), cap)
			c.limb(head + Vector3(5, 6, -2), head + Vector3(11, 11, -6), 1.4, 0.5, "5w")
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 14.0, 35, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 20.0, 23, 7), 14.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 3.0, -1.0, -2.0)
		var cloth: String = RED if side < 0 else BLUE
		c.ball(shoulder, Vector3(4.8, 4.4, 4.8), STEEL)
		c.limb(shoulder, elbow, 3.6, 3.2, cloth)
		c.limb(elbow, hand, 3.2, 3.4, cloth)
		c.ball(hand, Vector3(2.8, 2.8, 2.8), BONE)
		var way: Vector3 = Vector3(side * 0.12, 1.0, 0.0)
		way = way.lerp(Vector3(-side * 0.2, -0.05, 1.0), maxf(o.smash, o.thrust))
		way = way.lerp(Vector3(side * 0.5, 0.8, -0.4), o.rush)
		way = way.lerp(Vector3(side * 0.3, 0.6, -0.5), maxf(o.raise, o.cast)).normalized()
		_flag(c, o, hand - way * 16.0, hand + way * 22.0, side)
	if o.glow > 0.0:
		_lights(c, o, 25.0, 12)


## A pole with a torn flag that blows to the side it is on.
func _flag(c: BossCanvas, o: BossPose, foot: Vector3, end: Vector3, side: int) -> void:
	c.limb(foot, end, 1.2, 1.2, WOOD)
	c.limb(end, end + (end - foot).normalized() * 5.0, 1.8, 0.4, "yYz")
	var down: Vector3 = (foot - end).normalized()
	var cloth: String = "rRq" if side < 0 else "bBc"
	for row: int in 7:
		var long: float = 12.0 - (row * 5) % 4
		var from: Vector3 = end + down * (1.0 + row * 2.0)
		var last: Vector3 = from
		for i: int in range(1, 5):
			var t: float = i / 4.0
			var wave: float = sin(o.phase - t * 3.0 + row * 0.3) * 1.8 * t
			var at: Vector3 = from + Vector3(-side * long * t, wave - t * 1.4, -2.0 * t)
			c.limb(last, at, 1.4, 1.4, "yYz" if row == 0 else cloth)
			last = at


## What was left on the field when everyone had gone home. It never heard it was over.
func _war(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.7
	c.lean = o.lean
	c.turn = 0.35
	c.disc(Vector2(24.0, 17.0), "Kn")
	var rise: float = o.raise * 3.0 + o.cast * 2.0 - o.smash * 4.0 - o.hurt * 2.0
	# Four legs made of whatever stood upright.
	for side: int in [-1, 1]:
		for back: int in [0, 1]:
			var foot: Vector3 = Vector3(side * (15.0 - back * 2.0), 1.6, 6.0 - back * 14.0)
			foot += o.foot(side if back else -side) * 0.8
			var knee: Vector3 = Vector3(side * 17.0, 13.0, foot.z * 0.7)
			c.limb(Vector3(side * 9.0, 20.0, foot.z * 0.5), knee, 3.8, 3.2, WOOD)
			c.limb(knee, foot, 3.4, 2.6, STEEL)
			c.ball(knee, Vector3(4.2, 3.8, 4.2), STEEL)
			c.ball(foot + Vector3(0, 0.4, 1.6), Vector3(4.4, 2.2, 5.4), STEEL)
	# The heap itself.
	c.ball(Vector3(0, 27.0 + rise * 0.4, -2), Vector3(20.0, 14.6, 14.6), "Knm")
	# A war drum where a heart would be; its skin glows when it is about to beat.
	var beat: float = 1.0 + sin(o.phase * 2.0) * 0.05 + o.cast * 0.14 + o.smash * 0.1
	var drum: Vector3 = Vector3(0, 25.0 + rise * 0.4, 11.0)
	c.ball(drum, Vector3(10.6 * beat, 10.0 * beat, 4.6), "krRq")
	c.ball(drum + Vector3(0, 0, 2.4), Vector3(8.4 * beat, 7.9 * beat, 3.6), "9iaA")
	if o.glow > 0.0:
		c.ball(drum + Vector3(0, 0, 4.4), Vector3(6.0 * beat, 5.6 * beat, 2.6), GHOST, true)
	else:
		c.ball(drum + Vector3(0, 0, 5.0), Vector3(1.8, 1.8, 1.6), "yYz")
	# Shields of both armies all over it, like scales.
	for plate: Array in [
		[-15, 34, 5, 6.4, RED],
		[15, 33, 5, 6.4, BLUE],
		[-17, 23, 3, 5.6, BLUE],
		[17, 22, 3, 5.6, RED],
		[-8, 40, 6, 5.8, BLUE],
		[8, 40, 6, 5.8, RED],
		[-12, 36, -11, 6.6, BLUE],
		[12, 36, -11, 6.6, RED],
		[0, 29, -16, 7.4, RED],
		[-13, 24, -12, 6.0, RED],
		[13, 24, -12, 6.0, BLUE],
	]:
		var at: Vector3 = Vector3(plate[0], plate[1] + rise * 0.5, plate[2])
		c.ball(at, Vector3(plate[3], plate[3], 3.4), plate[4])
		c.ball(at + Vector3(0, 0, signf(plate[2]) * 2.8), Vector3(1.8, 1.8, 1.6), "yYz")
	# Spears and a broken flag stuck in its back.
	for spear: Array in [[-14, 60, -9], [-5, 64, -12], [6, 63, -10], [15, 58, -8]]:
		var sway: float = sin(o.phase + spear[0]) * 0.8
		var root: Vector3 = Vector3(spear[0] * 0.6, 36.0 + rise * 0.6, -6)
		var end: Vector3 = Vector3(spear[0] * 1.3 + sway, spear[1] - 6.0 + rise, spear[2])
		c.limb(root, end, 1.1, 1.0, WOOD)
		c.limb(end, end + (end - root).normalized() * 6.0, 1.9, 0.4, STEEL)
	for row: int in 4:
		var from: Vector3 = Vector3(8.4, 54.0 + rise - row * 2.0, -10)
		var wave: float = sin(o.phase + row * 0.4) * 1.4
		c.limb(from, from + Vector3(9.0 - row, -1.6 + wave, -2), 1.4, 1.0, "aAw")
	# Three heads, and the middle one is in charge.
	for head: Array in [[-10, 44, 4.4], [10, 43, 4.4], [0, 47, 6.4]]:
		var nod: float = sin(o.phase + head[0]) * 0.8
		var at: Vector3 = Vector3(head[0], head[1] + rise + nod, 6.0 + o.thrust * 3.0)
		_skull(c, o, at, head[2])
		c.ball(
			at + Vector3(0, head[2] * 0.72, -0.4),
			Vector3(head[2] * 1.14, head[2] * 0.76, head[2] * 1.1),
			STEEL
		)
		if head[0] == 0:
			c.ball(at + Vector3(0, 4.0, 0), Vector3(10.6, 1.7, 9.6), STEEL)
			for i: int in 5:
				var tine: Vector3 = at + Vector3((i - 2) * 3.0, 7.6, 1.0)
				c.limb(tine, tine + Vector3((i - 2) * 0.9, 5.4, 0), 1.1, 0.4, "nyYz")
	# Two arms end in a maul made of a cart wheel, and in five swords.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 18.0, 35.0 + rise * 0.6, 1)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 25.0, 19, 9), 16.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, 1.0, -2.4)
		c.ball(shoulder, Vector3(6.6, 6.0, 6.4), STEEL)
		c.limb(shoulder, elbow, 4.0, 3.6, WOOD)
		c.ball(elbow, Vector3(4.2, 4.0, 4.2), "yYz")
		c.limb(elbow, hand, 4.0, 4.4, STEEL)
		if side < 0:
			c.ball(hand + Vector3(0, -1, 2), Vector3(7.0, 7.0, 4.0), WOOD)
			c.ball(hand + Vector3(0, -1, 4.6), Vector3(4.6, 4.6, 2.4), "Knm")
			c.ball(hand + Vector3(0, -1, 6.0), Vector3(1.9, 1.9, 1.6), STEEL)
			continue
		c.ball(hand, Vector3(4.6, 4.6, 4.6), STEEL)
		for i: int in 5:
			var out: Vector3 = Vector3((i - 2) * 3.4, -5.0 + o.raise * 13.0 + o.cast * 9.0, 7.0)
			c.limb(hand, hand + out, 1.7, 0.5, "345w")
	if o.glow > 0.0:
		_lights(c, o, 27.0, 14)


## Grave lights that gather round whoever is casting.
func _lights(c: BossCanvas, o: BossPose, wide: float, count: int) -> void:
	for i: int in count:
		var turn: float = TAU * i / count + o.phase / count
		var up: float = 5.0 + fmod(i * 9.0 + o.phase * 4.0, 34.0)
		c.spark(Vector3(sin(turn) * wide, up, cos(turn) * wide * 0.7), "T" if i % 2 else "u", 2)
