extends RefCounted
## The Breathing Hole's bosses as solids (see boss_canvas.gd for the space they are in):
## the Skipper Below, the One That Got Away and the Slow Breather.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const ICE: String = "Bcuw"
const OILSKIN: String = "nyYz"
const IRON: String = "1234"
const WOOD: String = "nmlj"
const HIDE: String = "1234"
const TUSK: String = "9iaAw"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"skipper_below":
			_skipper(c, o)
		&"got_away":
			_got_away(c, o)
		&"slow_breather":
			_breather(c, o)
		_:
			return false
	return true


## He went through the ice with the boat and gave the order to carry on.
func _skipper(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.8
	c.lean = o.lean
	c.turn = 0.35
	c.disc(Vector2(17.0, 11.0), "Bcu")
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 6.4, 2.0, 0) + o.foot(side)
		c.limb(Vector3(side * 5.0, 18, 0), foot + Vector3(0, 3, 0), 4.2, 4.0, "K12")
		c.ball(foot + Vector3(0, 0.4, 2.4), Vector3(4.6, 2.8, 6.0), "K12")
	c.cone(
		Vector3(0, 11, 0),
		20.0,
		Vector2(14.0, 11.0),
		Vector2(9.6, 7.6),
		OILSKIN,
		{"folds": 6.0, "phase": o.phase * 0.5, "hem": 2.0}
	)
	c.ball(Vector3(0, 33, 0), Vector3(13.0, 9.6, 8.6), OILSKIN)
	for i: int in 3:
		c.ball(Vector3(0, 36.0 - i * 5.0, 8.6), Vector3(1.4, 1.4, 1.0), "K12")
	# Ice has grown up his back, and he has not noticed.
	for spike: Array in [[-8, 34, 10], [-2, 38, 14], [5, 37, 12], [10, 31, 8]]:
		var root: Vector3 = Vector3(spike[0], spike[1], -5)
		c.limb(root, root + Vector3(spike[0] * 0.4, spike[2], -5), 3.2, 0.5, ICE)
	# Head: a sou'wester over a beard frozen in the wind.
	var head: Vector3 = Vector3(0, 46.0 - o.hurt * 2.0, 2.0 + o.thrust * 2.0)
	c.ball(head, Vector3(7.0, 7.0, 6.6), "BcuE")
	for side: int in [-1, 1]:
		c.ball(head + Vector3(side * 3.0, 0.8, 5.8), Vector3(1.6, 1.5, 1.2), "k")
		if o.hurt == 0.0:
			c.ball(head + Vector3(side * 3.0, 0.8, 6.8), Vector3(0.9, 0.9, 0.8), "Yz", true)
	c.ball(head + Vector3(0, -1.4, 6.8), Vector3(1.9, 1.7, 1.8), "cq")
	for i: int in range(-3, 4):
		var from: Vector3 = head + Vector3(i * 1.9, -3.0, 5.0 - absi(i) * 0.6)
		c.limb(
			from,
			from + Vector3(i * 0.8, -8.0 + absi(i) * 1.2 - o.mouth * 2.0, 2.0),
			2.0,
			0.6,
			"5www"
		)
	if o.mouth > 0.2:
		c.ball(head + Vector3(0, -3.4, 7.0), Vector3(2.2, o.mouth * 2.0, 1.6), "k")
	c.ball(head + Vector3(0, 4.4, -1.0), Vector3(12.0, 2.0, 11.6), OILSKIN)
	c.ball(head + Vector3(0, 6.6, -0.4), Vector3(7.4, 5.0, 7.0), OILSKIN)
	c.limb(head + Vector3(0, 4.0, -8), head + Vector3(0, 0.0, -13), 4.6, 2.4, OILSKIN)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 12.0, 37, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 18.0, 22, 8), 15.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 3.6, -1.6, -1.6)
		c.limb(shoulder, elbow, 5.0, 4.4, OILSKIN)
		c.limb(elbow, hand, 4.4, 4.6, OILSKIN)
		c.ball(hand, Vector3(3.6, 3.6, 3.6), "Bcu")
		if side > 0:
			_wheel(c, o, hand + Vector3(2.0, 1.0, 4.0))
			continue
		var way: Vector3 = Vector3(-0.1, -1.0, 0.1)
		way = way.lerp(Vector3(0.1, -0.3, 1.0), maxf(o.smash, o.thrust))
		way = way.lerp(Vector3(-0.3, 1.0, -0.2), maxf(o.raise, o.cast)).normalized()
		_anchor(c, hand, way)
	if o.glow > 0.0:
		_bubbles(c, o, 23.0, 12)


func _wheel(c: BossCanvas, o: BossPose, at: Vector3) -> void:
	for i: int in 8:
		var turn: float = TAU * i / 8.0 + o.phase * 0.25
		var way: Vector3 = Vector3(cos(turn), sin(turn), 0)
		c.limb(at + way * 2.0, at + way * 11.0, 0.9, 0.9, WOOD)
		var next: float = turn + TAU / 8.0
		var on: Vector3 = Vector3(cos(next), sin(next), 0)
		c.limb(at + way * 8.0, at + on * 8.0, 1.5, 1.5, WOOD)
	c.ball(at + Vector3(0, 0, 0.8), Vector3(2.6, 2.6, 1.8), "yYz")


func _anchor(c: BossCanvas, hand: Vector3, way: Vector3) -> void:
	var foot: Vector3 = hand - way * 5.0
	var end: Vector3 = hand + way * 17.0
	c.limb(foot, end, 1.8, 2.0, IRON)
	c.limb(foot + Vector3(-5, 0, 0), foot + Vector3(5, 0, 0), 1.3, 1.3, IRON)
	for side: int in [-1, 1]:
		var tip: Vector3 = end + Vector3(side * 9.0, 0, 0) - way * 6.0
		c.limb(end, tip, 2.4, 1.8, IRON)
		c.limb(tip, tip - way * 3.4 + Vector3(-side * 2.4, 0, 0), 2.4, 0.6, "234w")


## Everybody on the lake has met it. It has been getting bigger every time it is told.
func _got_away(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 1.6 + o.raise * 5.0 - o.smash * 6.0 + sin(o.phase) * 0.8
	c.lean = o.lean * 0.5
	c.turn = 0.5
	c.disc(Vector2(17.0, 12.0), "Kb")
	var up: float = 23.0
	# Tail first, it is the last thing anybody saw.
	var sway: float = sin(o.phase) * 4.0
	c.limb(Vector3(0, up, -12), Vector3(sway * 0.5, up + 1.0, -26), 10.0, 5.0, "gtTh")
	for side: int in [-1, 1]:
		c.limb(
			Vector3(sway * 0.6, up + 1.0, -26),
			Vector3(sway * 1.6, up + 1.0 + side * 12.0, -36),
			4.0,
			1.0,
			"rRq"
		)
	c.ball(Vector3(0, up, -4), Vector3(13.0, 14.0, 17.0), "gtTh")
	c.ball(Vector3(0, up - 5.0, -1), Vector3(11.4, 9.4, 15.6), "5www")
	for i: int in 9:
		var turn: float = i * 2.4
		c.ball(
			Vector3(cos(turn) * 11.6, up + 4.0 + sin(turn) * 4.0, -10.0 + i * 2.0),
			Vector3(1.8, 1.5, 2.0),
			"hH"
		)
	# Head: a duck's bill with eighty years of teeth.
	var gape: float = 2.0 + o.mouth * 7.0 + o.rush * 3.0
	var chin: Vector3 = Vector3(0, up - 4.0 - gape * 0.7, 14.0 + o.thrust * 3.0)
	var lip: Vector3 = Vector3(0, up + 2.0 + gape * 0.3, 14.0 + o.thrust * 3.0)
	c.limb(Vector3(0, up - 5, 6), chin + Vector3(0, 0, 8), 8.6, 5.4, "5www")
	c.ball(Vector3(0, up - 1.0, 13), Vector3(8.4, 3.0 + gape * 0.5, 9.0), "krR")
	c.limb(Vector3(0, up + 3, 5), lip + Vector3(0, 0.4, 9), 10.0, 5.8, "gtTh")
	for i: int in range(-3, 4):
		var tooth: Vector3 = Vector3(i * 2.4, 0, 9.0 - absi(i) * 1.4)
		c.limb(lip + tooth, lip + tooth + Vector3(0, -4.6, 0.4), 1.1, 0.4, "aAw")
		c.limb(chin + tooth, chin + tooth + Vector3(0, 4.0, 0.4), 1.0, 0.4, "aAw")
	for side: int in [-1, 1]:
		var eye: Vector3 = Vector3(side * 8.2, up + 8.0, 11.0)
		c.ball(eye, Vector3(3.8, 3.8, 3.4), "yYzw")
		c.ball(eye + Vector3(side * 1.4, 0.4, 2.0), Vector3(1.7, 2.0, 1.6), "k")
		# A hook for each time, with the line still on it.
		for i: int in 3:
			var at: Vector3 = lip + Vector3(side * (6.0 + i), 1.0 - i * 2.2, 3.0 - i * 5.0)
			c.limb(at, at + Vector3(side * 2.6, -2.4, 1.0), 0.9, 0.9, "45w")
			c.limb(
				at + Vector3(side * 2.6, -2.4, 1.0),
				at + Vector3(side * 3.0, 1.0, 1.4),
				0.8,
				0.4,
				"45w"
			)
			var drift: Vector3 = Vector3(
				side * (6.0 + i * 2.0), -7.0 + sin(o.phase + i) * 2.0, -9.0
			)
			c.limb(at, at + drift, 0.45, 0.45, "aA")
		# Fins, which do for hands.
		var root: Vector3 = Vector3(side * 11.0, up - 3.0, 2.0)
		var flap: float = sin(o.phase + side) * 3.0
		var tip: Vector3 = o.hand(side, root, root + Vector3(side * 12.0, -8.0 + flap, -4.0), 13.0)
		for ray: int in 4:
			c.limb(
				root + Vector3(0, 0, -ray * 1.6),
				tip + Vector3(0, -ray * 0.6, -ray * 3.0),
				2.0,
				0.8,
				"rRq"
			)
	for i: int in 6:
		var at: Vector3 = Vector3(0, up + 12.0 - absf(i - 2.0), 3.0 - i * 4.0)
		c.limb(at, at + Vector3(0, 8.0 - absf(i - 2.0) * 1.4, -4), 1.7, 0.6, "rRq")
	# The boot that made the story famous.
	c.limb(lip + Vector3(-5, -3, 8), lip + Vector3(-6, -10, 9), 2.4, 2.2, "Knm")
	c.ball(lip + Vector3(-5.4, -11, 11), Vector3(2.4, 2.0, 4.0), "Knm")
	if o.glow > 0.0:
		_bubbles(c, o, 24.0, 14)


## The lake rises and falls because of this. In. And out.
func _breather(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.6
	c.lean = o.lean * 0.7
	c.turn = 0.3
	c.disc(Vector2(28.0, 19.0), "Kb")
	var breath: float = (
		1.0 + sin(o.phase) * 0.035 + o.cast * 0.09 + o.raise * 0.05 - o.thrust * 0.05
	)
	var rise: float = o.raise * 4.0 + o.cast * 2.0 - o.smash * 5.0 - o.hurt * 2.0
	# Flukes at the back, then the hill of it.
	for side: int in [-1, 1]:
		c.limb(
			Vector3(0, 10, -20), Vector3(side * 17.0, 9.0 + sin(o.phase) * 2.0, -27), 6.0, 2.0, HIDE
		)
	c.ball(Vector3(0, 22.0 + rise * 0.3, -6), Vector3(26.0 * breath, 20.0 * breath, 20.0), HIDE)
	c.ball(Vector3(0, 15.0 + rise * 0.3, 5), Vector3(20.0 * breath, 13.0 * breath, 14.0), "2345")
	for i: int in 5:
		var at: Vector3 = Vector3((i - 2) * 6.4, 13.0 + rise * 0.3, 18.6 - absf(i - 2.0) * 2.0)
		c.limb(at + Vector3(0, 6, -1), at - Vector3(0, 7, 0), 1.0, 1.0, "12")
	# Ice and barnacles, and whatever people have thrown at it.
	for crust: Array in [[-14, 37, -4], [-5, 42, -8], [8, 41, -5], [17, 34, -8], [0, 40, -16]]:
		c.ball(Vector3(crust[0], crust[1] + rise * 0.6, crust[2]), Vector3(7.0, 3.4, 6.0), "cuww")
	for spear: Array in [[-17, 58, -14], [-7, 64, -18], [13, 62, -16]]:
		var root: Vector3 = Vector3(spear[0] * 0.7, 36.0 + rise * 0.6, -10)
		var end: Vector3 = Vector3(spear[0] + sin(o.phase + spear[0]), spear[1] + rise, spear[2])
		c.limb(root, end, 1.1, 1.1, WOOD)
		c.limb(end, end + Vector3(4, -7, 1), 0.5, 0.5, "aA")
	# One harpooner left a lamp up there, and it never went out.
	var lamp: Vector3 = Vector3(15.0 + sin(o.phase) * 1.4, 52.0 + rise, -13)
	c.ball(lamp, Vector3(3.0, 3.6, 3.0), "yYz")
	c.ball(lamp + Vector3(0, 0, 1.6), Vector3(1.9, 2.3, 2.0), "Yzw", true)
	# Head: broad and low, whiskers, and two tusks that open lakes.
	var head: Vector3 = Vector3(0, 27.0 + rise, 14.0 + o.thrust * 3.0)
	c.ball(head, Vector3(14.6, 11.6, 11.0), HIDE)
	for side: int in [-1, 1]:
		c.ball(head + Vector3(side * 5.0, -4.0, 8.4), Vector3(6.4, 5.4, 5.4), "2345")
		for i: int in 4:
			var from: Vector3 = head + Vector3(side * (5.0 + i), -3.0 - i, 13.0)
			c.limb(from, from + Vector3(side * 6.0, -1.0 - i, 0.6), 0.5, 0.4, "5w")
		var eye: Vector3 = head + Vector3(side * 8.6, 4.4, 7.4)
		c.ball(eye, Vector3(2.8, 2.4, 2.2), "K1")
		if o.hurt == 0.0 and o.glow + o.raise + o.rush > 0.0:
			c.ball(eye + Vector3(0, -0.3, 1.4), Vector3(1.7, 1.5, 1.3), "Tuw", true)
		else:
			# Asleep, more or less.
			c.limb(eye + Vector3(-1.8, 0, 2.0), eye + Vector3(1.8, 0, 2.0), 0.5, 0.5, "u")
		var tusk: Vector3 = head + Vector3(side * 5.0, -6.0, 11.0)
		c.limb(tusk, tusk + Vector3(side * 2.0, -10.0, 2.0 + o.thrust * 5.0), 2.6, 2.0, TUSK)
		c.limb(
			tusk + Vector3(side * 2.0, -10.0, 2.0 + o.thrust * 5.0),
			tusk + Vector3(side * 1.0, -16.0 + o.thrust * 5.0, 5.0 + o.thrust * 8.0),
			2.0,
			0.6,
			TUSK
		)
	c.ball(head + Vector3(0, -2.0, 13.4), Vector3(3.4, 2.4, 2.0), "K1")
	if o.mouth > 0.2:
		c.ball(head + Vector3(0, -8.4, 12.0), Vector3(5.0, 1.6 + o.mouth * 2.6, 2.6), "kr")
	# The breath itself goes straight up, and somewhere above a lake sighs.
	for i: int in 5:
		var high: float = fmod(i * 4.4 + o.phase * 3.4, 22.0)
		var wide: float = 1.4 + high * 0.14
		if high < 15.0 + o.cast * 7.0:
			var at: Vector3 = Vector3(sin(i * 2.2) * wide, 42.0 + rise + high, 0)
			c.ball(at, Vector3(wide, wide, wide), "cuw")
	for side: int in [-1, 1]:
		var root: Vector3 = Vector3(side * 21.0, 17.0 + rise * 0.6, 5)
		var hand: Vector3 = o.hand(side, root, Vector3(side * 29.0, 4, 12), 15.0)
		c.limb(root, hand, 7.4, 4.4, HIDE)
		for i: int in 3:
			c.limb(hand, hand + Vector3(side * 2.0 + (i - 1) * 3.0, -1.6, 5.0), 2.6, 1.0, "345w")
	if o.glow > 0.0:
		_bubbles(c, o, 28.0, 16)


func _bubbles(c: BossCanvas, o: BossPose, wide: float, count: int) -> void:
	for i: int in count:
		var turn: float = TAU * i / count + o.phase / count
		var up: float = 4.0 + fmod(i * 11.0 + o.phase * 4.0, 38.0)
		c.spark(Vector3(sin(turn) * wide, up, cos(turn) * wide * 0.7), "c" if i % 3 else "w", 2)
