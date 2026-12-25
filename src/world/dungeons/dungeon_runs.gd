class_name DungeonRuns
extends RefCounted
## What is done in the current run of each open dungeon (OpenDungeon), saved in
## Character.dungeon_runs: dead bosses, cleared camps, broken nests and mined
## veins stay that way until a new run starts. Dying or walking out keeps the run.
## Keys look like &"boss:pale_regent", &"camp:Camp3" or &"vein:Vein2".

## Dungeon id -> {key: true}
var _done: Dictionary[StringName, Dictionary] = {}
## Dungeon id -> runs started after the first.
var _resets: Dictionary[StringName, int] = {}
## Raid id -> the in-game day (WorldClock.day) its run began.
var _days: Dictionary[StringName, int] = {}


static func boss_key(boss_id: StringName) -> StringName:
	return StringName("boss:%s" % boss_id)


static func camp_key(camp_name: StringName) -> StringName:
	return StringName("camp:%s" % camp_name)


static func vein_key(vein_name: StringName) -> StringName:
	return StringName("vein:%s" % vein_name)


func is_done(dungeon: StringName, key: StringName) -> bool:
	return _done.has(dungeon) and _done[dungeon].has(key)


func mark(dungeon: StringName, key: StringName) -> void:
	if not _done.has(dungeon):
		_done[dungeon] = {}
	_done[dungeon][key] = true


## How many of `keys` are done.
func count(dungeon: StringName, keys: Array[StringName]) -> int:
	var total: int = 0
	for key: StringName in keys:
		if is_done(dungeon, key):
			total += 1
	return total


## Every boss that is dead in a run that still goes on.
func bosses_done() -> Array[StringName]:
	var out: Array[StringName] = []
	for dungeon: StringName in _done:
		for key: StringName in _done[dungeon]:
			if String(key).begins_with("boss:"):
				out.append(StringName(String(key).trim_prefix("boss:")))
	return out


## True once anything was done in this run.
func is_started(dungeon: StringName) -> bool:
	return _done.has(dungeon) and not _done[dungeon].is_empty()


## The run's number, from 1.
func number(dungeon: StringName) -> int:
	return _resets.get(dungeon, 0) + 1


## Everything is alive again.
func start_new(dungeon: StringName) -> void:
	_done.erase(dungeon)
	_resets[dungeon] = _resets.get(dungeon, 0) + 1


## A raid's run belongs to one in-game day: on a later `day` everything is alive
## again.
func start_day(dungeon: StringName, day: int) -> void:
	if _days.get(dungeon, -1) == day:
		return
	if is_started(dungeon):
		start_new(dungeon)
	_days[dungeon] = day


func to_dict() -> Dictionary:
	var out: Dictionary = {}
	for dungeon: StringName in _done:
		out[String(dungeon)] = {
			"done": _done[dungeon].keys().map(func(k: StringName) -> String: return String(k)),
			"resets": _resets.get(dungeon, 0),
		}
	for dungeon: StringName in _resets:
		if not out.has(String(dungeon)):
			out[String(dungeon)] = {"done": [], "resets": _resets[dungeon]}
	for dungeon: StringName in _days:
		if not out.has(String(dungeon)):
			out[String(dungeon)] = {"done": [], "resets": 0}
		out[String(dungeon)]["day"] = _days[dungeon]
	return out


func load_dict(d: Dictionary) -> void:
	_done.clear()
	_resets.clear()
	_days.clear()
	for dungeon: String in d:
		for key: Variant in d[dungeon].get("done", []):
			mark(StringName(dungeon), StringName(str(key)))
		_resets[StringName(dungeon)] = maxi(0, int(d[dungeon].get("resets", 0)))
		if d[dungeon].has("day"):
			_days[StringName(dungeon)] = int(d[dungeon]["day"])
