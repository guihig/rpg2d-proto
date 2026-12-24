class_name Camp
extends Node2D
## A WoW-style enemy camp in the open world. Its enemies exist only while the
## player is near (they spawn within `wake_distance` and are removed past
## `sleep_distance` unless fighting), so a big world costs only what's close.
## When all are dead the camp waits `respawn_time` seconds of game time before
## it can spawn again (and not while the player stands in it).
## At night (WorldClock.is_night) camps field their enemies NIGHT_LEVELS higher
## (more HP and damage, more XP), and `night_only` camps (wisps and shades)
## come out only then and fade away at dawn unless they're fighting.
## A camp with a `route` is a patrol (open world phase 8): a leader point walks
## the route back and forth at PATROL_PACE and the members walk their spots
## around it (Enemy.wandering); it waits for stragglers and stops while they fight.

## Every member is dead.
signal cleared

enum Phase { ASLEEP, AWAKE, RESPAWNING, CLEARED }

const CHECK_EVERY: float = 0.25
## Levels added to a camp spawned at night (not to night-only camps).
const NIGHT_LEVELS: int = 1
## Patrols: leader speed (px/s), how far a member may lag before the leader
## waits, and how long it waits for a stuck one.
const PATROL_PACE: float = 22.0
const PATROL_SLACK: float = 40.0
const PATROL_WAIT: float = 4.0

## One enemy scene per member.
@export var members: Array[PackedScene] = []
@export var level: int = 1
## Members stand on a ring of this radius around the camp.
@export var spread: float = 22.0
@export var respawn_time: float = 90.0
@export var wake_distance: float = 360.0
## Camps in a dungeon: dead is dead until the next run (OpenDungeon), and night
## changes nothing down there.
@export var once: bool = false
@export var sleep_distance: float = 520.0
## Only out at night (spawns after dusk, leaves at dawn).
@export var night_only: bool = false
## Patrol waypoints (world positions; the first is where it starts). Empty =
## a camp that stays put.
@export var route: PackedVector2Array = PackedVector2Array()

var phase: Phase = Phase.ASLEEP
var _enemies: Array[Enemy] = []
var _timer: float = 0.0
var _check: float = 0.0
## Patrols: the moving center, the waypoint it heads to, the direction along
## the route, and how long it has waited for stragglers.
var _leader: Vector2 = Vector2.ZERO
var _leg: int = 0
var _step: int = 1
var _waited: float = 0.0


func _ready() -> void:
	y_sort_enabled = true
	add_to_group(&"camps")
	_leader = route[0] if not route.is_empty() else global_position


## Where the camp is now (a patrol's leader, else the camp itself).
func center() -> Vector2:
	return _leader if not route.is_empty() else global_position


func is_patrol() -> bool:
	return route.size() > 1


func _physics_process(delta: float) -> void:
	if phase == Phase.RESPAWNING:
		_timer -= delta
	if phase == Phase.AWAKE and is_patrol():
		_patrol(delta)
	_check -= delta
	if _check > 0.0:
		return
	_check = CHECK_EVERY
	var player: Node2D = get_tree().get_first_node_in_group(Player.GROUP) as Node2D
	var distance: float = INF if player == null else player.global_position.distance_to(center())
	match phase:
		Phase.ASLEEP:
			if distance < wake_distance and is_out():
				spawn()
		Phase.AWAKE:
			if alive().is_empty():
				phase = Phase.CLEARED if once else Phase.RESPAWNING
				_timer = respawn_time
				cleared.emit()
			elif (distance > sleep_distance or not is_out()) and not _fighting():
				despawn()
		Phase.RESPAWNING:
			if _timer <= 0.0 and distance > spread * 4.0:
				phase = Phase.ASLEEP


## Time passed while the player rested: an emptied camp may come back.
func rested() -> void:
	if phase == Phase.RESPAWNING:
		_timer = 0.0


## Members still alive.
func alive() -> Array[Enemy]:
	_enemies = _enemies.filter(
		func(e: Variant) -> bool: return is_instance_valid(e) and not e.health.is_dead()
	)
	return _enemies


## Whether the camp is out now (night-only camps sleep by day).
func is_out() -> bool:
	return not night_only or _night()


## The level its enemies spawn at now.
func spawn_level() -> int:
	return level + (NIGHT_LEVELS if _night() and not night_only else 0)


func spawn() -> void:
	phase = Phase.AWAKE
	var at_level: int = spawn_level()
	for i: int in members.size():
		var enemy: Enemy = members[i].instantiate() as Enemy
		enemy.level = at_level
		enemy.position = center() - global_position + _slot(i)
		add_child(enemy)
		_enemies.append(enemy)


func despawn() -> void:
	for enemy: Enemy in _enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	_enemies.clear()
	phase = Phase.ASLEEP


## Member `i`'s spot around the center.
func _slot(i: int) -> Vector2:
	if members.size() <= 1:
		return Vector2.ZERO
	var angle: float = TAU * i / members.size() + 0.6
	return Vector2.from_angle(angle) * spread


## Moves the leader along the route while nobody fights and nobody lags, and
## points each member at its spot.
func _patrol(delta: float) -> void:
	var team: Array[Enemy] = alive()
	if team.is_empty() or _fighting():
		return
	var lagging: bool = false
	for i: int in _enemies.size():
		var enemy: Enemy = _enemies[i]
		var spot: Vector2 = _leader + _slot(i)
		enemy.wander_target = spot
		enemy.wandering = true
		if enemy.global_position.distance_to(spot) > PATROL_SLACK:
			lagging = true
	_waited = _waited + delta if lagging else 0.0
	if lagging and _waited < PATROL_WAIT:
		return
	var goal: Vector2 = route[_leg]
	_leader = _leader.move_toward(goal, PATROL_PACE * delta)
	if _leader.distance_to(goal) < 1.0:
		if _leg + _step < 0 or _leg + _step >= route.size():
			_step = -_step
		_leg += _step


func _night() -> bool:
	return not once and GameState.ensure_character().clock.is_night()


func _fighting() -> bool:
	for enemy: Enemy in alive():
		if enemy.state_machine.get_current_name() != &"Idle":
			return true
	return false
