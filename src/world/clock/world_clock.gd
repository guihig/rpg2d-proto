class_name WorldClock
extends RefCounted
## The saved world clock (game time, docs/OPEN_WORLD.md): one in-game day is
## DAY_LENGTH seconds of play. Raids lock their loot until the next day once
## you've looted them (`lockouts`: raid id -> the day it was looted).
## The same clock drives day and night outdoors (open world phase 7):
## `daylight()` is 1 by day (07:00–18:00), 0 at night (21:00–04:00) and ramps
## at dusk and dawn; it is night while daylight is under NIGHT_BELOW
## (about 20:00–05:00, 7.5 minutes of each 20-minute day).
## Pure data; Character owns one and saves it; GameState advances it.

const DAY_LENGTH: float = 1200.0
## The hour at time 0 (a new character starts the morning).
const START_HOUR: float = 6.0
const DAY_FROM: float = 7.0
const DUSK_FROM: float = 18.0
const NIGHT_FROM: float = 21.0
const DAWN_FROM: float = 4.0
const NIGHT_BELOW: float = 0.35

## In-game hours awake before you can rest again.
const AWAKE_HOURS: float = 6.0

var time: float = 0.0
## When the last rest ended (below 0 = never rested).
var last_rest: float = -1.0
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
	return "Day %d · %s" % [day() + 1, hour_text()]


## "14:05".
func hour_text() -> String:
	var minutes: int = floori(hour() * 60.0)
	return "%02d:%02d" % [minutes / 60, minutes % 60]


## The hour of the day, 0.0 up to 24.0 (a day starts at START_HOUR).
func hour() -> float:
	return fmod(START_HOUR + fmod(time, DAY_LENGTH) / DAY_LENGTH * 24.0, 24.0)


## 1 by day, 0 at night, in between at dusk and dawn.
func daylight() -> float:
	return daylight_at(hour())


func is_night() -> bool:
	return daylight() < NIGHT_BELOW


## Moves the clock forward to the next `at` o'clock (resting; this can cross
## into the next day, which resets raid lockouts).
func skip_to(at: float) -> void:
	time += fposmod(at - hour(), 24.0) / 24.0 * DAY_LENGTH


## Marks the end of a rest.
func slept() -> void:
	last_rest = time


## In-game hours until you are tired enough to rest again (0 = you are).
func hours_awake_left() -> float:
	if last_rest < 0.0 or last_rest > time:
		return 0.0
	return maxf(0.0, AWAKE_HOURS - (time - last_rest) / DAY_LENGTH * 24.0)


## Moves the clock to `at` o'clock within the current day (the day still
## starts at START_HOUR, so raid lockouts don't change). For bots and tests.
func set_hour(at: float) -> void:
	var into_day: float = fposmod(at - START_HOUR, 24.0) / 24.0 * DAY_LENGTH
	time = day() * DAY_LENGTH + into_day


static func daylight_at(at: float) -> float:
	if at >= DAY_FROM and at <= DUSK_FROM:
		return 1.0
	if at > DUSK_FROM and at < NIGHT_FROM:
		return 1.0 - (at - DUSK_FROM) / (NIGHT_FROM - DUSK_FROM)
	if at >= DAWN_FROM and at < DAY_FROM:
		return (at - DAWN_FROM) / (DAY_FROM - DAWN_FROM)
	return 0.0


func is_locked(raid_id: StringName) -> bool:
	return lockouts.get(raid_id, -1) == day()


## Marks `raid_id` looted today.
func lock(raid_id: StringName) -> void:
	lockouts[raid_id] = day()


func to_dict() -> Dictionary:
	var locks: Dictionary = {}
	for id: StringName in lockouts:
		locks[String(id)] = lockouts[id]
	return {"time": time, "lockouts": locks, "last_rest": last_rest}


func load_dict(d: Dictionary) -> void:
	time = float(d.get("time", 0.0))
	last_rest = float(d.get("last_rest", -1.0))
	lockouts.clear()
	var locks: Dictionary = d.get("lockouts", {})
	for id: String in locks:
		lockouts[StringName(id)] = int(locks[id])
