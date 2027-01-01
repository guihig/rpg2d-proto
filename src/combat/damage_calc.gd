class_name DamageCalc
extends RefCounted
## Pure damage formulas. No scene access, so it stays fully testable.

## Defense constant: defense == DEFENSE_K halves incoming damage.
const DEFENSE_K: float = 50.0
## Damage types: armor counts only this much against magic.
const PHYSICAL: StringName = &"physical"
const MAGIC: StringName = &"magic"
const MAGIC_DEFENSE: float = 0.5
## Crit chance stops here; what is above it adds to the crit multiplier one for one
## (a rogue at 141% crits 75% of the time for 0.66 more). Uncapped, rogue gear passed
## 100% by level 9 and every crit roll after that did nothing.
const CRIT_CAP: float = 0.75


## Outgoing damage before the target's defense. Returns {amount: int, is_crit: bool}.
## `power` scales the hit (e.g. 2.5 for a charged attack).
static func roll_outgoing(
	base_damage: float,
	attack: float,
	crit_chance: float,
	crit_multiplier: float,
	rng: RandomNumberGenerator,
	power: float = 1.0
) -> Dictionary:
	var raw: float = (base_damage + attack) * power
	var is_crit: bool = rng.randf() < minf(crit_chance, CRIT_CAP)
	if is_crit:
		raw *= crit_multiplier + maxf(0.0, crit_chance - CRIT_CAP)
	return {"amount": maxi(1, roundi(raw)), "is_crit": is_crit}


## The share of `defense` that counts against a hit of `type`.
static func defense_against(type: StringName, defense: float) -> float:
	return defense * MAGIC_DEFENSE if type == MAGIC else defense


## Damage after defense, using diminishing returns: raw * K / (K + defense).
## Always at least 1 so hits never feel like nothing happened.
static func mitigate(raw: int, defense: float) -> int:
	if raw <= 0:
		return 0
	var factor: float = DEFENSE_K / (DEFENSE_K + maxf(0.0, defense))
	return maxi(1, roundi(raw * factor))
