extends RefCounted
## The Hollow's bosses as solids (see boss_canvas.gd for the space they are in):
## the Threadmother, the Lantern Eater, the Drowned Bellringer and the Pale Regent.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")
const FRONT: int = HeroPieces.FRONT
const BACK: int = HeroPieces.BACK
const SIDE: int = HeroPieces.SIDE

const SILK: String = "35w"
const GOLD: String = "myYz"
const TEAL: String = "bttT"
const PALE: String = "345w"
const VIOLET: String = "KpPP"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"threadmother":
			_threadmother(c, o)
		&"lantern_eater":
			_lantern_eater(c, o)
		&"drowned_bellringer":
			_bellringer(c, o)
		&"pale_regent":
			_regent(c, o)
		_:
			return false
	return true


## A spider with a crown of bobbins and a web grown into her back.
func _threadmother(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.8
	var rear: float = o.raise * 6.0 - o.smash * 3.0
	var belly: Vector3 = Vector3(0, 17.0 + o.cast * 5.0 + sin(o.phase) * 0.5, -10.0)
	belly.z -= o.lean * 0.3
	var chest: Vector3 = Vector3(0, 11.0 + rear, 7.0 + o.lean * 0.7)
	c.ball(belly, Vector3(13, 12, 13), "KppPPPv")
	# The web on her back: a mast and three ribs, seen from behind and above.
	for i: int in 9:
		var turn: float = -0.35 + i * 0.3
		c.ball(
			belly + Vector3(0, sin(turn) * 12.0, -cos(turn) * 13.0), Vector3(0.9, 1.0, 0.9), "5w"
		)
	for rib: int in 3:
		var turn: float = 0.05 + rib * 0.55
		for i: int in 9:
			var x: float = (i - 4) * (2.5 - rib * 0.4)
			var y: float = sin(turn) * 12.0 - absf(x) * 0.35
			var z: float = sqrt(maxf(0.0, 1.0 - pow(x / 13.0, 2.0) - pow(y / 12.0, 2.0)))
			c.ball(belly + Vector3(x, y, -z * 13.0), Vector3(1.1, 1.0, 1.0), "45")
	c.ball(chest, Vector3(8, 7, 8), "KppPPPv")
	for i: int in 5:
		var turn: float = (i - 2) * 0.55
		var root: Vector3 = chest + Vector3(sin(turn) * 5.5, 5.0, cos(turn) * 3.0 - 1.0)
		c.limb(root, root + Vector3(sin(turn) * 1.6, 5.5 - absf(i - 2) * 0.7, 0), 1.1, 0.7, SILK)
	# Eight eyes and two fangs.
	var lids: String = "K" if o.hurt > 0.0 else "R"
	for side: int in [-1, 1]:
		c.ball(chest + Vector3(side * 2.4, 1.0, 7.4), Vector3(1.6, 1.6, 1.0), lids + "q")
		c.ball(chest + Vector3(side * 5.2, 1.6, 5.6), Vector3(1.2, 1.2, 1.2), lids)
		c.ball(chest + Vector3(side * 1.6, 3.8, 6.2), Vector3(0.9, 0.9, 0.9), lids)
		c.ball(chest + Vector3(side * 4.4, 4.2, 4.6), Vector3(0.9, 0.9, 0.9), lids)
		var fang: Vector3 = chest + Vector3(side * (2.2 + o.mouth * 1.4), -3.5, 7.0)
		c.limb(fang, fang + Vector3(-side * 0.6, -4.2, 1.2), 1.5, 0.8, SILK)
		for i: int in 4:
			_thread_leg(c, o, chest, side, i)
	if o.glow > 0.0:
		for i: int in 8:
			var turn: float = TAU * i / 8.0 + o.phase / 8.0
			var at: Vector3 = Vector3(sin(turn) * 20.0, 8.0 + (i % 3) * 7.0, cos(turn) * 16.0)
			c.spark(at, "w" if i % 2 else "v", 2)


func _thread_leg(c: BossCanvas, o: BossPose, chest: Vector3, side: int, i: int) -> void:
	var hip: Vector3 = chest + Vector3(side * 5.5, 0, [4.0, 1.0, -2.5, -5.5][i])
	var foot: Vector3 = Vector3(
		side * [15.0, 22.0, 22.0, 17.0][i], 0.5, [19.0, 9.0, -4.0, -16.0][i]
	)
	foot += o.foot(side if i % 2 == 0 else -side) * 0.8
	var knee: Vector3 = Vector3(
		side * [13.0, 17.0, 17.0, 14.0][i], 21.0, [11.0, 6.0, -4.0, -11.0][i]
	)
	if i == 0:  # the front pair strikes and weaves
		var weave: float = sin(o.phase + side) * 3.0
		foot = foot.lerp(Vector3(side * 13.0, 33.0, 15.0), o.raise)
		knee = knee.lerp(Vector3(side * 14.0, 24.0, 8.0), o.raise)
		foot = foot.lerp(Vector3(side * 4.0, 1.0, 27.0), maxf(o.smash, o.thrust))
		knee = knee.lerp(Vector3(side * 8.0, 20.0, 18.0), maxf(o.smash, o.thrust))
		foot = foot.lerp(Vector3(side * 8.0 + weave, 26.0 + weave, 20.0), o.cast)
	knee.y -= o.rush * 5.0 + o.hurt * 4.0
	c.limb(hip, knee, 2.0, 1.5, "K12")
	c.limb(knee, foot, 1.5, 0.8, "123")
	c.ball(knee, Vector3(1.9, 1.9, 1.9), "KpP")


## A round thing that is mostly mouth, with a stolen lantern for a lure.
func _lantern_eater(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.sway = sin(o.phase) * (2.0 if o.stride > 0.0 else 0.0)
	var tilt: float = o.lean * 0.6
	var body: Vector3 = Vector3(0, 15.0 + o.raise * 4.0 - o.smash * 2.0, tilt)
	c.ball(body, Vector3(14, 13, 13), "kk1bbB")
	# The gullet glows; it opens wide to swallow.
	var open: float = 4.5 + o.mouth * 4.0
	var gullet: Vector3 = body + Vector3(0, -3.0, 6.6)
	c.ball(gullet, Vector3(11.0, open + 1.8, 8.0), "k")
	c.ball(gullet + Vector3(0, -0.8, 0.9), Vector3(9.6, open, 7.8), "tTuuw", true)
	for i: int in 9:
		var turn: float = (i - 4) * 0.31
		var root: Vector3 = (
			gullet
			+ Vector3(
				sin(turn) * 10.6,
				open * sqrt(1.0 - pow(sin(turn) * 0.92, 2.0)) + 0.6,
				cos(turn) * 7.9
			)
		)
		c.limb(root, root + Vector3(0, -3.2 + (i % 2) * 0.8, 0.3), 1.3, 0.6, "5ww")
		if i % 2 == 0:
			root.y = gullet.y * 2.0 - root.y - 0.8
			c.limb(root, root + Vector3(0, 2.6, 0.2), 1.2, 0.6, "5w")
	for side: int in [-1, 1]:
		var eye: Vector3 = body + Vector3(side * 7.5, 10.0, 4.5)
		c.ball(eye, Vector3(3.4, 3.2, 3.2), "1bB")
		if o.hurt == 0.0:
			c.ball(eye + Vector3(side * 0.6, 0.2, 1.6), Vector3(2.5, 2.2, 2.4), "Yzz")
			c.ball(eye + Vector3(side * 0.8, 0.2, 3.0), Vector3(0.8, 1.6, 1.6), "k")
		# Fins for arms, stubs for feet.
		var fin: Vector3 = body + Vector3(side * 19.0, -8.0 + sin(o.phase) * 1.0, 2.0)
		fin += Vector3(0, 0, -o.foot(side).z * 0.6)
		fin = fin.lerp(body + Vector3(side * 17.0, 13.0, 4.0), maxf(o.raise, o.cast * 0.8))
		fin = fin.lerp(body + Vector3(side * 12.0, -11.0, 16.0), maxf(o.smash, o.thrust))
		c.limb(body + Vector3(side * 12.0, -1, 0), fin, 3.0, 2.2, "KpPP")
		for claw: int in [-1, 0, 1]:
			c.limb(fin, fin + Vector3(side * 1.5 + claw * 1.6, -2.6, 1.4), 1.0, 0.6, "Pv")
		var foot: Vector3 = Vector3(side * 6.5, 1.8, 1.0) + o.foot(side) * 0.8
		c.limb(Vector3(side * 6.0, 6, 0), foot, 3.4, 2.8, "k1b")
		c.ball(foot + Vector3(0, -0.4, 1.5), Vector3(3.2, 1.8, 3.6), "KpP")
	for i: int in 4:
		var spine: Vector3 = body + Vector3(0, 12.0 - i * 2.6, -6.0 - i * 2.4)
		c.limb(spine, spine + Vector3(0, 3.0, -3.0), 1.6, 0.6, "pPv")
	# The lure: a stalk that throws its lantern forward.
	var swing: float = sin(o.phase) * 1.5
	var neck: Vector3 = body + Vector3(0, 12, -2)
	var top: Vector3 = body + Vector3(swing * 0.5, 24.0 + o.cast * 3.0, 4.0 + o.thrust * 6.0)
	var lamp: Vector3 = (
		top + Vector3(swing, -3.0 + o.cast * 2.0, 8.0 + o.thrust * 6.0 + o.smash * 4.0)
	)
	c.limb(neck, top, 1.6, 1.3, "123")
	c.limb(top, lamp + Vector3(0, 3.5, 0), 1.3, 0.9, "123")
	c.ball(lamp, Vector3(3.6, 4.2, 3.6), "Yzzww", true)
	c.limb(lamp + Vector3(-3, 3.6, 0), lamp + Vector3(3, 3.6, 0), 1.0, 1.0, "yY")
	c.limb(lamp + Vector3(-2.4, -4.0, 0), lamp + Vector3(2.4, -4.0, 0), 0.9, 0.9, "yY")
	if o.glow > 0.0:
		for i: int in 6:
			var turn: float = TAU * i / 6.0 + o.phase / 6.0
			c.spark(lamp + Vector3(sin(turn), cos(turn), 0) * 7.0, "z" if i % 2 else "u")


## A drowned man wearing his bell. He swings its clapper on a chain.
func _bellringer(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean
	var toll: float = sin(o.phase) * (3.0 if o.cast > 0.5 else 0.8)
	c.sway = toll
	c.cone(
		Vector3.ZERO,
		26.0,
		Vector2(12, 10),
		Vector2(7.5, 6.5),
		TEAL,
		{"folds": 8.0, "hem": 3.0, "phase": o.phase if o.stride > 0.0 else sin(o.phase) * 0.4}
	)
	c.cone(Vector3(0, 15, 0), 12.0, Vector2(11, 9), Vector2(6, 5.5), "bttTT", {"hem": 4.0})
	c.ball(Vector3(0, 28, 0.5), Vector3(6.5, 5.5, 6), "kK")
	for side: int in [-1, 1]:
		if o.hurt == 0.0:
			c.ball(Vector3(side * 2.6, 27.6, 6.2), Vector3(1.4, 1.1, 1.0), "u")
	# The bell: lip, waist, crown; verdigris runs down it.
	var bell: Vector3 = Vector3(0, 30.5, 0)
	c.cone(bell, 3.0, Vector2(12.5, 11.5), Vector2(10.5, 9.5), "yYYz")
	c.cone(bell + Vector3(0, 2.6, 0), 9.0, Vector2(10, 9), Vector2(7, 6.5), GOLD)
	c.ball(bell + Vector3(0, 11.6, 0), Vector3(7, 4.6, 6.5), GOLD)
	c.ball(bell + Vector3(0, 17, 0), Vector3(2.2, 2.2, 2.2), GOLD)
	for spot: Vector3 in [
		Vector3(-7, 8, 6),
		Vector3(6, 5, 8),
		Vector3(2, 11, 7),
		Vector3(-5, 5, -8),
		Vector3(4, 10, -7),
		Vector3(8, 9, -3)
	]:
		c.limb(bell + spot, bell + spot + Vector3(0, -2.6, spot.z * 0.12), 1.1, 0.8, "tT")
	# Chain of office, front only by nature.
	for i: int in 7:
		var x: float = (i - 3) * 2.2
		c.ball(Vector3(x, 20.5 + x * x * 0.09, 8.6 - x * x * 0.06), Vector3(0.9, 0.9, 0.9), "35")
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 8.5, 24, 0)
		var rest: Vector3 = Vector3(side * 14.0, 11, 4)
		var hand: Vector3 = o.hand(side, shoulder, rest, 16.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 2.5, -1.5, -1.0)
		c.limb(shoulder, elbow, 4.0, 3.6, TEAL)
		c.limb(elbow, hand, 3.6, 4.0, "btTu")
		c.ball(hand, Vector3(2.8, 2.8, 2.8), "bBc")
		if side == -1:
			var way: Vector3 = Vector3(toll * 0.6, -7.0, 1.0)
			way = way.lerp(Vector3(3, 6, -4), o.raise)
			way = way.lerp(Vector3(3, -2, 8), maxf(o.smash, o.thrust * 0.8))
			way = way.lerp(Vector3(toll * 1.6, 6.5, 0), o.cast)
			for link: int in 3:
				c.ball(hand + way * (0.3 + link * 0.2), Vector3(0.9, 0.9, 0.9), "35")
			c.ball(hand + way, Vector3(4.4, 4.4, 4.4), GOLD)
	if o.glow > 0.0:
		for i: int in 8:
			var turn: float = TAU * i / 8.0
			var ring: float = 15.0 + 2.0 * sin(o.phase)
			c.spark(Vector3(sin(turn) * ring, 36, cos(turn) * ring), "u" if i % 2 else "z")


## The Regent: a long pale face, a crown of candles, a lamp that gives no light.
func _regent(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.8
	c.lean = o.lean
	var drift: float = o.phase if o.stride > 0.0 else sin(o.phase) * 0.4
	c.cone(
		Vector3.ZERO,
		30.0,
		Vector2(13, 11),
		Vector2(6.5, 5.5),
		PALE,
		{"folds": 10.0, "hem": 2.6, "phase": drift, "panel": VIOLET, "panel_width": 0.62}
	)
	for i: int in 8:  # gold edges of the open robe
		var y: float = 2.0 + i * 3.4
		var r: float = lerpf(13.2, 6.8, y / 30.0)
		for side: int in [-1, 1]:
			c.limb(
				Vector3(side * r * 0.6, y, r * 0.72),
				Vector3(side * r * 0.57, y + 3.0, r * 0.69),
				0.9,
				0.9,
				"yY"
			)
	c.cone(
		Vector3(0, 20, -0.5),
		11.0,
		Vector2(13, 9.5),
		Vector2(5, 4.5),
		"45ww",
		{"folds": 7.0, "hem": 3.0}
	)
	var head: Vector3 = Vector3(0, 36, 1.0)
	c.ball(head, Vector3(6.2, 7.6, 6.0), "45ww")
	c.ball(head + Vector3(0, -5.0, 1.6), Vector3(3.8, 3.8, 3.8), "45w")
	for side: int in [-1, 1]:
		c.ball(head + Vector3(side * 2.7, 0.4, 5.0), Vector3(1.5, 1.6, 1.2), "K")
		if o.hurt == 0.0:
			c.ball(head + Vector3(side * 2.7, 0, 6.2), Vector3(0.8, 0.8, 0.8), "v")
	c.limb(head + Vector3(0, 0, 5.8), head + Vector3(0, -2.4, 6.0), 0.9, 0.9, "4")
	c.ball(head + Vector3(0, -5.2, 5.0), Vector3(1.6, 0.6 + o.mouth * 1.4, 1.0), "K")
	c.cone(head + Vector3(0, 4.0, 0), 2.6, Vector2(6.8, 6.6), Vector2(6.8, 6.6), "yYz")
	for i: int in 8:
		var turn: float = TAU * i / 8.0
		var root: Vector3 = head + Vector3(sin(turn) * 5.6, 6.5, cos(turn) * 5.4)
		c.limb(root, root + Vector3(0, 4.0, 0), 1.2, 1.0, "5ww")
		c.spark(root + Vector3(0, 6.2, 0), "v" if (i + int(o.phase * 2.0)) % 2 else "P", 2)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 8.0, 27, 0)
		var rest: Vector3 = Vector3(side * 13.0, 17, 5 if side == 1 else 10)
		var hand: Vector3 = o.hand(side, shoulder, rest, 16.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 3.0, -2.0, -1.0)
		c.limb(shoulder, elbow, 3.6, 3.8, PALE)
		c.limb(elbow, hand, 3.8, 4.4, PALE)
		c.ball(hand, Vector3(2.3, 2.3, 2.3), "34")
		if side == -1:
			var up: Vector3 = Vector3(0, 1, 0)
			up = up.lerp(Vector3(0.1, 0.65, -0.75), o.raise)
			up = up.lerp(Vector3(0.2, -0.1, 1.0), maxf(o.smash, o.thrust * 0.7)).normalized()
			var top: Vector3 = hand + up * 18.0
			c.limb(hand - up * minf(16.0, hand.y), top, 1.1, 1.1, "yYz")
			c.box(top + up * 3.0, Vector3(3.4, 4.0, 3.4), "K12")
			c.ball(top + up * 3.0 + Vector3(0, 0, 2.4), Vector3(1.8, 2.4, 2.0), "pPv", true)
			c.ball(top + up * 3.0 + Vector3(-2.4, 0, 0), Vector3(2.0, 2.4, 1.8), "pPv", true)
			c.limb(
				top + up * 7.6 + Vector3(-3.4, 0, 0),
				top + up * 7.6 + Vector3(3.4, 0, 0),
				1.2,
				1.2,
				"yYz"
			)
	if o.glow > 0.0:
		for i: int in 8:
			var turn: float = TAU * i / 8.0 + o.phase / 8.0
			c.spark(
				Vector3(sin(turn) * 19.0, 14.0 + (i % 3) * 8.0, cos(turn) * 14.0),
				"v" if i % 2 else "w",
				2
			)
