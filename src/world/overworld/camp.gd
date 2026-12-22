class_name Camp
extends Node2D
## A WoW-style enemy camp in the open world. Its enemies exist only while the
## player is near (they spawn within `wake_distance` and are removed past
## `sleep_distance` unless fighting), so a big world costs only what's close.
## When all are dead the camp waits `respawn_time` seconds of game time before
## it can spawn again (and not while the player stands in it).

enum Phase { ASLEEP, AWAKE, RESPAWNING }

const CHECK_EVERY: float = 0.25

## One enemy scene per member.
@export var members: Array[PackedScene] = []
@export var level: int = 1
## Members stand on a ring of this radius around the camp.
@export var spread: float = 22.0
@export var respawn_time: float = 90.0
@export var wake_distance: float = 360.0
@export var sleep_distance: float = 520.0

var phase: Phase = Phase.ASLEEP
var _enemies: Array[Enemy] = []
var _timer: float = 0.0
var _check: float = 0.0


func _ready() -> void:
	y_sort_enabled = true


func _physics_process(delta: float) -> void:
	if phase == Phase.RESPAWNING:
		_timer -= delta
	_check -= delta
	if _check > 0.0:
		return
	_check = CHECK_EVERY
	var player: Node2D = get_tree().get_first_node_in_group(Player.GROUP) as Node2D
	var distance: float = (
		INF if player == null else player.global_position.distance_to(global_position)
	)
	match phase:
		Phase.ASLEEP:
			if distance < wake_distance:
				spawn()
		Phase.AWAKE:
			if alive().is_empty():
				phase = Phase.RESPAWNING
				_timer = respawn_time
			elif distance > sleep_distance and not _fighting():
				despawn()
		Phase.RESPAWNING:
			if _timer <= 0.0 and distance > spread * 4.0:
				phase = Phase.ASLEEP


## Members still alive.
func alive() -> Array[Enemy]:
	_enemies = _enemies.filter(
		func(e: Enemy) -> bool: return is_instance_valid(e) and not e.health.is_dead()
	)
	return _enemies


func spawn() -> void:
	phase = Phase.AWAKE
	for i: int in members.size():
		var enemy: Enemy = members[i].instantiate() as Enemy
		enemy.level = level
		var angle: float = TAU * i / maxf(1.0, members.size()) + 0.6
		enemy.position = Vector2.from_angle(angle) * (spread if members.size() > 1 else 0.0)
		add_child(enemy)
		_enemies.append(enemy)


func despawn() -> void:
	for enemy: Enemy in _enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	_enemies.clear()
	phase = Phase.ASLEEP


func _fighting() -> bool:
	for enemy: Enemy in alive():
		if enemy.state_machine.get_current_name() != &"Idle":
			return true
	return false
