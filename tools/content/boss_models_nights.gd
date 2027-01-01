extends RefCounted
## The bosses of the Hundred Nights as solids (see boss_canvas.gd for the space they are in): the
## Unrisen Moon, the Nine-Star Heron, the Late Comet and the Hundredth Night.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const MOONLIGHT: String = "a5Aw"
const SHADE: String = "KKb1"
const NIGHT: String = "KbbB"
const DEEP: String = "kKpP"
const STAR: String = "Yzw"
const GOLD: String = "yYz"
const ICE: String = "Bcuw"
const ROPE: String = "nml"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"unrisen_moon":
			_moon(c, o)
		&"star_heron":
			_heron(c, o)
		&"late_comet":
			_comet(c, o)
		&"hundredth_night":
			_night(c, o)
		_:
			return false
	return true


## A moon that was due up a hundred years ago and is still tied to its berth with two ropes. It
## is a crescent while it sulks; when it gathers its light the shadow on it draws back.
func _moon(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob + sin(o.phase) * 0.8 + o.raise * 5.0 - o.smash * 5.0
	c.lean = o.lean * 0.4 + o.rush * 2.0
	c.turn = 0.5
	c.disc(Vector2(20.0, 12.0), "Kb")
	var full: float = clampf(o.cast + o.glow * 0.5 + o.raise * 0.5, 0.0, 1.0)
	var at: Vector3 = Vector3(0, 29.0, 0)
	c.ball(at, Vector3(21.0, 21.0, 17.0), MOONLIGHT)
	# Seas and craters.
	for spot: Array in [
		[Vector3(-13.0, 9.0, 11.0), 4.0],
		[Vector3(-8.0, -12.0, 12.0), 3.4],
		[Vector3(6.0, 13.0, 11.0), 3.0],
		[Vector3(12.0, -9.0, 11.0), 4.2],
		[Vector3(9.0, 6.0, -14.0), 4.6],
		[Vector3(-8.0, -6.0, -15.0), 5.0],
	]:
		c.ball(at + spot[0], Vector3(spot[1], spot[1] * 0.8, 3.0), "4a")
	# The shadow: the part that never got to rise. It shrinks as the light comes.
	var dark: float = lerpf(20.6, 7.0, full)
	c.ball(
		at + Vector3(lerpf(9.0, 15.0, full), 1.0, 2.5),
		Vector3(dark, dark, 17.0 * dark / 20.6),
		SHADE
	)
	# The face, half in the light.
	var face: Vector3 = at + Vector3(-6.0, 1.0 - o.hurt * 2.0, 20.0)
	for side: int in [-1, 1]:
		var eye: Vector3 = face + Vector3(side * 5.0, 3.0, 0)
		if o.hurt > 0.0 or (o.raise == 0.0 and o.cast == 0.0 and o.mouth == 0.0):
			c.box(eye, Vector3(2.4, 0.6, 0.4), "kk")
		else:
			c.ball(eye, Vector3(2.0, 2.2, 0.6), "kK")
			c.spark(eye + Vector3(-0.4, 0.8, 1.2), "z")
	c.ball(face + Vector3(0, -6.0, 0), Vector3(3.0, 0.9 + o.mouth * 3.0, 0.6), "kn")
	# Ropes to the pegs of its berth.
	for side: int in [-1, 1]:
		var peg: Vector3 = Vector3(side * 25.0, 2.0, 6.0)
		c.limb(peg, at + Vector3(side * 17.0, -10.0, 4.0), 1.0, 1.0, ROPE)
		c.limb(peg, peg + Vector3(0, 5.0, 0), 1.8, 1.4, "nml")
		# Hands of light, loose until it slams them down.
		var shoulder: Vector3 = at + Vector3(side * 20.0, 0, 4.0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 25.0, 22.0, 8.0), 20.0)
		c.ball(hand, Vector3(4.4, 4.0, 4.0), "5Aw")
		for finger: int in 3:
			c.ball(hand + Vector3((finger - 1) * 3.0, -3.2, 2.0), Vector3(1.5, 2.0, 1.5), "Aw")
	for i: int in 8:
		var t: float = TAU * i / 8.0 + o.phase * 0.5
		c.spark(at + Vector3(cos(t) * 27.0, sin(t) * 25.0, 4.0), "zwu"[i % 3])
	if o.glow > 0.0:
		for i: int in 14:
			var t: float = TAU * i / 14.0
			c.spark(at + Vector3(cos(t) * 24.0, sin(t) * 24.0, 6.0), "w", 2)


## A heron somebody once saw in nine stars, and joined up. The stars are real; the heron is only
## the dark between them, and it wades in the reeds of the night looking for fish.
func _heron(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.7
	c.lean = o.lean * 0.4 + o.rush * 4.0
	c.turn = 0.35
	c.disc(Vector2(18.0, 11.0), "Kb")
	var body: Vector3 = Vector3(0, 33.0 - o.smash * 6.0 + o.raise * 2.0, -3.0)
	# Legs: two lines of light, a star at each knee and foot.
	for side: int in [-1, 1]:
		var hip: Vector3 = body + Vector3(side * 4.0, -5.0, -1.0)
		var foot: Vector3 = Vector3(side * 6.0, 2.0, 2.0) + o.foot(side)
		var knee: Vector3 = hip.lerp(foot, 0.48) + Vector3(side * 1.5, 1.0, -5.0)
		c.limb(hip, knee, 1.6, 1.2, "Bcu")
		c.limb(knee, foot, 1.2, 1.0, "Bcu")
		_star(c, knee, 2.2)
		_star(c, foot, 2.0)
		for toe: int in 3:
			c.limb(foot, foot + Vector3((toe - 1) * 3.0, -1.4, 4.0), 0.7, 0.5, "Bc")
	# The dark between the stars: body, tail and folded wings.
	c.ball(body, Vector3(9.0, 8.0, 13.0), NIGHT)
	c.limb(body + Vector3(0, 0, -9.0), body + Vector3(0, -4.0, -22.0), 5.0, 1.6, NIGHT)
	_star(c, body + Vector3(0, -4.0, -22.0), 2.2)
	_star(c, body + Vector3(0, 3.0, 11.0), 2.8)
	var open: float = clampf(o.raise + o.cast + o.rush * 0.8, 0.0, 1.0)
	for side: int in [-1, 1]:
		var root: Vector3 = body + Vector3(side * 7.0, 3.0, 2.0)
		for feather: int in 6:
			var t: float = feather / 5.0
			var folded: Vector3 = root + Vector3(side * 2.5, -3.0 - t * 5.0, -5.0 - t * 12.0)
			var flap: float = sin(o.phase + t) * 2.0
			var spread: Vector3 = (
				root + Vector3(side * (20.0 - t * 9.0), 15.0 - t * 19.0 + flap, -2.0 - t * 3.0)
			)
			c.limb(root, folded.lerp(spread, open), 2.8, 1.3, "KbBc")
	# The neck in an S, the head and the long bill, which it stabs down with.
	var reach: float = maxf(o.smash, o.thrust)
	var bend: Vector3 = body + Vector3(0, 12.0 - reach * 4.0, 13.0 + reach * 4.0)
	var head: Vector3 = (
		body + Vector3(0, 25.0 - reach * 22.0 - o.hurt * 4.0, 9.0 + reach * 11.0 - o.raise * 4.0)
	)
	c.limb(body + Vector3(0, 3.0, 9.0), bend, 3.0, 2.4, NIGHT)
	c.limb(bend, head, 2.4, 2.2, NIGHT)
	_star(c, bend, 2.2)
	c.ball(head, Vector3(4.2, 4.0, 5.0), "bBc")
	c.limb(head + Vector3(0, 2.0, -2.0), head + Vector3(0, 4.0, -12.0), 1.4, 0.5, "Bcu")
	var tip: Vector3 = head + Vector3(0, -4.0 - reach * 6.0, 15.0)
	var gape: float = o.mouth * 2.0
	c.limb(head + Vector3(0, 0.6, 3.0), tip + Vector3(0, gape, 0), 1.9, 0.7, STAR)
	c.limb(head + Vector3(0, -1.0, 3.0), tip + Vector3(0, -gape, 0), 1.5, 0.6, GOLD)
	_star(c, head + Vector3(0, 1.0, 2.0), 2.0)
	if o.hurt == 0.0:
		for side: int in [-1, 1]:
			c.ball(head + Vector3(side * 3.0, 1.2, 3.2), Vector3(1.1, 1.1, 0.8), "zw", true)
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 12:
			var t: float = TAU * i / 12.0 + o.phase * 0.5
			c.spark(body + Vector3(cos(t) * 26.0, sin(t) * 20.0, 6.0), "zw"[i % 2])


func _star(c: BossCanvas, at: Vector3, r: float) -> void:
	c.ball(at, Vector3(r, r, r), STAR, true)


## A comet that was due past a hundred years ago. It has been running ever since, tail streaming,
## in a stationmaster's cap it must have picked up on the way, with its watch in its hand.
func _comet(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob + sin(o.phase) * 1.2 + o.raise * 3.0 - o.smash * 7.0
	c.lean = o.lean * 0.5
	c.turn = 0.45
	c.disc(Vector2(15.0, 9.0), "Kb")
	var at: Vector3 = Vector3(0, 27.0, 6.0 + o.rush * 4.0)
	# The tail, back and up, longer and flatter when it runs.
	for strand: int in 7:
		var side: float = (strand - 3) / 3.0
		var last: Vector3 = at + Vector3(side * 8.0, 2.0, -6.0)
		var wide: float = 6.0 - absf(side) * 2.0
		for k: int in 4:
			var t: float = (k + 1) / 4.0
			var wave: float = sin(o.phase + t * 4.0 + strand) * 2.6
			var next: Vector3 = (
				at
				+ Vector3(
					side * (9.0 + t * 8.0) + wave,
					(6.0 + t * (22.0 - absf(side) * 7.0)) * (1.0 - o.rush * 0.55) + wave * 0.5,
					-8.0 - t * (22.0 + o.rush * 7.0)
				)
			)
			c.limb(
				last, next, wide * (1.1 - t * 0.8), wide * (0.86 - t * 0.8), ["ucB", "cBb"][k / 2]
			)
			last = next
	# The head: a lump of old ice with splinters standing off it.
	c.ball(at, Vector3(13.5, 12.5, 12.5), ICE)
	for i: int in 9:
		var t: float = TAU * i / 9.0 + 0.4
		var out: Vector3 = Vector3(cos(t), sin(t) * 0.9, -0.1 + 0.3 * sin(t * 2.0))
		c.limb(at + out * 10.0, at + out * (16.5 + (i % 3) * 1.4), 3.0, 0.5, "Bcw")
	# The cap.
	var cap: Vector3 = at + Vector3(0, 11.0, 2.0)
	c.ball(cap, Vector3(9.5, 2.0, 8.5), GOLD)
	c.ball(cap + Vector3(0, 3.0, 0), Vector3(9.0, 3.8, 8.0), "KbB")
	c.ball(cap + Vector3(0, -0.6, 8.0), Vector3(7.0, 1.0, 3.6), "kK")
	c.ball(cap + Vector3(0, 3.0, 8.0), Vector3(1.8, 1.8, 0.8), STAR, true)
	# A cross, hurried face.
	var face: Vector3 = at + Vector3(0, 1.0 - o.hurt * 2.0, 12.4)
	for side: int in [-1, 1]:
		var eye: Vector3 = face + Vector3(side * 4.6, 1.6, 0)
		if o.hurt > 0.0:
			c.box(eye, Vector3(2.0, 0.6, 0.4), "kk")
		else:
			c.ball(eye, Vector3(2.4, 2.8, 0.8), "kb")
			c.spark(eye + Vector3(-0.6, 1.0, 1.6), "w", 2)
			c.limb(
				eye + Vector3(-side * 2.4, 2.6, 1.0),
				eye + Vector3(side * 2.4, 4.4, 0.6),
				0.9,
				0.7,
				"bb"
			)
	c.ball(face + Vector3(0, -5.0, -0.4), Vector3(3.4, 0.9 + o.mouth * 2.6, 0.8), "kb")
	# Hands of ice, a watch on a chain in the right one.
	for side: int in [-1, 1]:
		var hand: Vector3 = o.hand(
			side, at + Vector3(side * 12.0, 0, 2.0), Vector3(side * 19.0, 20.0, 12.0), 18.0
		)
		c.ball(hand, Vector3(3.6, 3.4, 3.6), ICE)
		if side < 0:
			var swing: float = sin(o.phase) * 2.0
			c.limb(hand, hand + Vector3(swing, -7.0 + o.smash * 7.0, 1.0), 0.6, 0.6, "Yz")
			c.ball(hand + Vector3(swing, -9.0 + o.smash * 9.0, 1.4), Vector3(3.2, 3.2, 1.4), GOLD)
			c.ball(
				hand + Vector3(swing, -9.0 + o.smash * 9.0, 2.6), Vector3(2.0, 2.0, 0.8), "Aw", true
			)
	for i: int in 9:
		var t: float = fposmod(i * 0.37 + o.phase / TAU, 1.0)
		c.spark(
			(
				at
				+ Vector3(
					sin(i * 2.1) * 15.0, 8.0 + t * 24.0 * (1.0 - o.rush * 0.5), -8.0 - t * 24.0
				)
			),
			"wuz"[i % 3]
		)
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 12:
			var t: float = TAU * i / 12.0 + o.phase
			c.spark(at + Vector3(cos(t) * 23.0, sin(t) * 21.0, 8.0), "w")


## The last of the nights that were put away, and by now all of them together: tall, in a gown
## with the stars still in it, the new moon for a crown. She holds the key to the gate, which
## was always on her side of the door.
func _night(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.6
	c.lean = o.lean * 0.5
	c.sway = sin(o.phase) * 0.8
	c.disc(Vector2(24.0, 14.0), "Kb")
	var drop: float = o.smash * 5.0
	# The gown, and the train of it that lies on the floor behind.
	c.cone(Vector3(0, 1.0, -6.0), 20.0, Vector2(22.0, 17.0), Vector2(9.0, 8.0), DEEP)
	c.cone(
		Vector3(0, 1.0, 0),
		40.0 - drop,
		Vector2(18.0, 13.0),
		Vector2(5.6, 4.8),
		"KKbbB",
		{"folds": 7.0, "phase": o.phase * 0.5, "hem": 3.0, "panel": "KppP", "panel_width": 0.42}
	)
	# The stars that are still in it.
	for i: int in 16:
		var t: float = i * 2.4
		var y: float = 4.0 + fposmod(i * 7.3, 30.0)
		var r: float = lerpf(18.5, 7.0, y / 40.0)
		var lit: bool = sin(o.phase + i) > -0.3
		c.spark(Vector3(sin(t) * r, y, cos(t) * r * 0.78), "w" if lit else "B")
		if i % 5 == 0 and lit:
			c.ball(Vector3(sin(t) * r, y, cos(t) * r * 0.78), Vector3(1.2, 1.2, 1.2), STAR, true)
	var chest: Vector3 = Vector3(0, 41.0 - drop, 0)
	c.ball(chest, Vector3(8.0, 5.0, 5.4), "KbbB")
	c.ball(chest + Vector3(0, 2.6, 0), Vector3(9.6, 2.4, 6.0), GOLD)
	# Hair like smoke, flowing up and back.
	var head: Vector3 = chest + Vector3(0, 11.0 - o.hurt * 2.0, 1.0 + o.thrust * 2.0)
	for lock: int in 7:
		var side: float = (lock - 3) / 3.0
		var last: Vector3 = head + Vector3(side * 4.0, 2.0, -3.0)
		for k: int in 4:
			var t: float = (k + 1) / 4.0
			var wave: float = sin(o.phase + t * 3.0 + lock * 0.8) * 2.4
			var next: Vector3 = (
				head
				+ Vector3(
					side * (6.0 + t * 12.0) + wave,
					4.0 - t * (15.0 - o.cast * 22.0) + absf(side) * 2.0,
					-4.0 - t * 9.0
				)
			)
			c.limb(last, next, 3.8 * (1.1 - t * 0.7), 3.8 * (0.9 - t * 0.7), "KbpP")
			last = next
	c.ball(head, Vector3(6.4, 7.0, 6.0), "45ww")
	c.ball(head + Vector3(0, 4.6, -1.4), Vector3(7.4, 4.6, 6.2), "KKbp")
	var awake: bool = o.cast > 0.0 or o.raise > 0.0 or o.mouth > 0.3
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 2.8, -0.6, 5.6)
		if awake and o.hurt == 0.0:
			c.ball(eye, Vector3(1.5, 1.7, 0.6), "Yz", true)
		else:
			c.box(eye, Vector3(1.6, 0.6, 0.4), "KK")
	c.ball(head + Vector3(0, -4.2, 4.8), Vector3(1.3, 0.6 + o.mouth * 1.2, 0.6), "rR")
	# The crown: a thin new moon lying on its back.
	for i: int in 13:
		var t: float = PI * (0.94 + 1.12 * i / 12.0)
		var thick: float = 2.2 - absf(i - 6) * 0.22
		c.ball(
			head + Vector3(cos(t) * 7.5, 16.0 + sin(t) * 6.5, 0),
			Vector3(thick, thick, thick),
			"zww" if o.glow > 0.0 else STAR,
			true
		)
	# Long sleeves, and the key.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = chest + Vector3(side * 7.0, 1.0, 0)
		var rest: Vector3 = Vector3(side * 17.0, 24.0, 8.0)
		var hand: Vector3 = o.hand(side, shoulder, rest, 24.0)
		var elbow: Vector3 = shoulder.lerp(hand, 0.55) + Vector3(side * 2.0, -3.0, -1.0)
		c.limb(shoulder, elbow, 3.0, 3.4, "KbB")
		c.limb(elbow, hand, 3.6, 4.4, "KpP")
		c.ball(hand, Vector3(2.4, 2.4, 2.4), "5Aw")
		if side < 0:
			var bit: Vector3 = (
				hand + Vector3(-2.0, -12.0 + o.smash * 12.0 + o.raise * 20.0 + o.cast * 22.0, 3.0)
			)
			c.limb(hand, bit, 1.2, 1.2, GOLD)
			for prong: float in [0.72, 0.95]:
				var root: Vector3 = hand.lerp(bit, prong)
				c.limb(root, root + Vector3(-4.0, 0, 0), 1.0, 1.0, STAR)
			c.ball(hand + (hand - bit) * 0.25, Vector3(3.0, 3.0, 1.4), GOLD)
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 16:
			var t: float = TAU * i / 16.0 + o.phase * 0.5
			c.spark(Vector3(cos(t) * 32.0, 36.0 + sin(t) * 28.0, 4.0), "wzu"[i % 3])
