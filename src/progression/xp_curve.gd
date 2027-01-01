class_name XpCurve
extends RefCounted
## Experience curves. All pure/static so they are easy to test and tune.

const MAX_LEVEL: int = 50
const MAX_SKILL_LEVEL: int = 50
## The character curve: 45 × level^1.6 × 1.03^(level - 1). The last factor makes each
## level dearer than the one before by more the higher you are (level 10 costs 2337, 30
## costs 24484, 49 costs 94127). It was 15 × level^1.6 until 2026-12-27; quests carry
## most of a hero's levels now, kills a little (EnemyScaling.KILL_XP).
const LEVEL_XP: float = 45.0
const LEVEL_GROWTH: float = 1.03

static var _skill_table: PackedInt32Array = []


## XP needed to go from `level` to `level + 1` (character levels).
static func xp_to_next(level: int) -> int:
	return roundi(LEVEL_XP * pow(level, 1.6) * pow(LEVEL_GROWTH, level - 1))


## Total XP for skill `level`, RuneScape-style (level 2 = 83 XP, ~+10%/level).
static func skill_xp_for_level(level: int) -> int:
	if _skill_table.is_empty():
		_build_skill_table()
	return _skill_table[clampi(level, 1, MAX_SKILL_LEVEL)]


static func skill_level_for_xp(xp: int) -> int:
	if _skill_table.is_empty():
		_build_skill_table()
	var level: int = 1
	while level < MAX_SKILL_LEVEL and xp >= _skill_table[level + 1]:
		level += 1
	return level


static func _build_skill_table() -> void:
	_skill_table.resize(MAX_SKILL_LEVEL + 1)
	_skill_table[0] = 0
	_skill_table[1] = 0
	var points: float = 0.0
	for level: int in range(1, MAX_SKILL_LEVEL):
		points += floorf(level + 300.0 * pow(2.0, level / 7.0))
		_skill_table[level + 1] = floori(points / 4.0)
