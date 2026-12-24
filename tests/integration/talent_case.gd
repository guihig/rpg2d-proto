extends GutTest
## What the talent effect tests share: a hero with just the talents asked for,
## and enemies that stand still.

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")
const CUTTER: PackedScene = preload("res://src/entities/enemies/lampless_cutter.tscn")
const GNAWJAW: PackedScene = preload("res://src/entities/enemies/boss/gnawjaw.tscn")
const POOL_SCRIPT: GDScript = preload("res://src/combat/projectiles/projectile_pool.gd")

var level: Node2D
var player: Player
var pool: ProjectilePool
var _old_save_dir: String


func before_each() -> void:
	GameState.reseed(77)
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_talent_effects/"


func after_each() -> void:
	for action: StringName in [&"move_right", &"attack"]:
		Input.action_release(action)
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir


func _make(class_id: StringName, talents: Array[StringName] = []) -> void:
	GameState.new_character(class_id)
	GameState.character.level = 30
	level = Node2D.new()
	add_child_autofree(level)
	pool = POOL_SCRIPT.new()
	pool.size = 150
	level.add_child(pool)
	player = PLAYER.instantiate()
	player.position = Vector2(100, 100)
	level.add_child(player)
	# Only these talents: the small ones on the way would blur the numbers.
	var book: TalentBook = player.character.talents
	for id: StringName in talents:
		book.taken[book.wheel.keys.find(id)] = true
	book._refresh()
	await wait_physics_frames(2)
	player.health.heal(9999)
	player.mana = player.max_mana()
	player.update_facing(Vector2.RIGHT)


## A cutter that stands there, too far to notice anyone, with plenty of HP.
func _dummy(offset: Vector2, scene: PackedScene = CUTTER) -> Enemy:
	var enemy: Enemy = scene.instantiate()
	enemy.position = player.position + offset
	level.add_child(enemy)
	enemy.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	enemy.health.max_health = 5000
	enemy.health.current = 5000
	return enemy


func _hurt_player(amount: int) -> void:
	player.hurtbox.invulnerable = false
	player.hurtbox._iframes_left = 0.0
	player.hurtbox.receive(DamageInfo.create(amount, &"enemy"))


func _in_flight() -> int:
	return pool.size - pool.free_count()


func _attack() -> float:
	return player.stats.get_stat(player.character.class_data.attack_stat)


## Damage of one hit of the hero's own hitbox on `enemy`, without crits.
func _hit(enemy: Enemy) -> int:
	var before: int = enemy.health.current
	player.slash_hitbox.reset_hits()
	var crits: float = player.stats.get_stat(&"crit_chance")
	player.stats.add_modifier(StatModifier.create(&"crit_chance", -crits, 0.0, &"test"))
	player.slash_hitbox._on_area_entered(enemy.hurtbox)
	player.stats.remove_modifiers_from(&"test")
	return before - enemy.health.current
