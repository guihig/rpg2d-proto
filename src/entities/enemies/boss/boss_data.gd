class_name BossData
extends EnemyData
## A boss: EnemyData plus phases and attack tuning. Attack names used in
## `phase_attacks`: fan, ring, spiral, slam, charge, summon,
## hazard (marked circles on the ground, GroundHazard) and blink.

@export var title: String = ""
## Raid lockout id ("" = none): its loot drops once per in-game day
## (WorldClock); later kills that day drop nothing.
@export var lockout_id: StringName = &""
## HP ratios where the next phase starts (descending).
@export var phase_thresholds: PackedFloat32Array = [0.66, 0.33]
## One attack list per phase, cycled in order.
@export var phase_attacks: Array[PackedStringArray] = []
## Pause between attacks, per phase (seconds).
@export var phase_cooldowns: PackedFloat32Array = [1.4, 1.1, 0.8]
## Extra move speed per phase (0.6 = +60%).
@export var phase_speed_bonus: PackedFloat32Array = [0.0, 0.0, 0.6]
## Attacks that show a cast bar: attack name -> SpellData (its name, cast time and
## whether it can be interrupted). The others keep their short wind-up.
@export var casts: Dictionary[StringName, SpellData] = {}
@export var roar_time: float = 1.3

@export_group("Bullets")
@export var fan_pattern: BulletPattern
@export var ring_pattern: BulletPattern
@export var spiral_pattern: BulletPattern

@export_group("Slam")
@export var slam_radius: float = 42.0
@export var slam_damage: int = 8
@export var slam_windup: float = 0.8

@export_group("Charge")
@export var charge_speed: float = 230.0
@export var charge_windup: float = 0.6
@export var charge_time: float = 0.45
@export var charge_damage: int = 6

@export_group("Summon")
@export_file("*.tscn") var summon_scene: String
@export var summon_count: int = 2
@export var max_adds: int = 3

@export_group("Hazard")
@export var hazard_count: int = 3
@export var hazard_radius: float = 24.0
## Seconds between the mark and the strike.
@export var hazard_delay: float = 0.9
## Seconds it stays after that (0 = one strike).
@export var hazard_lasts: float = 0.0
## Move speed lost inside it while it stays (0.4 = -40%).
@export var hazard_slow: float = 0.0
@export var hazard_damage: int = 5
## How far from the player the later ones land, at most.
@export var hazard_spread: float = 60.0
@export var hazard_tint: Color = Color(1.0, 0.25, 0.2)
## Atlas region drawn on it, and whether it falls from above.
@export var hazard_region: Rect2 = Rect2()
@export var hazard_falls: bool = false

@export_group("Blink")
## How far from the player it comes back.
@export var blink_distance: float = 80.0


func phase_count() -> int:
	return phase_thresholds.size() + 1


## 0-based phase for an HP ratio.
func phase_for(hp_ratio: float) -> int:
	var phase: int = 0
	for threshold: float in phase_thresholds:
		if hp_ratio <= threshold:
			phase += 1
	return phase


func attacks_for(phase: int) -> PackedStringArray:
	if phase_attacks.is_empty():
		return []
	return phase_attacks[clampi(phase, 0, phase_attacks.size() - 1)]


func cooldown_for(phase: int) -> float:
	return phase_cooldowns[clampi(phase, 0, phase_cooldowns.size() - 1)]
