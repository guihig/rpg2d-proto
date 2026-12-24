class_name SpellData
extends Resource
## Something an enemy casts: it stands still while a bar fills under its
## nameplate, and hits don't stop it. An `interruptible` cast is cut short by the
## player's interrupt (ClassInterrupt), which also locks the caster's spells for a
## while; the others (heavy blows, drawn with a shield) can only be dodged.

## BOLTS: fires `pattern` at the player. GROUND: marks circles under the player
## (GroundHazard). MEND: heals every hurt ally in `reach`. SPECIAL: the enemy
## does the rest itself (a nest hatching, a boss's attack).
enum Kind { BOLTS, GROUND, MEND, SPECIAL }

const PLAIN_WINDUP: float = 0.45

@export var id: StringName
@export var display_name: String
@export var kind: Kind = Kind.BOLTS
@export var cast_time: float = 1.4
## Seconds before the same spell can be cast again (the enemy's own
## attack_cooldown always comes on top).
@export var cooldown: float = 0.0
@export var interruptible: bool = true
## Cast when the player is this close (px). MEND: how far it can heal.
@export var reach: float = 130.0
@export var pattern: BulletPattern
## BOLTS: multiplies the pattern's damage: a cast that gets through should hurt.
## For a boss's attack too (SPECIAL).
@export var power: float = 1.0
## The pattern's bullets per wave, multiplied (rounded up).
@export var density: float = 1.0
## SPECIAL: this many more adds or circles than the boss's own numbers.
@export var extra: int = 0
## MEND: share of the max HP of every hurt ally in reach.
@export var heal_share: float = 0.25

@export_group("Ground")
@export var count: int = 3
@export var radius: float = 18.0
@export var delay: float = 0.8
@export var lasts: float = 0.0
@export var slow: float = 0.0
@export var damage: int = 5
@export var spread: float = 40.0
@export var tint: Color = Color(1.0, 0.45, 0.1)


## How much longer it takes than a plain wind-up. Whoever cast it rests that much
## less, so casting announces an attack without making a fight slower.
func extra_time() -> float:
	return maxf(0.0, cast_time - PLAIN_WINDUP)


## `shots` at this spell's power (a copy, unless nothing changes).
func empowered(shots: BulletPattern) -> BulletPattern:
	if is_equal_approx(power, 1.0) and is_equal_approx(density, 1.0):
		return shots
	var strong: BulletPattern = shots.duplicate()
	strong.power *= power
	strong.count = ceili(shots.count * density)
	return strong
