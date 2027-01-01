extends RefCounted
## The Last Lantern's bosses as solids (see boss_canvas.gd for the space they are in): the
## Shutter, the Night Watch, the Unlit and the Last Flame.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")

const IRON: String = "K123"
const BRASS: String = "nyYz"
const LIGHT: String = "qYzw"
const COAT: String = "KbBc"
const GHOST: String = "Bcu5w"
const DARK: String = "KKp1"
const FLAME: String = "RqYzw"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"the_shutter":
			_shutter(c, o)
		&"night_watch":
			_watch(c, o)
		&"the_unlit":
			_unlit(c, o)
		&"last_flame":
			_flame(c, o)
		_:
			return false
	return true


## The iron louvres that close the light at dawn, which one dawn did not open again. It
## walks on its hinges, and between its slats the light it keeps is still burning.
func _shutter(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob + o.raise * 3.0 - o.smash * 4.0
	c.lean = o.lean * 0.6 + o.rush * 2.0
	c.turn = 0.4
	c.disc(Vector2(18.0, 10.0), "Kp")
	for side: int in [-1, 1]:
		var foot: Vector3 = Vector3(side * 9.0, 1.5, 0) + o.foot(side)
		c.limb(Vector3(side * 8.0, 12, 0), foot + Vector3(0, 2, 0), 3.0, 2.6, IRON)
		c.box(foot, Vector3(4.0, 2.0, 5.0), "K1")
	var open: float = clampf(0.25 + o.cast * 0.5 + o.glow * 0.4 + o.raise * 0.3, 0.0, 1.0)
	# The light behind the slats.
	c.box(Vector3(0, 32, 0.5), Vector3(12.0, 20.0, 1.4), LIGHT)
	# Eight slats, tilting open.
	for i: int in 8:
		var y: float = 15.0 + i * 4.6
		c.box(Vector3(0, y, 3.0 + open * 1.0), Vector3(14.0, 1.4 - open * 0.7, 1.0), IRON)
	# The frame and its hinges.
	for side: int in [-1, 1]:
		c.box(Vector3(side * 14.0, 32, 0), Vector3(2.4, 21.0, 4.0), BRASS)
		for y: float in [18.0, 46.0]:
			c.ball(Vector3(side * 15.0, y, 2.0), Vector3(2.2, 2.2, 2.2), BRASS)
	c.box(Vector3(0, 53, 0), Vector3(16.0, 2.4, 4.4), BRASS)
	c.box(Vector3(0, 12, 0), Vector3(16.0, 2.0, 4.4), BRASS)
	# Arms of iron bar, with the catch for a hand.
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 15.0, 44, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 20.0, 24, 6), 18.0)
		c.limb(shoulder, hand, 2.4, 2.0, IRON)
		c.box(hand, Vector3(3.0, 3.0, 3.0), BRASS)
	if o.hurt == 0.0:
		for side: int in [-1, 1]:
			c.ball(Vector3(side * 4.0, 49, 3.6), Vector3(1.4, 0.8, 0.6), "z", true)


## The watchman who walked the gallery every night for three hundred years and has not
## noticed he died. Bell in one hand, lamp in the other, and he will ask who goes there.
func _watch(c: BossCanvas, o: BossPose) -> void:
	c.bob = 4.0 + o.bob + sin(o.phase) * 1.6
	c.lean = o.lean + o.rush * 3.0
	c.turn = 0.4
	c.disc(Vector2(15.0, 9.0), "Kp")
	c.cone(
		Vector3(0, 2, 0),
		30.0,
		Vector2(13.0, 9.0),
		Vector2(8.0, 6.0),
		GHOST,
		{"folds": 7.0, "phase": o.phase, "hem": 4.0}
	)
	c.cone(Vector3(0, 8, 1), 26.0, Vector2(10.0, 8.0), Vector2(7.6, 5.6), COAT, {"folds": 5.0})
	c.ball(Vector3(0, 35, 0), Vector3(9.0, 5.0, 6.0), COAT)
	var head: Vector3 = Vector3(0, 43.0 - o.hurt * 2.0, 1.0 + o.thrust * 2.0)
	c.ball(head, Vector3(5.0, 5.6, 5.0), GHOST)
	if o.hurt == 0.0:
		for side: int in [-1, 1]:
			c.ball(head + Vector3(side * 2.0, 0.4, 4.4), Vector3(1.0, 1.2, 0.6), "u", true)
	if o.mouth > 0.2:
		c.ball(head + Vector3(0, -2.4, 4.4), Vector3(1.4, o.mouth * 1.8, 0.8), "K")
	# The hat: a tall watchman's hat with a brim.
	c.box(head + Vector3(0, 4.6, 0), Vector3(7.4, 0.8, 6.6), "K1")
	c.box(head + Vector3(0, 8.4, 0), Vector3(4.4, 3.6, 4.2), "K1b")
	c.box(head + Vector3(0, 6.0, 0), Vector3(4.6, 0.8, 4.4), BRASS)
	for side: int in [-1, 1]:
		var shoulder: Vector3 = Vector3(side * 8.0, 36, 0)
		var rest: Vector3 = Vector3(side * 13.0, 24 + o.cast * 10.0 * float(side < 0), 6)
		var hand: Vector3 = o.hand(side, shoulder, rest, 16.0)
		c.limb(shoulder, hand, 2.4, 1.8, COAT)
		c.ball(hand, Vector3(1.8, 1.8, 1.8), GHOST)
		if side > 0:
			# The lamp.
			var lamp: Vector3 = hand + Vector3(0, -6.0, 0)
			c.limb(hand, lamp + Vector3(0, 3.0, 0), 0.5, 0.5, BRASS)
			c.box(lamp, Vector3(2.6, 3.4, 2.6), BRASS)
			c.ball(lamp, Vector3(1.8, 2.6, 1.8), "Bcuw", true)
		else:
			# The bell.
			var bell: Vector3 = hand + Vector3(0, -5.0, 0)
			c.cone(bell, 5.0, Vector2(3.4, 3.4), Vector2(1.6, 1.6), BRASS)
			c.limb(bell + Vector3(0, 5.0, 0), hand, 0.8, 0.8, "nm")
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 10:
			var turn: float = TAU * i / 10.0 + o.phase
			c.spark(Vector3(cos(turn) * 18.0, 24.0 + sin(turn * 2.0) * 10.0, sin(turn) * 10.0), "u")


## Not a thing but where a thing is not: a heap of the dark that came in under the door,
## with eyes in it where the light used to be.
func _unlit(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob + o.raise * 4.0 - o.smash * 6.0
	c.lean = o.lean * 0.4
	c.turn = 0.3
	c.disc(Vector2(24.0, 14.0), "Kp")
	var swell: float = 1.0 + sin(o.phase) * 0.05 + o.raise * 0.1
	c.ball(Vector3(0, 14, 0), Vector3(20.0 * swell, 13.0, 15.0), DARK)
	c.ball(Vector3(-6, 26, -2), Vector3(13.0, 12.0, 11.0) * swell, DARK)
	c.ball(Vector3(7, 30, 0), Vector3(11.0, 13.0, 10.0) * swell, DARK)
	c.ball(Vector3(0, 40, -1), Vector3(9.0, 9.0, 8.0) * swell, DARK)
	# Reaching arms of dark.
	for i: int in 5:
		var turn: float = TAU * i / 5.0 + o.phase * 0.3
		var root: Vector3 = Vector3(cos(turn) * 12.0, 18.0, sin(turn) * 9.0)
		var reach: float = 10.0 + o.thrust * 8.0 + o.cast * 4.0
		var tip: Vector3 = (
			root + Vector3(cos(turn) * reach, 6.0 + sin(o.phase + i) * 4.0, sin(turn) * reach)
		)
		c.limb(root, tip, 4.0, 0.8, DARK)
	# The eyes: white, a dozen, all looking.
	if o.hurt == 0.0:
		var eyes: Array[Vector3] = [
			Vector3(-6, 30, 9),
			Vector3(3, 34, 9),
			Vector3(10, 28, 8),
			Vector3(-2, 22, 13),
			Vector3(8, 18, 12),
			Vector3(-10, 16, 11),
			Vector3(1, 42, 7),
			Vector3(-6, 39, 6),
		]
		for i: int in eyes.size():
			var shut: float = 0.3 if (i + int(o.phase * 2.0)) % 7 == 0 else 1.0
			var eye: Vector3 = eyes[i] + Vector3(0, 0, 4.0)
			c.ball(eye, Vector3(2.4, 2.0 * shut, 0.8), "uw", true)
			c.ball(eye + Vector3(0, 0, 0.7), Vector3(0.9, 0.9 * shut, 0.4), "K")
	if o.mouth > 0.2:
		c.ball(Vector3(0, 24, 13.6), Vector3(6.0, o.mouth * 3.0, 1.0), "v", true)


## The last flame of the sun, in the great lantern at the top of the tower. It has burned
## for a hundred years on nothing, and it has decided it will burn on everything.
func _flame(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5 + o.raise * 3.0 - o.smash * 4.0
	c.lean = o.lean * 0.3
	c.turn = 0.3
	c.disc(Vector2(20.0, 12.0), "Kp")
	# The lantern's base: a brass dish on three feet.
	for i: int in 3:
		var turn: float = TAU * i / 3.0 + 0.5
		c.limb(
			Vector3(cos(turn) * 12.0, 8, sin(turn) * 9.0),
			Vector3(cos(turn) * 16.0, 0.5, sin(turn) * 12.0),
			1.6,
			1.6,
			BRASS
		)
	c.cone(Vector3(0, 6, 0), 6.0, Vector2(9.0, 7.0), Vector2(16.0, 12.0), BRASS)
	# The flame, in tongues that lick up, taller when it is angry.
	var tall: float = 1.0 + o.raise * 0.3 + o.cast * 0.2 + o.glow * 0.15
	var flick: float = o.phase * 2.0
	c.cone(Vector3(0, 12, 0), 34.0 * tall, Vector2(14.0, 11.0), Vector2(1.0, 1.0), "RqYz")
	for i: int in 6:
		var turn: float = TAU * i / 6.0 + 0.3
		var root: Vector3 = Vector3(cos(turn) * 9.0, 16.0, sin(turn) * 7.0)
		var tip: Vector3 = (
			root
			+ Vector3(
				cos(turn) * 4.0 + sin(flick + i) * 2.0,
				(14.0 + (i % 3) * 6.0) * tall,
				sin(turn) * 3.0
			)
		)
		c.limb(root, tip, 4.0, 0.4, FLAME, true)
	c.ball(Vector3(0, 24, 4.0), Vector3(7.0, 9.0, 3.0), "Yzww", true)
	# Its face, in the white of the middle.
	if o.hurt == 0.0:
		for side: int in [-1, 1]:
			c.ball(Vector3(side * 3.0, 28, 7.6), Vector3(1.4, 1.8, 0.6), "q")
	var open: float = 0.6 + o.mouth * 2.0 + o.cast
	c.ball(Vector3(0, 22, 7.6), Vector3(2.4, open, 0.6), "q")
	# The broken cage round it: four brass ribs.
	for i: int in 4:
		var turn: float = TAU * i / 4.0 + 0.8
		var low: Vector3 = Vector3(cos(turn) * 16.0, 12.0, sin(turn) * 12.0)
		var high: Vector3 = Vector3(
			cos(turn) * (10.0 + (i % 2) * 6.0), 46.0 - (i % 2) * 12.0, sin(turn) * 8.0
		)
		c.limb(low, high, 1.2, 1.0, BRASS)
	if o.glow > 0.0 or o.cast > 0.0:
		for i: int in 14:
			var turn: float = TAU * i / 14.0 - o.phase
			c.spark(Vector3(cos(turn) * 24.0, 28.0 + sin(turn) * 18.0, sin(turn) * 10.0), "z")
