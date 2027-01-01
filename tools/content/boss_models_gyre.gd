extends RefCounted
## The bosses of the Eye of the Storm as solids (see boss_canvas.gd for the space they are in):
## Number Nine, the Thunderhead, the Runaway Kite and the Long Wind.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const WALL: String = "nlaA"
const ROOF: String = "KrRq"
const WOOD: String = "nmlj"
const CLOUD: String = "2345w"
const DARK: String = "1234"
const LIT: String = "Yzw"
const GOLD: String = "yYz"
const SAIL: String = "rRqw"
const TRIM: String = "bBcu"
const WIND: String = "Bcuw"
const GREY: String = "345w"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"number_nine":
			_house(c, o)
		&"the_thunderhead":
			_cloud(c, o)
		&"runaway_kite":
			_kite(c, o)
		&"the_long_wind":
			_wind(c, o)
		_:
			return false
	return true


## A house that the wind took off its street with the fire still lit. It has been walking about
## on its own floor beams since, looking for the gap between numbers seven and eleven.
func _house(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob - o.smash * 4.0
	c.lean = o.lean * 0.5 + o.rush * 3.0
	c.turn = 0.4
	c.disc(Vector2(22.0, 13.0), "1")
	# Two floor beams to walk on, a slab of the street under each.
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 10.0, 2.0, 1.0) + o.foot(side)
		c.limb(Vector3(side * 8.0, 15.0, 0), foot + Vector3(0, 2.0, 0), 3.4, 2.8, WOOD)
		c.box(foot, Vector3(5.6, 1.8, 6.4), "2345")
	var at: Vector3 = Vector3(0, 27.0, 0)
	# What is left of the cellar hangs out from under it.
	for i: int in 5:
		var drop: float = 5.0 + (i % 3) * 2.0 + sin(o.phase + i)
		var root: Vector3 = at + Vector3((i - 2) * 6.0, -12.0, (i % 2) * 6.0 - 3.0)
		c.limb(root, root + Vector3(0, -drop, 0), 1.6, 0.6, "nml")
	c.box(at, Vector3(16.0, 12.0, 11.0), WALL)
	c.box(at + Vector3(0, -11.0, 0), Vector3(17.0, 1.6, 12.0), WOOD)
	for side: int in [-1, 1]:
		c.box(at + Vector3(side * 15.4, 0, 11.0), Vector3(1.2, 12.0, 0.8), WOOD)
	# The roof, a gable; the chimney still smokes.
	for i: int in 7:
		var wide: float = 19.0 - i * 2.7
		c.box(at + Vector3(0, 13.0 + i * 2.2, 0), Vector3(wide, 1.3, 13.0 - i * 0.5), ROOF)
	var pot: Vector3 = at + Vector3(9.0, 25.0, -3.0)
	c.box(pot, Vector3(3.0, 6.0, 3.0), "rmlj")
	for i: int in 4:
		var t: float = fposmod(i * 0.25 + o.phase / TAU, 1.0)
		c.ball(pot + Vector3(t * 9.0, 7.0 + t * 9.0, -t * 5.0), Vector3.ONE * (1.6 + t * 2.4), GREY)
	# The front: two lit windows with their shutters for brows, and the door for a mouth.
	var face: Vector3 = at + Vector3(0, 0, 11.6)
	for side: int in [-1, 1]:
		var eye: Vector3 = face + Vector3(side * 9.0, 4.0, 0)
		c.box(eye, Vector3(4.2, 4.4, 0.6), WOOD)
		if o.hurt > 0.0:
			c.box(eye + Vector3(0, 0, 1.0), Vector3(3.0, 1.0, 0.6), "kkk")
		else:
			c.ball(eye + Vector3(0, 0, 1.0), Vector3(3.2, 3.4, 0.8), LIT, true)
			c.box(eye + Vector3(0, 0, 2.0), Vector3(0.6, 3.2, 0.4), "nnn")
		var frown: float = 2.0 if o.hurt == 0.0 else -1.0
		c.limb(
			eye + Vector3(-side * 4.0, 4.4 - frown, 2.4),
			eye + Vector3(side * 4.6, 5.4 + frown * 0.6, 2.2),
			1.6,
			1.6,
			"gGh"
		)
	var gape: float = o.mouth * 3.0 + o.cast * 1.5
	c.box(face + Vector3(0, -5.0, 0.4), Vector3(4.6, 6.0, 0.8), WOOD)
	c.box(face + Vector3(0, -5.0, 1.4), Vector3(3.4, 5.0, 0.6), "kkK")
	if gape > 0.5:
		c.ball(face + Vector3(0, -6.0, 2.0), Vector3(2.4, 3.4, 0.6), "RYz", true)
	c.box(face + Vector3(-4.0 - gape, -5.0, 2.2), Vector3(2.0, 5.0, 0.6), "bBBc")
	c.stamp(["zzz", "z.z", "zzz", "..z", "zzz"], face + Vector3(0, 4.6, 2.0), [BossCanvas.FRONT])
	# Arms of drainpipe with a length of picket fence for hands.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = at + Vector3(side * 16.0, 4.0, 2.0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 25.0, 15.0, 8.0), 24.0)
		var elbow: Vector3 = shoulder.lerp(hand, 0.5) + Vector3(side * 4.0, -1.0, -2.0)
		c.limb(shoulder, elbow, 2.0, 2.0, "2345")
		c.limb(elbow, hand, 2.0, 2.2, "2345")
		c.ball(elbow, Vector3.ONE * 2.6, "2345")
		c.box(hand, Vector3(5.0, 1.0, 1.4), "45Aw")
		for picket: int in 3:
			var nail: Vector3 = hand + Vector3((picket - 1) * 3.8, 0, 1.0)
			c.limb(nail + Vector3(0, 3.0, 0), nail + Vector3(0, -5.0, 1.0), 1.4, 0.8, "5Aw")
	if o.glow > 0.0:
		for i: int in 14:
			var t: float = TAU * i / 14.0 + o.phase
			c.spark(at + Vector3(cos(t) * 30.0, sin(t) * 24.0, 8.0), "zYw"[i % 3])


## A thundercloud that was promoted: all anvil and shoulders, with a temper that shows
## through it in flashes. It walks on its own rain.
func _cloud(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob + sin(o.phase) * 1.0 + o.raise * 4.0 - o.smash * 2.0
	c.lean = o.lean * 0.5 + o.rush * 3.0
	c.turn = 0.3
	c.disc(Vector2(21.0, 12.0), "b")
	# The rain it stands on.
	for i: int in 22:
		var t: float = fposmod(i * 0.317 + o.phase / TAU, 1.0)
		var x: float = sin(i * 2.4) * 13.0
		var z: float = cos(i * 2.4) * 8.0
		c.spark(Vector3(x, 20.0 - t * 19.0, z), "Bcu"[i % 3], 3)
	var at: Vector3 = Vector3(0, 33.0, 0)
	var angry: bool = o.glow > 0.0 or o.cast > 0.0
	# The dark belly and the white heaps on top of it.
	c.ball(at + Vector3(0, -8.0, 0), Vector3(17.0, 8.0, 11.0), DARK)
	for lump: Array in [
		[Vector3(0, 0, 0), 14.0],
		[Vector3(-11.0, -2.0, 2.0), 9.5],
		[Vector3(11.0, -2.0, 1.0), 9.5],
		[Vector3(-6.0, 9.0, -2.0), 9.0],
		[Vector3(7.0, 9.0, -2.0), 9.5],
		[Vector3(0, 11.0, 1.0), 9.0],
	]:
		var swell: float = sin(o.phase + (lump[0] as Vector3).x) * 0.5
		var r: float = lump[1] + swell
		c.ball(at + lump[0], Vector3(r, r * 0.86, r * 0.9), CLOUD)
	# The anvil, flat on top and spread downwind.
	var top: Vector3 = at + Vector3(0, 23.0, -2.0)
	c.ball(top, Vector3(25.0, 4.6, 12.0), "345w")
	c.ball(top + Vector3(-15.0, 1.0, 0), Vector3(11.0, 3.4, 8.0), "45ww")
	c.ball(top + Vector3(17.0, -0.6, -1.0), Vector3(12.0, 3.0, 8.0), "345w")
	c.ball(top + Vector3(0, 2.6, 1.0), Vector3(14.0, 3.4, 8.0), "5www")
	# Brows, eyes and a grumble of a mouth.
	var face: Vector3 = at + Vector3(0, 3.0 - o.hurt * 2.0, 14.0)
	for side: int in [-1, 1]:
		var eye: Vector3 = face + Vector3(side * 5.4, 0, 0)
		if o.hurt > 0.0:
			c.box(eye, Vector3(2.6, 0.8, 0.6), "kkk")
		else:
			c.ball(eye, Vector3(2.8, 2.4, 1.0), "zww" if angry else "Yzw", true)
			c.box(eye + Vector3(0, -0.2, 1.2), Vector3(0.9, 1.2, 0.4), "bbb")
		c.limb(
			eye + Vector3(-side * 3.6, 1.6, 1.4),
			eye + Vector3(side * 4.4, 5.0, 0.4),
			2.2,
			2.6,
			DARK
		)
	c.ball(face + Vector3(0, -7.0, -0.4), Vector3(5.0, 1.2 + o.mouth * 3.4, 0.8), "kb")
	if o.mouth > 0.3:
		_bolt(c, face + Vector3(0, -7.0, 1.0), Vector3(0, -14.0, 5.0), o.phase)
	# Arms of cloud, and fists with the thunder in them.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = at + Vector3(side * 16.0, 3.0, 1.0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 25.0, 19.0, 8.0), 25.0)
		for i: int in 4:
			var t: float = (i + 0.5) / 4.0
			var bend: Vector3 = Vector3(side * sin(t * PI) * 4.0, 0, -1.0)
			c.ball(shoulder.lerp(hand, t) + bend, Vector3.ONE * (5.4 - t * 0.8), CLOUD)
		c.ball(hand, Vector3(6.4, 5.8, 6.0), DARK)
		c.ball(hand + Vector3(0, 1.6, 1.0), Vector3(5.2, 4.0, 5.0), "345")
		if angry:
			_bolt(c, hand, Vector3(side * 5.0, -11.0, 3.0), o.phase + side)
	if angry:
		for i: int in 3:
			var x: float = (i - 1) * 9.0
			_bolt(c, at + Vector3(x, -12.0, 8.0), Vector3(sin(o.phase + i) * 4.0, -19.0, 2.0), i)


## A crooked line of lightning from `from` along `way`.
func _bolt(c: BossCanvas, from: Vector3, way: Vector3, seed: float) -> void:
	var last: Vector3 = from
	for i: int in 3:
		var kink: float = (3.0 if i % 2 == 0 else -3.0) * (1.0 if sin(seed) > 0.0 else -1.0)
		var next: Vector3 = from + way * ((i + 1) / 3.0) + Vector3(kink if i < 2 else 0.0, 0, 0)
		c.limb(last, next, 1.3, 0.9, LIT, true)
		last = next


## A kite that broke its string and has been pleased about it ever since. It was made for a
## festival, with a grin painted on, and nobody has told it that the festival is over.
func _kite(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob + sin(o.phase) * 2.0 + o.raise * 5.0 - o.smash * 7.0
	c.lean = o.lean * 0.7 + o.rush * 7.0
	c.sway = sin(o.phase) * 1.5
	c.disc(Vector2(15.0, 8.0), "1")
	var mid: Vector3 = Vector3(0, 41.0, 0)
	# The tail: a long string of bows that never hangs still.
	var last: Vector3 = mid + Vector3(0, -24.0, -1.0)
	for i: int in 9:
		var t: float = (i + 1) / 9.0
		var wave: float = sin(o.phase + t * 7.0) * (4.0 + t * 7.0)
		var next: Vector3 = Vector3(
			wave, 15.0 - t * 12.0 + o.rush * t * 16.0, -3.0 - t * (22.0 + o.rush * 8.0)
		)
		c.limb(last, next, 0.8, 0.8, "5Aw")
		if i % 2 == 0:
			for side: int in [-1, 1]:
				c.ball(
					next + Vector3(side * 3.0, 0.4, 0),
					Vector3(2.6, 1.8, 1.6),
					[TRIM, GOLD, SAIL][i / 2 % 3]
				)
			c.ball(next, Vector3.ONE * 1.2, "KKb")
		last = next
	# The sail, full of wind: two wedges, red with a blue heart.
	var puff: float = 9.0 + o.cast * 3.0 + sin(o.phase) * 0.8
	var wide: float = 25.0 + o.cast * 2.0
	c.cone(
		mid + Vector3(0, -26.0, 0),
		26.0,
		Vector2(1.0, 1.0),
		Vector2(wide, puff),
		SAIL,
		{"panel": TRIM, "panel_width": 0.5}
	)
	c.cone(
		mid, 19.0, Vector2(wide, puff), Vector2(1.0, 1.0), TRIM, {"panel": SAIL, "panel_width": 0.5}
	)
	# The spars, and a tassel at each corner.
	c.limb(mid + Vector3(0, 20.0, 2.0), mid + Vector3(0, 23.0, 1.0), 1.4, 0.8, WOOD)
	for side: int in [-1, 1]:
		var tip: Vector3 = mid + Vector3(side * wide, 0, 0)
		c.ball(tip, Vector3.ONE * 2.0, GOLD)
		for k: int in 3:
			var flick: Vector3 = Vector3(side * (2.0 + k), -5.0 - k, sin(o.phase + k) * 3.0)
			c.limb(tip, tip + flick, 0.9, 0.5, GOLD)
		# Two ribbons with a hook of bent wire each: it caught things with them, for fun.
		var hand: Vector3 = o.hand(
			side, mid + Vector3(side * 13.0, -8.0, 5.0), Vector3(side * 21.0, 18.0, 10.0), 26.0
		)
		var from: Vector3 = mid + Vector3(side * 13.0, -8.0, 5.0)
		var prior: Vector3 = from
		for k: int in 4:
			var t: float = (k + 1) / 4.0
			var ripple: float = sin(o.phase + t * 5.0) * 2.4 * (1.0 - t)
			var next: Vector3 = from.lerp(hand, t) + Vector3(ripple, ripple, 0)
			c.limb(prior, next, 2.2, 1.9, GOLD)
			prior = next
		for k: int in 4:
			var t: float = PI * k / 3.0
			c.ball(
				hand + Vector3(side * (cos(t) * 3.0 - 3.0), -sin(t) * 4.0 - 1.0, 1.0),
				Vector3.ONE * 1.3,
				"345w"
			)
	# The grin.
	var face: Vector3 = mid + Vector3(0, 1.0, puff + 1.0)
	for side: int in [-1, 1]:
		var eye: Vector3 = face + Vector3(side * 6.4, 2.0, -1.0)
		if o.hurt > 0.0:
			c.box(eye, Vector3(3.0, 0.8, 0.6), "kkk")
		else:
			c.ball(eye, Vector3(3.4, 4.0, 0.9), "5www", true)
			c.ball(eye + Vector3(-side * 0.8, -0.6, 1.4), Vector3(1.4, 1.8, 0.5), "kk")
	var grin: float = 0.8 + o.mouth * 2.6
	for i: int in 9:
		var t: float = (i - 4) / 4.0
		c.ball(
			face + Vector3(t * 9.0, -7.0 + t * t * 4.0, -absf(t) * 2.0),
			Vector3(1.6, grin * (1.2 - t * t * 0.5), 0.8),
			"kk" if o.mouth > 0.3 else "ww"
		)
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 14:
			var t: float = TAU * i / 14.0 + o.phase * 0.6
			c.spark(mid + Vector3(cos(t) * 32.0, sin(t) * 28.0, 6.0), "wzu"[i % 3], 2)


## The wind that folded the Skyfold up, seen from the inside. It is old and it is not cruel. It
## goes from door to door, and every door is shut because of it; what it carries off it means
## to give back, and it has never once found anybody at home.
func _wind(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.8 + o.raise * 3.0
	c.lean = o.lean * 0.6 + o.rush * 4.0
	c.sway = sin(o.phase) * 1.2
	c.disc(Vector2(17.0, 10.0), "1")
	var drop: float = o.smash * 5.0
	# The funnel it stands on, and the coat that turns with it.
	c.cone(
		Vector3(0, 1.0, 0),
		20.0 - drop * 0.5,
		Vector2(6.0, 5.0),
		Vector2(15.0, 11.0),
		"34cu",
		{"folds": 9.0, "phase": o.phase}
	)
	c.cone(
		Vector3(0, 17.0 - drop * 0.5, 0),
		26.0 - drop * 0.5,
		Vector2(19.0, 14.0),
		Vector2(11.0, 8.0),
		"bB3cu",
		{"folds": 8.0, "phase": o.phase * 0.5, "hem": 6.0, "panel": "Bcuw", "panel_width": 0.34}
	)
	# Streaks of it, round and round.
	for ring: int in 4:
		var y: float = 4.0 + ring * 7.0
		var r: float = 10.0 + ring * 4.6
		for i: int in 9:
			var t: float = TAU * i / 26.0 + o.phase + ring * 1.7
			c.ball(
				Vector3(cos(t) * r, y + i * 0.3, sin(t) * r * 0.7), Vector3.ONE * 1.1, "cuw", true
			)
	# What it has picked up on the way and not been able to give back.
	_belongings(c, o)
	var chest: Vector3 = Vector3(0, 45.0 - drop, 0)
	c.ball(chest, Vector3(13.0, 6.4, 8.0), "345w")
	for i: int in 7:
		var t: float = (i - 3) / 3.0
		c.ball(
			chest + Vector3(t * 13.0, 2.0 - absf(t) * 2.0, 3.0 - absf(t) * 4.0),
			Vector3(4.2, 3.6, 4.2),
			"45ww"
		)
	# The eye of it: quite still.
	var calm: float = 2.6 + o.glow * 1.6 + o.cast * 1.0
	c.ball(chest + Vector3(0, -8.0, 9.6), Vector3(calm + 1.6, calm + 1.6, 1.0), GOLD)
	c.ball(chest + Vector3(0, -8.0, 11.0), Vector3(calm, calm, 0.8), "cuw", true)
	# An old face, and a beard that is mostly weather.
	var head: Vector3 = chest + Vector3(0, 12.0 - o.hurt * 2.0, 3.0 + o.thrust * 2.0)
	for lock: int in 9:
		var side: float = (lock - 4) / 4.0
		var last: Vector3 = head + Vector3(side * 5.0, 2.0 - absf(side) * 1.0, -2.0)
		for k: int in 4:
			var t: float = (k + 1) / 4.0
			var wave: float = sin(o.phase + t * 3.0 + lock) * 2.2
			var next: Vector3 = (
				head
				+ Vector3(
					side * (7.0 + t * 15.0) + wave,
					5.0 + t * (6.0 + o.cast * 6.0) * (1.2 - absf(side)) + wave * 0.5,
					-3.0 - t * (9.0 + o.rush * 8.0)
				)
			)
			c.limb(last, next, 3.4 * (1.1 - t * 0.8), 3.4 * (0.9 - t * 0.8), "4uww")
			last = next
	c.ball(head, Vector3(7.0, 7.6, 6.4), "345A")
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 3.0, 0.6, 6.0)
		if o.hurt > 0.0:
			c.box(eye, Vector3(1.8, 0.7, 0.4), "kkk")
		else:
			c.ball(eye, Vector3(1.8, 1.8, 0.7), "cuw" if o.glow == 0.0 else "www", true)
		c.limb(
			eye + Vector3(-side * 2.2, 2.4, 0.8),
			eye + Vector3(side * 3.4, 3.4, -0.4),
			1.4,
			0.9,
			"5ww"
		)
	c.ball(head + Vector3(0, -3.0, 6.2), Vector3(1.6, 1.0 + o.mouth * 2.2, 0.8), "kb")
	for lock: int in 7:
		var side: float = (lock - 3) / 3.0
		var last: Vector3 = head + Vector3(side * 5.0, -4.0 - (1.0 - absf(side)) * 1.6, 4.0)
		for k: int in 3:
			var t: float = (k + 1) / 3.0
			var wave: float = sin(o.phase + t * 2.6 + lock * 0.7) * 2.0
			var next: Vector3 = (
				head
				+ Vector3(side * 5.0 + wave, -6.0 - t * (15.0 - absf(side) * 6.0), 6.0 + t * 3.0)
			)
			c.limb(last, next, 2.8 * (1.1 - t * 0.7), 2.8 * (0.9 - t * 0.7), "45ww")
			last = next
	# Long sleeves of wind, open at the end, and large tired hands.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = chest + Vector3(side * 11.0, 0, 1.0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 23.0, 24.0, 9.0), 27.0)
		var elbow: Vector3 = shoulder.lerp(hand, 0.55) + Vector3(side * 4.0, -2.0, -2.0)
		c.limb(shoulder, elbow, 4.0, 4.4, "bB3c")
		c.limb(elbow, hand, 4.6, 5.6, "B3cu")
		c.ball(hand, Vector3(3.6, 3.2, 3.4), "345A")
		for finger: int in 4:
			var root: Vector3 = hand + Vector3((finger - 1.5) * 2.0, -1.4, 2.0)
			c.limb(root, root + Vector3((finger - 1.5) * 0.8, -4.4, 1.6), 1.1, 0.8, "45A")
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 18:
			var t: float = TAU * i / 18.0 + o.phase
			var r: float = 30.0 + (i % 3) * 3.0
			c.spark(Vector3(cos(t) * r, 36.0 + sin(t) * 25.0, 4.0), "wuc"[i % 3], 1 + i % 2)


## A hat, a door, a letter, a kettle and a boot, going round with it.
func _belongings(c: BossCanvas, o: BossPose) -> void:
	for i: int in 5:
		var t: float = TAU * i / 5.0 + o.phase
		var at: Vector3 = Vector3(cos(t) * 27.0, 14.0 + (i * 7) % 20 + sin(t) * 2.0, sin(t) * 17.0)
		match i:
			0:
				c.ball(at, Vector3(5.0, 1.2, 4.0), "Knmj")
				c.ball(at + Vector3(0, 2.4, 0), Vector3(3.0, 2.8, 2.6), "Knm")
			1:
				c.box(at, Vector3(3.2, 5.6, 0.9), "rRRq")
				c.ball(at + Vector3(2.0, 0, 1.2), Vector3.ONE * 0.8, "zz", true)
			2:
				c.box(at, Vector3(3.2, 2.2, 0.5), "5Aww")
				c.ball(at + Vector3(0, 0, 0.9), Vector3.ONE * 0.9, "RR", true)
			3:
				c.ball(at, Vector3(3.4, 3.0, 3.2), "nmlj")
				c.limb(at + Vector3(2.0, 0, 0), at + Vector3(5.4, 2.6, 0), 1.0, 0.7, "nmlj")
			4:
				c.limb(at + Vector3(0, 3.4, 0), at, 1.9, 1.9, "Knm")
				c.limb(at, at + Vector3(0, -0.6, 3.6), 1.9, 1.5, "Knm")
