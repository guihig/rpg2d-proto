extends RefCounted
## Lays out the talent wheel (data/talents/wheel.tres) for
## tools/build_content.gd: six wedges around a center, three rings, spokes,
## clusters around each major talent, class talents by the starts and capstones
## on the rim. What the talents do is in talent_content.gd.
## Saves use the keys made here, so keep them when you move things.

## [id, name, theme, color, class id, class name], clockwise from the top left.
const WEDGES: Array[Array] = [
	[&"might", "Might", "Standing in the fight", "e0584a", &"warrior", "Warrior"],
	[&"wild", "Wild", "Healing and lasting", "74b84a", &"druid", "Druid"],
	[&"spirit", "Spirit", "Spirits and Echoes", "3bb8b0", &"summoner", "Summoner"],
	[&"arcane", "Arcane", "Skills and mana", "8f7cf0", &"mage", "Mage"],
	[&"hunt", "Hunt", "Range and movement", "e8b83e", &"ranger", "Ranger"],
	[&"shadow", "Shadow", "Crits and timing", "c07ae8", &"rogue", "Rogue"],
]
const FIRST_ANGLE: float = -120.0
## [radius, spots per wedge], from the inside out.
const RINGS: Array[Array] = [[470.0, 5], [750.0, 10], [1070.0, 14]]
const START_RADIUS: float = 290.0
const DOOR_RADIUS: float = 385.0
const PETAL_RADII: Array[float] = [56.0, 104.0]
## Per spoke pair: [[radius, angle], [radius, angle], ring angle it starts
## from, ring angle it ends at]; mirrored to both sides of the wedge.
const SPOKES: Array[Array] = [
	[[560.0, 12.4], [658.0, 14.0], 12.0, 15.0],
	[[856.0, 14.6], [964.0, 15.0], 15.0, 15.0],
]
## [ring it hangs from, radius, cluster radius, angles].
const CLUSTERS: Array[Array] = [
	[0, 618.0, 46.0, [-22.5, 0.0, 22.5]],
	[1, 912.0, 52.0, [-22.0, -7.4, 7.4, 22.0]],
]
const CAPSTONE_ANGLES: Array[float] = [-12.0, 12.0]
const CAPSTONE_RADII: Array[float] = [1132.0, 1206.0]

var _wheel: TalentWheel
var _content: Object
var _small: Array[TalentData] = []
var _small_count: int = 0
var _wedge: int = 0
## Per ring: [spot, angle] pairs.
var _rings: Array[Array] = [[], [], []]


func build(content: Object) -> TalentWheel:
	_wheel = TalentWheel.new()
	_content = content
	for row: Array in WEDGES:
		_wheel.wedge_names.append(row[1])
		_wheel.wedge_themes.append(row[2])
		_wheel.wedge_colors.append(Color(row[3]))
		_wheel.wedge_classes.append(row[4])
	for w: int in WEDGES.size():
		_enter_wedge(w)
		_ring_spots()
	_link_rings()
	for w: int in WEDGES.size():
		_enter_wedge(w)
		_class_start()
		_spokes()
		_named_talents()
	return _wheel


func _enter_wedge(w: int) -> void:
	_wedge = w
	_small = _content.small(WEDGES[w][0])
	_small_count = 0


func _middle() -> float:
	return FIRST_ANGLE + _wedge * 60.0


func _ring_spots() -> void:
	for ring: int in RINGS.size():
		var count: int = RINGS[ring][1]
		for i: int in count:
			var angle: float = _middle() + (i - (count - 1) / 2.0) * 60.0 / count
			var spot: int = _add_small("r%d_%d" % [ring, i], _at(RINGS[ring][0], angle))
			_rings[ring].append([spot, angle])


func _link_rings() -> void:
	for ring: int in RINGS.size():
		var spots: Array = _rings[ring]
		for i: int in spots.size():
			_link(spots[i][0], spots[(i + 1) % spots.size()][0], RINGS[ring][0])


func _class_start() -> void:
	var row: Array = WEDGES[_wedge]
	var center: Vector2 = _at(START_RADIUS, _middle())
	var start: int = _add(_content.start(row[4], row[5]), center)
	var talents: Array[TalentData] = _content.class_talents(row[4])
	var last: int = start
	for i: int in talents.size():
		var inner: bool = i % 2 == 0
		var offset: Vector2 = _at(PETAL_RADII[i % 2], _middle() + 60.0 * (floori(i / 2.0) + 1))
		var spot: int = _add(talents[i], center + offset)
		_link(start if inner else last, spot)
		last = spot
	var door: int = _add_small("door", _at(DOOR_RADIUS, _middle()))
	_link(start, door)
	_link(door, _nearest(0, _middle()))


func _spokes() -> void:
	for ring: int in SPOKES.size():
		var spoke: Array = SPOKES[ring]
		for side: int in [-1, 1]:
			var key: String = "s%d%s" % [ring, "a" if side < 0 else "b"]
			var inner: int = _add_small(key + "0", _at(spoke[0][0], _middle() + side * spoke[0][1]))
			var outer: int = _add_small(key + "1", _at(spoke[1][0], _middle() + side * spoke[1][1]))
			_link(_nearest(ring, _middle() + side * spoke[2]), inner)
			_link(inner, outer)
			_link(outer, _nearest(ring + 1, _middle() + side * spoke[3]))


func _named_talents() -> void:
	var talents: Array[TalentData] = _content.named(WEDGES[_wedge][0])
	var next: int = 0
	for cluster: Array in CLUSTERS:
		for angle: float in cluster[3]:
			_cluster(cluster, _middle() + angle, talents[next], next)
			next += 1
	for i: int in CAPSTONE_ANGLES.size():
		var angle: float = _middle() + CAPSTONE_ANGLES[i]
		var gate: int = _add_small("gate%d" % i, _at(CAPSTONE_RADII[0], angle))
		_link(_nearest(2, angle), gate)
		_link(gate, _add(talents[next + i], _at(CAPSTONE_RADII[1], angle)))


## Four small talents around a major one: in at the bottom, around either side.
func _cluster(cluster: Array, angle: float, talent: TalentData, number: int) -> void:
	var center: Vector2 = _at(cluster[1], angle)
	var around: Array[int] = []
	for turn: float in [180.0, 90.0, -90.0, 0.0]:
		around.append(
			_add_small("c%d_%d" % [number, around.size()], center + _at(cluster[2], angle + turn))
		)
	_link(_nearest(cluster[0], angle), around[0])
	_link(around[0], around[1])
	_link(around[0], around[2])
	_link(around[1], around[3])
	_link(around[2], around[3])
	_link(around[3], _add(talent, center))


func _nearest(ring: int, angle: float) -> int:
	var best: Array = _rings[ring][0]
	for spot: Array in _rings[ring]:
		if _gap(spot[1], angle) < _gap(best[1], angle):
			best = spot
	return best[0]


func _gap(a: float, b: float) -> float:
	return absf(wrapf(a - b, -180.0, 180.0))


func _at(radius: float, degrees: float) -> Vector2:
	return (Vector2.from_angle(deg_to_rad(degrees)) * radius).snappedf(0.1)


func _add_small(place: String, position: Vector2) -> int:
	var talent: TalentData = _small[_small_count % _small.size()]
	_small_count += 1
	return _put(StringName("%s_%s" % [WEDGES[_wedge][0], place]), talent, position)


func _add(talent: TalentData, position: Vector2) -> int:
	return _put(talent.id, talent, position)


func _put(key: StringName, talent: TalentData, position: Vector2) -> int:
	_wheel.keys.append(key)
	_wheel.talents.append(talent)
	_wheel.positions.append(position)
	_wheel.wedges.append(_wedge)
	return _wheel.size() - 1


func _link(a: int, b: int, ring_radius: float = 0.0) -> void:
	_wheel.links.append_array([a, b])
	_wheel.link_radii.append(ring_radius)
