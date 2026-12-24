extends EnemyState
## Stops colliding, announces the kill, fades out and frees the enemy. Beasts
## leave a body to skin (EnemyData.carcass) instead of fading.
## Loot is handled by LootDropComponent (it listens to Health.died itself).

const FADE_TIME: float = 0.3


func enter(_previous: StringName, _data: Dictionary) -> void:
	enemy.movement.set_velocity(Vector2.ZERO)
	enemy.hurtbox.set_deferred(&"monitorable", false)
	enemy.set_deferred(&"collision_layer", 0)
	enemy.acted.emit(&"hurt", 1.0)
	enemy.remove_from_group(Enemy.GROUP)
	EventBus.enemy_killed.emit(enemy, enemy.global_position)
	if enemy.data.carcass != null:
		Carcass.leave(enemy)
		enemy.sprite.visible = false
	var tween: Tween = enemy.create_tween().set_parallel()
	tween.tween_property(enemy.sprite, "modulate:a", 0.0, FADE_TIME)
	tween.tween_property(enemy.sprite, "scale", enemy.sprite.scale * Vector2(1.4, 0.3), FADE_TIME)
	tween.chain().tween_callback(enemy.queue_free)


func physics_update(_delta: float) -> void:
	enemy.movement.move(enemy)
