extends GutTest
## Companions in a fight: an enemy they hit turns on them for a while (not bosses), and
## they draw in front of a big enemy they stand behind.

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")
const SPIDER: PackedScene = preload("res://src/entities/enemies/cave_spider.tscn")
const WARDEN: PackedScene = preload("res://src/entities/enemies/boss/hollow_warden.tscn")

var level: Node2D
var player: Player
var _old_save_dir: String


func before_each() -> void:
	GameState.reseed(99)
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_companions/"


func after_each() -> void:
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir


func _make(class_id: StringName) -> void:
	GameState.new_character(class_id)
	level = Node2D.new()
	add_child_autofree(level)
	player = PLAYER.instantiate()
	player.position = Vector2(100, 100)
	level.add_child(player)
	player.facing = Vector2.RIGHT
	await wait_physics_frames(2)


func _spawn(scene: PackedScene, offset: Vector2) -> Enemy:
	var enemy: Enemy = scene.instantiate()
	enemy.position = player.position + offset
	level.add_child(enemy)
	return enemy


func test_an_enemy_turns_on_the_companion_that_bit_it() -> void:
	await _make(&"ranger")
	var hound: Companion = player.interrupt.companion
	hound.global_position = player.global_position + Vector2(0, -60)
	var spider: Enemy = _spawn(SPIDER, Vector2(60, 0))
	await wait_physics_frames(1)
	spider.find_target()
	assert_almost_eq(spider.direction_to_target().angle(), Vector2.LEFT.angle(), 0.1, "the hero")
	hound._hit(spider, 0.4)
	var to_hound: Vector2 = spider.global_position.direction_to(hound.global_position)
	assert_almost_eq(spider.direction_to_target().angle(), to_hound.angle(), 0.05, "the hound")
	spider._focus_left = 0.0
	assert_almost_eq(spider.direction_to_target().angle(), Vector2.LEFT.angle(), 0.1, "back")


func test_bosses_ignore_companions_and_never_hide_them() -> void:
	await _make(&"ranger")
	var hound: Companion = player.interrupt.companion
	var warden: Enemy = _spawn(WARDEN, Vector2(80, 0))
	await wait_physics_frames(1)
	warden.find_target()
	hound.global_position = warden.global_position + Vector2(-60, 0)
	hound._hit(warden, 0.1)
	assert_almost_eq(
		warden.direction_to_target().angle(), (-warden.position + player.position).angle(), 0.1
	)
	hound.global_position = warden.global_position + Vector2(2, -12)
	await wait_physics_frames(2)
	assert_eq(hound.z_index, 1, "drawn over the boss it stands behind")
