extends RefCounted
## The Beating Dark's bosses as solids (see boss_canvas.gd for the space they are in): the
## Valve, the Murmur, the Clot King and the Stowaway.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const FLESH: String = "rRqE"
const GRISTLE: String = "9aA"
const CORD: String = "iaA"
const CLOT: String = "krR"
const MIST: String = "pPv"
const SKY: String = "bBcw"
const BONE: String = "0aA"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"the_valve":
			_valve(c, o)
		&"the_murmur":
			_murmur(c, o)
		&"clot_king":
			_clot_king(c, o)
		&"the_stowaway":
			_stowaway(c, o)
		_:
			return false
	return true


## The great valve between the chambers, stood on end: a ring of muscle on a fleshy root, four
## leaves of gristle across it and the cords that hold them. The leaves fly open before it pushes
## and slam shut when it strikes.
func _valve(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.4
	c.lean = o.lean * 0.4 + o.smash * 2.0
	c.turn = 0.3
	c.disc(Vector2(20.0, 12.0), "kr")
	var core: Vector3 = Vector3(0, 28.0 + o.raise * 2.0 - o.smash * 3.0, 0)
	# The root it grows from, and the cords anchored round it.
	c.ball(Vector3(0, 6.0, 0), Vector3(12.0, 7.0, 9.0), FLESH)
	for i: int in 6:
		var t: float = TAU * i / 6.0 + 0.3
		var foot: Vector3 = Vector3(cos(t) * 18.0, 0.5, sin(t) * 11.0)
		c.limb(foot, core + Vector3(cos(t) * 6.0, -6.0, sin(t) * 3.0 + 4.0), 0.8, 0.5, CORD)
		c.ball(foot, Vector3(2.2, 1.0, 1.8), "rR")
	# The ring: beads of muscle in a hoop.
	for i: int in 18:
		var t: float = TAU * i / 18.0
		c.ball(core + Vector3(cos(t) * 15.0, sin(t) * 15.0, 0), Vector3(3.6, 3.6, 3.6), FLESH)
	# The four leaves: closed they meet in the middle; open they fold back to the ring.
	var open: float = clampf(
		0.15 + o.cast * 0.8 + o.raise * 0.5 + o.mouth * 0.4 - o.smash, 0.0, 1.0
	)
	for i: int in 4:
		var t: float = TAU * i / 4.0 + PI / 4.0
		var rim: Vector3 = core + Vector3(cos(t) * 13.0, sin(t) * 13.0, 1.0)
		var tip: Vector3 = core.lerp(rim, open * 0.8) + Vector3(0, 0, 3.0 + open * 6.0)
		for k: int in 5:
			var at: Vector3 = rim.lerp(tip, k / 4.0)
			c.ball(at, Vector3(4.4 - k * 0.6, 4.4 - k * 0.6, 1.6), GRISTLE)
	# Through the open leaves: the dark of the next chamber, and what is coming.
	if open > 0.3:
		c.ball(core + Vector3(0, 0, -1.0), Vector3(8.0 * open, 8.0 * open, 1.0), "k", true)
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 10:
			var t: float = TAU * i / 10.0 + o.phase
			c.spark(core + Vector3(cos(t) * 22.0, sin(t) * 20.0, 6.0), "q" if i % 2 else "E")


## The heart's murmur: a skip in the beat that learned to walk. A tall hooded shape of dark red
## mist with a hollow where its chest should be; in the hollow a light beats, and now and then
## misses one.
func _murmur(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.6 + sin(o.phase * 0.8) * 1.4
	c.lean = o.lean * 0.5 + o.rush * 2.0
	c.turn = 0.45
	c.disc(Vector2(14.0, 9.0), "kp")
	var hip: Vector3 = Vector3(0, 14.0 - o.smash * 3.0, 0)
	# The trailing robe of mist, no feet under it.
	for i: int in 7:
		var t: float = i / 6.0
		var sway: float = sin(o.phase * 1.2 + i) * 1.5
		c.ball(Vector3(sway, 2.0 + t * 12.0, -t * 2.0), Vector3(8.0 - t * 2.0, 3.0, 6.0), MIST)
	# The body, then the hollow in its chest.
	var chest: Vector3 = hip + Vector3(0, 12.0 + o.raise * 3.0, 0)
	c.ball(chest, Vector3(9.0, 11.0, 7.0), MIST)
	var beat: float = absf(sin(o.phase * 2.0))
	if int(o.phase * 0.7) % 3 == 2:
		beat = 0.0
	c.ball(chest + Vector3(0, 1.0, 7.2), Vector3(4.4, 5.0, 1.0), "k", true)
	c.ball(
		chest + Vector3(0, 1.0, 7.8), Vector3(1.6 + beat * 2.0, 1.8 + beat * 2.0, 0.6), "Rq", true
	)
	# The hood, and two pale points in it.
	var head: Vector3 = chest + Vector3(0, 14.0 - o.hurt * 2.0, 2.0 + o.thrust * 3.0)
	c.ball(head, Vector3(7.0, 7.4, 7.0), "kpP")
	c.ball(head + Vector3(0, -1.0, 4.8), Vector3(4.4, 4.6, 1.6), "k", true)
	if o.hurt == 0.0:
		for side: int in [-1, 1]:
			c.ball(head + Vector3(side * 1.8, 0, 6.2), Vector3(0.8, 0.8, 0.4), "qE", true)
	# Long arms that end in thin fingers.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = chest + Vector3(side * 8.0, 6.0, 1.0)
		var rest: Vector3 = Vector3(side * 16.0, 14.0 + o.cast * 12.0, 8.0)
		var hand: Vector3 = o.hand(side, shoulder, rest, 22.0)
		c.limb(shoulder, hand, 2.4, 1.2, MIST)
		for f: int in 3:
			c.limb(hand, hand + Vector3(side * (1.0 + f), -3.0, 2.0), 0.5, 0.3, "Pv")
	# The beats it lost, drifting off it.
	for i: int in 5:
		var t: float = o.phase * 0.7 + i * 1.3
		var y: float = fposmod(t * 4.0, 20.0)
		c.spark(chest + Vector3(sin(t) * 10.0, y - 4.0, cos(t) * 5.0), "R" if i % 2 else "v")
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 10:
			var t: float = TAU * i / 10.0 + o.phase
			c.spark(chest + Vector3(cos(t) * 20.0, sin(t) * 18.0, 6.0), "v")


## A clot that grew a crown: a great dark lump of stuck blood, bits of everything the vein ever
## carried caught in it, a ring of bone splinters on top. Lumps fall off it and crawl.
func _clot_king(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.4 + sin(o.phase * 0.5) * 0.6
	c.lean = o.lean * 0.4 + o.rush * 2.0 + o.smash * 3.0
	c.turn = 0.45
	c.disc(Vector2(22.0, 13.0), "kr")
	var squash: float = 1.0 + o.smash * 0.25 - o.raise * 0.1
	var core: Vector3 = Vector3(0, 16.0 / squash + o.raise * 3.0, 0)
	c.ball(core, Vector3(18.0 * squash, 15.0 / squash, 13.0 * squash), CLOT)
	# The lumps it is made of.
	for i: int in 9:
		var t: float = i * 0.8 + o.phase * 0.15
		var at: Vector3 = core + Vector3(sin(t) * 13.0, cos(t * 1.3) * 9.0, cos(t) * 9.0 + 3.0)
		c.ball(at, Vector3(4.6, 4.0, 3.6), "rRq" if i % 3 else CLOT)
	# Things caught in it: a bone, a tooth, a ring of metal.
	c.limb(core + Vector3(-12, 4, 10), core + Vector3(-4, 10, 12), 1.0, 0.8, BONE)
	c.ball(core + Vector3(9, -4, 12), Vector3(1.6, 2.2, 1.0), "aA")
	c.ball(core + Vector3(4, 8, 13), Vector3(1.8, 1.8, 0.6), "yY")
	# The face: two small eyes, a wide mouth.
	var face: Vector3 = core + Vector3(0, 4.0 - o.hurt * 2.0, 13.4 * squash + o.thrust * 3.0)
	if o.hurt == 0.0:
		for side: int in [-1, 1]:
			c.ball(face + Vector3(side * 4.0, 2.0, 0.6), Vector3(1.4, 1.0, 0.4), "zw", true)
	var mouth: float = 0.8 + o.mouth * 2.4 + o.cast * 1.4
	c.ball(face + Vector3(0, -3.0, 0.8), Vector3(5.0, mouth, 0.6), "k", true)
	# The crown of bone splinters.
	var top: Vector3 = core + Vector3(0, 14.0 / squash, 0)
	for i: int in 7:
		var t: float = TAU * i / 7.0
		var root: Vector3 = top + Vector3(cos(t) * 7.0, 0, sin(t) * 5.0)
		c.limb(root, root + Vector3(cos(t) * 1.5, 6.0 + (i % 2) * 2.0, sin(t)), 1.4, 0.4, BONE)
	# Two thick arms of clot.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = core + Vector3(side * 15.0, 4.0, 2.0)
		var rest: Vector3 = Vector3(side * 22.0, 6.0 + o.cast * 12.0, 8.0)
		var hand: Vector3 = o.hand(side, shoulder, rest, 18.0)
		c.limb(shoulder, hand, 4.6, 3.4, CLOT)
		c.ball(hand, Vector3(5.0, 4.4, 4.6), "rRq")
	for i: int in 4:
		var t: float = o.phase * 0.5 + i * 1.6
		c.spark(core + Vector3(sin(t) * 20.0, -12.0 + fposmod(t * 3.0, 6.0), cos(t) * 10.0), "R")
	if o.glow > 0.0 or o.smash > 0.0:
		for i: int in 10:
			var t: float = TAU * i / 10.0
			c.spark(Vector3(cos(t) * 24.0, 2.0, sin(t) * 14.0), "q")


## Whatever rode down inside the giant: a thin pale-blue traveller with a round glass head full
## of night and stars, hanging in the heartstrings it has been working for three hundred years.
## It pulls them, and the heart beats.
func _stowaway(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5 + sin(o.phase * 0.7) * 1.4 + o.raise * 2.0
	c.lean = o.lean * 0.4 + o.rush * 2.0
	c.turn = 0.4
	c.disc(Vector2(18.0, 11.0), "kb")
	var hip: Vector3 = Vector3(0, 18.0 - o.smash * 5.0, 0)
	# The strings it hangs in, from the floor and up out of sight.
	for i: int in 4:
		var t: float = TAU * i / 4.0 + PI / 4.0
		var foot: Vector3 = Vector3(cos(t) * 20.0, 0.5, sin(t) * 12.0)
		c.limb(foot, hip + Vector3(cos(t) * 4.0, 18.0, sin(t) * 3.0), 0.7, 0.5, CORD)
		c.ball(foot, Vector3(2.6, 1.2, 2.0), FLESH)
	# Thin legs folded under it.
	for side: int in [-1, 1]:
		var knee: Vector3 = hip + Vector3(side * 5.0, -6.0, 5.0)
		c.limb(hip + Vector3(side * 3.0, 0, 0), knee, 2.0, 1.6, SKY)
		c.limb(knee, knee + Vector3(side * 1.0, -6.0, -3.0), 1.6, 1.0, SKY)
	# The body: narrow, in a coat that was blue once, with a pale star on the chest.
	var chest: Vector3 = hip + Vector3(0, 11.0 + o.raise * 2.0, 0)
	c.limb(hip, chest, 5.0, 6.4, "bBc")
	c.ball(chest + Vector3(0, 1.0, 5.4), Vector3(1.6, 1.6, 0.6), "cw", true)
	# The head: a glass ball of night, with stars in it that move.
	var head: Vector3 = chest + Vector3(0, 13.0 - o.hurt * 2.0, 1.0 + o.thrust * 3.0)
	var size: float = 1.0 + o.cast * 0.12
	c.ball(head, Vector3(9.0, 9.0, 9.0) * size, "kbB")
	for i: int in 7:
		var t: float = i * 0.9 + o.phase * 0.4
		var sx: float = sin(t) * 5.0
		var sy: float = cos(t * 1.3) * 5.0
		var at: Vector3 = (
			head + Vector3(sx, sy, sqrt(maxf(81.0 - sx * sx - sy * sy, 0.0)) + 0.6) * size
		)
		c.spark(at, "w" if i % 2 else "c")
	c.ball(head + Vector3(-3.0, 3.0, 8.4) * size, Vector3(1.6, 1.0, 0.4), "w", true)
	c.limb(head + Vector3(0, -8.0, 0), chest + Vector3(0, 5.0, 0), 2.6, 3.0, "bB")
	# Long arms; the hands hold two strings and pull.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = chest + Vector3(side * 6.0, 4.0, 1.0)
		var rest: Vector3 = Vector3(side * 16.0, 30.0 + o.cast * 6.0 - o.smash * 10.0, 6.0)
		var hand: Vector3 = o.hand(side, shoulder, rest, 24.0)
		c.limb(shoulder, hand, 1.8, 1.2, SKY)
		c.ball(hand, Vector3(1.8, 1.8, 1.8), "cw")
		c.limb(hand, hand + Vector3(side * 3.0, 18.0, -2.0), 0.5, 0.4, CORD)
	# Stars that fall off it and go out.
	for i: int in 6:
		var t: float = o.phase * 0.9 + i * 1.05
		var y: float = fposmod(-t * 5.0, 30.0)
		c.spark(head + Vector3(sin(t * 1.7) * 14.0, 6.0 - y, cos(t) * 5.0), "c" if i % 2 else "w")
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 12:
			var t: float = TAU * i / 12.0 + o.phase
			c.spark(chest + Vector3(cos(t) * 26.0, sin(t) * 24.0, 6.0), "c" if i % 2 else "w")
