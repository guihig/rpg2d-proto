class_name Enemy
extends CharacterBody2D
## Shared enemy actor. The type (stats, loot, ranges, patterns) comes from
## `data`; behavior comes from the states under StateMachine in each scene.

## What it does now, for the animation: windup, strike, cast or hurt, and how
## long it lasts; idle when an action is over or cut short.
signal acted(action: StringName, seconds: float)

const GROUP: StringName = &"enemies"

@export var data: EnemyData
## 0 = the data's own level. Camps set it before adding the enemy.
@export var level: int = 0
## Extra HP multiplier on top of the level (raid bosses: a long fight).
@export var hp_scale: float = 1.0

var target: Player
## Patrols: where to walk while idle (the Camp sets it; Idle walks there).
var wander_target: Vector2 = Vector2.ZERO
var wandering: bool = false
## Where it looks (EnemyAnimator picks the view).
var facing: Vector2 = Vector2.DOWN
var pattern_index: int = 0
var _attack_cooldown_left: float = 0.0

@onready var health: HealthComponent = $Health
@onready var movement: VelocityComponent = $Velocity
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var sprite: Sprite2D = $Sprite
@onready var state_machine: StateMachine = $StateMachine


func _enter_tree() -> void:
	# Runs before the children's _ready, so Health/Velocity see the right stats.
	if data != null:
		if level <= 0:
			level = data.level
		var scaled: StatBlock = EnemyScaling.stats(data.stats, data.level, level)
		scaled.max_hp = maxi(1, roundi(scaled.max_hp * hp_scale))
		(get_node(^"Stats") as StatsComponent).base = scaled
		var drop: LootDropComponent = get_node_or_null(^"LootDrop")
		if drop != null and drop.loot_table == null:
			drop.loot_table = data.loot_table
		if drop != null:
			drop.gold_range = Vector2i(data.gold_min, data.gold_max)
			drop.gold_chance = data.gold_chance


func _ready() -> void:
	add_to_group(GROUP)
	if not is_in_group(&"boss"):
		var tag: EnemyLevelTag = EnemyLevelTag.new()
		tag.position = Vector2(0, roundf(EnemySheet.top_of(sprite)) - 3)
		add_child(tag)
	health.died.connect(_on_died)
	hurtbox.hurt.connect(_on_hurt)


func _physics_process(delta: float) -> void:
	if _attack_cooldown_left > 0.0:
		_attack_cooldown_left -= delta


## Changes how much HP it has compared to its level (at full health again).
func set_hp_scale(value: float) -> void:
	hp_scale = value
	var scaled: StatBlock = EnemyScaling.stats(data.stats, data.level, level)
	scaled.max_hp = maxi(1, roundi(scaled.max_hp * hp_scale))
	(get_node(^"Stats") as StatsComponent).set_base(scaled)
	health.heal(health.max_health)


## XP for killing this enemy at player level `player_level`.
func xp_for(player_level: int) -> int:
	return EnemyScaling.xp(data.xp, data.level, maxi(level, 1), player_level)


func find_target() -> Player:
	if target == null or not is_instance_valid(target) or target.health.is_dead():
		target = get_tree().get_first_node_in_group(Player.GROUP) as Player
		if target != null and target.health.is_dead():
			target = null
	return target


func distance_to_target() -> float:
	return global_position.distance_to(target.global_position) if target else INF


func direction_to_target() -> Vector2:
	return global_position.direction_to(target.global_position) if target else Vector2.ZERO


func attack_ready() -> bool:
	return _attack_cooldown_left <= 0.0


func start_attack_cooldown() -> void:
	_attack_cooldown_left = data.attack_cooldown


func next_pattern() -> BulletPattern:
	if data.patterns.is_empty():
		return null
	var pattern: BulletPattern = data.patterns[pattern_index % data.patterns.size()]
	pattern_index += 1
	return pattern


func face(direction: Vector2) -> void:
	if direction != Vector2.ZERO:
		facing = direction


func _on_hurt(info: DamageInfo) -> void:
	info.skill_xp_scale = data.skill_xp_scale
	EventBus.enemy_damaged.emit(info)
	if not health.is_dead():
		state_machine.transition_to(&"Hurt")


func _on_died() -> void:
	state_machine.transition_to(&"Dead")
