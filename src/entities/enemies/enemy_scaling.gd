class_name EnemyScaling
extends RefCounted
## Enemy levels (open world camps; docs/OPEN_WORLD.md). An EnemyData is tuned
## for its own `level`; a camp can field it higher or lower:
##   HP +20% and attack +10% per level above (down to half below).
## XP grows +25% per level above the base, then shrinks with the gap to the
## player (WoW's "grey" enemies): 3 levels below you 60%, 4 → 30%, 5+ → 10%.

const HP_PER_LEVEL: float = 0.2
const ATTACK_PER_LEVEL: float = 0.1
const XP_PER_LEVEL: float = 0.25
## The share of its XP a kill pays (not bosses: Enemy.xp_for). Quests carry the levels.
const KILL_XP: float = 0.3
## Player level minus enemy level -> XP share (below 3 = full).
const GAP_XP: Dictionary[int, float] = {3: 0.6, 4: 0.3}
const GREY_XP: float = 0.1
const GREY_GAP: int = 5
## Level tag colors (open world phase 8), by enemy level minus yours.
const TAG_RED: Color = Color("ff5a4a")
const TAG_ORANGE: Color = Color("ff9f3a")
const TAG_YELLOW: Color = Color("ffe066")
const TAG_GREEN: Color = Color("7ee07a")
const TAG_GREY: Color = Color("9a98a8")


## `base` (tuned for `base_level`) adjusted for `level`. Returns a copy.
static func stats(base: StatBlock, base_level: int, level: int) -> StatBlock:
	var out: StatBlock = base.duplicate()
	var steps: int = level - base_level
	if steps == 0:
		return out
	out.max_hp = maxi(1, roundi(base.max_hp * maxf(0.5, 1.0 + HP_PER_LEVEL * steps)))
	out.attack = maxi(1, roundi(base.attack * maxf(0.5, 1.0 + ATTACK_PER_LEVEL * steps)))
	return out


## XP for killing an enemy of `level` (base xp `base_xp` at `base_level`) at
## player level `player_level`. Never below 1.
static func xp(base_xp: int, base_level: int, level: int, player_level: int) -> int:
	var amount: float = base_xp * maxf(0.5, 1.0 + XP_PER_LEVEL * (level - base_level))
	var gap: int = player_level - level
	if gap >= GREY_GAP:
		amount *= GREY_XP
	elif GAP_XP.has(gap):
		amount *= GAP_XP[gap]
	return maxi(1, roundi(amount))


## The level tag's color for an enemy of `level` seen by a player of
## `player_level`: red 3+ above, orange 1–2 above, yellow up to 2 below, green
## while XP shrinks (3–4 below), grey when it barely gives any (5+ below).
static func tag_color(level: int, player_level: int) -> Color:
	var diff: int = level - player_level
	if diff >= 3:
		return TAG_RED
	if diff >= 1:
		return TAG_ORANGE
	if -diff >= GREY_GAP:
		return TAG_GREY
	if GAP_XP.has(-diff):
		return TAG_GREEN
	return TAG_YELLOW
