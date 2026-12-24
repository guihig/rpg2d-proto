class_name Level
extends Node2D
## Base for playable maps. Expects: World/Map (with a Ground TileMapLayer),
## World/Player, and optional Spawns/<Marker2D>s. On ready, moves the player to
## the spawn chosen by the last TravelGate (GameState.spawn_point) and fits the
## camera limits to the map.

@onready var map: Node2D = $World/Map
@onready var player: Player = $World/Player


func _ready() -> void:
	_place_player()
	_fit_camera()


func _place_player() -> void:
	var spawns: Node = get_node_or_null(^"Spawns")
	if spawns == null:
		return
	var marker: Node2D = spawns.get_node_or_null(NodePath(String(GameState.spawn_point)))
	if marker == null:
		marker = spawns.get_node_or_null(^"Default")
	if marker != null:
		player.global_position = marker.global_position
	GameState.spawn_point = &"Default"


## The scene to wake in after a death.
func respawn_scene() -> String:
	return GameState.start_scene()


## Spawn marker of respawn_scene() to wake at after the player dies at `at`.
## Overworld and Dungeon override it.
func respawn_point(_at: Vector2) -> StringName:
	return &"Revive"


func _fit_camera() -> void:
	var ground: TileMapLayer = map.get_node(^"Ground")
	var used: Rect2i = ground.get_used_rect()
	var size: Vector2i = ground.tile_set.tile_size
	var camera: Camera2D = player.camera
	camera.limit_left = used.position.x * size.x
	camera.limit_top = used.position.y * size.y
	camera.limit_right = used.end.x * size.x
	camera.limit_bottom = used.end.y * size.y
	camera.reset_smoothing()
