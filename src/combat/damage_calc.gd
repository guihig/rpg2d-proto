class_name DamageCalc
extends RefCounted
## Pure damage formulas. No scene access, so it stays fully testable.

## Defense constant: defense == DEFENSE_K halves incoming damage.
const DEFENSE_K: float = 50.0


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
	var is_crit: bool = rng.randf() < crit_chance
	if is_crit:
		raw *= crit_multiplier
	return {"amount": maxi(1, roundi(raw)), "is_crit": is_crit}


## Damage after defense, using diminishing returns: raw * K / (K + defense).
## Always at least 1 so hits never feel like nothing happened.
static func mitigate(raw: int, defense: float) -> int:
	if raw <= 0:
		return 0
	var factor: float = DEFENSE_K / (DEFENSE_K + maxf(0.0, defense))
	return maxi(1, roundi(raw * factor))
