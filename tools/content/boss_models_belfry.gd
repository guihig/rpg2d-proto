extends RefCounted
## The Drowned Belfry's bosses as solids (see boss_canvas.gd for the space they are
## in): Old Clapperclaw, the Drowned Organist and the Thirteenth Bell.

const BossCanvas = preload("res://tools/content/boss_canvas.gd")
const BossPose = preload("res://tools/content/boss_pose.gd")
const FRONT: int = HeroPieces.FRONT
const SIDE: int = HeroPieces.SIDE

const BRONZE: String = "nyYz"
const PATINA: String = "btTu"
const SHELL: String = "rRqE"
const CORAL: String = "RqqE"
const CLOTH: String = "Kb1B"
const SKIN: String = "tTuw"


func draw(id: StringName, c: BossCanvas, o: BossPose) -> bool:
	match id:
		&"clapperclaw":
			_clapperclaw(c, o)
		&"drowned_organist":
			_organist(c, o)
		&"thirteenth_bell":
			_bell(c, o)
		_:
			return false
	return true


## A hermit crab that moved into a cracked bell and rings it when it runs.
func _clapperclaw(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob * 0.5
	var rear: float = o.raise * 6.0 + o.cast * 3.0
	# The bell lies over its back, mouth to the front, tipped a little.
	var back: Vector3 = Vector3(0, 11.0 + rear * 0.4, -10.0)
	var swing: float = sin(o.phase) * (1.0 + o.rush * 2.0)
	c.cone(
		back,
		22.0,
		Vector2(16.0, 14.0),
		Vector2(9.5, 8.5),
		"bttTTu",
		{"tip": Vector3(swing, 0, -5.0)}
	)
	c.cone(back, 3.6, Vector2(17.6, 15.4), Vector2(16.4, 14.4), BRONZE)
	c.cone(back + Vector3(0, 10.5, -2.4), 2.2, Vector2(13.2, 11.6), Vector2(12.6, 11.0), BRONZE)
	var top: Vector3 = back + Vector3(swing, 22.0, -5.0)
	c.ball(top, Vector3(9.6, 5.0, 8.6), "bttTTu")
	c.limb(top + Vector3(-3.5, 4, 0), top + Vector3(0, 8, 0), 1.6, 1.6, BRONZE)
	c.limb(top + Vector3(3.5, 4, 0), top + Vector3(0, 8, 0), 1.6, 1.6, BRONZE)
	# The crack, and what grew on the rim since.
	for i: int in 4:
		c.ball(
			back + Vector3(9.0 - i * 1.2, 4.0 + i * 3.6, 12.0 - i * 2.4),
			Vector3(1.0, 2.2, 1.4),
			"k"
		)
	for bud: Vector3 in [Vector3(-13, 4, 6), Vector3(-11, 14, 3), Vector3(14, 6, -4)]:
		c.ball(back + bud, Vector3(2.6, 2.4, 2.4), CORAL)
	# The crab itself: a low head, stalked eyes, feelers.
	var head: Vector3 = Vector3(0, 9.0 + rear - o.smash * 2.0, 8.0 + o.thrust * 2.0 + o.smash * 2.0)
	c.ball(head, Vector3(9.5, 6.4, 7.0), SHELL)
	c.ball(head + Vector3(0, -2.6, 4.2), Vector3(5.0, 2.4 + o.mouth * 1.6, 3.4), "kr")
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 4.0, 9.0 - o.hurt * 5.0, 3.0)
		c.limb(head + Vector3(side * 3.0, 4, 2), eye, 1.3, 1.1, SHELL)
		c.ball(eye, Vector3(2.3, 2.3, 2.3), "zw" if o.hurt == 0.0 else "n")
		if o.hurt == 0.0:
			c.ball(eye + Vector3(0, 0, 1.8), Vector3(0.9, 1.3, 0.9), "k")
		c.limb(
			head + Vector3(side * 2.0, 1, 5),
			head + Vector3(side * (9.0 + sin(o.phase) * 1.5), 5, 14),
			0.7,
			0.5,
			"qE"
		)
		for i: int in 3:
			var hip: Vector3 = Vector3(side * 8.0, 7.0, 4.0 - i * 5.0)
			var foot: Vector3 = Vector3(side * (17.0 + i * 1.5), 0.8, 9.0 - i * 8.0)
			foot += o.foot(side if i % 2 == 0 else -side) * 0.7
			var knee: Vector3 = (hip + foot) * 0.5 + Vector3(side * 2.0, 6.0, 0)
			c.limb(hip, knee, 2.3, 1.9, SHELL)
			c.limb(knee, foot, 1.9, 0.8, SHELL)
		_claw(c, o, side, rear)
	if o.glow > 0.0:
		_bubbles(c, o, 24.0, 7)


## Its right claw holds the bell's own clapper, its left one is all pincer.
func _claw(c: BossCanvas, o: BossPose, side: int, rear: float) -> void:
	var from: Vector3 = Vector3(side * 8.0, 9.0 + rear * 0.6, 9.0)
	var hand: Vector3 = Vector3(side * 15.0, 9.0, 17.0) + o.foot(side) * 0.3
	hand = hand.lerp(Vector3(side * 17.0, 30.0, 12.0), maxf(o.raise, o.cast))
	hand = hand.lerp(Vector3(side * 6.0, 4.0, 26.0), maxf(o.smash, o.thrust))
	c.limb(from, (from + hand) * 0.5 + Vector3(side * 4.0, 1, 0), 2.8, 2.8, SHELL)
	c.limb((from + hand) * 0.5 + Vector3(side * 4.0, 1, 0), hand, 2.8, 3.4, SHELL)
	if side < 0:
		c.ball(hand, Vector3(4.6, 4.2, 4.6), SHELL)
		var tip: Vector3 = hand + Vector3(0, 3.0, 2.0).lerp(Vector3(0, 0, 4.0), o.smash)
		c.limb(tip, tip + Vector3(0, 6.0, 3.0).lerp(Vector3(0, -1, 7.0), o.smash), 1.4, 1.4, "1234")
		var knob: Vector3 = tip + Vector3(0, 8.0, 4.0).lerp(Vector3(0, -1, 9.0), o.smash)
		c.ball(knob, Vector3(4.2, 4.2, 4.2), "12345")
		return
	c.ball(hand + Vector3(0, 0, 1), Vector3(5.8, 5.2, 5.4), SHELL)
	var gape: float = 2.0 + o.mouth * 2.0 + o.raise * 2.0
	for jaw: int in [-1, 1]:
		c.limb(
			hand + Vector3(jaw * 2.4, 1.0, 4.0),
			hand + Vector3(jaw * gape, 2.0, 12.0),
			2.4,
			0.8,
			"RqEw"
		)


## She was playing when the tower went under. The organ grew into her.
func _organist(c: BossCanvas, o: BossPose) -> void:
	c.bob = o.bob
	c.lean = o.lean * 0.7
	# The pipes stand up behind her like wings, and blow light while she plays.
	for i: int in 9:
		var u: float = (i - 4) / 4.0
		var tall: float = 60.0 - absf(u) * 24.0 + sin(o.phase + i) * o.cast * 2.0
		var foot: Vector3 = Vector3(u * 18.0, 8.0, -9.0 + absf(u) * 2.0)
		var end: Vector3 = Vector3(u * 21.0, tall, -10.0)
		c.limb(foot, end, 2.5, 2.5, "btTTu" if i % 2 == 0 else "gtTuu")
		c.limb(end, end + Vector3(0, 1.4, 0), 2.9, 2.9, BRONZE)
		if o.glow > 0.0:
			c.ball(end + Vector3(0, 3.0, 0), Vector3(1.8, 2.4, 1.8), "cuw", true)
		c.ball(foot + Vector3(0, 7.0, 2.6), Vector3(1.4, 0.8, 0.8), "k")
	c.box(Vector3(0, 7.0, -6.0), Vector3(20.0, 5.0, 5.0), "nmlj")
	# A long wet gown; the keys run around her hips.
	c.cone(
		Vector3(0, 1.5, 0),
		25.0,
		Vector2(14.0, 11.0),
		Vector2(6.5, 5.4),
		CLOTH,
		{"folds": 9.0, "phase": o.phase * 0.5, "hem": 3.0, "panel": "45ww", "panel_width": 0.3}
	)
	for i: int in 14:
		var turn: float = TAU * i / 14.0
		var at: Vector3 = Vector3(sin(turn) * 13.0, 17.0, cos(turn) * 10.0)
		c.limb(at, at + Vector3(sin(turn), 0, cos(turn)) * 2.6, 1.5, 1.3, "5w" if i % 3 else "K1")
	c.ball(Vector3(0, 31, 0), Vector3(8.4, 7.4, 6.2), CLOTH)
	c.ball(Vector3(0, 35.5, 0.6), Vector3(8.8, 3.0, 6.6), "45ww")
	# Veil, a still face, coral for a crown.
	var head: Vector3 = Vector3(0, 44.0 - o.hurt * 2.0, 1.0 + o.thrust * 1.5)
	c.ball(head + Vector3(0, 0.4, -1.4), Vector3(8.2, 8.8, 7.8), "45ww")
	c.cone(Vector3(0, 26.0, -3.0), 16.0, Vector2(9.5, 6.0), Vector2(7.4, 6.2), "45ww", {"hem": 3.0})
	c.ball(head + Vector3(0, -0.8, 2.4), Vector3(5.6, 6.4, 5.4), SKIN)
	for side: int in [-1, 1]:
		var eye: Vector3 = head + Vector3(side * 2.3, 0.0, 7.4)
		c.ball(eye, Vector3(1.4, 1.5 if o.hurt == 0.0 else 0.6, 1.0), "K")
		if o.glow > 0.0:
			c.ball(eye + Vector3(0, 0, 0.8), Vector3(0.9, 0.9, 0.9), "uw", true)
	c.ball(head + Vector3(0, -4.0, 6.6), Vector3(1.4, 0.7 + o.mouth * 1.8, 1.0), "Kb")
	for i: int in 7:
		var u: float = (i - 3) / 3.0
		var root: Vector3 = head + Vector3(u * 6.4, 6.6 - absf(u) * 2.4, 1.0)
		var tip: Vector3 = root + Vector3(u * 4.0, 7.0 - absf(u) * 2.0, 0)
		c.limb(root, tip, 1.6, 0.9, CORAL)
		c.limb((root + tip) * 0.5, tip + Vector3(u * 2.0 + 1.4, -1.6, 1.0), 1.0, 0.7, CORAL)
	# Four hands: two play, two reach.
	for side: int in [-1, 1]:
		var low_from: Vector3 = Vector3(side * 6.5, 28, 2)
		var keys: Vector3 = Vector3(side * (9.0 + sin(o.phase + side) * 2.0), 18.5, 12.0)
		c.limb(low_from, keys, 2.4, 1.8, SKIN)
		c.ball(keys, Vector3(2.2, 1.6, 2.6), SKIN)
		var shoulder: Vector3 = Vector3(side * 8.4, 34, 0)
		var hand: Vector3 = o.hand(side, shoulder, Vector3(side * 16.0, 25, 5), 14.0)
		var elbow: Vector3 = (shoulder + hand) * 0.5 + Vector3(side * 4.0, -2.0, -1.0)
		c.limb(shoulder, elbow, 3.4, 3.4, CLOTH)
		c.limb(elbow, hand, 3.6, 4.4, CLOTH)
		c.ball(hand, Vector3(2.8, 2.8, 2.8), SKIN)
		for finger: int in [-1, 0, 1]:
			c.limb(hand, hand + Vector3(finger * 2.6, -1.0, 4.4), 1.0, 0.6, SKIN)
	if o.glow > 0.0:
		_bubbles(c, o, 23.0, 9)


## The town cast twelve. This one was in the tower anyway.
func _bell(c: BossCanvas, o: BossPose) -> void:
	c.lean = o.lean * 0.6
	var swing: float = sin(o.phase) * (2.0 if o.stride > 0.0 else 0.8)
	var lift: float = 9.0 + o.bob * 1.4 + o.raise * 5.0 + o.cast * 3.0 - o.smash * 8.0
	var mouth: Vector3 = Vector3(0, lift, 0)
	# What is inside: the dark, one eye, and a clapper like a tongue.
	c.disc(Vector2(17.0, 14.0), "Kb")
	c.cone(mouth + Vector3(0, -1.0, 0), 4.0, Vector2(17.0, 14.5), Vector2(17.0, 14.5), "kK")
	var tongue: Vector3 = Vector3(swing * 1.6, maxf(2.6, lift - 6.0), 3.0 + o.thrust * 7.0)
	if o.smash < 0.6:
		c.limb(mouth + Vector3(0, 3, 0), tongue, 1.8, 2.2, "123")
		c.ball(tongue, Vector3(4.4, 4.0, 4.4), "12345")
	# The bell: a broad lip, bands, a waist, a crown.
	var tip: Vector3 = Vector3(swing, 0, 0)
	var body: Dictionary = {"tip": tip}
	c.cone(mouth, 6.0, Vector2(21.0, 18.0), Vector2(18.0, 15.4), "nyYYz")
	c.cone(mouth, 2.0, Vector2(21.8, 18.8), Vector2(21.4, 18.4), PATINA)
	c.cone(mouth + Vector3(0, 6, 0), 26.0, Vector2(17.6, 15.0), Vector2(11.5, 10.0), "nyyYYz", body)
	c.ball(mouth + Vector3(swing, 32, 0), Vector3(11.8, 7.0, 10.2), "nyyYYz")
	for band: float in [7.0, 27.5]:
		var wide: float = lerpf(18.4, 12.6, band / 32.0)
		c.cone(
			mouth + Vector3(swing * band / 32.0, band, 0),
			2.0,
			Vector2(wide, wide * 0.86),
			Vector2(wide - 0.4, wide * 0.84),
			PATINA
		)
	# Runs of green, a crack that glows, a face nobody engraved.
	for run: Vector3 in [Vector3(-10, 24, 7), Vector3(11, 20, 7), Vector3(4, 25, -9)]:
		c.limb(mouth + run + tip * 0.6, mouth + run + Vector3(run.x * 0.2, -9, 1), 1.6, 0.8, "tTT")
	var face: Vector3 = mouth + Vector3(swing * 0.5, 18.0, 12.6)
	var open: float = 0.0 if o.hurt > 0.0 else 1.0
	c.ball(face + Vector3(0, 1.5, -1.0), Vector3(7.2, 1.4 + open * 3.4, 2.6), "kK")
	if open > 0.0:
		c.ball(face + Vector3(0, 1.5, 0.6), Vector3(4.0, 3.8, 2.4), "Tuww", true)
		c.ball(face + Vector3(0, 1.5, 2.6), Vector3(1.4, 2.8, 1.0), "k")
	c.limb(face + Vector3(5, -3, -0.6), face + Vector3(8, -9, -0.6), 0.9, 0.7, "uw")
	c.limb(face + Vector3(8, -9, -0.6), face + Vector3(6, -14, 1.0), 0.7, 0.6, "uw")
	# The headstock it tore loose, with its broken yoke for shoulders.
	var stock: Vector3 = mouth + Vector3(swing, 41.0, 0)
	c.limb(stock + Vector3(-4, -4, 0), stock + Vector3(-3, 1, 0), 1.8, 1.8, "1234")
	c.limb(stock + Vector3(4, -4, 0), stock + Vector3(3, 1, 0), 1.8, 1.8, "1234")
	c.limb(stock + Vector3(-15, 2, 0), stock + Vector3(15, 2, 0), 3.0, 3.0, "nmlj")
	for side: int in [-1, 1]:
		c.ball(stock + Vector3(side * 15.5, 2, 0), Vector3(2.4, 3.6, 3.6), "1234")
		# Chains for arms, a little bell at the end of each.
		var from: Vector3 = stock + Vector3(side * 14.0, 0, 0)
		var hand: Vector3 = o.hand(side, from, Vector3(side * 25.0, 20.0 + lift, 5), 11.0)
		hand.y = maxf(hand.y, 8.0)
		for i: int in 7:
			var t: float = (i + 1) / 8.0
			var sag: float = sin(t * PI) * 5.0
			var link: Vector3 = from.lerp(hand, t) + Vector3(side * sag, -sag * 0.6, 0)
			c.ball(link, Vector3(1.7, 1.7, 1.7) if i % 2 else Vector3(1.2, 2.0, 1.2), "1234")
		c.cone(hand + Vector3(0, -7, 0), 6.0, Vector2(5.0, 5.0), Vector2(2.8, 2.8), BRONZE)
		c.ball(hand + Vector3(0, -1, 0), Vector3(2.9, 2.0, 2.9), BRONZE)
		c.ball(hand + Vector3(0, -7.4, 1.0), Vector3(1.5, 1.5, 1.5), "123")
	if o.glow > 0.0:
		_bubbles(c, o, 27.0, 10)


## Air that rises around a caster.
func _bubbles(c: BossCanvas, o: BossPose, wide: float, count: int) -> void:
	for i: int in count:
		var turn: float = TAU * i / count + o.phase / count
		var up: float = 5.0 + fmod(i * 9.0 + o.phase * 4.0, 34.0)
		c.spark(Vector3(sin(turn) * wide, up, cos(turn) * wide * 0.7), "u" if i % 2 else "w", 1)
