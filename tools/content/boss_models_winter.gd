extends RefCounted
## The Long Winter's bosses as solids (see boss_canvas.gd for the space they are in):
## Heel the White Hound, the Kind Host, Quarter to Spring and Winter, the Guest.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const ICE: String = "Bcuw"
const FUR: String = "345w"
const SNOW: String = "45ww"
const WOOD: String = "nmlj"
const GOLD: String = "yYzw"
const COAT: String = "Kb1B"
const COAT_BROWN: String = "nyYz"
const HAIR: String = "Knml"
const CHAIR: String = "gGGh"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"white_hound":
			_hound(c, o)
		&"kind_host":
			_host(c, o)
		&"quarter_to_spring":
			_clock(c, o)
		&"winter_guest":
			_guest(c, o)
		_:
			return false
	return true


## Winter's dog. It was told to stay, and it is very good at that.
func _hound(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob + o.raise * 2.0
	c.lean = o.lean * 0.6
	c.turn = 0.45
	var low: float = o.rush * 3.0 + o.smash * 3.0
	for side: int in [-1, 1]:
		for back: int in [0, 1]:
			var foot: Vector3 = Vector3(side * (7.6 + back), 1.8, 10.0 - back * 24.0)
			foot += o.foot(side if back else -side)
			if back == 0:
				foot += Vector3(0, o.raise * 13.0, o.raise * 5.0 + o.smash * 5.0)
			var knee: Vector3 = Vector3(
				side * 8.6, 11.0 - low * 0.5, foot.z * 0.8 - 1.0 + back * 2.0
			)
			c.limb(Vector3(side * 7.0, 21.0 - low, 7.0 - back * 18.0), knee, 5.4, 3.4, FUR)
			c.limb(knee, foot + Vector3(0, 1, 0), 3.2, 2.8, FUR)
			c.ball(foot + Vector3(0, 0.2, 1.8), Vector3(4.0, 2.4, 5.0), SNOW)
			for claw: int in 3:
				var at: Vector3 = foot + Vector3((claw - 1) * 2.2, -0.4, 5.4)
				c.limb(at, at + Vector3(0, -0.6, 2.4), 0.9, 0.4, "Bcu")
	c.ball(Vector3(0, 23.0 - low, -9), Vector3(10.0, 9.4, 11.0), FUR)
	c.ball(Vector3(0, 25.0 - low, 4), Vector3(11.6, 11.4, 11.6), FUR)
	# Its coat stands up in icicles when it means it.
	for i: int in 9:
		var along: float = 8.0 - i * 3.0
		var high: float = 7.0 + (o.raise + o.cast + o.glow) * 3.0 - absf(i - 3.0) * 0.5
		var root: Vector3 = Vector3(sin(i * 2.0) * 4.0, 33.0 - low - i * 0.3, along)
		c.limb(root, root + Vector3(sin(i * 2.0) * 2.0, high, -5.0), 2.2, 0.5, ICE)
	var wag: float = sin(o.phase * 2.0) * 5.0
	c.limb(Vector3(0, 27.0 - low, -18), Vector3(wag, 36, -28), 4.4, 4.0, FUR)
	c.limb(Vector3(wag, 36, -28), Vector3(wag * 1.4, 43, -27), 4.2, 0.8, SNOW)
	# Collar, with a tag that has only one word on it.
	var neck: Vector3 = Vector3(0, 32.0 - low, 11.0)
	c.ball(neck, Vector3(9.6, 8.0, 7.0), SNOW)
	c.limb(neck + Vector3(-8, -3, 4), neck + Vector3(8, -3, 4), 1.5, 1.5, "rRq")
	c.ball(neck + Vector3(0, -6.4, 7.0), Vector3(2.4, 2.8, 1.2), GOLD)
	var head: Vector3 = Vector3(0, 40.0 - low * 1.4 - o.hurt * 3.0, 17.0 + o.thrust * 4.0)
	c.ball(head, Vector3(9.0, 8.0, 8.4), FUR)
	var gape: float = 1.0 + o.mouth * 5.0
	c.limb(head + Vector3(0, -3.6, 4), head + Vector3(0, -4.0 - gape, 13), 4.0, 2.4, SNOW)
	c.ball(head + Vector3(0, -2.6 - gape * 0.4, 9), Vector3(3.8, 1.0 + gape * 0.5, 4.0), "rRq")
	c.limb(head + Vector3(0, -0.6, 5), head + Vector3(0, -1.0, 15), 5.2, 3.2, SNOW)
	c.ball(head + Vector3(0, 0.6, 18.0), Vector3(2.4, 1.9, 1.7), "K1")
	for side: int in [-1, 1]:
		for i: int in 3:
			var at: Vector3 = head + Vector3(side * (1.4 + i * 0.8), -2.0, 15.6 - i * 2.6)
			c.limb(at, at + Vector3(0, -3.4, 0), 0.9, 0.3, "cuw")
		var eye: Vector3 = head + Vector3(side * 4.4, 2.6, 7.0)
		c.ball(eye, Vector3(1.9, 1.5, 1.4), "K")
		if o.hurt == 0.0:
			c.ball(eye + Vector3(0, 0, 1.0), Vector3(1.2, 1.0, 0.9), "Tuw", true)
		var ear: Vector3 = head + Vector3(side * 5.6, 6.0, -1)
		var back: float = o.rush * 5.0 + o.hurt * 4.0
		c.limb(ear, ear + Vector3(side * 2.6, 8.4 - back, -2.0 - back), 3.4, 0.7, FUR)
		c.limb(head + Vector3(side * 7.4, -2, 1), head + Vector3(side * 9.6, -8, 1), 2.8, 0.6, ICE)
	if o.glow > 0.0:
		_flakes(c, o, 24.0, 14)


## "You'll stay for supper?" he said, forty years ago. He has been smiling since.
func _host(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean
	c.turn = 0.3
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 8.0, 2.0, 0) + o.foot(side) * 0.8
		c.limb(Vector3(side * 7.0, 15, 0), foot + Vector3(0, 2, 0), 5.4, 4.4, "K12")
		c.ball(foot + Vector3(0, 0.2, 2.6), Vector3(5.2, 2.8, 6.4), "nml")
	var belly: float = 1.0 + sin(o.phase) * 0.02 + o.mouth * 0.04
	c.ball(Vector3(0, 24, 0), Vector3(20.0 * belly, 17.0, 15.6 * belly), "5www")
	c.ball(Vector3(0, 25, -2.6), Vector3(20.6 * belly, 17.4, 15.0), COAT_BROWN)
	c.ball(Vector3(0, 22, 3.4), Vector3(16.4, 15.0, 13.6 * belly), "bBBc")
	for i: int in 4:
		c.ball(
			Vector3(0, 33.0 - i * 5.4, 15.6 - absf(i - 1.6) * 1.5), Vector3(1.5, 1.5, 1.0), "Yzw"
		)
	c.limb(Vector3(3, 22, 17), Vector3(12, 24, 12), 0.6, 0.6, "Yz")
	# Frost up to the shoulders: he has not moved much.
	for i: int in 12:
		var turn: float = TAU * i / 12.0
		var at: Vector3 = Vector3(sin(turn) * 18.6, 14.0, cos(turn) * 14.0)
		c.limb(at, at + Vector3(sin(turn) * 1.6, 7.0 + (i * 5) % 6, cos(turn)), 2.2, 0.5, ICE)
	var head: Vector3 = Vector3(0, 48.0 - o.hurt * 2.0, 2.0 + o.thrust * 2.0)
	c.ball(head + Vector3(0, -6, 0), Vector3(8.4, 4.0, 6.6), "gGG")
	c.ball(head, Vector3(9.6, 8.6, 8.4), "sSEw")
	for side: int in [-1, 1]:
		c.ball(head + Vector3(side * 5.4, -2.0, 6.4), Vector3(2.8, 2.4, 1.8), "qE")
		c.ball(head + Vector3(side * 3.4, 1.8, 7.8), Vector3(1.4, 1.5 - o.hurt, 1.0), "k")
		c.limb(
			head + Vector3(side * 1.8, 4.6, 7.6),
			head + Vector3(side * 5.4, 4.0 + o.raise * 1.6, 6.6),
			1.1,
			0.6,
			HAIR
		)
		c.limb(
			head + Vector3(side * 0.6, -2.8, 8.6),
			head + Vector3(side * 8.0, -1.6, 7.0),
			2.4,
			0.7,
			HAIR
		)
		c.limb(
			head + Vector3(side * 5.0, -3.0, 8.0),
			head + Vector3(side * 5.4, -9.0, 8.4),
			1.0,
			0.3,
			"cuw"
		)
		c.ball(head + Vector3(side * 9.0, 1.0, -1), Vector3(3.0, 4.0, 4.0), HAIR)
	c.ball(head + Vector3(0, 0, 9.0), Vector3(2.0, 1.8, 1.8), "qE")
	c.ball(head + Vector3(0, -5.4 - o.mouth, 7.4), Vector3(4.4, 1.0 + o.mouth * 2.2, 1.6), "kr")
	c.limb(head + Vector3(-3.4, -5.0, 8.4), head + Vector3(3.4, -5.0, 8.4), 0.6, 0.6, "w")
	# A little hair, combed over for company.
	for i: int in 5:
		var lock: Vector3 = head + Vector3(-6.0 + i, 7.0 + i * 0.3, 3.0 - i * 1.6)
		c.limb(lock, lock + Vector3(9, 1.0 - i * 0.3, 0), 1.2, 0.6, HAIR)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 16.0, 36, 1)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 23.0, 27, 11), 15.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 3.0, -4.0, -1.0)
		c.limb(shoulder, elbow, 5.8, 5.0, COAT_BROWN)
		c.limb(elbow, hand, 4.8, 4.2, "5www")
		c.ball(hand, Vector3(3.6, 3.6, 3.6), "sSE")
		if side > 0:
			_tray(c, o, hand + Vector3(0, 3.6, 2.0))
			continue
		# The poker. He only meant to see to the fire.
		var way: Vector3 = Vector3(-0.2, 1.0, 0.2)
		way = way.lerp(Vector3(0.1, -0.1, 1.0), maxf(o.smash, o.thrust))
		way = way.lerp(Vector3(-0.5, 0.8, -0.4), maxf(o.raise, o.cast)).normalized()
		c.limb(hand - way * 5.0, hand + way * 19.0, 1.3, 1.1, "K123")
		c.limb(hand + way * 13.0, hand + way * 17.0 + Vector3(5, 0, 0), 1.2, 0.5, "K123")
		c.ball(hand - way * 6.0, Vector3(2.2, 2.2, 2.2), GOLD)
	if o.glow > 0.0:
		_flakes(c, o, 26.0, 14)


func _tray(c: BossCanvas, o: BossPose, at: Vector3) -> void:
	c.ball(at, Vector3(10.4, 1.5, 7.6), "345w")
	var pot: Vector3 = at + Vector3(-2.4, 6.0, 0)
	c.ball(pot, Vector3(5.2, 4.6, 4.8), "Bcuw")
	c.limb(pot + Vector3(4, 0, 1), pot + Vector3(8.4, 3.4, 2), 1.5, 0.8, "Bcu")
	c.ball(pot + Vector3(0, 5.0, 0), Vector3(1.5, 1.3, 1.5), "Yz")
	c.ball(at + Vector3(6.4, 2.4, 2), Vector3(2.4, 1.9, 2.2), "5ww")
	for i: int in 3:
		var high: float = fmod(i * 2.4 + o.phase * 2.0, 6.0)
		c.spark(pot + Vector3(9.0 + sin(high), 4.0 + high, 2), "w", 2)


## The clock in the hall stopped the night he came. It has been trying to strike since.
func _clock(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean * 0.8
	c.turn = 0.4
	var tilt: float = sin(o.phase) * 0.8
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 8.0, 1.8, 0) + o.foot(side)
		c.limb(Vector3(side * 6.4, 11, 0), foot + Vector3(0, 1.4, 0), 3.4, 2.4, WOOD)
		c.ball(foot + Vector3(0, 0.4, 2.0), Vector3(4.4, 2.8, 5.0), WOOD)
		for i: int in 3:
			c.ball(foot + Vector3((i - 1) * 2.4, 0, 6.0), Vector3(1.3, 1.3, 1.6), GOLD)
	c.box(Vector3(0, 13, 0), Vector3(14.0, 5.0, 9.0), WOOD)
	c.box(Vector3(tilt * 0.4, 28, 0), Vector3(10.4, 13.0, 7.4), WOOD)
	# The glass door, and the pendulum, frozen at the far end of its swing.
	c.box(Vector3(tilt * 0.4, 28, 7.4), Vector3(6.6, 10.4, 1.0), "K1b")
	var swing: float = 0.5 + (o.cast + o.raise) * sin(o.phase * 2.0) * 0.6 - o.smash * 0.9
	var pivot: Vector3 = Vector3(tilt * 0.4, 37, 9.0)
	var bob: Vector3 = pivot + Vector3(sin(swing) * 14.0, -cos(swing) * 14.0, 0)
	c.limb(pivot, bob, 0.8, 0.8, GOLD)
	c.ball(bob, Vector3(3.6, 3.6, 1.6), "nyYz" if o.glow == 0.0 else "Tuw", o.glow > 0.0)
	c.box(Vector3(tilt * 0.4, 42.6, 0), Vector3(14.0, 1.6, 9.4), "mljj")
	# The face.
	var face: Vector3 = Vector3(tilt, 53.0 - o.hurt * 2.0, 1.0 + o.thrust * 2.0)
	c.box(face, Vector3(12.6, 10.4, 8.0), WOOD)
	c.ball(face + Vector3(0, 0, 8.0), Vector3(9.6, 9.4, 2.4), "yYz")
	c.ball(face + Vector3(0, 0, 9.4), Vector3(8.2, 8.0, 2.2), "aAww")
	for i: int in 12:
		var turn: float = TAU * i / 12.0
		c.ball(face + Vector3(sin(turn) * 6.6, cos(turn) * 6.4, 11.4), Vector3(0.7, 0.7, 0.6), "n")
	for side: int in [-1, 1]:
		c.ball(face + Vector3(side * 3.0, 1.6, 11.4), Vector3(1.4, 1.7 - o.hurt, 1.0), "b")
	# A quarter to. The hands shake when it is about to strike.
	var shake: float = sin(o.phase * 3.0) * (o.raise + o.cast) * 0.4
	c.limb(
		face + Vector3(0, -1.4, 12.0),
		face + Vector3(-6.0 * cos(shake), -1.4 + sin(shake) * 6.0, 12.0),
		0.9,
		0.5,
		"K1"
	)
	c.limb(
		face + Vector3(0, -1.4, 12.0), face + Vector3(-3.4, 1.8 + shake * 3.0, 12.0), 1.0, 0.6, "K1"
	)
	if o.mouth > 0.2:
		c.ball(face + Vector3(0, -4.6, 11.4), Vector3(3.0, o.mouth * 2.2, 1.0), "k")
	# The roof, icicles along it, and a little door where a bird used to live.
	c.limb(face + Vector3(-13, 11, 0), face + Vector3(0, 18, 0), 3.0, 3.4, WOOD)
	c.limb(face + Vector3(13, 11, 0), face + Vector3(0, 18, 0), 3.0, 3.4, WOOD)
	c.ball(face + Vector3(0, 13.6, 5.0), Vector3(3.4, 3.4, 2.0), "K1")
	if o.mouth > 0.2 or o.cast > 0.0:
		var bird: Vector3 = face + Vector3(0, 13.4, 9.0 + o.mouth * 4.0)
		c.ball(bird, Vector3(2.4, 2.4, 2.8), "bBcu")
		c.limb(bird + Vector3(0, 0, 2), bird + Vector3(0, -0.4, 5.4), 0.9, 0.3, "Yz")
	for i: int in 7:
		var at: Vector3 = face + Vector3((i - 3) * 4.0, 9.8 + (3.0 - absf(i - 3.0)) * 0.4, 8.4)
		c.limb(at, at - Vector3(0, 3.0 + (i * 5) % 4, 0), 1.2, 0.3, "cuw")
	c.ball(face + Vector3(0, 20.4, 0), Vector3(2.2, 2.6, 2.2), GOLD)
	# Its weights, on chains.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 13.0, 40, 1)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 20.0, 17, 7), 16.0)
		c.ball(shoulder, Vector3(3.4, 3.4, 3.4), GOLD)
		for i: int in 7:
			var t: float = i / 6.0
			var sag: Vector3 = Vector3(side * sin(t * PI) * 3.0, 0, 0)
			c.ball(shoulder.lerp(hand, t) + sag, Vector3(1.5, 1.7, 1.5), "yYz")
		c.limb(hand + Vector3(0, 4, 0), hand - Vector3(0, 6, 0), 4.2, 4.2, "K123")
		c.ball(hand - Vector3(0, 8, 0), Vector3(3.0, 2.2, 3.0), GOLD)
	if o.glow > 0.0:
		_flakes(c, o, 25.0, 14)


## He came for one night. He still has the good chair, and it still has him.
func _guest(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.8
	c.lean = o.lean
	c.turn = 0.3
	c.disc(Vector2(23.0, 15.0), "cuw")
	# The chair, stuck to his back.
	c.box(Vector3(0, 36, -12), Vector3(17.0, 19.0, 3.6), CHAIR)
	c.limb(Vector3(-14, 55, -12), Vector3(14, 55, -12), 4.0, 4.0, CHAIR)
	c.ball(Vector3(0, 57, -12), Vector3(8.0, 4.0, 3.6), "nyYz")
	for side: int in [-1, 1]:
		c.limb(Vector3(side * 17.0, 50, -11), Vector3(side * 18.0, 27, -7), 4.0, 4.4, CHAIR)
		c.ball(Vector3(side * 17.0, 55, -11), Vector3(2.6, 2.6, 2.6), "nyYz")
		var foot: Vector3 = Vector3(side * 7.0, 2.0, 0) + o.foot(side) * 0.7
		c.ball(foot + Vector3(0, 0.4, 3.0), Vector3(5.0, 3.0, 6.6), "K12")
	# A traveling coat, and what it is made of.
	c.cone(
		Vector3(0, 4, 0),
		30.0,
		Vector2(18.0, 13.0),
		Vector2(10.6, 7.8),
		COAT,
		{"folds": 8.0, "phase": o.phase * 0.4, "hem": 4.0, "panel": "cuww", "panel_width": 0.34}
	)
	c.ball(Vector3(0, 38, 0), Vector3(14.0, 10.4, 9.0), COAT)
	for i: int in 9:
		var turn: float = (i - 4) * 0.42
		c.ball(
			Vector3(sin(turn) * 12.4, 44.0 - absf(i - 4.0) * 0.5, cos(turn) * 7.0),
			Vector3(4.2, 3.6, 3.8),
			SNOW
		)
	for i: int in 3:
		c.ball(Vector3(-5.0, 34.0 - i * 6.0, 9.4 + i * 0.9), Vector3(1.3, 1.3, 1.0), "345w")
	# A long scarf somebody here must have knitted for him.
	c.limb(Vector3(-6, 45, 6), Vector3(6, 45, 6), 2.8, 2.8, "rRq")
	for i: int in 6:
		var at: Vector3 = Vector3(
			6.0 + sin(o.phase + i * 0.6) * (0.4 + i * 0.4), 43.0 - i * 4.0, 8.6
		)
		c.ball(at, Vector3(2.8, 2.8, 1.6), "rRq" if i % 2 else "5ww")
	# Head: under a tall hat, a dark window with frost on it, and two lamps far behind.
	var head: Vector3 = Vector3(0, 53.0 - o.hurt * 2.0, 2.0 + o.thrust * 2.0)
	c.ball(head, Vector3(8.8, 9.0, 8.0), "bBcu")
	c.ball(head + Vector3(0, -0.4, 3.0), Vector3(7.2, 7.4, 6.0), "Kb")
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 3.0, 0.8, 8.4)
		c.ball(eye, Vector3(1.6, 1.9 - o.hurt * 1.2, 1.2), "Tuw", true)
		c.limb(
			head + Vector3(side * 7.0, 4, 6), head + Vector3(side * 3.6, 4.6, 8.6), 0.7, 0.4, "uw"
		)
		c.limb(
			head + Vector3(side * 7.0, -4, 6), head + Vector3(side * 3.0, -3.4, 8.8), 0.7, 0.4, "uw"
		)
	for i: int in range(-3, 4):
		var from: Vector3 = head + Vector3(i * 2.0, -5.4 + absi(i) * 0.5, 7.4 - absi(i) * 0.7)
		c.limb(from, from + Vector3(i * 0.4, -8.0 + absi(i) * 1.4, 1.0), 1.7, 0.4, ICE)
	if o.mouth > 0.2:
		c.ball(head + Vector3(0, -3.6, 8.6), Vector3(2.4, o.mouth * 1.9, 1.0), "u", true)
	c.ball(head + Vector3(0, 6.4, -0.4), Vector3(13.6, 2.0, 12.0), "K123")
	c.cone(head + Vector3(0, 6.4, -0.4), 13.0, Vector2(7.4, 6.8), Vector2(8.4, 7.6), "K123")
	c.ball(head + Vector3(0, 19.4, -0.4), Vector3(8.4, 1.8, 7.6), SNOW)
	c.limb(head + Vector3(-7, 8.6, 4.6), head + Vector3(7, 8.6, 4.6), 1.2, 1.2, "Bcu")
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 13.0, 41, 1)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 21.0, 25, 9), 17.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, -2.0, -2.0)
		c.limb(shoulder, elbow, 5.2, 4.4, COAT)
		c.limb(elbow, hand, 4.6, 5.0, COAT)
		c.ball(hand - (hand - elbow).normalized() * 1.6, Vector3(5.2, 4.6, 5.2), SNOW)
		if side > 0 and o.raise + o.cast + o.smash + o.thrust + o.rush == 0.0:
			# The tea has been cold for forty years. He is being polite about it.
			c.ball(hand + Vector3(0, 2.6, 3.4), Vector3(4.2, 1.0, 3.8), "5ww")
			c.ball(hand + Vector3(0, 5.0, 3.4), Vector3(3.0, 2.6, 2.8), "5www")
			c.ball(hand + Vector3(0, 7.0, 3.4), Vector3(2.4, 0.8, 2.2), "Bc")
		for i: int in 4:
			var out: Vector3 = Vector3((i - 1.5) * 2.6, -5.0 + o.raise * 11.0 + o.cast * 9.0, 4.4)
			c.limb(hand + Vector3(0, 0, 2), hand + Vector3(0, 0, 2) + out, 1.6, 0.4, ICE)
	if o.glow > 0.0:
		_flakes(c, o, 28.0, 18)


func _flakes(c: BossCanvas, o: BossPose, wide: float, count: int) -> void:
	for i: int in count:
		var turn: float = TAU * i / count + o.phase / count
		var down: float = 46.0 - fmod(i * 9.0 + o.phase * 4.0, 40.0)
		c.spark(Vector3(sin(turn) * wide, down, cos(turn) * wide * 0.7), "w" if i % 2 else "u", 2)
