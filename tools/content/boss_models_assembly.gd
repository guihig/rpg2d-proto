extends RefCounted
## The Assembly's bosses as solids (see boss_canvas.gd for the space they are in): Mother
## Press, the Timekeeper and the Prototype.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const IRON: String = "K123"
const STEEL: String = "1234"
const BRASS: String = "nyYz"
const COPPER: String = "rRqY"
const DIAL: String = "45w"
const LAMP: String = "qYzw"
const EYE: String = "Tuw"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"mother_press":
			_press(c, o)
		&"the_timekeeper":
			_timekeeper(c, o)
		&"the_prototype":
			_prototype(c, o)
		_:
			return false
	return true


## A stamping press on four short legs: two columns, a crown on top and the ram between
## them, which goes up before it comes down.
func _press(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5
	c.lean = o.lean * 0.4
	c.turn = 0.45
	c.disc(Vector2(20.0, 13.0), "Kp")
	for front: int in [-1, 1]:
		for side: int in [-1, 1]:
			var foot: Vector3 = Vector3(side * 13.0, 2.0, front * 8.0)
			if front == 1:
				foot += o.foot(side) * 0.5
			c.limb(Vector3(side * 12.0, 12, front * 6.0), foot, 3.6, 3.0, IRON)
			c.ball(foot, Vector3(4.0, 2.0, 4.0), "K1")
	# The bed, the columns and the crown.
	c.box(Vector3(0, 14, 0), Vector3(17.0, 4.0, 10.0), STEEL)
	for side: int in [-1, 1]:
		c.box(Vector3(side * 14.0, 32, 0), Vector3(3.4, 16.0, 4.0), IRON)
		c.ball(Vector3(side * 14.0, 26, 4.4), Vector3(1.0, 1.0, 0.6), "yY")
		c.ball(Vector3(side * 14.0, 38, 4.4), Vector3(1.0, 1.0, 0.6), "yY")
	c.box(Vector3(0, 52, 0), Vector3(19.0, 5.0, 10.0), BRASS)
	for side: int in [-1, 1]:
		c.ball(Vector3(side * 8.0, 52, 10.4), Vector3(1.2, 1.2, 0.6), "K1")
	# The ram: up when she gathers, down when she strikes.
	var ram_y: float = 34.0 + o.raise * 9.0 + o.cast * 4.0 - o.smash * 14.0
	c.box(Vector3(0, ram_y, 1.0), Vector3(10.0, 6.0, 7.0), STEEL)
	c.box(Vector3(0, ram_y - 7.0, 1.0), Vector3(8.0, 1.6, 6.0), "K12")
	c.limb(Vector3(0, ram_y + 6.0, 1.0), Vector3(0, 47, 1.0), 2.4, 2.4, "234")
	# Her eye: one lamp in the crown, red when she means it.
	var lit: String = "rRq" if o.cast > 0.0 or o.raise > 0.0 else LAMP
	if o.hurt == 0.0:
		c.ball(Vector3(0, 53, 10.6), Vector3(3.2, 2.2, 1.0), lit, true)
	# Oil drips off the ram, and steam from the crown.
	for i: int in 3:
		c.spark(Vector3(-6.0 + i * 6.0, ram_y - 9.0 - (i % 2) * 2.0, 5.0), "P")
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 8:
			var turn: float = TAU * i / 8.0 + o.phase
			c.spark(Vector3(cos(turn) * 22.0, 58.0 + sin(turn * 2.0) * 3.0, sin(turn) * 8.0), "4")


## A punch clock on two thin legs, grown long arms: a bell in one hand, a time card in the
## other, and a clock face for a head.
func _timekeeper(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob + sin(o.phase) * 0.8
	c.lean = o.lean + o.rush * 3.0
	c.turn = 0.4
	c.disc(Vector2(15.0, 10.0), "Kp")
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 5.0, 1.5, 0) + o.foot(side)
		c.limb(Vector3(side * 5.0, 20, 0), foot + Vector3(0, 3, 0), 2.2, 1.8, IRON)
		c.ball(foot + Vector3(0, 0.6, 2.0), Vector3(3.0, 2.0, 4.4), "K1")
	# The case: dark wood with brass corners and a slot for the cards.
	c.box(Vector3(0, 32, 0), Vector3(10.0, 12.0, 7.0), "nmlj")
	for side: int in [-1, 1]:
		c.box(Vector3(side * 9.0, 32, 6.0), Vector3(1.2, 12.0, 1.2), BRASS)
	c.box(Vector3(0, 28, 7.2), Vector3(5.0, 1.0, 0.6), "K")
	c.ball(Vector3(0, 36, 7.4), Vector3(2.6, 2.6, 0.6), BRASS)
	# The pendulum behind the glass, swinging.
	var swing: float = sin(o.phase * 2.0) * 3.0
	c.limb(Vector3(0, 40, 6.6), Vector3(swing, 30, 6.6), 0.5, 0.5, "yY")
	c.ball(Vector3(swing, 29, 6.8), Vector3(1.8, 1.8, 0.6), "Yz")
	# The head: a round dial in a brass rim.
	var head: Vector3 = Vector3(0, 52.0 - o.hurt * 2.0, 1.0 + o.thrust * 2.0)
	c.ball(head, Vector3(8.4, 8.4, 4.0), BRASS)
	c.ball(head + Vector3(0, 0, 3.4), Vector3(7.0, 7.0, 1.2), DIAL)
	if o.hurt == 0.0:
		var hour: float = o.phase * 0.3
		var minute: float = o.phase * 2.0
		var face: Vector3 = head + Vector3(0, 0, 4.8)
		c.limb(face, face + Vector3(sin(hour) * 3.6, cos(hour) * 3.6, 0), 0.5, 0.4, "K")
		c.limb(face, face + Vector3(sin(minute) * 5.6, cos(minute) * 5.6, 0), 0.4, 0.3, "R")
	c.ball(head + Vector3(0, 9.4, 0), Vector3(2.4, 1.6, 2.4), BRASS)
	# The arms: long and jointed like a crane's.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 11.0, 42, 0)
		var rest: Vector3 = Vector3(side * 17.0, 30 + o.cast * 14.0, 8)
		var hand: Vector3 = o.hand(side, shoulder, rest, 22.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, 2.0, -2.0)
		c.limb(shoulder, elbow, 1.8, 1.4, STEEL)
		c.limb(elbow, hand, 1.4, 1.2, STEEL)
		if side == 1:
			c.cone(hand + Vector3(0, -7.0, 0), 7.0, Vector2(4.4, 4.4), Vector2(1.4, 1.4), BRASS)
		else:
			c.box(hand + Vector3(0, -2.0, 1.0), Vector3(2.6, 3.6, 0.6), "aAw")
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 12:
			var turn: float = TAU * i / 12.0 - o.phase * 0.5
			c.spark(Vector3(cos(turn) * 20.0, 40.0 + sin(turn) * 16.0, 6.0), "z")


## The first machine the Makers built: big and still not finished. One arm plated in
## brass, the other bare to the rods; gears turning in an open chest; one lamp for an eye.
func _prototype(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob + o.raise * 3.0
	c.lean = o.lean + o.smash * 3.0 + o.rush * 2.0
	c.turn = 0.4
	c.disc(Vector2(18.0, 11.0), "Kp")
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 8.0, 2.0, 0) + o.foot(side)
		var hip: Vector3 = Vector3(side * 7.0, 20, 0)
		var knee: Vector3 = (hip + foot) * 0.5 + Vector3(0, 0, 3.0)
		c.limb(hip, knee, 4.2, 3.4, BRASS if side == 1 else STEEL)
		c.limb(knee, foot + Vector3(0, 3, 0), 3.4, 3.0, BRASS if side == 1 else STEEL)
		c.ball(knee + Vector3(0, 0, 2.0), Vector3(2.4, 2.4, 2.4), "K1")
		c.ball(foot + Vector3(0, 0.8, 2.0), Vector3(5.0, 2.6, 6.0), IRON)
	# The hips, the chest with its plates half on, and the gears inside.
	c.ball(Vector3(0, 22, 0), Vector3(10.0, 5.0, 7.0), IRON)
	c.ball(Vector3(0, 36, 0), Vector3(14.0, 12.0, 9.0), BRASS)
	c.ball(Vector3(-4.0, 36, 6.4), Vector3(7.0, 7.0, 3.6), "K1")
	var spin: float = o.phase * 2.0
	for i: int in 6:
		var turn: float = TAU * i / 6.0 + spin
		c.ball(
			Vector3(-4.0 + cos(turn) * 4.0, 36.0 + sin(turn) * 4.0, 8.6),
			Vector3(1.4, 1.4, 0.6),
			"yYz"
		)
	c.ball(Vector3(-4.0, 36, 9.0), Vector3(1.6, 1.6, 0.6), "qY", true)
	c.ball(Vector3(7.0, 40, 7.0), Vector3(1.0, 1.0, 0.6), "K")
	c.ball(Vector3(7.0, 32, 7.6), Vector3(1.0, 1.0, 0.6), "K")
	# Head: a dome too small for the body, one lamp.
	var head: Vector3 = Vector3(0, 53.0 - o.hurt * 2.0, 2.0 + o.thrust * 2.0)
	c.limb(Vector3(0, 46, 0), head, 3.0, 3.0, STEEL)
	c.ball(head, Vector3(6.4, 6.0, 6.0), BRASS)
	c.ball(head + Vector3(0, -1.0, 4.6), Vector3(4.6, 1.6, 1.4), "K")
	if o.hurt == 0.0:
		var eye: String = "rRq" if o.cast > 0.0 else EYE
		c.ball(head + Vector3(0, -1.0, 5.6), Vector3(1.8, 1.2, 0.8), eye, true)
	# Arms: the plated one (its left, x+) is heavy; the bare one is all rods and a claw.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 15.0, 44, 0)
		var rest: Vector3 = Vector3(side * 20.0, 26 + o.cast * 12.0 + o.raise * 10.0, 8)
		var hand: Vector3 = o.hand(side, shoulder, rest, 24.0)
		c.ball(shoulder, Vector3(5.0, 5.0, 5.0), BRASS if side == 1 else IRON)
		if side == 1:
			c.limb(shoulder, hand, 4.6, 4.0, BRASS)
			c.ball(hand, Vector3(5.0, 4.4, 5.0), BRASS)
		else:
			c.limb(shoulder, hand, 1.2, 1.2, STEEL)
			c.limb(shoulder + Vector3(0, -2.0, 1.0), hand, 0.8, 0.8, "23")
			for finger: int in 3:
				c.limb(hand, hand + Vector3(-2.0 + finger * 2.0, -4.0, 2.0), 0.8, 0.4, STEEL)
	# Steam out of the back, sparks when it means it.
	for i: int in 2:
		c.ball(
			Vector3(-5.0 + i * 10.0, 52.0 + sin(o.phase * 2.0 + i) * 2.0, -8.0),
			Vector3(3, 3, 3),
			"45w"
		)
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 10:
			var turn: float = TAU * i / 10.0 + o.phase
			c.spark(Vector3(cos(turn) * 22.0, 32.0 + sin(turn * 3.0) * 10.0, sin(turn) * 12.0), "u")
