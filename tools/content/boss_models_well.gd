extends RefCounted
## The Marrow Well's bosses as solids (see boss_canvas.gd for the space they are in): the
## Marrow Mother, the Old Nightmare and the Long Fall.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const BONE: String = "890aA"
const PALE: String = "0aAw"
const MARROW: String = "rRqS"
const PINK: String = "seES"
const SINEW: String = "rRq"
const DREAM: String = "pPv"
const SHADOW: String = "kKp"
const SKY: String = "bBcu"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"marrow_mother":
			_mother(c, o)
		&"old_nightmare":
			_nightmare(c, o)
		&"the_long_fall":
			_fall(c, o)
		_:
			return false
	return true


## A soft pink mass as big as a barn in a cradle of spongy bone, budding. She swells before
## the marrow comes up, and her little eyes are always nearly shut.
func _mother(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5
	c.lean = o.lean * 0.4 + o.smash * 2.0
	c.turn = 0.4
	c.disc(Vector2(21.0, 13.0), "Kr")
	# The cradle: knuckles of bone round her foot.
	for i: int in 7:
		var t: float = PI * 0.15 + PI * 1.7 * i / 6.0
		var at: Vector3 = Vector3(cos(t) * 17.0, 5.0, sin(t) * 10.0)
		c.ball(at, Vector3(4.6, 5.0, 4.2), BONE)
		c.ball(at + Vector3(0, 1.6, 1.8), Vector3(1.4, 1.2, 0.6), "r")
	# The mass: how full she is.
	var swell: float = 1.0 + o.raise * 0.2 + o.cast * 0.15 - o.smash * 0.12
	var core: Vector3 = Vector3(0, 22.0 + o.raise * 2.0, 0)
	c.ball(core, Vector3(17.0, 15.0, 12.0) * swell, PINK)
	c.ball(core + Vector3(0, -6.0, 2.0), Vector3(15.0, 8.0, 11.0) * swell, MARROW)
	# Veins over her, and the buds.
	for i: int in 5:
		var t: float = -1.2 + i * 0.6
		var top: Vector3 = core + Vector3(sin(t) * 12.0, 12.0, cos(t) * 8.0) * swell
		c.limb(core + Vector3(sin(t) * 16.0, -4.0, cos(t) * 10.0) * swell, top, 0.7, 0.5, "rR")
	var buds: Array[Vector3] = [
		Vector3(-12, 10, 6), Vector3(11, 14, 7), Vector3(-5, 17, 9), Vector3(14, 3, 6)
	]
	for i: int in buds.size():
		var grow: float = 1.0 + 0.25 * sin(o.phase * 1.5 + i)
		c.ball(core + buds[i] * swell, Vector3(3.4, 3.0, 3.0) * grow, PINK)
		c.ball(core + buds[i] * swell + Vector3(-0.8, 1.0, 2.0), Vector3(1.0, 0.8, 0.6), "E")
	# Arms of sinew, reaching out when she strikes.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = core + Vector3(side * 14.0, 2.0, 4.0)
		var rest: Vector3 = Vector3(side * 22.0, 6.0 + o.cast * 10.0, 10.0)
		var hand: Vector3 = o.hand(side, shoulder, rest, 22.0)
		c.limb(shoulder, hand, 3.2, 1.8, SINEW)
		c.ball(hand, Vector3(3.0, 2.2, 3.0), MARROW)
	# The face: a fold for a mouth, eyes nearly shut.
	var face: Vector3 = core + Vector3(0, 6.0 - o.hurt * 2.0, 11.0 * swell)
	var mouth: float = 0.8 + o.mouth * 2.6 + o.cast * 1.6
	c.ball(face + Vector3(0, -5.0, 0.6), Vector3(5.0, mouth, 1.0), "kr", false)
	if o.hurt == 0.0:
		for side: int in [-1, 1]:
			c.ball(face + Vector3(side * 4.4, 1.0, 0.6), Vector3(1.8, 0.6, 0.6), "Pv", true)
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 8:
			var t: float = TAU * i / 8.0 + o.phase
			c.spark(core + Vector3(cos(t) * 20.0, 4.0 + sin(t * 2.0) * 4.0, sin(t) * 12.0), "q")


## The dream the giant always had: something long and dark coming up out of the deep, a head
## all teeth and too many eyes, arms like a spider's. It rises out of its own shadow.
func _nightmare(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5 + sin(o.phase) * 0.8
	c.lean = o.lean * 0.5 + o.rush * 2.0
	c.turn = 0.45
	c.disc(Vector2(18.0, 11.0), "kp")
	# The pool it comes up out of.
	for i: int in 8:
		var t: float = TAU * i / 8.0 + o.phase * 0.3
		c.ball(Vector3(cos(t) * 11.0, 1.6, sin(t) * 7.0), Vector3(5.0, 1.6, 4.0), SHADOW)
	# The neck: a long run of dark rings, bending as it sways.
	var rear: float = o.raise * 8.0 + o.cast * 4.0 - o.smash * 10.0
	var head: Vector3 = Vector3(
		sin(o.phase * 0.8) * 3.0, 48.0 + rear - o.hurt * 3.0, 6.0 + o.thrust * 7.0 + o.smash * 9.0
	)
	var base: Vector3 = Vector3(0, 4, -1.0)
	var bend: Vector3 = Vector3(sin(o.phase) * 5.0, 0, -3.0)
	for i: int in 10:
		var t: float = i / 9.0
		var at: Vector3 = base.lerp(head, t) + bend * sin(t * PI)
		var r: float = 6.0 - t * 2.4
		c.ball(at, Vector3(r, 3.0, r), SHADOW)
		if i % 2 == 0:
			c.ball(at + Vector3(0, 1.0, r * 0.7), Vector3(r * 0.5, 0.8, 0.6), "P")
	# The arms: long, thin, many-jointed, from halfway up.
	var chest: Vector3 = base.lerp(head, 0.45) + bend
	for side: int in [-1, 1]:
		var elbow: Vector3 = chest + Vector3(side * 14.0, 8.0 + o.cast * 6.0, 2.0)
		var rest: Vector3 = Vector3(side * 20.0, 6.0 + o.cast * 14.0, 8.0)
		var hand: Vector3 = o.hand(side, elbow, rest, 18.0)
		c.limb(chest, elbow, 1.6, 1.2, SHADOW)
		c.limb(elbow, hand, 1.2, 0.8, SHADOW)
		for f: int in 3:
			c.limb(hand, hand + Vector3(side * (1.0 + f), -3.0 - f, 2.0), 0.5, 0.3, PALE)
	# The head: long, with a jaw of bone teeth and a crown of eyes.
	c.ball(head + Vector3(0, 1.0, 1.0), Vector3(6.4, 5.0, 7.0), SHADOW)
	var jaw: float = 1.2 + o.mouth * 3.4 + o.cast * 2.0
	c.ball(head + Vector3(0, -2.0 - jaw * 0.5, 5.0), Vector3(4.6, jaw * 0.6, 2.0), "kr")
	for i: int in 7:
		var x: float = -4.2 + i * 1.4
		c.limb(head + Vector3(x, -1.2, 6.6), head + Vector3(x, -2.6, 7.0), 0.5, 0.3, PALE)
		c.limb(
			head + Vector3(x, -2.8 - jaw, 6.4), head + Vector3(x, -1.6 - jaw, 6.8), 0.5, 0.3, PALE
		)
	if o.hurt == 0.0:
		var eyes: Array[Vector3] = [
			Vector3(-3.4, 3.4, 6.0),
			Vector3(3.4, 3.4, 6.0),
			Vector3(-1.4, 4.6, 6.4),
			Vector3(1.4, 4.6, 6.4),
			Vector3(0, 2.6, 7.0)
		]
		var lit: String = "vw" if o.cast > 0.0 or o.raise > 0.0 else "Pv"
		for e: Vector3 in eyes:
			c.ball(head + e, Vector3(0.9, 0.8, 0.5), lit, true)
	for i: int in 5:
		var t: float = o.phase * 0.6 + i * 1.5
		c.spark(head + Vector3(sin(t) * 6.0, 7.0 + i * 2.0, cos(t) * 3.0), "p" if i % 2 else "P")
	if o.glow > 0.0 or o.smash > 0.0:
		for i: int in 8:
			c.spark(head + Vector3(-4.0 + i, -7.0, 9.0 + (i % 3) * 2.0), "v")


## The giant's last dream: falling. A shape of night sky and broken bone, curled and turning
## in the air above its shadow, its hair streaming up; it never lands.
func _fall(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5 + sin(o.phase * 0.7) * 2.0 + o.raise * 3.0
	c.lean = o.lean * 0.4 + o.rush * 2.0
	c.turn = 0.45
	c.disc(Vector2(16.0, 10.0), "kb")
	var drop: float = -o.smash * 10.0
	var core: Vector3 = Vector3(0, 34.0 + drop, 0)
	var tumble: float = o.phase * 0.35
	# The body: sky, with stars in it, curled.
	c.ball(core, Vector3(12.0, 13.0, 9.0), SKY)
	c.ball(core + Vector3(0, -8.0, 2.0), Vector3(9.0, 7.0, 7.0), "bB")
	for i: int in 9:
		var t: float = i * 2.1 + tumble
		c.ball(
			core + Vector3(sin(t) * 8.0, cos(t * 1.3) * 9.0, 8.4),
			Vector3(0.6, 0.6, 0.4),
			"uw",
			true
		)
	# Plates of broken bone on it, like a shell split in the fall.
	for i: int in 5:
		var t: float = -1.6 + i * 0.8 + sin(tumble) * 0.2
		var at: Vector3 = core + Vector3(sin(t) * 11.0, 4.0 - absf(t) * 4.0, cos(t) * 8.0)
		c.box(at, Vector3(3.2, 1.4, 1.2), PALE)
		c.ball(at + Vector3(0, -1.4, 0.6), Vector3(2.6, 0.5, 0.6), "9")
	# The head, thrown back, and the hair streaming up from it.
	var head: Vector3 = core + Vector3(0, 15.0 - o.hurt * 2.0, 2.0)
	c.ball(head, Vector3(6.4, 6.0, 5.6), PALE)
	c.ball(head + Vector3(0, -1.0, 4.4), Vector3(4.0, 3.6, 1.4), "aA")
	if o.hurt == 0.0:
		for side: int in [-1, 1]:
			c.ball(head + Vector3(side * 2.2, 0.4, 5.4), Vector3(1.2, 0.5, 0.5), "cu", true)
		c.ball(head + Vector3(0, -2.4 - o.mouth, 5.4), Vector3(1.4, 0.6 + o.mouth, 0.5), "k")
	for i: int in 7:
		var x: float = -5.0 + i * 1.66
		var sway: float = sin(o.phase * 1.4 + i) * 2.0
		c.limb(
			head + Vector3(x, 4.0, -1.0),
			head + Vector3(x * 1.4 + sway, 16.0 + (i % 3) * 3.0, -4.0),
			1.0,
			0.4,
			"bBc"
		)
	# Arms flung up, as anything falling flings them; legs trailing under.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = core + Vector3(side * 10.0, 8.0, 0)
		var rest: Vector3 = Vector3(side * 18.0, 52.0 + drop + o.cast * 4.0, 4.0)
		var hand: Vector3 = o.hand(side, shoulder, rest, 20.0)
		c.limb(shoulder, hand, 2.6, 1.6, "bB")
		c.ball(hand, Vector3(2.4, 2.4, 2.4), PALE)
		var hip: Vector3 = core + Vector3(side * 5.0, -10.0, 0)
		var knee: Vector3 = hip + Vector3(side * 6.0, -6.0, 5.0 + sin(o.phase + side) * 2.0)
		c.limb(hip, knee, 3.0, 2.2, "bB")
		c.limb(knee, knee + Vector3(side * 2.0, -8.0, -3.0), 2.2, 1.6, "bB")
	# The air rushing past.
	for i: int in 6:
		var t: float = o.phase * 2.0 + i * 1.1
		var y: float = fposmod(t * 6.0, 30.0)
		c.spark(core + Vector3(-14.0 + i * 5.6, -16.0 + y, 6.0), "c" if i % 2 else "u", 3)
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 10:
			var t: float = TAU * i / 10.0 + o.phase
			c.spark(core + Vector3(cos(t) * 22.0, sin(t) * 18.0, 6.0), "w")
