extends RefCounted
## The Honeyed Door's bosses as solids (see boss_canvas.gd for the space they are in):
## the Waxwright, Sugarpaw and the Humming Queen.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const TALLOW: String = "9iiAw"
const HONEY: String = "yYzw"
const COMB: String = "nyYz"
const FUR: String = "nmlj"
const SKIN: String = "dDSE"
const CHITIN: String = "Knm"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"waxwright":
			_waxwright(c, o)
		&"sugarpaw":
			_sugarpaw(c, o)
		&"humming_queen":
			_queen(c, o)
		_:
			return false
	return true


## The palace's candle maker, who stood too near the work. Mostly candle now.
func _waxwright(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean * 0.8
	c.disc(Vector2(21.0, 16.0), "9iA")
	# He has melted into his own skirts: rolls of wax, one over the other.
	for i: int in 4:
		var wide: float = 17.0 - i * 2.4 + sin(o.phase + i) * 0.5
		c.cone(
			Vector3(0, 0.5 + i * 5.6, 0),
			8.0,
			Vector2(wide, wide * 0.8),
			Vector2(wide - 4.0, (wide - 4.0) * 0.8),
			TALLOW,
			{"folds": 7.0 + i, "phase": i * 1.7, "hem": 2.0}
		)
	c.ball(Vector3(0, 31, 0), Vector3(13.0, 10.0, 9.4), TALLOW)
	# What is left of a leather apron, and the ladle on its string.
	c.ball(Vector3(0, 26, 5.6), Vector3(8.0, 10.0, 5.4), "Knm")
	c.limb(Vector3(-8, 34, 6), Vector3(8, 34, 6), 1.2, 1.2, "nml")
	c.limb(Vector3(5, 26, 11), Vector3(6, 18, 12), 0.8, 0.8, "yYz")
	c.ball(Vector3(6, 16.6, 12.4), Vector3(2.6, 1.8, 2.4), "nyYz")
	# Candles stand on his shoulders where the drips set.
	for spot: Vector3 in [
		Vector3(-12, 38, -2), Vector3(-7, 41, -5), Vector3(12, 38, -2), Vector3(7, 40.5, -6)
	]:
		var tall: float = 5.0 + fmod(absf(spot.x) * 3.0, 4.0)
		c.limb(spot, spot + Vector3(0, tall, 0), 2.0, 1.8, TALLOW)
		_flame(c, o, spot + Vector3(0, tall + 1.6, 0), 1.0)
	# A long tallow face that has slipped, and the great wick on top.
	var head: Vector3 = Vector3(0, 44.0 - o.hurt * 2.0, 4.0 + o.thrust * 2.0)
	c.cone(
		head + Vector3(0, -7.0, 0),
		17.0,
		Vector2(7.4, 6.6),
		Vector2(5.4, 5.0),
		TALLOW,
		{"hem": 2.0, "folds": 5.0}
	)
	for drip: Vector3 in [
		Vector3(-6, 3, 3), Vector3(6, -1, 3), Vector3(3, 6, 5), Vector3(-3, 8, 4)
	]:
		c.limb(head + drip, head + drip + Vector3(0, -6, 0.6), 1.5, 1.9, "Aww")
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 2.8, 1.0 - side * 0.9, 6.4)
		c.ball(eye, Vector3(1.9, 2.2 if o.hurt == 0.0 else 0.8, 1.4), "Kn")
		if o.hurt == 0.0:
			c.ball(eye + Vector3(0, -0.3, 1.0), Vector3(1.0, 1.1, 0.9), "Yzw", true)
	c.ball(head + Vector3(0.8, -4.0, 6.6), Vector3(2.4, 1.0 + o.mouth * 2.2, 1.2), "Kn")
	c.ball(head + Vector3(0, 10, 0), Vector3(5.6, 2.2, 5.2), "iAw")
	c.limb(head + Vector3(0, 11, 0), head + Vector3(0.6, 14, 0), 0.9, 0.7, "K")
	_flame(c, o, head + Vector3(0.6, 15.4, 0), 2.3 + o.glow * 0.8)
	# Heavy arms, dripping from the elbows; a lit taper like a mace in his right.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 12.0, 34, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 19.0, 18, 7), 14.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, -1.0, -1.0)
		c.limb(shoulder, elbow, 5.0, 4.4, TALLOW)
		c.limb(elbow, hand, 4.6, 4.0, TALLOW)
		c.ball(hand, Vector3(4.4, 4.2, 4.4), TALLOW)
		for i: int in 3:
			var from: Vector3 = shoulder.lerp(hand, 0.35 + i * 0.25)
			c.limb(from + Vector3(0, -3, 1), from + Vector3(0, -7.0 - i % 2 * 2, 1), 1.4, 1.0, "Aw")
		if side > 0:
			continue
		var way: Vector3 = Vector3(-0.15, 1.0, 0.15)
		way = way.lerp(Vector3(0.0, 0.1, 1.0), maxf(o.smash, o.thrust)).normalized()
		c.limb(hand - way * 7.0, hand + way * 11.0, 2.6, 2.8, "rRq")
		c.ball(hand - way * 4.0, Vector3(3.4, 2.0, 3.4), COMB)
		c.limb(hand + way * 11.0, hand + way * 13.0, 2.9, 2.2, "Aw")
		_flame(c, o, hand + way * 14.0 + Vector3(0, 1.6, 0), 1.5)
	if o.glow > 0.0:
		_motes(c, o, 24.0, 9, "zw")


func _flame(c: BossCanvas, o: BossPose, at: Vector3, size: float) -> void:
	var lick: float = sin(o.phase * 2.0 + at.x) * 0.5
	c.ball(at, Vector3(1.5, 2.0, 1.5) * size, "qYzw", true)
	c.limb(at, at + Vector3(lick, 3.2 * size, 0), size, 0.4, "Yzw", true)


## It got into the honey a hundred years ago, and nobody has got it out.
func _sugarpaw(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean * 0.5
	c.turn = 0.35
	# How far it stands up: on all fours in a run, upright to strike.
	var up: float = clampf(1.0 - o.rush - o.smash * 0.8 + o.raise * 0.2, 0.0, 1.2)
	var chest: Vector3 = Vector3(0, 15.0 + up * 13.0, 11.0 - up * 9.0)
	var rump: Vector3 = Vector3(0, 13.0, -10.0 + up * 6.0)
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 9.0, 2.4, rump.z + 3.0) + o.foot(side)
		c.limb(rump + Vector3(side * 6.0, -1, 0), foot + Vector3(0, 3, -1), 6.4, 5.0, FUR)
		c.ball(foot + Vector3(0, 0, 2.0), Vector3(5.0, 3.0, 6.4), "Knm")
	c.ball(rump, Vector3(14.0, 12.0, 12.4), FUR)
	c.limb(rump, chest, 13.0, 12.0, FUR)
	c.ball(chest, Vector3(14.6, 12.0, 11.4), FUR)
	c.ball(chest.lerp(rump, 0.4) + Vector3(0, -1.0, 6.6), Vector3(9.4, 10.0, 6.4), "ljai")
	# Honey down its front and back, with bits of comb stuck in it.
	for run: Vector3 in [Vector3(-8, 9, 6), Vector3(7, 8, 7), Vector3(1, 9, 8)]:
		c.limb(chest + run, chest + run + Vector3(0, -12.0 - run.x * 0.3, 1.4), 2.6, 1.8, HONEY)
	for bit: Vector3 in [Vector3(-9, 9, -6), Vector3(8, 10, -7), Vector3(-1, 11, -9)]:
		c.box(chest + bit, Vector3(3.6, 2.6, 2.6), COMB)
		c.ball(chest + bit + Vector3(0.6, 0.4, 2.6), Vector3(1.4, 1.2, 0.8), "yn")
	# A broad head, small ears, a muzzle that has never been wiped.
	var head: Vector3 = chest + Vector3(0, 9.0 + up * 5.0, 9.0 - up * 3.0)
	head += Vector3(0, -o.hurt * 2.0, o.thrust * 2.0)
	for side: int in [-1, 1]:
		c.ball(head + Vector3(side * 7.6, 7.0, -1.0), Vector3(3.6, 3.8, 2.4), FUR)
		c.ball(head + Vector3(side * 7.6, 6.8, 0.8), Vector3(2.0, 2.2, 1.6), "dDS")
	c.ball(head, Vector3(9.6, 8.6, 8.6), FUR)
	c.ball(head + Vector3(0, -2.0, 7.6), Vector3(5.4, 4.2, 5.4), "ljai")
	c.ball(head + Vector3(0, 0.6, 12.2), Vector3(2.4, 1.7, 1.6), "kK")
	var gape: float = o.mouth * 4.4
	if gape > 1.0:
		c.ball(head + Vector3(0, -4.0 - gape * 0.4, 9.6), Vector3(4.2, gape * 0.8, 3.6), "krR")
		c.limb(head + Vector3(-3.4, -4, 12), head + Vector3(-3.2, -6.6, 12), 1.0, 0.4, "w")
		c.limb(head + Vector3(3.4, -4, 12), head + Vector3(3.2, -6.6, 12), 1.0, 0.4, "w")
	c.ball(head + Vector3(0, -5.4 - gape, 8.4), Vector3(4.2, 1.8, 4.0), HONEY)
	c.limb(
		head + Vector3(2.0, -6.0 - gape, 10), head + Vector3(2.0, -11.0 - gape, 10), 1.4, 0.8, HONEY
	)
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 4.2, 2.0, 7.4)
		c.ball(eye, Vector3(1.9, 1.7 if o.hurt == 0.0 else 0.6, 1.2), "k")
		if o.hurt == 0.0:
			c.ball(eye + Vector3(-0.5, 0.5, 1.0), Vector3(0.8, 0.8, 0.6), "zw", true)
		c.limb(
			eye + Vector3(-side * 1.8, 2.4, 0), eye + Vector3(side * 2.2, 3.4, 0), 0.9, 0.9, "Kn"
		)
	# Arms like doors. The right paw is still in the pot.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = chest + Vector3(side * 12.0, 3.0, 1.0)
		var rest: Vector3 = Vector3(side * 18.0, 14.0, 9.0)
		var hand: Vector3 = o.hand(side, shoulder, rest, 15.0)
		var run: Vector3 = Vector3(side * 11.0, 3.5, 19.0) + o.foot(-side) * 1.1
		hand = hand.lerp(run, o.rush)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 3.6, 0, -2.0)
		c.ball(shoulder, Vector3(6.6, 6.6, 6.6), FUR)
		c.limb(shoulder, elbow, 6.0, 5.6, FUR)
		c.limb(elbow, hand, 5.6, 5.2, FUR)
		if side < 0:
			c.ball(hand, Vector3(7.0, 6.6, 7.0), "fdDS")
			c.ball(hand + Vector3(0, 5.0, 0), Vector3(5.6, 1.8, 5.6), "fdD")
			c.ball(hand + Vector3(0, 6.0, 0.4), Vector3(4.4, 1.6, 4.4), HONEY)
			c.limb(hand + Vector3(2, 5, 6), hand + Vector3(2, -2, 7), 1.4, 1.0, HONEY)
			continue
		c.ball(hand, Vector3(6.0, 5.2, 6.0), FUR)
		for claw: int in 4:
			var root: Vector3 = hand + Vector3(claw * 2.6 - 3.9, -1.0, 4.8)
			c.limb(root, root + Vector3(0, -2.4, 3.6), 1.1, 0.5, "aAw")
	if o.glow > 0.0:
		_motes(c, o, 25.0, 7, "zY")


## The palace had a queen. Then it had bees. She saw no reason to choose.
func _queen(c: BossCanvas, o: BossPose) -> void:
	c.lean = o.lean * 0.6
	var lift: float = 6.0 + o.bob * 1.6 + o.raise * 3.0 + o.cast * 3.0 - o.smash * 2.0
	var beat: float = sin(o.phase * 2.0)
	c.disc(Vector2(13.0, 9.0), "Kn")
	# Wings first, behind everything: two pairs, lit by the honey under them.
	for side: int in [-1, 1]:
		for pair: int in 2:
			var root: Vector3 = Vector3(side * 4.0, 34.0 + lift - pair * 5.0, -7.0)
			var reach: float = 25.0 - pair * 7.0
			var tip: Vector3 = root + Vector3(side * reach, 13.0 - pair * 15.0 + beat * 2.0, -4.0)
			c.limb(root, tip, 2.4, 5.6 - pair, "Tuuw")
			c.limb(root + Vector3(0, 0, 0.8), tip + Vector3(0, 2, 0.8), 0.7, 0.6, "yYz")
	# The long body hangs behind and under her, banded, with its sting.
	var last: Vector3 = Vector3(0, 21.0 + lift, -4.0)
	for i: int in 6:
		var t: float = i / 5.0
		var at: Vector3 = last + Vector3(0, -3.6 + t, -3.4 - t * 0.6)
		at = at.lerp(Vector3(0, 9.0 - i * 0.6 + lift * 0.4, -4.0 + i * 5.0), o.thrust * 0.85)
		var wide: float = 9.8 - absf(t - 0.35) * 8.0
		c.ball(at, Vector3(wide, wide * 0.86, 4.8), "nyYYz" if i % 2 == 0 else CHITIN)
		last = at
	var sting: Vector3 = last + Vector3(0, -3.0, -6.0).lerp(Vector3(0, -1.0, 9.0), o.thrust)
	c.limb(last, sting, 2.4, 0.6, "aAw")
	# A court gown of comb, cut open down the front.
	var waist: Vector3 = Vector3(0, 24.0 + lift, 0)
	c.cone(
		Vector3(0, 6.0 + lift * 0.7, 1.0),
		19.0,
		Vector2(12.5, 9.6),
		Vector2(5.2, 4.6),
		"rRRq",
		{"folds": 9.0, "phase": o.phase * 0.5, "hem": 4.0, "panel": "yYzz", "panel_width": 0.34}
	)
	for i: int in 12:
		var turn: float = TAU * i / 12.0
		var at: Vector3 = Vector3(sin(turn) * 9.4, 14.0 + lift * 0.8, 1.0 + cos(turn) * 7.6)
		c.ball(at, Vector3(1.6, 1.6, 1.6), "yYz" if i % 2 else "Yzw")
	c.ball(waist + Vector3(0, 6.5, 0), Vector3(7.0, 7.4, 5.4), CHITIN)
	c.ball(waist + Vector3(0, 7.0, 2.0), Vector3(4.4, 6.0, 4.4), "nyYz")
	# A ruff like a flower, and fur under it.
	var neck: Vector3 = waist + Vector3(0, 13.5, 0)
	c.ball(neck, Vector3(9.4, 3.6, 7.0), "ljaA")
	for i: int in 11:
		var turn: float = lerpf(-2.3, 2.3, i / 10.0)
		var out: Vector3 = Vector3(sin(turn) * 9.0, 2.0 - cos(turn) * 3.0, -cos(turn) * 2.0 - 1.0)
		c.limb(neck + out * 0.6, neck + out * 1.35 + Vector3(0, 3.4, 0), 1.7, 1.2, "iAw")
	# The face she kept: pale, composed, with eyes that see all around.
	var head: Vector3 = neck + Vector3(0, 9.0 - o.hurt * 2.0, 1.4 + o.thrust * 1.5)
	c.ball(head + Vector3(0, 0.6, -1.4), Vector3(7.6, 7.8, 6.8), "Knm")
	c.ball(head + Vector3(0, -1.0, 1.6), Vector3(5.8, 6.4, 5.2), SKIN)
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 3.8, 0.6, 5.0)
		c.ball(eye, Vector3(2.4, 3.0 if o.hurt == 0.0 else 1.0, 2.2), "KnR")
		if o.hurt == 0.0:
			c.ball(eye + Vector3(-0.6, 1.0, 1.8), Vector3(0.9, 0.9, 0.7), "zw", true)
		var bend: Vector3 = head + Vector3(side * 5.0, 12.0, 4.0)
		c.limb(head + Vector3(side * 2.4, 6, 3), bend, 0.8, 0.7, "Kn")
		c.limb(bend, bend + Vector3(side * 5.0, 2.0 + beat, 4.0), 0.7, 0.6, "Kn")
		c.ball(bend + Vector3(side * 5.0, 2.0 + beat, 4.0), Vector3(1.5, 1.4, 1.4), "Yz")
	c.ball(head + Vector3(0, -4.4, 6.2), Vector3(1.5, 0.7 + o.mouth * 1.8, 0.9), "rR")
	c.limb(head + Vector3(-5.4, 5.6, 1), head + Vector3(5.4, 5.6, 1), 1.5, 1.5, "yYz")
	for i: int in 5:
		var x: float = (i - 2) * 2.6
		var tall: float = 5.6 - absf(x) * 0.5
		c.limb(
			head + Vector3(x, 6.0, 1.0), head + Vector3(x * 1.3, 6.0 + tall, 0.6), 1.3, 0.7, "yYzw"
		)
	c.ball(head + Vector3(0, 6.8, 3.6), Vector3(1.6, 1.8, 1.2), "RqE", true)
	# Four arms: two folded like a portrait, two that give the orders.
	for side: int in [-1, 1]:
		var low: Vector3 = waist + Vector3(side * 5.0, 5.0, 2.0)
		var fold: Vector3 = waist + Vector3(side * 1.6, 1.6, 7.6)
		c.limb(low, low + Vector3(side * 4.4, -3.0, 2.6), 1.7, 1.5, CHITIN)
		c.limb(low + Vector3(side * 4.4, -3.0, 2.6), fold, 1.5, 1.3, CHITIN)
		var shoulder: Vector3 = waist + Vector3(side * 7.0, 10.0, 0)
		var rest: Vector3 = waist + Vector3(side * 14.0, -1.0, 6.0)
		var hand: Vector3 = o.hand(side, shoulder, rest, 13.0)
		hand.y = maxf(hand.y, 6.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, 0, -2.0)
		c.ball(shoulder, Vector3(3.6, 3.4, 3.4), "rRq")
		c.limb(shoulder, elbow, 2.6, 2.2, "rRq")
		c.limb(elbow, hand, 2.0, 1.6, CHITIN)
		c.ball(hand, Vector3(2.0, 2.0, 2.0), "yYz")
		for finger: int in [-1, 0, 1]:
			c.limb(hand, hand + Vector3(finger * 2.0, -0.6, 3.6), 0.8, 0.4, "yYz")
	if o.glow > 0.0:
		_motes(c, o, 26.0, 12, "zw")


## Sparks, or bees, that rise around a caster.
func _motes(c: BossCanvas, o: BossPose, wide: float, count: int, keys: String) -> void:
	for i: int in count:
		var turn: float = TAU * i / count + o.phase / count
		var up: float = 5.0 + fmod(i * 9.0 + o.phase * 4.0, 34.0)
		c.spark(Vector3(sin(turn) * wide, up, cos(turn) * wide * 0.7), keys[i % 2], 1)
