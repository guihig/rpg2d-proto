class_name EncounterRoom
extends Node2D
## A dungeon room. When the player walks in while enemies are alive inside,
## its Barriers close; when every enemy inside is dead they open again and
## `cleared` fires (gates can wait for it). Children: Enemies, Barriers.

signal cleared

## Room floor in world pixels (set by tools/build_dungeons.gd).
@export var room_rect: Rect2
@export var lock_on_enter: bool = true

var is_cleared: bool = false
var is_locked: bool = false
var _trigger: Area2D

@onready var _enemies: Node2D = $Enemies
@onready var _barriers: Node2D = $Barriers


func _ready() -> void:
	# Trigger = the room minus a 1-tile border, so the player is fully inside
	# (and clear of the barriers) when it fires.
	_trigger = Area2D.new()
	_trigger.collision_layer = 0
	_trigger.collision_mask = 2
	_trigger.monitorable = false
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	var inner: Rect2 = room_rect.grow(-16.0)
	rect.size = inner.size
	shape.shape = rect
	shape.position = inner.get_center() - global_position
	_trigger.add_child(shape)
	add_child(_trigger)
	_trigger.body_entered.connect(_on_body_entered)
	if living_enemies() == 0:
		is_cleared = true


## Enemies still alive inside the room (stragglers lured outside don't count).
func living_enemies() -> int:
	var area: Rect2 = room_rect.grow(4.0)
	var count: int = 0
	for node: Node in _enemies.get_children():
		var enemy: Enemy = node as Enemy
		if enemy != null and not enemy.health.is_dead() and area.has_point(enemy.global_position):
			count += 1
	return count


func _on_body_entered(body: Node2D) -> void:
	if body is Player and lock_on_enter and not is_cleared and not is_locked:
		if living_enemies() > 0:
			_set_locked.call_deferred(true)


func _physics_process(_delta: float) -> void:
	if is_cleared or not is_inside_tree():
		return
	if living_enemies() == 0:
		is_cleared = true
		if is_locked:
			_set_locked(false)
			Fx.float_text(get_parent(), room_rect.get_center(), "Room cleared", Color("6ee06e"))
		cleared.emit()


func _set_locked(value: bool) -> void:
	is_locked = value
	Audio.play(&"gate_shut" if value else &"gate_open")
	for node: Node in _barriers.get_children():
		(node as Barrier).set_closed(value)
