class_name HitBonuses
extends RefCounted
## What talents and gear change about someone's hits, by whom and how they land.
## Shared by all of their hitboxes, emitters and bullets; TalentEffects fills it
## in. Every share is a change: 0.2 = 20% more damage.

## A hit went through (`info.amount` is what it took).
signal landed(info: DamageInfo)

## A foe this many px from the hero (5 tiles) or more is "far", else "close".
const FAR: float = 80.0
## No mix of drawbacks takes a hit below this share.
const MIN_FACTOR: float = 0.2
const BOSS_GROUP: StringName = &"boss"

## The hero, to tell far foes from close ones.
var origin: Node2D
var damage: float = 0.0
var crits: float = 0.0
var other_hits: float = 0.0
var far_foes: float = 0.0
var close_foes: float = 0.0
var unhurt_foes: float = 0.0
var bosses: float = 0.0
var never_crits: bool = false
## Bullets fly this much farther and pass through this many more foes.
var reach: float = 0.0
var pierce: int = 0


## The damage multiplier for one hit. Pure, for tests.
func factor(is_crit: bool, distance: float, unhurt: bool, is_boss: bool) -> float:
	var share: float = 1.0 + damage
	share += far_foes if distance >= FAR else close_foes
	if unhurt:
		share += unhurt_foes
	if is_boss:
		share += bosses
	return maxf(MIN_FACTOR, share * (1.0 + (crits if is_crit else other_hits)))


## Scales `info` for a hit on `hurtbox`, before it lands.
func apply(info: DamageInfo, hurtbox: Hurtbox) -> void:
	var foe: HealthComponent = hurtbox.health
	var unhurt: bool = foe != null and foe.current >= foe.max_health
	var is_boss: bool = hurtbox.owner != null and hurtbox.owner.is_in_group(BOSS_GROUP)
	var distance: float = 0.0
	if is_instance_valid(origin):
		distance = origin.global_position.distance_to(hurtbox.global_position)
	info.amount = maxi(1, roundi(info.amount * factor(info.is_crit, distance, unhurt, is_boss)))
