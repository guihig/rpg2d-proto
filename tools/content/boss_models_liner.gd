extends RefCounted
## The Unsinkable's bosses as solids (see boss_canvas.gd for the space they are in):
## Old Clinker the chief stoker, Madame Encore and the Captain Who Stayed.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const IRON: String = "K1234"
const SOOT: String = "K123"
const BRASS: String = "nyYz"
const GOLD: String = "yYzw"
const SKIN: String = "tTuw"
const FIRE: String = "RqYz"
const COAL: String = "rRqY"
const NAVY: String = "Kb1B"
const GOWN: String = "pPv"
const LINEN: String = "45ww"
const WOOD: String = "nmlj"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"old_clinker":
			_clinker(c, o)
		&"madame_encore":
			_singer(c, o)
		&"captain_who_stayed":
			_captain(c, o)
		_:
			return false
	return true


## They told him to keep the steam up. The sea came in, and he kept the steam up.
func _clinker(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean
	c.turn = 0.4
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 9.0, 2.0, 0) + o.foot(side) * 0.8
		c.limb(Vector3(side * 8.0, 15, 0), foot + Vector3(0, 2, 0), 5.4, 4.6, SOOT)
		c.ball(foot + Vector3(0, 0.6, 2.4), Vector3(5.6, 3.4, 7.0), "nml")
	# The boiler: riveted hoops, a gauge, and a door that never quite shuts.
	c.ball(Vector3(0, 26, 0), Vector3(18.0, 16.6, 15.0), IRON)
	for ring: int in 3:
		var high: float = 18.0 + ring * 8.0
		var wide: float = [16.4, 18.6, 16.0][ring]
		for i: int in 20:
			var turn: float = TAU * i / 20.0
			c.ball(
				Vector3(sin(turn) * wide, high, cos(turn) * wide * 0.84),
				Vector3(1.5, 1.2, 1.5),
				BRASS if i % 4 == 0 else "234"
			)
	c.box(Vector3(0, 23, 14.0), Vector3(8.4, 7.0, 2.6), SOOT)
	var hot: float = 0.35 + maxf(o.glow, maxf(o.mouth, o.raise)) * 0.65
	c.ball(Vector3(0, 22.6, 16.4), Vector3(6.4, 5.4 * hot + 0.6, 1.6), FIRE, true)
	for i: int in 4:
		c.limb(
			Vector3(i * 3.4 - 5.1, 17.6, 18.0), Vector3(i * 3.4 - 5.1, 28.4, 18.0), 0.7, 0.7, SOOT
		)
	c.ball(Vector3(8.4, 34.0, 11.6), Vector3(3.0, 3.0, 1.6), BRASS)
	c.ball(Vector3(8.4, 34.0, 12.8), Vector3(2.1, 2.1, 1.2), "aAw")
	# Two funnels on his back, and what comes out of them.
	for side: int in [-1, 1]:
		var pipe: Vector3 = Vector3(side * 8.0, 40, -9)
		c.limb(pipe, pipe + Vector3(side * 1.6, 17, -2), 3.8, 3.4, "rRq")
		c.limb(
			pipe + Vector3(side * 1.6, 15.6, -2),
			pipe + Vector3(side * 1.8, 18.6, -2),
			4.0,
			4.0,
			SOOT
		)
		for i: int in 3:
			var up: float = fmod(i * 4.0 + o.phase * 1.3, 8.0)
			var puff: Vector3 = pipe + Vector3(side * (2.0 + sin(up) * 1.4), 21.0 + up, -2)
			c.ball(puff, Vector3.ONE * (2.0 + up * 0.16), "2345" if o.glow == 0.0 else COAL)
	var head: Vector3 = Vector3(0, 48.0 - o.hurt * 2.4, 4.0 + o.thrust * 2.0)
	c.ball(head + Vector3(0, -5.6, -1), Vector3(9.6, 4.0, 7.4), "rRq")
	c.ball(head, Vector3(8.8, 8.0, 8.0), SKIN)
	for side: int in [-1, 1]:
		c.ball(head + Vector3(side * 3.6, 1.0, 6.4), Vector3(2.9, 2.5, 2.0), "K1")
		c.ball(head + Vector3(side * 3.6, 1.0, 8.2), Vector3(1.6, 1.6 - o.hurt, 1.0), FIRE, true)
		c.ball(head + Vector3(side * 8.8, 0, 0), Vector3(1.9, 2.8, 2.2), SKIN)
	for i: int in 9:
		var turn: float = (i - 4) * 0.36
		var root: Vector3 = head + Vector3(sin(turn) * 7.6, -4.0, cos(turn) * 6.8)
		c.limb(root, root + Vector3(sin(turn), -5.0 - (4 - absi(i - 4)), 1.0), 2.3, 0.9, "234")
	if o.mouth > 0.2:
		c.ball(head + Vector3(0, -3.8, 8.6), Vector3(3.0, 0.6 + o.mouth * 1.9, 1.4), FIRE, true)
	c.ball(head + Vector3(0, 5.0, -0.6), Vector3(9.4, 5.0, 8.8), SOOT)
	c.ball(head + Vector3(0, 3.4, 7.0), Vector3(7.0, 1.3, 4.0), "K1")
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 16.0, 36, 1)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 23.0, 24, 11), 16.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 3.6, -3.0, -1.0)
		c.ball(shoulder, Vector3(6.2, 6.0, 6.0), "rRq")
		c.limb(shoulder, elbow, 5.0, 4.6, SKIN)
		c.limb(elbow, hand, 4.6, 4.6, SKIN)
		c.ball(hand, Vector3(4.8, 4.6, 4.8), "nml")
		if side < 0:
			_shovel(c, o, hand)
	if o.glow > 0.0:
		_sparks(c, o, 24.0, 16, "Y", "q")


func _shovel(c: BossCanvas, o: BossPose, hand: Vector3) -> void:
	var way: Vector3 = Vector3(-0.15, 1.0, 0.15)
	way = way.lerp(Vector3(0.1, -0.1, 1.0), maxf(o.smash, o.thrust))
	way = way.lerp(Vector3(-0.5, 0.8, -0.5), maxf(o.raise, o.cast)).normalized()
	c.limb(hand - way * 14.0, hand + way * 12.0, 1.5, 1.4, WOOD)
	var blade: Vector3 = hand + way * 16.0
	c.limb(blade - way * 4.0, blade + way * 4.0, 5.2, 4.2, IRON)
	c.ball(blade + way * 1.0 + Vector3(0, 1.4, 1.8), Vector3(3.4, 3.0, 3.0), COAL, true)


## She was in the middle of a song. She will take it from the top.
func _singer(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean * 0.8
	c.turn = 0.25
	c.sway = sin(o.phase) * 0.8
	# Behind her head, the horn she used to need.
	var bell: Vector3 = Vector3(0, 52.0 - o.hurt * 2.0, -6.0)
	c.limb(Vector3(0, 34, -8), bell, 3.0, 6.0, BRASS)
	for i: int in 9:
		var turn: float = PI * 0.5 + (i - 4) * 0.56
		var wide: float = 14.0 + o.mouth * 2.6 + o.glow * 1.6
		var tip: Vector3 = bell + Vector3(cos(turn) * wide, sin(turn) * wide, 0)
		c.limb(bell, tip, 4.6, 5.4, BRASS if i % 2 else "yYzz")
	c.ball(bell + Vector3(0, 0, 3.0), Vector3(9.6, 9.6, 3.0), "ny")
	c.cone(
		Vector3(0, 2, 0),
		28.0,
		Vector2(18.6, 15.0),
		Vector2(7.0, 5.6),
		GOWN,
		{"folds": 9.0, "phase": o.phase * 0.5, "hem": 3.0, "panel": "PvE", "panel_width": 0.3}
	)
	for i: int in 14:
		var turn: float = TAU * i / 14.0
		var at: Vector3 = Vector3(sin(turn) * 15.4, 9.0 + sin(turn * 3.0) * 1.6, cos(turn) * 12.6)
		c.ball(at, Vector3(1.9, 1.9, 1.9), "Eww" if i % 2 else "sSE")
	c.ball(Vector3(0, 35, 0), Vector3(8.4, 8.0, 6.4), GOWN)
	c.ball(Vector3(0, 40.4, 1.0), Vector3(7.4, 4.0, 5.4), SKIN)
	# A record on her sash; it is what is playing.
	var disc: Vector3 = Vector3(0, 28.0, 7.4)
	c.ball(disc, Vector3(5.2, 5.2, 1.6), "K12")
	c.ball(disc + Vector3(0, 0, 1.2), Vector3(1.9, 1.9, 1.0), "rRq")
	c.ball(
		disc + Vector3(cos(o.phase) * 3.4, sin(o.phase) * 3.4, 1.4), Vector3(0.8, 0.8, 0.5), "5w"
	)
	var head: Vector3 = Vector3(0, 50.0 - o.hurt * 2.0, 2.0 + o.thrust * 2.0)
	c.ball(head + Vector3(0, 2.0, -1.6), Vector3(8.4, 7.6, 7.0), "rRq")
	c.ball(head, Vector3(6.8, 7.4, 6.6), SKIN)
	c.ball(head + Vector3(-4.0, 5.4, 1.6), Vector3(5.4, 3.4, 5.0), "rRq")
	c.ball(head + Vector3(4.6, 4.6, 1.6), Vector3(4.6, 3.0, 5.0), "rRq")
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 2.8, 0.6, 5.8)
		c.ball(eye, Vector3(1.7, 1.7 - o.hurt, 1.0), "K")
		c.ball(eye + Vector3(-0.4, 0.5, 0.9), Vector3(0.7, 0.8 - o.hurt * 0.5, 0.5), "w")
		c.limb(
			eye + Vector3(side * 0.4, 2.0, 0.2), eye + Vector3(side * 2.2, 2.8, -1), 0.7, 0.3, "K"
		)
		c.ball(head + Vector3(side * 4.6, -2.0, 4.6), Vector3(1.5, 1.2, 1.0), "qS")
		c.ball(head + Vector3(side * 6.8, -3.0, 1.0), Vector3(1.4, 1.8, 1.4), GOLD)
	c.ball(head + Vector3(0, -3.6, 6.2), Vector3(1.7 + o.mouth, 0.9 + o.mouth * 2.4, 1.2), "kr")
	# Pearls, and a feather that has been under water for forty years.
	for i: int in 7:
		var turn: float = (i - 3) * 0.5
		c.ball(
			Vector3(sin(turn) * 6.4, 41.6 - cos(turn) * 2.0, cos(turn) * 4.8 + 1.0),
			Vector3(1.2, 1.2, 1.0),
			"5ww"
		)
	c.limb(head + Vector3(5, 7, 0), head + Vector3(10.0 + sin(o.phase), 17, -2), 2.2, 0.9, "tTuw")
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 8.6, 40, 1)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 17.0, 34, 10), 15.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 2.4, -3.0, 0)
		c.limb(shoulder, elbow, 2.6, 2.3, SKIN)
		c.limb(elbow, hand, 2.7, 2.2, LINEN)
		c.ball(hand, Vector3(2.8, 2.8, 2.8), LINEN)
		if side < 0:
			var fan: Vector3 = Vector3(-0.3 - o.raise * 0.4, 1.0 - o.smash * 0.9, 0.2 + o.smash)
			for i: int in 5:
				var blade: Vector3 = fan + Vector3((i - 2) * 0.36, -absf(i - 2.0) * 0.12, 0)
				c.limb(hand, hand + blade.normalized() * 11.0, 1.0, 1.9, "rRq" if i % 2 else GOLD)
	if o.glow > 0.0:
		_sparks(c, o, 23.0, 14, "z", "v")


## The captain walked away. The uniform would not hear of it.
func _captain(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean
	c.turn = 0.3
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 6.4, 2.0, 0) + o.foot(side) * 0.9
		c.limb(Vector3(side * 5.4, 22, 0), foot + Vector3(0, 3, 0), 5.0, 3.4, LINEN)
		c.limb(Vector3(side * 8.6, 20, 1), foot + Vector3(side * 2.2, 5, 1), 0.8, 0.8, GOLD)
		c.ball(foot + Vector3(0, 0.6, 2.4), Vector3(4.4, 3.2, 6.4), "K12")
	c.cone(
		Vector3(0, 13, -1),
		24.0,
		Vector2(14.6, 11.0),
		Vector2(9.4, 7.0),
		NAVY,
		{"folds": 6.0, "phase": o.phase * 0.4, "hem": 3.0, "panel": "45ww", "panel_width": 0.36}
	)
	c.ball(Vector3(0, 38, 0), Vector3(13.0, 10.0, 8.8), NAVY)
	c.ball(Vector3(0, 38, 3.4), Vector3(6.4, 8.6, 6.2), "45ww")
	c.limb(Vector3(-10, 44, 5), Vector3(9, 26, 8), 2.4, 2.4, "tTu")
	for side: int in [-1, 1]:
		for i: int in 4:
			var at: Vector3 = Vector3(side * (6.8 - i * 0.5), 42.0 - i * 5.0, 7.6 + i * 0.5)
			c.ball(at, Vector3(1.4, 1.4, 1.0), GOLD)
		# Epaulettes, dripping.
		var top: Vector3 = Vector3(side * 13.4, 45.4, 0)
		c.ball(top, Vector3(6.2, 2.6, 5.4), GOLD)
		for i: int in 5:
			var fringe: Vector3 = top + Vector3(side * (i - 2) * 1.8, -1.4, 4.4 - absf(i - 2.0))
			c.limb(fringe, fringe - Vector3(0, 4.0, 0), 1.0, 0.5, "yYz")
	c.ball(Vector3(-7.0, 37.0, 8.6), Vector3(1.9, 2.4, 1.0), "rqz")
	# The collar stands up around nobody.
	c.ball(Vector3(0, 47.4, 0), Vector3(7.0, 3.6, 6.0), NAVY)
	c.ball(Vector3(0, 49.4, 0.6), Vector3(5.6, 2.0, 4.8), "Kk")
	var head: Vector3 = Vector3(0, 55.0 - o.hurt * 3.0, 1.0 + o.thrust * 2.6)
	for i: int in 6:
		var turn: float = TAU * i / 6.0 + o.phase
		c.ball(
			head + Vector3(sin(turn) * 4.0, -3.4 + (i % 3) * 1.6, cos(turn) * 3.4),
			Vector3(1.6, 1.9, 1.6),
			"tTu",
			true
		)
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 3.0, 0.6, 5.0)
		c.ball(eye, Vector3(1.9, 2.1 - o.hurt * 1.3, 1.2), "uw", true)
	if o.mouth > 0.2:
		c.ball(head + Vector3(0, -3.6, 5.2), Vector3(2.8, o.mouth * 1.8, 1.0), "Tu", true)
	var cap: Vector3 = head + Vector3(0, 6.0 + o.cast * 2.4 + sin(o.phase) * 0.5, -0.4)
	c.ball(cap, Vector3(9.0, 3.4, 8.0), NAVY)
	c.ball(cap + Vector3(0, 3.4, -0.6), Vector3(11.4, 3.4, 9.8), "5www")
	c.limb(cap + Vector3(-7.6, 0.4, 4), cap + Vector3(7.6, 0.4, 4), 1.4, 1.4, GOLD)
	c.ball(cap + Vector3(0, -1.6, 7.4), Vector3(7.0, 1.2, 3.6), "K1")
	c.ball(cap + Vector3(0, 2.4, 8.4), Vector3(2.2, 2.2, 1.2), GOLD)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 13.0, 42, 1)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 15.0, 27, 13), 17.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.6, -2.0, -2.0)
		c.limb(shoulder, elbow, 4.6, 4.2, NAVY)
		c.limb(elbow, hand, 4.2, 4.6, NAVY)
		c.ball(hand - (hand - elbow).normalized() * 1.0, Vector3(4.8, 4.2, 4.8), GOLD)
		c.ball(hand + Vector3(0, 0, 1.6), Vector3(4.0, 4.0, 4.0), "5www")
		if side > 0:
			_wheel(c, o, hand + Vector3(side * 2.0, 0, 4.0))
	if o.glow > 0.0:
		_sparks(c, o, 26.0, 16, "u", "w")


## He took the wheel with him. It turns by itself when he is about to.
func _wheel(c: BossCanvas, o: BossPose, at: Vector3) -> void:
	var spin: float = o.phase * (1.0 if o.cast + o.rush > 0.0 else 0.0) + 0.2
	for i: int in 16:
		var turn: float = TAU * i / 16.0
		var next: float = TAU * (i + 1) / 16.0
		c.limb(
			at + Vector3(cos(turn), sin(turn), 0) * 8.0,
			at + Vector3(cos(next), sin(next), 0) * 8.0,
			1.7,
			1.7,
			WOOD
		)
	for i: int in 6:
		var turn: float = TAU * i / 6.0 + spin
		var way: Vector3 = Vector3(cos(turn), sin(turn), 0)
		c.limb(at, at + way * 11.6, 1.0, 1.4, WOOD)
		c.ball(at + way * 12.0, Vector3(1.6, 1.6, 1.4), GOLD)
	c.ball(at + Vector3(0, 0, 0.8), Vector3(2.8, 2.8, 1.8), GOLD)


func _sparks(c: BossCanvas, o: BossPose, wide: float, count: int, one: String, two: String) -> void:
	for i: int in count:
		var turn: float = TAU * i / count + o.phase / count
		var up: float = 6.0 + fmod(i * 9.0 + o.phase * 4.0, 46.0)
		c.spark(Vector3(sin(turn) * wide, up, cos(turn) * wide * 0.7), one if i % 2 else two, 2)
