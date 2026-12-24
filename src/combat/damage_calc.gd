class_name DamageCalc
extends RefCounted
## Pure damage formulas. No scene access, so it stays fully testable.

## Defense constant: defense == DEFENSE_K halves incoming damage.
const DEFENSE_K: float = 50.0
## Damage types: armor counts only this much against magic.
const PHYSICAL: StringName = &"physical"
const MAGIC: StringName = &"magic"
const MAGIC_DEFENSE: float = 0.5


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
