class_name TalentBook
extends RefCounted
## A character's talents on the TalentWheel: the spots taken, always linked to
## the class's start. Points come from the character level and from combat
## skills. Character keeps `level` and `skill_points` in sync.

signal changed

const POINTS_PER_LEVEL: int = 2
## One point per this many levels of the class's attack skill and of Defense.
const SKILL_LEVELS_PER_POINT: int = 5

var class_data: ClassData
var wheel: TalentWheel
var level: int = 1
var skill_points: int = 0
## Taken spots in the order they were taken; the free start is first.
var taken: Dictionary[int, bool] = {}

var _values: Dictionary[StringName, float] = {}
## Powers of the gear worn (EquipmentData.specials, summed).
var _gear: Dictionary[StringName, float] = {}
var _tuned: Dictionary[StringName, SkillData] = {}


func _init(p_class: ClassData = null) -> void:
	class_data = p_class
	wheel = TalentWheel.main()
	_restart()


func points_total() -> int:
	return POINTS_PER_LEVEL * (level - 1) + skill_points


func points_spent() -> int:
	return maxi(0, taken.size() - 1)


func points_free() -> int:
	return points_total() - points_spent()


func has(spot: int) -> bool:
	return taken.has(spot)


func has_talent(id: StringName) -> bool:
	return taken.has(wheel.keys.find(id))


## The spots that must be taken to get to `spot`, itself included.
func path_to(spot: int) -> PackedInt32Array:
	return wheel.path_to(spot, taken, class_data.id)


## Why `spot` can't be taken now, with the whole path to it ("" = it can).
func block_reason(spot: int) -> String:
	if taken.has(spot):
		return "Taken"
	if not wheel.talents[spot].finished:
		return "Not made yet"
	if not wheel.is_open_to(spot, class_data.id):
		return "Not your class"
	var path: PackedInt32Array = path_to(spot)
	for step: int in path:
		if level < wheel.talents[step].level_required:
			return "Needs level %d" % wheel.talents[step].level_required
	if path.is_empty() or path.size() > points_free():
		return "Needs %d points" % path.size()
	return ""


## Takes `spot` and the shortest path to it.
func learn(spot: int) -> bool:
	if block_reason(spot) != "":
		return false
	for step: int in path_to(spot):
		taken[step] = true
	_refresh()
	return true


## Gives back `spot` and whatever is no longer linked. Returns points freed.
func refund(spot: int) -> int:
	var start: int = wheel.start_of(class_data.id)
	if spot == start or not taken.has(spot):
		return 0
	var before: int = taken.size()
	taken = wheel.still_linked(taken, start, spot)
	_refresh()
	return before - taken.size()


func reset() -> void:
	_restart()
	_refresh()


## Sets the powers of the gear worn; they add up with the talents' specials.
func set_gear_specials(specials: Dictionary[StringName, float]) -> void:
	_gear = specials
	_recount()


## Sum of `special` over the taken talents and the gear worn.
func value(special: StringName) -> float:
	return _values.get(special, 0.0)


## Stat changes of the taken talents, one per stat, tagged with `source`.
func modifiers(source: StringName) -> Array[StatModifier]:
	var sums: Dictionary[StringName, Vector2] = {}
	for talent: TalentData in taken_talents():
		for mod: StatModifier in talent.modifiers:
			var stat: StringName = class_data.attack_stat if mod.stat == &"power" else mod.stat
			sums[stat] = sums.get(stat, Vector2.ZERO) + Vector2(mod.flat, mod.percent)
	var result: Array[StatModifier] = []
	for stat: StringName in sums:
		result.append(StatModifier.create(stat, sums[stat].x, sums[stat].y, source))
	return result


func taken_talents() -> Array[TalentData]:
	var result: Array[TalentData] = []
	for spot: int in taken:
		result.append(wheel.talents[spot])
	return result


## `skill` with every talent change applied (the skill itself if none does).
func tuned_skill(skill: SkillData) -> SkillData:
	if skill == null:
		return null
	if not _tuned.has(skill.id):
		_tuned[skill.id] = SkillTuner.tune(
			skill, class_data.skills.find(skill), taken_talents(), _values
		)
	return _tuned[skill.id]


func to_array() -> Array[String]:
	var result: Array[String] = []
	for spot: int in taken:
		if wheel.talents[spot].kind != TalentData.Kind.START:
			result.append(String(wheel.keys[spot]))
	return result


## Unknown spots and any left without a link are dropped. If the points don't
## cover the rest (e.g. after a rebalance), everything is refunded.
func load_array(saved: Array) -> void:
	_restart()
	for key: Variant in saved:
		var spot: int = wheel.keys.find(StringName(str(key)))
		if spot >= 0 and wheel.is_open_to(spot, class_data.id):
			taken[spot] = true
	taken = wheel.still_linked(taken, wheel.start_of(class_data.id))
	if points_free() < 0:
		_restart()
	_refresh()


func _restart() -> void:
	taken = {}
	if class_data != null and wheel.start_of(class_data.id) >= 0:
		taken[wheel.start_of(class_data.id)] = true


func _refresh() -> void:
	_recount()
	changed.emit()


func _recount() -> void:
	_tuned.clear()
	_values = _gear.duplicate()
	for talent: TalentData in taken_talents():
		for special: StringName in talent.specials:
			_values[special] = value(special) + talent.specials[special]
