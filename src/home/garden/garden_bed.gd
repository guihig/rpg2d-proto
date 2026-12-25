class_name GardenBed
extends RefCounted
## One bed of a garden: what is planted and how far it is. It grows on the world clock, so
## also while the hero sleeps or is in another land; wet soil doubles the speed. Nothing
## ever withers. Pure data, saved. All times are WorldClock.time (seconds).

## In-game hours the soil stays wet.
const WET_HOURS: float = 12.0
const WET_SPEED: float = 2.0
## What compost adds to a harvest.
const COMPOST_YIELD: int = 2
const HOUR: float = WorldClock.DAY_LENGTH / 24.0
## Share of the growing time after which it isn't a sprout anymore.
const YOUNG_FROM: float = 0.4

enum Stage { EMPTY, SPROUT, YOUNG, RIPE }

var seeds: SeedData
var composted: bool = false
## Hours of growth up to `_at`.
var _grown: float = 0.0
var _at: float = 0.0
var _wet_until: float = 0.0


func plant(p_seeds: SeedData, compost: bool, now: float) -> void:
	seeds = p_seeds
	composted = compost
	_grown = 0.0
	_at = now


func clear() -> void:
	seeds = null
	composted = false


func water(now: float) -> void:
	_grown = grown(now)
	_at = now
	_wet_until = now + WET_HOURS * HOUR


func is_wet(now: float) -> bool:
	return now < _wet_until


## Hours of growth it has had.
func grown(now: float) -> float:
	var past: float = maxf(0.0, now - _at)
	var wet: float = clampf(_wet_until - _at, 0.0, past)
	return _grown + (past + wet * (WET_SPEED - 1.0)) / HOUR


## In-game hours until it is ripe if nobody waters it again (0 = ripe).
func hours_left(now: float) -> float:
	if seeds == null:
		return 0.0
	var missing: float = maxf(0.0, seeds.hours - grown(now))
	var wet: float = maxf(0.0, _wet_until - maxf(now, _at)) / HOUR
	if missing <= wet * WET_SPEED:
		return missing / WET_SPEED
	return missing - wet * (WET_SPEED - 1.0)


func stage(now: float) -> Stage:
	if seeds == null:
		return Stage.EMPTY
	var share: float = grown(now) / seeds.hours
	if share >= 1.0:
		return Stage.RIPE
	return Stage.YOUNG if share >= YOUNG_FROM else Stage.SPROUT


func to_dict() -> Dictionary:
	return {
		"seeds": String(seeds.id) if seeds != null else "",
		"compost": composted,
		"grown": _grown,
		"at": _at,
		"wet_until": _wet_until,
	}


func load_dict(d: Dictionary) -> void:
	seeds = ItemDB.get_item(StringName(str(d.get("seeds", "")))) as SeedData
	composted = bool(d.get("compost", false))
	_grown = float(d.get("grown", 0.0))
	_at = float(d.get("at", 0.0))
	_wet_until = float(d.get("wet_until", 0.0))
