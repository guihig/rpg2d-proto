extends GutTest
## Melee against bullet-throwing enemies (balance pass, docs/OPEN_WORLD.md
## phase 5): swings cut enemy bullets, and kiting enemies back off slower than
## they come, so a melee hero can catch them.

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")
const WISP: PackedScene = preload("res://src/entities/enemies/wisp.tscn")
const POOL_SCRIPT: GDScript = preload("res://src/combat/projectiles/projectile_pool.gd")

var level: Node2D
var player: Player


func before_each() -> void:
	GameState.reseed(1234)
	GameState.new_character(&"warrior")
	level = Node2D.new()
	add_child_autofree(level)
	player = PLAYER.instantiate()
	player.position = Vector2(100, 100)
	level.add_child(player)


func _add_pool(size: int) -> ProjectilePool:
	var pool: ProjectilePool = POOL_SCRIPT.new()
	pool.size = size
	level.add_child(pool)
	return pool


func _spawn(scene: PackedScene, pos: Vector2) -> Enemy:
	var enemy: Enemy = scene.instantiate()
	enemy.position = pos
	level.add_child(enemy)
	return enemy


func test_slash_cuts_enemy_bullets_in_its_arc() -> void:
	var pool: ProjectilePool = _add_pool(4)
	# Mask 0: these bullets hit nothing, so only a cut can take them away.
	var front: Projectile = pool.spawn(
		player.position + Vector2(16, 0), Vector2.ZERO, &"enemy", 3, 0, 2.0
	)
	var behind: Projectile = pool.spawn(
		player.position + Vector2(-16, 0), Vector2.ZERO, &"enemy", 3, 0, 2.0
	)
	var own: Projectile = pool.spawn(
		player.position + Vector2(14, 4), Vector2.ZERO, &"player", 3, 0, 2.0
	)
	player.facing = Vector2.RIGHT
	player.state_machine.transition_to(&"Attack", {"charged": false})
	await wait_physics_frames(3)
	assert_false(front.active, "the bullet in front is cut")
	assert_true(behind.active, "the one behind is not")
	assert_true(own.active, "the player's own shots are never cut")
	player.state_machine.transition_to(&"Attack", {"charged": true})
	await wait_physics_frames(3)
	assert_false(behind.active, "the charged spin cuts all around")


func test_kiting_enemies_back_off_slower_than_they_come() -> void:
	var wisp: Enemy = _spawn(WISP, player.position + Vector2(30, 0))
	var fastest: float = 0.0
	for i: int in 40:
		await wait_physics_frames(1)
		fastest = maxf(fastest, wisp.velocity.length())
	var speed: float = wisp.data.stats.move_speed
	assert_gt(wisp.position.x - player.position.x, 30.0, "backed away")
	assert_lt(fastest, speed * 0.6 + 1.0, "at retreat speed, not full speed")
