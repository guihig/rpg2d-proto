class_name Enemy
extends CharacterBody2D
## Shared enemy actor. The type (stats, roles, loot, ranges, patterns, spells)
## comes from `data`; behavior comes from the states under StateMachine in each
## scene. Casters get a Cast state and melee fighters that also shoot a Shoot
## state here, so scenes only hold what is special about them.

## It started doing something for `seconds`: &"windup" (a telegraph), &"strike"
## (the hit, shot or spell goes off), &"cast", &"hurt", or &"idle" (over, or cut
## short). EnemyAnimator shows it.
signal acted(action: StringName, seconds: float)

const GROUP: StringName = &"enemies"
## States a steady enemy (EnemyData.steady) finishes whatever hits it.
const ATTACKS: Array[StringName] = [&"Attack", &"Shoot"]
const CastState: GDScript = preload("res://src/entities/enemies/states/cast.gd")
const ShootState: GDScript = preload("res://src/entities/enemies/states/shoot.gd")
## Shortest pause between two attacks.
const MIN_PAUSE: float = 0.4
## How long an interrupted enemy reels.
const REEL_TIME: float = 0.6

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
var caster: EnemyCaster
## Seconds it stays stunned: it does nothing, and hits don't wake it.
var stun_left: float = 0.0
## A companion that hit it: it goes for that one instead of the hero for a while (`taunt`).
var focus: Node2D
var _focus_left: float = 0.0
var _attack_cooldown_left: float = 0.0
var _shoot_cooldown_left: float = 0.0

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
			drop.food = data.food
			drop.food_chance = data.food_chance
		_equip_for_roles()


func _ready() -> void:
	add_to_group(GROUP)
	add_child(Nameplate.new())
	health.died.connect(_on_died)
	hurtbox.hurt.connect(_on_hurt)
	var voice: EnemyVoice = EnemyVoice.new()
	voice.name = "Voice"
	voice.enemy = self
	add_child(voice)


func _physics_process(delta: float) -> void:
	stun_left = maxf(0.0, stun_left - delta)
	_focus_left = maxf(0.0, _focus_left - delta)
	if _attack_cooldown_left > 0.0:
		_attack_cooldown_left -= delta
	if _shoot_cooldown_left > 0.0:
		_shoot_cooldown_left -= delta


## Changes how much HP it has compared to its level (at full health again).
func set_hp_scale(value: float) -> void:
	hp_scale = value
	var scaled: StatBlock = EnemyScaling.stats(data.stats, data.level, level)
	scaled.max_hp = maxi(1, roundi(scaled.max_hp * hp_scale))
	(get_node(^"Stats") as StatsComponent).set_base(scaled)
	health.heal(health.max_health)


## XP for killing this enemy at player level `player_level`.
func xp_for(player_level: int) -> int:
	var amount: int = EnemyScaling.xp(data.xp, data.level, maxi(level, 1), player_level)
	# Bosses pay in full; everything else a share, so quests carry the levels.
	return amount if data is BossData else maxi(1, roundi(amount * EnemyScaling.KILL_XP))


func find_target() -> Player:
	if target == null or not is_instance_valid(target) or target.health.is_dead():
		target = get_tree().get_first_node_in_group(Player.GROUP) as Player
		if target != null and target.health.is_dead():
			target = null
	if target != null and target.camping.is_sheltered():
		target = null
	return target


func distance_to_target() -> float:
	return global_position.distance_to(_aim()) if target else INF


func direction_to_target() -> Vector2:
	return global_position.direction_to(_aim()) if target else Vector2.ZERO


## Turns on `by` (a companion that hit it) for `seconds`, while the hero is in sight.
## Bosses keep their eyes on the hero.
func taunt(by: Node2D, seconds: float) -> void:
	if data is BossData:
		return
	focus = by
	_focus_left = maxf(_focus_left, seconds)


## Where it fights toward: the taunting companion while that lasts, else the hero.
func _aim() -> Vector2:
	if _focus_left > 0.0 and is_instance_valid(focus) and focus.is_in_group(Companion.GROUP):
		return focus.global_position
	return target.global_position


func attack_ready() -> bool:
	return _attack_cooldown_left <= 0.0


## `less`: seconds off the usual pause.
func start_attack_cooldown(less: float = 0.0) -> void:
	_attack_cooldown_left = maxf(MIN_PAUSE, data.attack_cooldown - less)


func shoot_ready() -> bool:
	return attack_ready() and _shoot_cooldown_left <= 0.0


func start_shoot_cooldown() -> void:
	_shoot_cooldown_left = data.shoot_cooldown


## The living enemies within `reach` px (itself too) that are hurt enough to be
## worth mending. Bosses and nests can't be mended.
func hurt_allies(reach: float) -> Array[Enemy]:
	var found: Array[Enemy] = []
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		var other: Enemy = node as Enemy
		if other is Boss or other is Nest or other.health.is_dead():
			continue
		var share: float = float(other.health.current) / float(maxi(1, other.health.max_health))
		if share >= EnemyCaster.MEND_BELOW:
			continue
		if global_position.distance_to(other.global_position) <= reach:
			found.append(other)
	return found


## The player's interrupt: breaks an interruptible cast, locks its spells for
## `lock` seconds and makes it reel. False if there was nothing to break.
func interrupt(lock: float) -> bool:
	if health.is_dead() or not caster.interrupt(lock):
		return false
	_on_interrupted()
	return true


## Bosses and nests can't be stunned outside a cast that was broken.
func can_be_stunned() -> bool:
	return stun_left <= 0.0


## Knocks it senseless for `seconds`, whatever it was doing.
func stun(seconds: float) -> void:
	if health.is_dead():
		return
	stun_left = seconds
	StunStars.over(self, seconds)
	_on_stunned(seconds)


## Top of the drawing, from the enemy's origin (the nameplate sits on it).
func head_y() -> float:
	return EnemySheet.top_of(sprite)


## About how far its body reaches from its middle (from the hurtbox).
func body_radius() -> float:
	var shape: Shape2D = (hurtbox.get_node(^"Shape") as CollisionShape2D).shape
	return shape.get_rect().size.x * 0.5


func next_pattern() -> BulletPattern:
	if data.patterns.is_empty():
		return null
	var pattern: BulletPattern = data.patterns[pattern_index % data.patterns.size()]
	pattern_index += 1
	return pattern


func face(direction: Vector2) -> void:
	if direction != Vector2.ZERO:
		facing = direction.normalized()


func _on_hurt(info: DamageInfo) -> void:
	info.skill_xp_scale = data.skill_xp_scale
	EventBus.enemy_damaged.emit(info)
	# A cast goes on through hits: only an interrupt (or death) stops it.
	if health.is_dead() or caster.is_casting() or stun_left > 0.0:
		return
	if not (data.steady and state_machine.get_current_name() in ATTACKS):
		state_machine.transition_to(&"Hurt")


func _on_interrupted() -> void:
	state_machine.transition_to(&"Hurt", {"time": REEL_TIME})


func _on_stunned(seconds: float) -> void:
	state_machine.transition_to(&"Hurt", {"time": seconds})


## Adds what the roles in `data` need and the scene doesn't have.
func _equip_for_roles() -> void:
	if caster != null:
		return
	caster = EnemyCaster.new()
	caster.name = "Caster"
	add_child(caster)
	var states: Node = get_node(^"StateMachine")
	if not states.has_node(^"Chase"):
		return  # nests and bosses run their own casts
	if not data.spells.is_empty():
		_add_state(states, "Cast", CastState)
	if data.has_role(EnemyData.MELEE) and data.has_role(EnemyData.RANGED):
		_add_state(states, "Shoot", ShootState)


func _add_state(states: Node, state_name: String, script: GDScript) -> void:
	var shots: PatternEmitter = get_node_or_null(^"Emitter")
	if shots == null:
		shots = PatternEmitter.new()
		shots.name = "Emitter"
		shots.source = self
		add_child(shots)
	var state: State = script.new()
	state.name = state_name
	state.set(&"emitter", shots)
	states.add_child(state)


func _on_died() -> void:
	state_machine.transition_to(&"Dead")
