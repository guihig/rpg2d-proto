extends RefCounted
## Behind the Eye's bosses as solids (see boss_canvas.gd for the space they are in): the Iris,
## the Old Grudge, the Forgotten and the Last Thought.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const SKULL: String = "2345"
const PALE: String = "0aAw"
const NERVE: String = "aAw"
const IRIS: String = "bBcu"
const DREAM: String = "pPv"
const GRUDGE: String = "rRqE"
const SHADOW: String = "kKp"
const BRIGHT: String = "vzw"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"the_iris":
			_iris(c, o)
		&"old_grudge":
			_grudge(c, o)
		&"the_forgotten":
			_forgotten(c, o)
		&"the_last_thought":
			_thought(c, o)
		_:
			return false
	return true


## The giant's eye, loose in its socket: a veined white ball as big as a room on stalks of nerve,
## the iris on its front. The pupil opens wide before it flashes and shuts tight when it is hurt.
func _iris(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5 + sin(o.phase * 0.6) * 1.0
	c.lean = o.lean * 0.4 + o.smash * 2.0
	c.turn = 0.35
	c.disc(Vector2(18.0, 11.0), "kb")
	var core: Vector3 = Vector3(0, 30.0 + o.raise * 3.0 - o.smash * 4.0, 0)
	# The stalks of nerve it stands on.
	for side: int in [-1, 0, 1]:
		var foot: Vector3 = Vector3(side * 10.0, 0.5, -side * side * 3.0)
		c.limb(foot, core + Vector3(side * 6.0, -14.0, -2.0), 2.4, 1.6, NERVE)
		c.ball(foot, Vector3(3.2, 1.2, 2.6), "aA")
	# The eyeball, veined, then the ring on its front.
	c.ball(core, Vector3(16.0, 16.0, 15.0), PALE)
	for i: int in 6:
		var t: float = -2.4 + i * 0.95
		var from: Vector3 = core + Vector3(sin(t) * 15.0, cos(t) * 15.0, -2.0)
		c.limb(from, from.lerp(core + Vector3(0, 0, 13.0), 0.45), 0.5, 0.3, "rR")
	var front: Vector3 = core + Vector3(0, 0, 12.0)
	c.ball(front, Vector3(10.5, 10.5, 3.6), IRIS)
	for i: int in 14:
		var t: float = TAU * i / 14.0 + o.phase * 0.2
		var inner: Vector3 = front + Vector3(cos(t) * 4.0, sin(t) * 4.0, 3.4)
		var outer: Vector3 = front + Vector3(cos(t) * 9.4, sin(t) * 9.4, 2.4)
		c.limb(inner, outer, 0.5, 0.3, "c" if i % 2 else "B")
	# The pupil: wide open when it gathers light, a slit when hurt.
	var open: float = 3.0 + o.cast * 2.2 + o.raise * 1.4 - o.hurt * 2.2 + o.mouth * 1.0
	c.ball(front + Vector3(0, 0, 3.6), Vector3(open, open, 0.8), "k", true)
	c.ball(front + Vector3(-open * 0.5, open * 0.5, 4.2), Vector3(1.1, 1.1, 0.4), "w", true)
	# The lids' lashes round the top of the front.
	for i: int in 9:
		var t: float = PI * 0.15 + PI * 0.7 * i / 8.0
		var root: Vector3 = core + Vector3(cos(t) * 13.0, sin(t) * 13.0, 8.0)
		c.limb(root, root + Vector3(cos(t) * 5.0, sin(t) * 6.0, 3.0), 0.7, 0.3, "kK")
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 12:
			var t: float = TAU * i / 12.0 + o.phase
			c.spark(core + Vector3(cos(t) * 24.0, sin(t) * 22.0, 6.0), "u" if i % 2 else "w")


## Something the giant never forgave: a hunched red lump of old knotted feeling with a mouth
## that never stops muttering and two fists that never unclench.
func _grudge(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5
	c.lean = o.lean * 0.5 + o.rush * 2.0 + o.smash * 3.0
	c.turn = 0.45
	c.disc(Vector2(18.0, 11.0), "kr")
	var core: Vector3 = Vector3(0, 18.0 + o.raise * 3.0 - o.smash * 3.0, 0)
	# Short legs like stumps.
	for side: int in [-1, 1]:
		c.limb(Vector3(side * 7.0, 1.0, 0), core + Vector3(side * 6.0, -8.0, 0), 4.0, 3.4, GRUDGE)
	# The body: knotted over and over.
	c.ball(core, Vector3(15.0, 13.0, 11.0), GRUDGE)
	for i: int in 7:
		var t: float = i * 0.9 + o.phase * 0.2
		var at: Vector3 = core + Vector3(sin(t) * 10.0, cos(t * 1.4) * 8.0, cos(t) * 7.0 + 4.0)
		c.ball(at, Vector3(3.6, 3.0, 2.6), "RqE")
		c.limb(at, at + Vector3(2.0, -2.0, 1.0), 1.0, 0.6, "r")
	# The head sunk in the shoulders, frowning.
	var head: Vector3 = core + Vector3(0, 12.0 - o.hurt * 2.0, 4.0 + o.thrust * 3.0)
	c.ball(head, Vector3(8.0, 6.6, 6.6), GRUDGE)
	c.box(head + Vector3(0, 2.4, 5.4), Vector3(6.0, 0.8, 0.8), "r")
	if o.hurt == 0.0:
		for side: int in [-1, 1]:
			c.ball(head + Vector3(side * 3.0, 0.8, 6.0), Vector3(1.2, 0.6, 0.4), "zw", true)
	var mouth: float = 0.6 + o.mouth * 2.0 + o.cast * 1.4 + absf(sin(o.phase * 3.0)) * 0.6
	c.ball(head + Vector3(0, -3.0, 6.0), Vector3(3.6, mouth, 0.8), "k", true)
	# The fists, which come down.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = core + Vector3(side * 13.0, 6.0, 2.0)
		var rest: Vector3 = Vector3(side * 20.0, 10.0 + o.cast * 12.0, 8.0)
		var hand: Vector3 = o.hand(side, shoulder, rest, 20.0)
		c.limb(shoulder, hand, 4.2, 3.0, GRUDGE)
		c.ball(hand, Vector3(5.0, 4.4, 4.6), "RqE")
	# What it mutters, rising off it.
	for i: int in 4:
		var t: float = o.phase * 0.8 + i * 1.6
		var y: float = fposmod(t * 4.0, 18.0)
		c.spark(head + Vector3(sin(t) * 6.0, 6.0 + y, 4.0), "q" if i % 2 else "E")
	if o.glow > 0.0 or o.smash > 0.0:
		for i: int in 8:
			var t: float = TAU * i / 8.0
			c.spark(Vector3(cos(t) * 20.0, 2.0, sin(t) * 12.0), "E")


## Everything the giant forgot: a long pale coil with no face at all, only a smooth blank where
## one should be. The ground under it goes white.
func _forgotten(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5
	c.lean = o.lean * 0.4 + o.rush * 2.0
	c.turn = 0.45
	c.disc(Vector2(22.0, 13.0), "3a")
	# The coils on the ground.
	for i: int in 14:
		var t: float = TAU * i / 12.0 + o.phase * 0.25
		var r: float = 15.0 - i * 0.5
		var at: Vector3 = Vector3(cos(t) * r, 3.0 + i * 0.7, sin(t) * r * 0.6)
		c.ball(at, Vector3(4.6, 3.6, 4.6) * (1.0 - i * 0.025), PALE)
	# The neck rising out of the coils.
	var rear: float = o.raise * 8.0 + o.cast * 4.0 - o.smash * 10.0
	var head: Vector3 = Vector3(
		sin(o.phase * 0.7) * 3.0, 34.0 + rear - o.hurt * 3.0, 4.0 + o.thrust * 8.0 + o.smash * 8.0
	)
	var base: Vector3 = Vector3(0, 12.0, 0)
	for i: int in 8:
		var t: float = i / 7.0
		var at: Vector3 = base.lerp(head, t) + Vector3(sin(t * PI) * 4.0, 0, -sin(t * PI) * 3.0)
		c.ball(at, Vector3(4.4 - t, 3.0, 4.4 - t), PALE)
	# The blank: a smooth head with no face, and a mouth only when it opens.
	c.ball(head, Vector3(6.6, 5.4, 7.0), PALE)
	c.ball(head + Vector3(0, 0.6, 5.4), Vector3(4.6, 3.6, 1.6), "Aw")
	if o.mouth > 0.0 or o.cast > 0.0:
		var jaw: float = 1.0 + o.mouth * 3.0 + o.cast * 1.6
		c.ball(head + Vector3(0, -2.0, 6.2), Vector3(3.6, jaw * 0.6, 0.8), "3k", true)
	# Wisps of what it took, drifting away and fading.
	for i: int in 6:
		var t: float = o.phase * 0.6 + i * 1.05
		var y: float = fposmod(t * 5.0, 24.0)
		c.spark(head + Vector3(sin(t * 1.3) * 10.0, -6.0 + y, cos(t) * 4.0), "4" if i % 2 else "5")
	if o.glow > 0.0 or o.smash > 0.0:
		for i: int in 10:
			var t: float = TAU * i / 10.0 + o.phase
			c.spark(Vector3(cos(t) * 24.0, 2.0, sin(t) * 14.0), "w")


## The last thing the giant thought, as it fell: a knot of bright threads round a white-hot
## middle, hanging in the air above the mind's floor, thinking it again and again.
func _thought(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5 + sin(o.phase * 0.9) * 1.6 + o.raise * 2.0
	c.lean = o.lean * 0.3 + o.rush * 2.0
	c.turn = 0.4
	c.disc(Vector2(16.0, 10.0), "kp")
	var core: Vector3 = Vector3(0, 32.0 - o.smash * 8.0, 0)
	var size: float = 1.0 + o.cast * 0.15 + o.raise * 0.1 - o.hurt * 0.08
	# The threads: loops round the middle at different tilts.
	for ring: int in 4:
		var tilt: float = ring * PI / 4.0 + o.phase * 0.3
		for i: int in 14:
			var t: float = TAU * i / 14.0
			var p: Vector3 = Vector3(
				cos(t) * 16.0, sin(t) * 16.0 * cos(tilt), sin(t) * 16.0 * sin(tilt)
			)
			c.ball(core + p * size, Vector3(1.4, 1.4, 1.4), DREAM if ring % 2 else "pv")
	# The middle: a ball of light with a darker skin.
	c.ball(core, Vector3(9.0, 9.0, 8.0) * size, "Pvz")
	c.ball(core + Vector3(0, 0, 3.0), Vector3(5.6, 5.6, 5.0) * size, BRIGHT)
	# Something like a face in it, when it is not hurt.
	if o.hurt == 0.0:
		for side: int in [-1, 1]:
			c.ball(core + Vector3(side * 2.6, 1.6, 8.0 * size), Vector3(1.0, 1.4, 0.4), "p", true)
		c.ball(
			core + Vector3(0, -2.4, 8.2 * size), Vector3(2.0, 0.6 + o.mouth * 1.6, 0.4), "p", true
		)
	# Tendrils of thought that reach down to the floor and strike.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = core + Vector3(side * 8.0, -4.0, 2.0)
		var rest: Vector3 = Vector3(side * 16.0, 6.0 + o.cast * 14.0, 8.0)
		var hand: Vector3 = o.hand(side, shoulder, rest, 26.0)
		c.limb(shoulder, hand, 1.6, 0.6, DREAM)
		c.ball(hand, Vector3(1.8, 1.8, 1.8), BRIGHT)
	for i: int in 8:
		var t: float = o.phase * 1.4 + i * 0.8
		c.spark(
			core + Vector3(cos(t) * 20.0, sin(t * 1.3) * 18.0, sin(t) * 6.0), "w" if i % 2 else "v"
		)
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 12:
			var t: float = TAU * i / 12.0 + o.phase
			c.spark(core + Vector3(cos(t) * 26.0, sin(t) * 22.0, 6.0), "z")
