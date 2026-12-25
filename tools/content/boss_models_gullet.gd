extends RefCounted
## The Gullet's bosses as solids (see boss_canvas.gd for the space they are in): the
## Long Moray, the Maiden Prow, the Ninth Mate and Old Hunger.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")
const FRONT: int = HeroPieces.FRONT
const SIDE: int = HeroPieces.SIDE

const EEL: String = "gGGhh"
const EEL_BELLY: String = "yYza"
const WOOD: String = "nmlj"
const FLESH: String = "rRRqE"
const TOOTH: String = "9aAw"
const DROWNED: String = "tT45"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"long_moray":
			_moray(c, o)
		&"maiden_prow":
			_maiden(c, o)
		&"ninth_mate":
			_mate(c, o)
		&"old_hunger":
			_hunger(c, o)
		_:
			return false
	return true


## An eel nobody has seen the end of: it lies in coils and strikes from the middle.
func _moray(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5
	var stretch: float = o.rush * 5.0
	# Two coils on the ground, spotted, with the tail over the edge.
	for ring: int in 2:
		var wide: float = 17.0 - ring * 5.5
		for i: int in 22:
			var turn: float = TAU * i / 22.0 + ring * 0.5
			var ripple: float = sin(turn * 3.0 + o.phase) * 0.8
			var at: Vector3 = Vector3(
				sin(turn) * (wide + ripple),
				5.0 + ring * 6.0,
				cos(turn) * wide * 0.9 - 4.0 - stretch
			)
			c.ball(at, Vector3(5.8, 5.2, 5.8), EEL)
			if i % 4 == 1:
				c.ball(
					at + Vector3(sin(turn) * 3.6, 2.6, cos(turn) * 3.6), Vector3.ONE * 1.8, "yYz"
				)
	var wag: Vector3 = Vector3(sin(o.phase) * 2.0, 0, 0)
	c.limb(Vector3(-15, 4, -14), Vector3(-24, 3, -17) + wag, 4.2, 1.2, EEL)
	# The neck: a curve up from the coils to the head.
	var head: Vector3 = Vector3(sin(o.phase) * 1.4, 40.0 + o.raise * 6.0 + o.cast * 3.0, 8.0)
	head = head.lerp(Vector3(0, 12.0, 25.0), o.smash)
	head = head.lerp(Vector3(0, 30.0, 18.0), o.thrust)
	head = head.lerp(Vector3(0, 19.0, 22.0), o.rush)
	head += Vector3(0, -5.0, -6.0) * o.hurt
	var root: Vector3 = Vector3(0, 12, -4)
	var bend: Vector3 = Vector3(-6.0 * (1.0 - o.rush), 28.0 - o.smash * 6.0 - o.rush * 8.0, -8.0)
	var last: Vector3 = root
	for i: int in 9:
		var t: float = (i + 1) / 9.0
		var at: Vector3 = root.lerp(bend, t).lerp(bend.lerp(head, t), t)
		c.limb(last, at, 6.6 - t * 1.2, 6.5 - t * 1.2, EEL)
		c.limb(last + Vector3(0, -0.6, 2.6), at + Vector3(0, -0.6, 2.6), 4.2, 4.2, EEL_BELLY)
		c.ball(at + Vector3(0, 1.0, -5.4), Vector3(1.2, 3.6, 2.6), "rRq")
		last = at
	# A long head: a hooked snout, a jaw full of needles, small cold eyes.
	var gape: float = 1.0 + o.mouth * 5.5
	c.ball(head, Vector3(7.4, 6.6, 7.6), EEL)
	c.limb(head + Vector3(0, 1.4, 3), head + Vector3(0, 0.6, 13), 5.4, 3.0, EEL)
	c.limb(head + Vector3(0, -3.0, 3), head + Vector3(0, -2.6 - gape, 11.5), 4.4, 2.2, EEL_BELLY)
	if gape > 1.5:
		c.ball(head + Vector3(0, -1.8 - gape * 0.4, 5.5), Vector3(4.2, gape * 0.62, 5.0), "krR")
	for i: int in 4:
		for side: int in [-1, 1]:
			var at: Vector3 = head + Vector3(side * (3.8 - i * 0.7), -1.2, 5.0 + i * 2.6)
			c.limb(at, at + Vector3(0, -2.8, 0.4), 0.9, 0.4, "w")
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 5.2, 3.0, 5.0)
		c.ball(eye, Vector3(2.2, 2.2, 2.2), "zw" if o.hurt == 0.0 else "g", o.hurt == 0.0)
		if o.hurt == 0.0:
			c.ball(eye + Vector3(side * 0.8, 0, 1.4), Vector3(0.9, 1.4, 1.0), "k")
	if o.glow > 0.0:
		_drops(c, o, 22.0, 8, "zw")


## The front of a ship, and the oak lady on it, who never stopped going forward.
func _maiden(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.7
	c.lean = o.lean * 0.8
	var rock: float = sin(o.phase) * 0.8
	# The bow, split off behind her, dragging its planks.
	for i: int in 6:
		var up: float = 5.0 + i * 5.0
		var wide: float = 9.0 + i * 2.1
		c.limb(Vector3(0, up, 7.0 + i * 0.6), Vector3(-wide, up, -17.0), 2.9, 2.9, WOOD)
		c.limb(Vector3(0, up, 7.0 + i * 0.6), Vector3(wide, up, -17.0), 2.9, 2.9, WOOD)
	c.box(Vector3(0, 17, -10), Vector3(9.0, 15.0, 7.0), "nnm")
	c.limb(Vector3(0, 2, 9), Vector3(0, 34, 12), 2.6, 2.2, "nmm")
	for side: int in [-1, 1]:
		c.limb(Vector3(0, 35, 11), Vector3(side * 21.0, 37, -17), 1.8, 1.8, "yYz")
		c.ball(Vector3(side * 13.0, 21, -2), Vector3(3.0, 3.4, 3.4), "1234")
		c.ball(Vector3(side * 14.4, 21, -1), Vector3(1.8, 2.0, 2.0), "k")
		for j: int in 3:
			c.ball(
				Vector3(side * (8.0 + j * 4.0), 3.0 + j * 4.0, 4.0 - j * 8.0),
				Vector3(2.0, 1.8, 2.0),
				"45w"
			)
	c.limb(Vector3(0, 36, -8), Vector3(0, 47, -14), 2.6, 1.8, WOOD)
	# Her gown grows out of the keel.
	c.cone(
		Vector3(0, 10, 11),
		24.0,
		Vector2(8.5, 6.5),
		Vector2(5.6, 4.8),
		"bBBcu",
		{"folds": 8.0, "tip": Vector3(0, 0, 3), "panel": "yYz", "panel_width": 0.2}
	)
	c.ball(Vector3(0, 37, 14), Vector3(7.4, 6.4, 5.6), "bBcu")
	c.limb(Vector3(-5, 33, 17), Vector3(5, 33, 17), 1.2, 1.2, "yYz")
	var head: Vector3 = Vector3(rock, 48.0 - o.hurt * 2.0, 14.0 + o.thrust * 2.0)
	c.limb(Vector3(0, 41, 14), head, 2.8, 2.8, "dDSE")
	c.ball(head + Vector3(0, 1.4, -1.8), Vector3(7.6, 7.8, 7.0), "nyYz")
	c.ball(head + Vector3(0, -0.8, 1.6), Vector3(5.4, 6.2, 5.2), "dDSE")
	for side: int in [-1, 1]:
		for curl: int in 4:
			c.ball(
				head + Vector3(side * (6.4 + curl * 0.8), -2.0 - curl * 4.0, -1.0 - curl),
				Vector3(2.8, 2.9, 2.8),
				"nyYz"
			)
		var eye: Vector3 = head + Vector3(side * 2.3, 0.2, 6.4)
		c.ball(eye, Vector3(1.4, 1.3 if o.hurt == 0.0 else 0.5, 1.0), "k")
		if o.glow > 0.0:
			c.ball(eye + Vector3(0, 0, 0.8), Vector3(1.0, 0.9, 0.9), "cu", true)
		# The paint has run.
		c.limb(eye + Vector3(0, -1.4, 0), eye + Vector3(side * 0.4, -5.0, -0.8), 0.6, 0.6, "k")
	c.ball(head + Vector3(0, -3.8, 6.0), Vector3(1.6, 0.8 + o.mouth * 1.8, 1.0), "rR")
	c.limb(head + Vector3(-6, 6, 1), head + Vector3(6, 6, 1), 1.4, 1.4, "TuwT")
	c.ball(head + Vector3(0, 7.4, 3.4), Vector3(2.0, 2.2, 2.0), "cuw", true)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 7.0, 39, 13)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 13.0, 27, 15), 13.0)
		hand.z += 6.0 * maxf(o.smash, o.thrust)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 3.0, -2.0, -2.0)
		c.limb(shoulder, elbow, 2.8, 2.4, "dDSE")
		c.limb(elbow, hand, 2.4, 2.0, "dDSE")
		c.ball(hand, Vector3(2.4, 2.4, 2.4), "dDSE")
		# Splinters where fingers were.
		for finger: int in [-1, 0, 1]:
			c.limb(hand, hand + Vector3(finger * 2.4, -1.4, 3.4), 0.9, 0.4, WOOD)
	if o.glow > 0.0:
		_drops(c, o, 24.0, 9, "uc")


## Eight mates came before this one. The anchor is what he came down with.
func _mate(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.turn = 0.5
	c.lean = o.lean
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 6.5, 2.0, 1.0) + o.foot(side)
		c.limb(Vector3(side * 5.5, 17, 0), foot + Vector3(0, 3, 0), 4.8, 4.2, "Kb1")
		c.ball(foot + Vector3(0, 0.6, 1.8), Vector3(4.6, 3.0, 6.2), "Knm")
	# A bosun's coat burst over a barrel of a chest.
	c.cone(
		Vector3(0, 11, 0),
		15.0,
		Vector2(13.0, 9.6),
		Vector2(11.0, 8.4),
		"KbbB",
		{"folds": 6.0, "hem": 3.0, "phase": o.stride * 0.1, "panel": "45w", "panel_width": 0.4}
	)
	c.ball(Vector3(0, 32, 0), Vector3(14.5, 11.0, 9.6), "KbbB")
	c.ball(Vector3(0, 31, 3.4), Vector3(8.0, 9.4, 7.0), "45ww")
	for i: int in 4:
		c.limb(Vector3(-6, 25.0 + i * 4.0, 9), Vector3(6, 25.0 + i * 4.0, 9), 0.9, 0.9, "bB")
	c.limb(Vector3(-10, 22, 6), Vector3(10, 22, 6), 2.0, 2.0, "nmm")
	c.ball(Vector3(0, 22, 8.4), Vector3(2.6, 2.4, 1.2), "yYz")
	# A small head low between big shoulders: beard of weed, one lamp of an eye.
	var head: Vector3 = Vector3(0, 45.0 - o.hurt * 2.0, 4.0)
	c.ball(head, Vector3(6.8, 7.0, 6.4), DROWNED)
	c.ball(head + Vector3(0, -4.4, 2.6), Vector3(6.4, 5.6 + o.mouth, 5.0), "gGGh")
	for i: int in 5:
		var x: float = (i - 2) * 2.4
		c.limb(
			head + Vector3(x, -7, 5),
			head + Vector3(x * 1.2 + sin(o.phase + i), -13.0 + absf(x) * 0.6, 6),
			1.4,
			0.8,
			"gGh"
		)
	c.ball(head + Vector3(0, -3.2, 6.8), Vector3(2.4, 0.6 + o.mouth * 1.6, 1.0), "k")
	c.ball(head + Vector3(-2.6, 1.0, 5.6), Vector3(1.9, 1.8, 1.4), "k")
	if o.hurt == 0.0:
		c.ball(head + Vector3(2.6, 1.0, 5.6), Vector3(2.0, 1.9, 1.6), "Yzw", true)
	c.limb(head + Vector3(-7, 3.6, 2), head + Vector3(4, 5.4, 6), 0.9, 0.9, "K")
	c.ball(head + Vector3(0, 6.0, -0.6), Vector3(7.6, 3.4, 7.2), "KbbB")
	c.ball(head + Vector3(0, 8.0, -0.6), Vector3(6.6, 3.0, 6.2), "45w")
	c.limb(head + Vector3(-5, 5.0, 5.4), head + Vector3(5, 5.0, 5.4), 1.4, 1.4, "K1")
	# The anchor in his right hand, its chain around his left arm.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 14.0, 37, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 19.0, 18, 6), 15.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, -1.0, -2.0)
		c.ball(shoulder, Vector3(6.4, 6.0, 6.2), "KbbB")
		c.limb(shoulder, elbow, 5.2, 4.8, "KbbB")
		c.limb(elbow, hand, 4.6, 4.4, DROWNED)
		c.ball(hand, Vector3(4.2, 4.0, 4.2), DROWNED)
		if side > 0:
			for i: int in 5:
				var t: float = i / 5.0
				c.ball(elbow.lerp(hand, t) + Vector3(0, 0, 3.6), Vector3(4.8, 1.2, 2.4), "1234")
			continue
		_anchor(c, o, hand)
	if o.glow > 0.0:
		_drops(c, o, 23.0, 7, "uc")


func _anchor(c: BossCanvas, o: BossPose, hand: Vector3) -> void:
	var way: Vector3 = Vector3(-0.1, 1.0, 0.1)
	way = way.lerp(Vector3(0.1, -0.1, 1.0), maxf(o.smash, o.thrust))
	way = way.lerp(Vector3(-0.2, 0.7, -0.6), o.rush).normalized()
	var across: Vector3 = Vector3(1, 0, 0)
	var top: Vector3 = hand + way * 16.0
	c.limb(hand - way * 6.0, top, 1.9, 2.2, "12345")
	c.limb(hand - way * 4.0 - across * 5.0, hand - way * 4.0 + across * 5.0, 1.4, 1.4, WOOD)
	for side: int in [-1, 1]:
		var elbow: Vector3 = top + across * side * 6.5 - way * 1.0
		var fluke: Vector3 = top + across * side * 10.0 - way * 8.0
		c.limb(top, elbow, 2.4, 2.2, "12345")
		c.limb(elbow, fluke, 2.2, 1.0, "12345")
		c.limb(fluke, fluke + across * -side * 3.4 - way * 0.5, 1.4, 0.6, "2345")


## What the Gullet is the throat of. Only the mouth ever comes up.
func _hunger(c: BossCanvas, o: BossPose) -> void:
	c.bob = 0.0
	var swell: float = sin(o.phase) * 0.7 + o.cast * 1.6
	var rise: float = o.bob * 0.6 + o.raise * 7.0 + o.cast * 3.0 - o.smash * 6.0 - o.hurt * 4.0
	c.disc(Vector2(27.0, 22.0), "KrR")
	# A neck of muscle, ring on ring.
	for i: int in 5:
		var up: float = i * (5.4 + rise * 0.16)
		var wide: float = 20.0 - i * 1.0 + (swell if i % 2 == 0 else -swell)
		c.cone(
			Vector3(0, up, 0),
			6.4 + rise * 0.16,
			Vector2(wide, wide * 0.86),
			Vector2(wide - 3.4, (wide - 3.4) * 0.86),
			"KrrRRRq",
			{"folds": 9.0, "phase": i * 1.3}
		)
	# The lips, the dark, and two rows of teeth pointing in.
	var lip: Vector3 = Vector3(0, 30.0 + rise, o.lean * 0.7)
	var gape: float = 1.0 + o.mouth * 0.24
	for i: int in 26:
		var turn: float = TAU * i / 26.0
		var out: Vector3 = Vector3(sin(turn) * 17.5 * gape, 0, cos(turn) * 14.5 * gape)
		c.ball(lip + out, Vector3(5.0, 4.6, 5.0), "RRqEE")
	c.ball(lip + Vector3(0, 1.0, 0), Vector3(15.5 * gape, 3.4, 13.0 * gape), "kkr")
	for row: int in 2:
		var count: int = 14 - row * 4
		for i: int in count:
			var turn: float = TAU * (i + row * 0.5) / count
			var reach: Vector2 = Vector2(16.0, 13.4) * (gape - row * 0.3)
			var root: Vector3 = lip + Vector3(sin(turn) * reach.x, 2.6, cos(turn) * reach.y)
			var bite: float = lerpf(7.0, 3.0, o.mouth) + o.smash * 2.0
			var tip: Vector3 = root + Vector3(-sin(turn) * bite, 7.0 - row * 2.0, -cos(turn) * bite)
			c.limb(root, tip, 2.1 - row * 0.4, 0.5, TOOTH)
	# Its lure: a ship's lantern on a tongue, swallowed long ago and still lit.
	var sway: float = sin(o.phase) * 3.0
	var lamp: Vector3 = lip + Vector3(sway, 22.0 + o.cast * 4.0, 4.0)
	lamp = lamp.lerp(lip + Vector3(0, 7.0, 25.0), maxf(o.smash, o.thrust))
	var middle: Vector3 = lip + Vector3(-sway, 12.0, -3.0)
	c.limb(lip + Vector3(0, -2, 0), middle, 3.6, 2.8, "RqqE")
	c.limb(middle, lamp + Vector3(0, 2, 0), 2.8, 1.6, "RqqE")
	c.box(lamp + Vector3(0, 4.6, 0), Vector3(3.4, 1.0, 3.0), "nyY")
	c.ball(lamp, Vector3(3.8, 4.4, 3.6), "Yzww", true)
	c.box(lamp + Vector3(0, -4.8, 0), Vector3(3.4, 1.0, 3.0), "nyY")
	# Eyes around the rim, never two shut at once.
	for i: int in 5:
		var turn: float = (i - 2) * 0.62
		var at: Vector3 = Vector3(sin(turn) * 20.4, 21.0 + rise * 0.7, cos(turn) * 17.0)
		c.ball(at, Vector3(2.9, 2.7, 2.7), "RqE")
		if o.hurt == 0.0 and (i + int(o.phase)) % 5 != 0:
			c.ball(at + Vector3(sin(turn), 0, cos(turn)) * 1.4, Vector3(2.0, 1.9, 2.0), "hHw")
			c.ball(at + Vector3(sin(turn), 0, cos(turn)) * 3.2, Vector3(0.7, 1.4, 0.7), "k")
	for side: int in [-1, 1]:
		for i: int in 2:
			_arm(c, o, side, i)
	if o.glow > 0.0:
		_drops(c, o, 27.0, 10, "Hh")


## A feeler out of the ground beside it.
func _arm(c: BossCanvas, o: BossPose, side: int, i: int) -> void:
	var root: Vector3 = Vector3(side * (24.0 - i * 3.0), 0.5, 7.0 - i * 18.0)
	var wave: float = sin(o.phase + i * 2.0 + side) * 3.0
	var tip: Vector3 = root + Vector3(side * 6.0 + wave, 27.0 + i * 5.0, 3.0)
	tip = tip.lerp(root + Vector3(side * 5.0, 36.0, -2.0), maxf(o.raise, o.cast * 0.6))
	if i == 0:
		tip = tip.lerp(Vector3(side * 17.0, 2.0, 27.0), maxf(o.smash, o.thrust))
	var bend: Vector3 = root + Vector3(side * 6.0 - wave * 0.6, 15.0, 0)
	var last: Vector3 = root
	for k: int in 6:
		var t: float = (k + 1) / 6.0
		var at: Vector3 = root.lerp(bend, t).lerp(bend.lerp(tip, t), t)
		c.limb(last, at, 3.6 - t * 2.4, 3.4 - t * 2.4, FLESH)
		if k % 2 == 1:
			c.ball(at + Vector3(-side * 1.6, 0, 1.4), Vector3(1.0, 1.0, 1.0), "Ew")
		last = at


## Drops that rise around a caster.
func _drops(c: BossCanvas, o: BossPose, wide: float, count: int, keys: String) -> void:
	for i: int in count:
		var turn: float = TAU * i / count + o.phase / count
		var up: float = 5.0 + fmod(i * 9.0 + o.phase * 4.0, 32.0)
		c.spark(Vector3(sin(turn) * wide, up, cos(turn) * wide * 0.7), keys[i % 2], 2)
