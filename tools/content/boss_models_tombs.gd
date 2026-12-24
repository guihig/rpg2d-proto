extends RefCounted
## The Hourglass Tombs' bosses as solids (see boss_canvas.gd for the space they are
## in): the Sunroller, the Glasswright, the Wrapped Captain and the King of Hours.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")
const FRONT: int = HeroPieces.FRONT
const BACK: int = HeroPieces.BACK
const SIDE: int = HeroPieces.SIDE

const GOLD: String = "nyYz"
const CHITIN: String = "KbbBc"
const LINEN: String = "9iaA"
const BONE: String = "0aAw"
const GLASS: String = "Bcuw"
const HOT: String = "RqYzw"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"sunroller":
			_sunroller(c, o)
		&"glasswright":
			_glasswright(c, o)
		&"wrapped_captain":
			_captain(c, o)
		&"king_of_hours":
			_king(c, o)
		_:
			return false
	return true


## A scarab that carries a small sun of amber on its back.
func _sunroller(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.6
	var rear: float = o.raise * 8.0 + o.cast * 4.0
	var back: Vector3 = Vector3(0, 13.0 + rear * 0.3, -6.0)
	# Wing cases, open while it casts, with a gold seam and spots.
	var gap: float = 1.0 + o.cast * 4.0 + o.rush * 2.0
	c.ball(back + Vector3(0, -2, 0), Vector3(12, 8, 14), "KnmY")
	for side: int in [-1, 1]:
		c.ball(back + Vector3(side * (6.0 + gap), 0.5, 0), Vector3(9.0, 11, 15.5), CHITIN)
		for spot: Vector3 in [Vector3(12.5, 5, 4), Vector3(13.0, 4, -5), Vector3(9, 5, -11)]:
			c.ball(
				back + Vector3(side * (spot.x + gap * 0.6), spot.y, spot.z),
				Vector3(1.8, 1.8, 1.8),
				"yYz"
			)
	# The sun it stole, held by three gold claws.
	var sun: Vector3 = back + Vector3(0, 17.0 + o.cast * 4.0, -1.0)
	for i: int in 3:
		var turn: float = TAU * i / 3.0
		var out: Vector3 = Vector3(sin(turn), 0, cos(turn))
		c.limb(back + out * 5.0 + Vector3(0, 8, 0), sun + out * 7.6, 1.8, 1.1, GOLD)
	c.ball(sun, Vector3(8.0, 8.0, 8.0), "yYYzzw" if o.glow > 0.0 else "nyYYz", o.glow > 0.0)
	c.ball(sun + Vector3(-2.4, 2.6, 5.4), Vector3(1.8, 1.6, 1.4), "zw")
	# Neck plate, head, and the forked horn it lowers to charge.
	var low: float = o.rush * 3.0 + o.smash * 4.0
	var plate: Vector3 = Vector3(0, 13.0 + rear - low * 0.5, 8.0)
	c.ball(plate, Vector3(12.0, 8.5, 7.5), CHITIN)
	c.limb(plate + Vector3(-9, 4.6, 3), plate + Vector3(9, 4.6, 3), 1.3, 1.3, GOLD)
	var head: Vector3 = Vector3(0, 9.5 + rear - low, 15.0 + o.thrust * 2.0 + o.smash * 2.0)
	c.ball(head, Vector3(7.0, 5.4, 5.6), CHITIN)
	var horn: Vector3 = head + Vector3(0, 9.0 - low * 1.6, 7.0 + low * 0.8)
	c.limb(head + Vector3(0, 3, 2), horn, 2.6, 1.9, GOLD)
	for side: int in [-1, 1]:
		c.limb(horn, horn + Vector3(side * 5.0, 5.0 - low * 0.4, 2.0), 1.8, 0.8, GOLD)
		var eye: Vector3 = head + Vector3(side * 5.4, 1.0, 3.0)
		c.ball(eye, Vector3(2.0, 1.9, 2.0), "Rqz" if o.hurt == 0.0 else "K")
		var jaw: Vector3 = head + Vector3(side * (3.0 + o.mouth * 2.0), -3.0, 4.6)
		c.limb(jaw, jaw + Vector3(-side * 1.6, -1.6, 4.0), 1.5, 0.8, "nyY")
		for i: int in 3:
			var hip: Vector3 = Vector3(side * 9.0, 9.0 + rear * [0.8, 0.3, 0.0][i], [7, -3, -12][i])
			var foot: Vector3 = Vector3(side * [15.0, 21.0, 18.0][i], 0.6, [16.0, -1.0, -17.0][i])
			foot += o.foot(side if i % 2 == 0 else -side) * 0.8
			if i == 0:
				foot = foot.lerp(Vector3(side * 13.0, 26.0, 18.0), maxf(o.raise, o.cast * 0.8))
				foot = foot.lerp(Vector3(side * 6.0, 1.0, 26.0), maxf(o.smash, o.thrust))
			var knee: Vector3 = (hip + foot) * 0.5 + Vector3(side * 4.0, 7.0, 0)
			c.limb(hip, knee, 2.4, 1.9, "K1bB")
			c.limb(knee, foot, 1.9, 0.9, "K1bB")
			c.ball(knee, Vector3(2.0, 2.0, 2.0), "yYz")
	if o.glow > 0.0:
		_grains(c, o, 22.0, 8, 34.0)


## A master of glass who burned away and kept working.
func _glasswright(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 1.4 + 2.0
	c.lean = o.lean
	c.sway = sin(o.phase) * 0.8
	c.cone(
		Vector3(0, 3, 0),
		26.0,
		Vector2(11.5, 9.5),
		Vector2(7, 5.6),
		"K667",
		{"folds": 7.0, "phase": o.phase, "hem": 6.0, "panel": "nmll", "panel_width": 0.75}
	)
	c.ball(Vector3(0, 33, 0), Vector3(9.5, 7.6, 6.6), "K667")
	c.box(Vector3(0, 30, 5.8), Vector3(5.6, 5.6, 1.0), "nmlj")
	c.limb(Vector3(-7, 25, 6), Vector3(7, 25, 6), 1.2, 1.2, "nyY")
	# Hood, and a face blown out of glass with a fire behind it.
	var head: Vector3 = Vector3(0, 45.0 - o.hurt * 2.0, 1.0)
	c.ball(head + Vector3(0, 0.6, -1.0), Vector3(8.0, 8.4, 7.6), "K667")
	c.ball(head + Vector3(0, -0.8, 2.6), Vector3(5.8, 6.4, 5.4), "k")
	c.ball(head + Vector3(0, -0.8, 3.6), Vector3(4.8, 5.6, 4.8), "Bccu")
	for side: int in [-1, 1]:
		if o.hurt == 0.0:
			c.ball(head + Vector3(side * 2.1, 0.2, 7.8), Vector3(1.5, 1.2, 1.0), "Yzw", true)
		else:
			c.ball(head + Vector3(side * 2.1, 0.2, 7.8), Vector3(1.3, 0.6, 1.0), "K")
	c.ball(head + Vector3(0, -3.6, 7.0), Vector3(1.4, 0.6 + o.mouth * 1.3, 1.0), "Kr")
	# A crown of shards floats over the hood.
	for i: int in 7:
		var turn: float = TAU * i / 7.0 + o.phase / 7.0
		var out: Vector3 = Vector3(sin(turn), 0, cos(turn))
		var from: Vector3 = head + out * 8.5 + Vector3(0, 8.0 + o.cast * 2.0, 0)
		c.limb(from, from + out * 1.5 + Vector3(0, 6.5 + (i % 2) * 2.0, 0), 1.9, 0.7, GLASS)
	# Sleeves: the left one hangs empty-handed, the right one holds the pipe.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 9.0, 36, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 14.0, 22, 6), 12.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, -2.0, -1.0)
		c.limb(shoulder, elbow, 3.8, 3.6, "K667")
		c.limb(elbow, hand, 3.6, 4.6, "K667")
		c.ball(hand, Vector3(2.6, 2.6, 2.6), "fdDS")
		if side > 0:
			for i: int in 4:
				var turn: float = TAU * i / 4.0 + o.phase
				var at: Vector3 = hand + Vector3(sin(turn) * 5.0, 5.0 + i, cos(turn) * 4.0)
				c.limb(at, at + Vector3(0, 3.4, 0), 1.1, 0.5, GLASS)
			continue
		var way: Vector3 = Vector3(-0.15, 0.95, 0.25)
		way = way.lerp(Vector3(-0.1, -0.15, 1.0), maxf(o.smash, o.thrust)).normalized()
		c.limb(hand - way * 7.0, hand + way * 12.0, 1.1, 1.1, "1234")
		var bulb: Vector3 = hand + way * 16.0
		var size: float = 5.0 + o.cast * 1.6 + o.raise
		c.ball(bulb, Vector3(size, size, size), HOT, true)
		c.ball(bulb + Vector3(-1.6, 1.8, size * 0.7), Vector3(1.4, 1.2, 1.0), "w")
	if o.glow > 0.0:
		for i: int in 9:
			var turn: float = TAU * i / 9.0 + o.phase / 9.0
			var up: float = 6.0 + fmod(i * 11.0 + o.phase * 4.0, 34.0)
			c.spark(Vector3(sin(turn) * 21.0, up, cos(turn) * 14.0), "z" if i % 3 else "u", 2)


## Captain of the king's guard, still at his post under forty yards of linen.
func _captain(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 5.5, 2.4, -side * 2.0) + o.foot(side)
		var hip: Vector3 = Vector3(side * 4.4, 19, 0)
		c.limb(hip, foot + Vector3(0, 2, 0), 4.4, 3.6, LINEN)
		for i: int in 4:
			var at: Vector3 = hip.lerp(foot, 0.3 + i * 0.18)
			c.limb(at + Vector3(-3.6, 0, 1.6), at + Vector3(3.6, -1.0, 1.6), 0.8, 0.8, "89i")
		c.ball(foot + Vector3(0, -0.6, 1.6), Vector3(3.6, 2.2, 5.0), "nmmy")
	# Kilt of gold and blue scales over the wrappings.
	c.cone(
		Vector3(0, 13, 0),
		11.0,
		Vector2(10.5, 8.0),
		Vector2(7.6, 5.8),
		"bBBc",
		{"folds": 12.0, "panel": "nyYz", "panel_width": 0.35}
	)
	c.cone(Vector3(0, 23, 0), 2.8, Vector2(8.4, 6.6), Vector2(8.4, 6.6), GOLD)
	c.ball(Vector3(0, 31, 0), Vector3(10.5, 8.6, 6.8), LINEN)
	for i: int in 4:
		var y: float = 26.0 + i * 2.6
		c.limb(Vector3(-7, y, 5.2), Vector3(7, y + 2.0, 5.2), 0.8, 0.8, "89i")
		c.limb(Vector3(-7, y + 2.0, -5.4), Vector3(7, y, -5.4), 0.8, 0.8, "89i")
	for i: int in 9:
		var turn: float = (i - 4) * 0.36
		c.ball(Vector3(sin(turn) * 9.4, 37.0 - cos(turn) * 2.6, 5.4), Vector3(1.9, 2.2, 1.9), "yYz")
	# Striped helm cloth, a gold brow and two lights behind the wrappings.
	var head: Vector3 = Vector3(0, 45.0 - o.hurt * 2.0, 1.4)
	c.ball(head, Vector3(6.4, 7.0, 6.4), LINEN)
	c.ball(head + Vector3(0, 2.4, -1.4), Vector3(7.8, 6.6, 6.8), "bBBc")
	for side: int in [-1, 1]:
		for i: int in 4:
			c.ball(
				head + Vector3(side * (7.4 + i * 0.5), 1.0 - i * 3.0, 0.4),
				Vector3(2.4, 1.9, 3.0),
				"yYz" if i % 2 else "bBc"
			)
	c.limb(head + Vector3(-5.6, 4.0, 4.8), head + Vector3(5.6, 4.0, 4.8), 1.2, 1.2, GOLD)
	c.limb(head + Vector3(0, 4.4, 6.0), head + Vector3(0, 9.0, 7.4), 1.4, 1.0, "yYzT")
	c.limb(head + Vector3(-4.4, 0.2, 5.8), head + Vector3(4.4, 0.2, 5.8), 1.5, 1.5, "k")
	for side: int in [-1, 1]:
		if o.hurt == 0.0:
			c.ball(head + Vector3(side * 2.3, 0.2, 7.0), Vector3(1.3, 1.1, 1.0), "Tuw", true)
	c.limb(head + Vector3(-4, -3.4, 5.4), head + Vector3(4, -2.4, 5.6), 0.7, 0.7, "89i")
	# Loose ends of linen trail behind him.
	for side: int in [-1, 1]:
		var from: Vector3 = Vector3(side * 6.0, 36, -6.0)
		var flap: float = sin(o.phase + side) * 2.5
		var mid: Vector3 = from + Vector3(side * 3.0 + flap * 0.4, -9.0, -5.0 - o.rush * 6.0)
		c.limb(from, mid, 1.6, 1.4, LINEN)
		c.limb(mid, mid + Vector3(flap, -8.0 + o.rush * 7.0, -3.0 - o.rush * 4.0), 1.4, 0.8, LINEN)
		var shoulder: Vector3 = Vector3(side * 11.0, 35, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 15.0, 20, 4), 15.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, -1.0, -2.0)
		c.ball(shoulder, Vector3(4.6, 4.2, 4.6), GOLD)
		c.limb(shoulder, elbow, 3.4, 3.0, LINEN)
		c.limb(elbow, hand, 3.0, 2.8, LINEN)
		c.ball(elbow.lerp(hand, 0.7), Vector3(3.4, 2.0, 3.4), GOLD)
		c.ball(hand, Vector3(2.9, 2.9, 2.9), "9ia")
		if side < 0:
			_sickle_sword(c, o, hand)
	if o.glow > 0.0:
		_grains(c, o, 19.0, 8, 40.0)


## A sword that runs straight and then bends like the new moon.
func _sickle_sword(c: BossCanvas, o: BossPose, hand: Vector3) -> void:
	var way: Vector3 = Vector3(-0.25, 0.75, 0.6)
	way = way.lerp(Vector3(0.1, 0.9, -0.4), o.raise)
	way = way.lerp(Vector3(0.2, -0.2, 1.0), maxf(o.smash, maxf(o.thrust, o.rush * 0.7)))
	way = way.normalized()
	var edge: Vector3 = Vector3(-0.6, 0.0, 0.8) if way.y > 0.4 else Vector3(-1.0, 0.0, 0.1)
	c.limb(hand - way * 4.0, hand + way * 3.0, 1.4, 1.4, "nmY")
	var last: Vector3 = hand + way * 3.0
	for i: int in range(1, 9):
		var t: float = i / 8.0
		var bend: float = sin(maxf(0.0, t - 0.3) / 0.7 * PI) * 5.0
		var at: Vector3 = hand + way * (3.0 + t * 15.0) + edge * bend
		c.limb(last, at, 1.5 + sin(t * PI) * 0.8, 1.5 + sin(t * PI) * 0.7, "345w")
		last = at


## The last king, buried with all the time he had left.
func _king(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 1.5 + 2.0
	c.lean = o.lean * 0.8
	# Robes that end in running sand.
	c.cone(
		Vector3(0, 6, 0),
		24.0,
		Vector2(13, 10),
		Vector2(8, 6),
		"KppPv",
		{"folds": 9.0, "phase": o.phase, "hem": 8.0, "panel": "nyYz", "panel_width": 0.2}
	)
	for i: int in 7:
		var turn: float = TAU * i / 7.0
		var at: Vector3 = Vector3(sin(turn) * 8.0, 8.0, cos(turn) * 6.0)
		c.limb(at, Vector3(at.x * 0.7, 1.0, at.z * 0.7), 1.6, 0.8, "9YYz")
	c.ball(Vector3(0, 1.4, 0), Vector3(11.0, 2.0, 8.0), "9yYz")
	# Ribs, and in them the hourglass that runs instead of a heart.
	c.ball(Vector3(0, 33, -2.0), Vector3(10.5, 8.6, 5.0), "KppP")
	for side: int in [-1, 1]:
		for i: int in 3:
			var y: float = 29.0 + i * 4.0
			c.limb(Vector3(side * 9.6, y, -1.0), Vector3(side * 5.4, y - 1.0, 6.4), 1.3, 0.9, BONE)
	var glass: Vector3 = Vector3(0, 33, 5.0)
	c.ball(glass + Vector3(0, 3.4, 0), Vector3(4.2, 3.8, 3.8), "yYzzw", true)
	c.ball(
		glass + Vector3(0, -3.6, 0),
		Vector3(4.2, 3.8, 3.8),
		"Bcuw" if o.glow == 0.0 else "Yzzw",
		true
	)
	c.limb(glass + Vector3(0, 1, 2.2), glass + Vector3(0, -5.0, 2.8), 0.8, 1.2, "zw")
	for y: float in [-7.6, 7.6]:
		c.box(glass + Vector3(0, y, 0), Vector3(5.2, 1.1, 4.0), GOLD)
	# Mantle of gold plates.
	for side: int in [-1, 1]:
		c.ball(Vector3(side * 10.5, 39, -1), Vector3(6.4, 4.0, 5.6), GOLD)
		c.ball(Vector3(side * 13.5, 37.5, -1), Vector3(4.6, 3.4, 4.6), "KppP")
	# The sundial behind his head: twelve hours, the hand of one moving.
	var head: Vector3 = Vector3(0, 48.0 - o.hurt * 2.0, 2.0 + o.thrust)
	var dial: Vector3 = Vector3(0, 48.0, -4.5)
	for i: int in 36:
		var turn: float = TAU * i / 36.0
		c.ball(dial + Vector3(sin(turn) * 12.4, cos(turn) * 12.4, 0), Vector3(1.5, 1.5, 1.2), "yYz")
	for i: int in 12:
		var turn: float = TAU * i / 12.0
		var out: Vector3 = Vector3(sin(turn), cos(turn), 0)
		c.limb(dial + out * 13.0, dial + out * (15.2 + int(i % 3 == 0) * 1.2), 1.1, 0.7, GOLD)
	var now: float = o.phase + PI
	c.limb(dial, dial + Vector3(sin(now), cos(now), 0) * 11.0, 1.1, 0.7, "Yzw")
	# A crowned skull.
	c.limb(Vector3(0, 39, -1), head, 2.4, 2.2, BONE)
	c.ball(head, Vector3(6.0, 6.2, 5.8), BONE)
	c.ball(head + Vector3(0, -4.6 - o.mouth * 2.0, 2.0), Vector3(3.8, 2.4, 3.8), BONE)
	c.ball(head + Vector3(0, -3.4, 3.4), Vector3(3.0, 0.6 + o.mouth * 1.4, 3.0), "k")
	for side: int in [-1, 1]:
		c.ball(head + Vector3(side * 2.4, 0.2, 4.0), Vector3(1.9, 2.0, 2.0), "k")
		if o.hurt == 0.0:
			c.ball(head + Vector3(side * 2.4, 0.2, 5.4), Vector3(1.0, 1.0, 1.0), "zw", true)
	for i: int in 9:
		var turn: float = TAU * i / 9.0
		var out: Vector3 = Vector3(sin(turn) * 5.6, 4.0, cos(turn) * 5.4)
		c.limb(head + out, head + out + Vector3(0, 3.0 + int(i % 3 == 0) * 2.0, 0), 1.5, 0.7, GOLD)
	# Bone arms; the right hand holds the hand of a great clock.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 12.0, 37, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 17.0, 24, 6), 10.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, -3.0, -2.0)
		c.limb(shoulder, elbow, 3.6, 4.2, "KppP")
		c.limb(elbow, hand, 2.0, 1.7, BONE)
		c.ball(hand, Vector3(2.6, 2.4, 2.6), BONE)
		if side > 0:
			if o.glow > 0.0 or o.thrust > 0.5:
				c.ball(hand + Vector3(0, 5, 2), Vector3(3.4, 3.4, 3.4), "Yzw", true)
			continue
		var way: Vector3 = Vector3(-0.1, 1.0, 0.15)
		way = way.lerp(Vector3(0.25, 0.9, -0.3), o.raise)
		way = way.lerp(Vector3(0.35, -0.25, 1.0), maxf(o.smash, maxf(o.thrust, o.rush)))
		way = way.normalized()
		var tip: Vector3 = hand + way * 14.0
		c.limb(hand - way * 14.0, tip, 1.2, 1.2, "nyY")
		for i: int in 8:
			var turn: float = TAU * i / 8.0
			c.ball(
				hand + way * 10.0 + Vector3(sin(turn) * 3.4, cos(turn) * 3.4, 0),
				Vector3(1.1, 1.1, 1.1),
				"yYz"
			)
		c.limb(tip, tip + way * 7.0, 2.6, 0.7, "Yzzw")
	if o.glow > 0.0:
		_grains(c, o, 24.0, 12, 52.0)


## Golden sand that runs upward around a caster.
func _grains(c: BossCanvas, o: BossPose, wide: float, count: int, tall: float) -> void:
	for i: int in count:
		var turn: float = TAU * i / count + o.phase / count
		var up: float = 4.0 + fmod(i * 13.0 + o.phase * 5.0, tall)
		c.spark(Vector3(sin(turn) * wide, up, cos(turn) * wide * 0.7), "z" if i % 2 else "Y", 2)
