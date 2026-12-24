class_name Shots
extends RefCounted
## What leaves a bow, a crossbow or a wand: the class's own pattern with the
## weapon's and the arrow's part added. Pure, for tests.


## `ammo` is null for wands; `extra` is damage on top (the weapon's upgrades).
## The class's pattern is never changed.
static func build(
	base: BulletPattern, weapon: EquipmentData, ammo: AmmoData, extra: int = 0
) -> BulletPattern:
	if base == null or weapon == null:
		return base
	var shot: BulletPattern = base.duplicate()
	shot.damage += weapon.shot_damage + extra
	shot.power *= weapon.shot_power
	shot.speed *= weapon.shot_speed
	shot.pierce += weapon.shot_pierce
	if weapon.shot_look != &"":
		shot.look = weapon.shot_look
	if ammo != null:
		shot.damage += ammo.shot_damage
		shot.pierce += ammo.pierce
		shot.look = ammo.look
	return shot
