extends RefCounted
## The Crownless Hall's bosses as solids (see boss_canvas.gd for the space they are in):
## Master Sippet, the Herald of Nobody, the Family Portrait and Nobody the First.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const GOLD: String = "yYYz"
const GILT: String = "nyYzw"
const VIOLET: String = "KpPv"
const VELVET: String = "krRq"
const SKIN: String = "dDSa"
const LINEN: String = "45ww"
const STEEL: String = "2345w"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"master_sippet":
			_sippet(c, o)
		&"herald_of_nobody":
			_herald(c, o)
		&"family_portrait":
			_portrait(c, o)
		&"nobody_first":
			_nobody(c, o)
		_:
			return false
	return true


## The king's taster. The king never came, so he has had to taste all of it.
func _sippet(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.8
	c.lean = o.lean * 0.7
	c.turn = 0.3
	var full: float = 1.0 + sin(o.phase) * 0.012 + o.cast * 0.05
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 9.0, 2.0, 1) + o.foot(side)
		c.limb(Vector3(side * 9.0, 14, 0), foot + Vector3(0, 3, 0), 4.8, 3.6, LINEN)
		c.ball(foot + Vector3(0, 0, 2.4), Vector3(4.4, 2.6, 6.0), "K12")
		c.ball(foot + Vector3(0, 1.2, 7.4), Vector3(1.6, 1.4, 1.0), GOLD)
	# All waistcoat.
	c.ball(Vector3(0, 23, 0), Vector3(21.0 * full, 16.4 * full, 17.0 * full), "gGGh")
	c.ball(Vector3(0, 21.6, 4.4), Vector3(15.6 * full, 14.4 * full, 14.0 * full), LINEN)
	# A napkin's worth of evidence.
	for stain: Array in [
		[-6, 25, 2.4, "rR"], [5, 19, 2.8, "nm"], [1, 28, 1.8, "yY"], [-4, 15, 2, "R"]
	]:
		c.ball(Vector3(stain[0], stain[1], 16.8), Vector3(stain[2], stain[2] * 0.8, 1.8), stain[3])
	for i: int in 3:
		for side: int in [-1, 1]:
			c.ball(Vector3(side * 13.6, 27.0 - i * 5.4, 11.4), Vector3(1.3, 1.3, 1.2), GOLD)
	c.ball(Vector3(0, 37, 1), Vector3(12.6, 5.0, 9.4), "gGGh")
	# A ruff like a serving plate, and the head on it.
	c.ball(Vector3(0, 40, 2), Vector3(13.4, 2.6, 11.4), LINEN)
	var head: Vector3 = Vector3(0, 48.0 - o.hurt * 2.0, 3.0 + o.thrust * 2.0)
	c.ball(head, Vector3(9.6, 8.6, 8.2), SKIN)
	for side: int in [-1, 1]:
		c.ball(head + Vector3(side * 6.4, -3.0, 3.6), Vector3(4.4, 3.8, 3.6), "DSqS")
		var eye: Vector3 = head + Vector3(side * 3.6, 2.4, 7.2)
		c.ball(eye, Vector3(1.7, 1.9 if o.hurt == 0.0 else 0.6, 1.0), "wh" if o.glow > 0.0 else "k")
		c.limb(
			eye + Vector3(-side * 1.8, 3.0, 0), eye + Vector3(side * 2.6, 3.8, -1), 0.9, 0.7, "nm"
		)
	c.ball(head + Vector3(0, -0.2, 8.4), Vector3(2.0, 1.8, 1.8), "Dq")
	c.ball(
		head + Vector3(0, -4.8 - o.mouth * 1.4, 6.8), Vector3(4.8, 1.0 + o.mouth * 4.0, 2.4), "krR"
	)
	if o.glow > 0.0:
		c.ball(head + Vector3(0, -5.6, 8.0), Vector3(3.0, 1.8, 1.8), "GhH", true)
	# A chef's hat that has slipped, on a wig that has slipped the other way.
	c.ball(head + Vector3(0, 5.8, -1), Vector3(9.8, 4.2, 8.2), LINEN)
	for i: int in 5:
		var turn: float = TAU * i / 5.0
		c.ball(
			head + Vector3(2.0 + sin(turn) * 5.0, 13.4, -1.0 + cos(turn) * 4.0),
			Vector3(4.6, 4.8, 4.4),
			LINEN
		)
	c.cone(head + Vector3(1.0, 7, -1), 5.0, Vector2(7.0, 6.0), Vector2(6.8, 6.0), VIOLET)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 16.0, 34, 1)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 23.0, 21, 9), 14.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, 0, -2)
		c.limb(shoulder, elbow, 5.4, 4.6, "gGGh")
		c.limb(elbow, hand, 4.6, 4.0, LINEN)
		c.ball(hand, Vector3(3.8, 3.6, 3.8), SKIN)
		if side < 0:
			_fork(c, o, hand)
			continue
		# The cup, never empty: whatever it is, it is green.
		var up: Vector3 = hand + Vector3(0, 3.4, 3.0)
		c.limb(hand + Vector3(0, -3, 3), up, 1.2, 1.2, GOLD)
		c.cone(up, 6.4, Vector2(3.0, 3.0), Vector2(5.4, 5.4), GILT)
		c.ball(up + Vector3(0, 6.4, 0), Vector3(4.8, 1.4, 4.8), "GhH", o.glow > 0.0)
	if o.glow > 0.0:
		_motes(c, o, 27.0, 11, "h", "H")


## A carving fork that would do for an ox.
func _fork(c: BossCanvas, o: BossPose, hand: Vector3) -> void:
	var way: Vector3 = Vector3(-0.1, 1.0, 0.1)
	way = way.lerp(Vector3(0.12, -0.1, 1.0), maxf(o.smash, o.thrust))
	way = way.lerp(Vector3(0.0, 0.2, 1.0), o.rush)
	way = way.lerp(Vector3(0.5, 0.7, 0.2), maxf(o.raise, o.cast)).normalized()
	var top: Vector3 = hand + way * 16.0
	c.limb(hand - way * 13.0, hand + way * 4.0, 1.8, 1.8, "nmlj")
	c.limb(hand + way * 4.0, top, 1.4, 1.4, STEEL)
	c.limb(top + Vector3(-5, 0, 0), top + Vector3(5, 0, 0), 1.4, 1.4, STEEL)
	for i: int in 3:
		var root: Vector3 = top + Vector3((i - 1) * 5.0, 0, 0)
		c.limb(root, root + way * 12.0, 1.4, 0.5, STEEL)


## He announces whoever comes in. For a hundred years, that has been nobody.
func _herald(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 1.2
	c.lean = o.lean
	c.turn = 0.25
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 4.4, 1.8, 0) + o.foot(side)
		c.limb(
			Vector3(side * 3.6, 22, 0),
			foot + Vector3(0, 2, 0),
			2.6,
			2.0,
			"45w" if side < 0 else "rRq"
		)
		c.ball(foot + Vector3(0, 0, 3), Vector3(2.4, 1.8, 5.6), "K1")
		c.ball(foot + Vector3(0, 2.0, 8.4), Vector3(1.2, 1.4, 1.2), GOLD)
	# A tabard stiff as a board, a crown sewn on it with nothing under the crown.
	c.cone(
		Vector3(0, 15, 0),
		23.0,
		Vector2(11.4, 6.6),
		Vector2(8.4, 4.8),
		VIOLET,
		{"panel": "rRRq", "panel_width": 0.62, "folds": 3.0, "phase": o.phase * 0.2}
	)
	c.limb(Vector3(-10.4, 16.4, 4), Vector3(10.4, 16.4, 4), 1.2, 1.2, GOLD)
	c.ball(Vector3(0, 38, 0), Vector3(9.4, 4.0, 5.6), VIOLET)
	c.stamp(
		["z..z..z", "zz.z.zz", "zzzzzzz", "YYYYYYY"] as Array[String],
		Vector3(0, 29, 7.0),
		[BossCanvas.FRONT, BossCanvas.BACK] as Array[int],
		9.0
	)
	# A long neck, a small face, cheeks full of the next announcement.
	c.limb(Vector3(0, 38, 1), Vector3(0, 46, 2), 2.6, 2.4, "dDS")
	c.ball(Vector3(0, 41.4, 1.4), Vector3(7.4, 1.8, 6.4), LINEN)
	var head: Vector3 = Vector3(0, 50.0 - o.hurt * 2.0, 3.0 + o.thrust * 2.0)
	c.ball(head, Vector3(6.0, 6.8, 5.8), "9aAw")
	var puff: float = 2.0 + o.cast * 1.8 + o.raise * 1.2
	for side: int in [-1, 1]:
		c.ball(head + Vector3(side * 3.8, -2.6, 3.0), Vector3(puff, puff, puff), "aEq")
		c.ball(
			head + Vector3(side * 2.5, 1.0, 5.2),
			Vector3(1.2, 1.4 if o.hurt == 0.0 else 0.5, 0.9),
			"v" if o.glow > 0.0 else "k",
			o.glow > 0.0
		)
	c.ball(head + Vector3(0, -4.4, 5.4), Vector3(1.5, 1.0 + o.mouth * 1.4, 1.0), "kr")
	c.ball(head + Vector3(0, 5.0, -0.6), Vector3(7.0, 3.6, 6.4), LINEN)
	c.ball(head + Vector3(0, 7.4, 0), Vector3(10.6, 1.8, 7.6), VIOLET)
	c.ball(head + Vector3(0, 9.6, -0.4), Vector3(6.6, 3.0, 5.4), VIOLET)
	for i: int in 3:
		var sway: float = sin(o.phase + i) * 1.0
		c.limb(
			head + Vector3(5.0, 9.0, -1.0 - i),
			head + Vector3(13.0 + sway + i, 15.0 - i * 3.4, -5.0 - i),
			2.2,
			0.8,
			"cuw"
		)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 8.8, 37, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 14.0, 26, 8), 15.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 3.4, -2.0, -1.4)
		c.ball(shoulder, Vector3(4.4, 4.0, 4.4), "rRRq")
		c.limb(shoulder, elbow, 3.0, 2.4, VIOLET)
		c.limb(elbow, hand, 2.4, 2.2, VIOLET)
		c.ball(hand, Vector3(2.4, 2.4, 2.4), LINEN)
		if side < 0:
			_trumpet(c, o, hand)
			continue
		# The guest list, down to the floor, blank.
		var last: Vector3 = hand + Vector3(0, 2, 3)
		c.limb(last + Vector3(-4, 0, 0), last + Vector3(4, 0, 0), 1.6, 1.6, "iaA")
		for i: int in 6:
			var at: Vector3 = hand + Vector3(sin(o.phase + i * 0.7) * 0.8, -1.4 - i * 3.0, 3)
			if at.y < 1.6:
				break
			c.box(at, Vector3(3.6, 1.7, 0.6), "aAw")


## Straight, and longer than he is. It points where he is about to be loud.
func _trumpet(c: BossCanvas, o: BossPose, hand: Vector3) -> void:
	var way: Vector3 = Vector3(-0.28, 0.94, 0.1)
	way = way.lerp(Vector3(0.1, 0.12, 1.0), maxf(maxf(o.smash, o.thrust), o.cast * 0.4))
	way = way.lerp(Vector3(0.0, 0.1, 1.0), o.rush)
	way = way.lerp(Vector3(0.5, 0.5, 0.5), o.raise).normalized()
	var bell: Vector3 = hand + way * 16.0
	c.limb(hand - way * 12.0, bell, 1.0, 1.5, GILT)
	c.ball(hand - way * 12.0, Vector3(1.9, 1.9, 1.9), GILT)
	c.ball(hand + way * 8.0, Vector3(2.0, 2.0, 2.0), GILT)
	c.limb(bell, bell + way * 7.0, 1.8, 5.8, GILT)
	c.ball(bell + way * 8.6, Vector3(4.2, 4.2, 4.2), "vw" if o.glow > 0.0 else "ny", o.glow > 0.0)
	for row: int in 4:
		var from: Vector3 = hand + way * (5.0 + row * 2.6)
		var wave: float = sin(o.phase + row * 0.5) * 1.0
		c.limb(from, from + Vector3(wave, -10.0 + row % 2 * 2.0, -0.6), 1.5, 1.2, "pPv")
	if o.glow > 0.0:
		_motes(c, o, 21.0, 10, "v", "w")


## Four generations in one frame. They have never agreed on a likeness.
func _portrait(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.8 + o.raise * 1.6
	c.lean = o.lean * 1.4
	c.turn = 0.7
	for side: int in [-1, 1]:
		for back: int in [0, 1]:
			var foot: Vector3 = Vector3(side * 15.0, 1.6, 6.0 - back * 11.0)
			foot += o.foot(side if back else -side) * 0.8
			c.limb(Vector3(side * 13.0, 13, 0), foot + Vector3(side * 2.0, 4, 0), 2.8, 2.2, GILT)
			c.ball(foot, Vector3(3.6, 2.4, 3.8), GILT)
	# Canvas: dark, deep, further back than the wall it hung on.
	c.box(Vector3(0, 33, -1.4), Vector3(18.6, 21.0, 1.6), "Kpp")
	c.box(Vector3(0, 33, -3.6), Vector3(18.0, 20.4, 0.6), "nm")
	# The frame: rails, corner scrolls, a crest with the crown broken off.
	for side: int in [-1, 1]:
		c.limb(Vector3(side * 19.0, 12, 0), Vector3(side * 19.0, 54, 0), 3.2, 3.2, GILT)
		c.limb(Vector3(-19, 33 + side * 21.0, 0), Vector3(19, 33 + side * 21.0, 0), 3.2, 3.2, GILT)
		for top: int in [-1, 1]:
			c.ball(Vector3(side * 19.6, 33 + top * 21.6, 0.6), Vector3(5.0, 4.6, 4.0), GILT)
		for i: int in 4:
			c.ball(Vector3(side * 19.0, 20.0 + i * 8.4, 3.0), Vector3(1.6, 1.8, 1.2), "rRq")
	c.ball(Vector3(0, 57, 0), Vector3(7.0, 4.0, 3.2), GILT)
	c.limb(Vector3(-4, 59, 0), Vector3(-5, 64, 0), 1.6, 0.6, GILT)
	c.limb(Vector3(1, 60, 0), Vector3(3, 62, 0), 1.6, 1.0, GILT)
	# The family. The one in the middle leans out; the others wait their turn.
	var out: float = 2.4 + o.thrust * 6.0 + o.cast * 3.0 + o.smash * 4.0 + o.raise * 2.0
	for kin: Array in [[-10.4, 38, "gGh", "nm"], [10.6, 39, "bBc", "45w"], [0, 49, "K12", "9ia"]]:
		var at: Vector3 = Vector3(kin[0], kin[1] + sin(o.phase + kin[0]) * 0.6, 1.4)
		c.ball(at + Vector3(0, -8.0, 0), Vector3(6.8, 5.6, 2.2), kin[2])
		c.ball(at, Vector3(3.8, 4.4, 2.6), "dDSe")
		c.ball(at + Vector3(0, 3.0, 0.2), Vector3(4.2, 2.4, 2.6), kin[3])
		for side: int in [-1, 1]:
			c.ball(at + Vector3(side * 1.5, 0.2, 2.6), Vector3(0.7, 0.9, 0.6), "k")
	var body: Vector3 = Vector3(0, 21, 1.4 + out)
	c.ball(body, Vector3(11.0, 8.6, 4.0 + out * 0.5), VELVET)
	c.ball(body + Vector3(0, 7.4, 0.6), Vector3(8.4, 2.6, 4.4), LINEN)
	c.ball(body + Vector3(0, -1, 4.0 + out * 0.4), Vector3(2.2, 2.4, 1.4), "yYz")
	var head: Vector3 = body + Vector3(0, 13.4 - o.hurt * 2.0, 1.6 + out * 0.3)
	c.ball(head, Vector3(6.0, 6.8, 5.2), "dDSe")
	c.ball(head + Vector3(0, 4.8, -1), Vector3(6.8, 3.8, 5.0), "nmF")
	for side: int in [-1, 1]:
		c.limb(
			head + Vector3(side * 6.0, 4, -0.6), head + Vector3(side * 7.0, -5, 0), 2.0, 1.4, "nmF"
		)
		c.ball(
			head + Vector3(side * 2.4, 0.6, 4.8),
			Vector3(1.3, 1.4 if o.hurt == 0.0 else 0.5, 0.9),
			"qz" if o.glow > 0.0 else "k",
			o.glow > 0.0
		)
	c.ball(head + Vector3(0, -3.8, 4.6), Vector3(2.4, 0.7 + o.mouth * 2.6, 1.0), "kr")
	# Cracked varnish.
	for crack: Array in [[-15, 47, -9, 41], [9, 25, 15, 18], [-14, 24, -10, 17], [12, 50, 7, 45]]:
		c.limb(Vector3(crack[0], crack[1], 1.2), Vector3(crack[2], crack[3], 1.2), 0.4, 0.4, "a")
	for side: int in [-1, 1]:
		var shoulder: Vector3 = body + Vector3(side * 9.6, 3.6, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 21.0, 17, 10.0 + out * 0.4), 14.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 2.0, -2.0, 1)
		c.limb(shoulder, elbow, 3.8, 3.4, VELVET)
		c.limb(elbow, hand, 3.4, 3.2, VELVET)
		c.ball(hand - (hand - elbow).normalized() * 1.6, Vector3(3.8, 3.2, 3.8), LINEN)
		c.ball(hand, Vector3(2.8, 2.8, 2.8), "dDSe")
		if side < 0:
			# It has the painter's brush. Nobody remembers seeing the painter leave.
			var way: Vector3 = Vector3(-0.2, 0.9, 0.3)
			way = way.lerp(Vector3(0.1, 0.0, 1.0), maxf(o.smash, o.thrust)).normalized()
			c.limb(hand - way * 7.0, hand + way * 10.0, 1.1, 1.1, "nmlj")
			c.limb(hand + way * 10.0, hand + way * 13.0, 1.8, 2.0, STEEL)
			c.limb(hand + way * 13.0, hand + way * 19.0, 2.6, 0.6, "rRqz", o.glow > 0.0)
	if o.glow > 0.0:
		_motes(c, o, 26.0, 12, "q", "z")


## The chair was empty and nobody sat in it. So Nobody is king.
func _nobody(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5
	c.lean = o.lean * 0.5
	c.turn = 0.35
	var rise: float = o.raise * 3.0 + o.cast * 4.0 - o.smash * 4.0 - o.hurt * 2.0
	# The throne walks, on four gilded feet, and it is in no hurry.
	for side: int in [-1, 1]:
		for back: int in [0, 1]:
			var foot: Vector3 = Vector3(side * 15.0, 2.0, 9.0 - back * 19.0)
			foot += o.foot(side if back else -side) * 0.6
			c.limb(Vector3(side * 13.6, 14, foot.z * 0.8), foot, 3.4, 2.8, GILT)
			c.ball(foot, Vector3(4.2, 2.8, 4.8), GILT)
	c.box(Vector3(0, 15, -1), Vector3(17.0, 3.4, 11.0), GILT)
	c.ball(Vector3(0, 19, 0), Vector3(15.0, 4.4, 11.0), VELVET)
	c.box(Vector3(0, 37, -11), Vector3(15.4, 21.0, 2.2), "nyYz")
	c.box(Vector3(0, 37, -9.2), Vector3(12.0, 18.4, 1.0), "rRR")
	for side: int in [-1, 1]:
		c.limb(Vector3(side * 16.0, 14, -11), Vector3(side * 16.0, 60, -11), 2.6, 2.4, GILT)
		c.ball(Vector3(side * 16.0, 62.4, -11), Vector3(3.6, 3.6, 3.6), GILT)
		c.limb(Vector3(side * 16.4, 27, -10), Vector3(side * 16.4, 27, 10), 2.4, 2.6, GILT)
		c.ball(Vector3(side * 16.4, 27, 11), Vector3(3.6, 3.6, 3.6), GILT)
	for i: int in 5:
		var tall: float = 6.0 - absf(i - 2.0) * 1.8
		c.limb(
			Vector3((i - 2) * 6.0, 58, -11),
			Vector3((i - 2) * 6.6, 60.0 + tall, -11),
			2.4,
			0.8,
			GILT
		)
	# A coronation robe, sitting up very straight, and no one in it.
	c.cone(
		Vector3(0, 4, 5),
		20.0,
		Vector2(14.0, 8.6),
		Vector2(8.6, 6.4),
		VIOLET,
		{"folds": 8.0, "phase": o.phase * 0.4, "hem": 3.0, "panel": "rRRq", "panel_width": 0.4}
	)
	c.ball(Vector3(0, 29.0 + rise * 0.4, 1), Vector3(11.6, 9.6, 7.4), VIOLET)
	c.limb(Vector3(0, 36.0 + rise * 0.4, 7), Vector3(0, 14, 13), 2.2, 2.4, "aAw")
	c.ball(Vector3(0, 37.0 + rise * 0.6, 1), Vector3(12.8, 4.2, 8.6), "Aww")
	for i: int in 7:
		var turn: float = (i - 3) * 0.5
		c.ball(
			Vector3(sin(turn) * 11.4, 36.6 + rise * 0.6, 1.0 + cos(turn) * 7.8),
			Vector3(0.8, 1.2, 0.8),
			"k"
		)
	c.ball(Vector3(0, 33.0 + rise * 0.5, 9.0), Vector3(2.8, 2.8, 1.8), "yYz")
	# Where the head should be: the inside of a collar, and two lights that are not eyes.
	var head: Vector3 = Vector3(0, 46.0 + rise, 2.0 + o.thrust * 2.0)
	c.ball(Vector3(0, 40.0 + rise * 0.7, 2), Vector3(6.4, 2.4, 5.2), "kK")
	for i: int in 6:
		var turn: float = TAU * i / 6.0 + o.phase
		c.spark(head + Vector3(sin(turn) * 5.4, cos(turn * 2.0) * 3.0, cos(turn) * 4.6), "p", 2)
	if o.hurt == 0.0:
		for side: int in [-1, 1]:
			var eye: Vector3 = head + Vector3(side * 3.0, 0.4, 4.4)
			c.ball(eye, Vector3(1.9, 1.5 + o.glow, 1.2), "Pvw", true)
	if o.mouth > 0.3:
		c.ball(head + Vector3(0, -4.4, 4.0), Vector3(3.0, o.mouth * 1.8, 1.2), "Pv", true)
	# The crown, in two pieces, hanging in the air above it.
	var gap: float = 1.6 + sin(o.phase) * 0.5 + o.cast * 2.6 + o.glow
	for i: int in 9:
		var turn: float = TAU * i / 9.0
		var half: float = 1.0 if sin(turn) >= 0.0 else -1.0
		var at: Vector3 = (
			head
			+ Vector3(
				sin(turn) * 8.0 + half * gap, 9.0 + sin(o.phase) * 0.8 + half * 0.8, cos(turn) * 7.0
			)
		)
		c.ball(at, Vector3(2.6, 1.9, 2.4), GILT)
		c.limb(at, at + Vector3(sin(turn) * 1.8, 8.0 if i % 2 else 5.4, 0), 1.7, 0.6, GILT)
		if i % 3 == 0:
			c.ball(at + Vector3(0, 0, 1.6), Vector3(1.2, 1.2, 1.2), "Rqw", true)
	# Empty gloves: one keeps the scepter, one beckons.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 11.0, 33.0 + rise * 0.5, 2)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 20.0, 31, 12), 15.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 2.6, -3.0, 0)
		c.limb(shoulder, elbow, 4.6, 4.8, VIOLET)
		c.limb(elbow, hand - (hand - elbow).normalized() * 3.0, 4.8, 5.6, VIOLET)
		c.ball(hand - (hand - elbow).normalized() * 3.4, Vector3(5.4, 4.2, 5.4), "Aww")
		c.ball(hand, Vector3(3.0, 3.0, 3.0), LINEN)
		if side > 0:
			for finger: int in [-1, 0, 1]:
				var end: Vector3 = hand + Vector3(finger * 2.4, 1.0 + o.cast * 3.0, 4.0)
				c.limb(hand, end, 1.3, 0.9, LINEN)
			continue
		var way: Vector3 = Vector3(-0.2, 1.0, 0.1)
		way = way.lerp(Vector3(0.1, -0.1, 1.0), maxf(o.smash, o.thrust)).normalized()
		c.limb(hand - way * 12.0, hand + way * 13.0, 1.4, 1.4, GILT)
		c.ball(hand + way * 15.0, Vector3(3.6, 3.6, 3.6), "Pvw", true)
		for i: int in 3:
			var turn: float = TAU * i / 3.0
			c.limb(
				hand + way * 12.0,
				hand + way * 18.0 + Vector3(sin(turn) * 4.0, 0, cos(turn) * 4.0),
				1.0,
				0.6,
				GILT
			)
	if o.glow > 0.0:
		_motes(c, o, 27.0, 14, "v", "z")


func _motes(
	c: BossCanvas, o: BossPose, wide: float, count: int, one: String, other: String
) -> void:
	for i: int in count:
		var turn: float = TAU * i / count + o.phase / count
		var up: float = 5.0 + fmod(i * 9.0 + o.phase * 4.0, 34.0)
		c.spark(Vector3(sin(turn) * wide, up, cos(turn) * wide * 0.7), one if i % 2 else other, 2)
