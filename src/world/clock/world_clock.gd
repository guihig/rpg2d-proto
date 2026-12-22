class_name WorldClock
extends RefCounted
## The saved world clock (game time, docs/OPEN_WORLD.md): one in-game day is
## DAY_LENGTH seconds of play. Raids lock their loot until the next day once
## you've looted them (`lockouts`: raid id -> the day it was looted).
## Pure data; Character owns one and saves it; GameState advances it.

const DAY_LENGTH: float = 1200.0

var time: float = 0.0
var lockouts: Dictionary[StringName, int] = {}


func advance(delta: float) -> void:
	time += delta


## Days since the character was made (0 on the first day).
func day() -> int:
	return floori(time / DAY_LENGTH)


## Seconds until the next day (when lockouts reset).
func time_to_reset() -> float:
	return DAY_LENGTH - fmod(time, DAY_LENGTH)


## "Day 3 · 14:05": a 24-hour clock over the day, starting at 06:00.
func text() -> String:
	var minutes: int = floori(fmod(time, DAY_LENGTH) / DAY_LENGTH * 1440.0) + 360
	return "Day %d · %02d:%02d" % [day() + 1, (minutes / 60) % 24, minutes % 60]


func is_locked(raid_id: StringName) -> bool:
	return lockouts.get(raid_id, -1) == day()


## Marks `raid_id` looted today.
func lock(raid_id: StringName) -> void:
	lockouts[raid_id] = day()


func to_dict() -> Dictionary:
	var locks: Dictionary = {}
	for id: StringName in lockouts:
		locks[String(id)] = lockouts[id]
	return {"time": time, "lockouts": locks}


func load_dict(d: Dictionary) -> void:
	time = float(d.get("time", 0.0))
	lockouts.clear()
	var locks: Dictionary = d.get("lockouts", {})
	for id: String in locks:
		lockouts[StringName(id)] = int(locks[id])
