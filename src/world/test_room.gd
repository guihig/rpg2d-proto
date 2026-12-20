extends Node2D
## Combat sandbox. Fits the camera to the map, and respawns the enemies placed
## under World/Enemies a few seconds after they are all dead.

const RESPAWN_DELAY: float = 2.5

var _spawns: Array[Dictionary] = []
var _respawn_timer: float = -1.0

@onready var _map: Node2D = $World/Map
@onready var _enemies: Node2D = $World/Enemies
@onready var _player: Player = $World/Player


func _ready() -> void:
	for child: Node in _enemies.get_children():
		if child is Enemy:
			_spawns.append({"scene": child.scene_file_path, "position": child.position})
	_fit_camera()


func _physics_process(delta: float) -> void:
	if _spawns.is_empty():
		return
	if _respawn_timer < 0.0:
		if get_tree().get_nodes_in_group(Enemy.GROUP).is_empty():
			_respawn_timer = RESPAWN_DELAY
		return
	_respawn_timer -= delta
	if _respawn_timer <= 0.0:
		_respawn_timer = -1.0
		for spawn: Dictionary in _spawns:
			var enemy: Enemy = load(spawn.scene).instantiate()
			enemy.position = spawn.position
			_enemies.add_child(enemy)


func _fit_camera() -> void:
	var ground: TileMapLayer = _map.get_node(^"Ground")
	var used: Rect2i = ground.get_used_rect()
	var size: Vector2i = ground.tile_set.tile_size
	var camera: Camera2D = _player.camera
	camera.limit_left = used.position.x * size.x
	camera.limit_top = used.position.y * size.y
	camera.limit_right = used.end.x * size.x
	camera.limit_bottom = used.end.y * size.y
	camera.reset_smoothing()
