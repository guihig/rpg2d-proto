class_name EnemyCaster
extends Node
## An enemy's spellcasting: the cast that is running, each spell's cooldown and
## the lock after an interrupt. Every Enemy makes one; the states (Cast, a nest's
## Brood, a boss's Fight) begin a cast, advance it and act when it is done.

signal started(spell: SpellData)
## The cast ended: `completed`, or cut short (interrupted, dead, new boss phase).
signal ended(spell: SpellData, completed: bool)
signal interrupted(spell: SpellData)

## An ally below this share of its HP is worth mending.
const MEND_BELOW: float = 0.8

## The spell being cast, or null.
var spell: SpellData
var elapsed: float = 0.0
## Seconds until it can cast interruptible spells again.
var lock_left: float = 0.0
var _cooldowns: Dictionary[StringName, float] = {}


func _physics_process(delta: float) -> void:
	lock_left = maxf(0.0, lock_left - delta)
	for id: StringName in _cooldowns:
		_cooldowns[id] = maxf(0.0, _cooldowns[id] - delta)


func is_casting() -> bool:
	return spell != null


func can_be_interrupted() -> bool:
	return spell != null and spell.interruptible


func is_locked() -> bool:
	return lock_left > 0.0


## 0 just begun … 1 done.
func progress() -> float:
	return clampf(elapsed / maxf(spell.cast_time, 0.01), 0.0, 1.0) if spell != null else 0.0


func time_left() -> float:
	return maxf(0.0, spell.cast_time - elapsed) if spell != null else 0.0


func is_ready(wanted: SpellData) -> bool:
	if wanted.interruptible and is_locked():
		return false
	return _cooldowns.get(wanted.id, 0.0) <= 0.0


func begin(wanted: SpellData) -> void:
	stop()
	spell = wanted
	elapsed = 0.0
	started.emit(spell)


## Runs the cast; true on the frame it completes (the caller then does it).
func advance(delta: float) -> bool:
	if spell == null:
		return false
	elapsed += delta
	if elapsed < spell.cast_time:
		return false
	_end(true)
	return true


## Cuts a cast short without locking anything. Nothing happens if none is running.
func stop() -> void:
	if spell != null:
		_end(false)


## Breaks an interruptible cast and locks such spells for `lock` seconds.
func interrupt(lock: float) -> bool:
	if not can_be_interrupted():
		return false
	var broken: SpellData = spell
	lock_left = maxf(lock_left, lock)
	_end(false)
	interrupted.emit(broken)
	return true


## The first spell in `spells` that is worth casting now, `distance` px from the
## player (null = none). `hurt_ally` says if there is someone to mend.
func choose(spells: Array[SpellData], distance: float, hurt_ally: bool) -> SpellData:
	for candidate: SpellData in spells:
		if not is_ready(candidate):
			continue
		if candidate.kind == SpellData.Kind.MEND:
			if hurt_ally:
				return candidate
		elif distance <= candidate.reach:
			return candidate
	return null


func _end(completed: bool) -> void:
	var done: SpellData = spell
	spell = null
	_cooldowns[done.id] = done.cooldown
	ended.emit(done, completed)
