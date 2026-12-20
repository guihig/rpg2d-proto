extends Level
## The first dungeon (combat sandbox). Respawns the enemies placed under
## World/Enemies a few seconds after they are all dead.

const RESPAWN_DELAY: float = 2.5

var _spawns: Array[Dictionary] = []
var _respawn_timer: float = -1.0

@onready var _enemies: Node2D = $World/Enemies


func _ready() -> void:
	super._ready()
	for child: Node in _enemies.get_children():
		if child is Enemy:
			_spawns.append({"scene": child.scene_file_path, "position": child.position})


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
