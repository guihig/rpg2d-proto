extends PlayerState
## Side view death: fall over, then restart the level at the last checkpoint
## (softcore: the character keeps everything).

const RESTART_DELAY: float = 1.4

var _time: float = 0.0
var _restarting: bool = false


func enter(_previous: StringName, _data: Dictionary) -> void:
	_time = 0.0
	_restarting = false
	player.movement.velocity.x = 0.0
	player.weapon_sprite.visible = false
	player.hurtbox.set_deferred(&"monitorable", false)
	player.sprite.modulate = Color(0.6, 0.6, 0.7)
	create_tween().tween_property(player.sprite, "rotation", PI / 2.0, 0.25)
	var pool: ProjectilePool = ProjectilePool.find(get_tree())
	if pool != null:
		pool.clear()
	EventBus.player_died.emit()


func physics_update(delta: float) -> void:
	_time += delta
	(player as SidePlayer).apply_gravity(delta)
	player.movement.move(player)
	if _time >= RESTART_DELAY and not _restarting:
		_restarting = true
		SceneRouter.change_scene(get_tree().current_scene.scene_file_path)
