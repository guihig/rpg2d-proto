class_name LevelGap
extends RefCounted
## What the gap in level between attacker and defender does to a hit (the old online-game
## rule that an enemy far above you is out of your league). A hero hits an enemy above
## them for less, and is hit harder by it, a share per level of the gap up to CAP levels.
## Below you nothing changes: those enemies are weaker by their own stats.

## A hero's hit on an enemy this many levels up loses this share per level, compounding.
const DEALT_PER_LEVEL: float = 0.9
## An enemy's hit on a hero this many levels down gains this share per level, compounding.
const TAKEN_PER_LEVEL: float = 1.1
const CAP: int = 10


## Damage multiplier for a hit from `attacker` (level) on `defender` (level). `on_hero`:
## the defender is the hero. 0 for a level means unknown: no change.
static func factor(attacker: int, defender: int, on_hero: bool) -> float:
	if attacker <= 0 or defender <= 0:
		return 1.0
	if on_hero:
		return pow(TAKEN_PER_LEVEL, clampi(attacker - defender, 0, CAP))
	return pow(DEALT_PER_LEVEL, clampi(defender - attacker, 0, CAP))


## The level of whoever stands behind `node` (a hero, an enemy, a boss), or 0.
static func level_of(node: Node) -> int:
	if node is Enemy:
		return (node as Enemy).level
	if node is Player:
		var hero: Character = (node as Player).character
		return hero.level if hero != null else 0
	return 0


## The multiplier for `info` landing on `defender`.
static func for_hit(info: DamageInfo, defender: Node) -> float:
	if info.source == null or not is_instance_valid(info.source) or defender == null:
		return 1.0
	return factor(level_of(info.source), level_of(defender), defender is Player)


## The `BossData.hit_scale` of the boss behind a hit's `source` (1 for anyone else).
static func boss_scale(source: Node) -> float:
	if source is Enemy and is_instance_valid(source):
		var boss: BossData = (source as Enemy).data as BossData
		if boss != null:
			return boss.hit_scale
	return 1.0
