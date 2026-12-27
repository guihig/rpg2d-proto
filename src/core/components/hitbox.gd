class_name Hitbox
extends Area2D
## Deals damage to Hurtboxes it overlaps. Call activate()/deactivate() to open and
## close an attack window (each activation can hit every target once again).

signal hit(hurtbox: Hurtbox, info: DamageInfo)

@export var team: StringName = &"player"
@export var base_damage: int = 1
## Multiplier on (base_damage + attack), e.g. 2.5 for charged attacks.
@export var power: float = 1.0
@export var damage_type: StringName = &"physical"
@export var knockback_force: float = 120.0
## Share of the target's armor that counts against this hit (bosses: BossData).
@export var armor_share: float = 1.0
## Optional: adds the attacker's `attack_stat` and crits.
@export var stats: StatsComponent
## Which stat scales the damage (&"attack" or &"magic").
@export var attack_stat: StringName = &"attack"
## Skill credited with the hit (for skill XP), e.g. &"melee".
@export var skill: StringName = &""
## If true, each hurtbox is hit at most once until reset_hits().
@export var hit_once_per_target: bool = true

## Who gets credit for hits (defaults to the scene owner). Projectiles set it
## to the shooter.
var source_node: Node
## What the attacker's talents change about the hit (null = nothing).
var bonuses: HitBonuses

var _already_hit: Array[Hurtbox] = []


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func reset_hits() -> void:
	_already_hit.clear()


## Hits everything overlapping right now again (multi-hit attacks).
func pulse() -> void:
	reset_hits()
	if not monitoring:
		return
	for area: Area2D in get_overlapping_areas():
		_on_area_entered(area)


## Opens an attack window. Deferred, so it is safe from physics callbacks.
func activate() -> void:
	reset_hits()
	set_deferred(&"monitoring", true)


func deactivate() -> void:
	set_deferred(&"monitoring", false)


func build_damage_info(target_position: Vector2, rng: RandomNumberGenerator) -> DamageInfo:
	var attack: float = stats.get_stat(attack_stat) if stats else 0.0
	var crit_chance: float = stats.get_stat(&"crit_chance") if stats else 0.0
	if bonuses != null and bonuses.never_crits:
		crit_chance = 0.0
	var crit_mult: float = stats.get_stat(&"crit_multiplier") if stats else 1.0
	var rolled: Dictionary = DamageCalc.roll_outgoing(
		base_damage, attack, crit_chance, crit_mult, rng, power
	)
	var info: DamageInfo = DamageInfo.create(rolled.amount, team, damage_type)
	info.is_crit = rolled.is_crit
	info.armor_share = armor_share
	info.skill = skill
	if source_node != null:
		info.source = source_node
	else:
		info.source = owner if owner else self
	info.knockback = (target_position - global_position).normalized() * knockback_force
	return info


func _on_area_entered(area: Area2D) -> void:
	if not area is Hurtbox:
		return
	var hurtbox: Hurtbox = area
	if hit_once_per_target and _already_hit.has(hurtbox):
		return
	var info: DamageInfo = build_damage_info(hurtbox.global_position, _get_rng())
	if bonuses != null:
		bonuses.apply(info, hurtbox)
	if hurtbox.receive(info):
		_already_hit.append(hurtbox)
		if bonuses != null:
			bonuses.landed.emit(info)
		hit.emit(hurtbox, info)


func _get_rng() -> RandomNumberGenerator:
	var game_state: Node = get_node_or_null(^"/root/GameState")
	if game_state != null:
		return game_state.rng
	return RandomNumberGenerator.new()
