extends GutTest
## Enemies above the hero's level take less from them and hit them harder (LevelGap).

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")
const SPIDER: PackedScene = preload("res://src/entities/enemies/cave_spider.tscn")

var level: Node2D
var player: Player
var spider: Enemy


func before_each() -> void:
	GameState.reseed(3)
	GameState.new_character(&"warrior")
	level = Node2D.new()
	add_child_autofree(level)
	player = PLAYER.instantiate()
	level.add_child(player)
	spider = SPIDER.instantiate()
	spider.position = Vector2(200, 0)
	level.add_child(spider)
	await wait_physics_frames(2)


func _hit(on: Hurtbox, from: Node, amount: int) -> int:
	var info: DamageInfo = DamageInfo.create(amount, &"test", DamageCalc.PHYSICAL)
	info.source = from
	on.invulnerable = false
	on.set(&"_iframes_left", 0.0)
	var health: HealthComponent = on.health
	health.max_health = 100000
	health.heal(health.max_health)
	on.receive(info)
	return info.amount


func test_the_rule() -> void:
	assert_eq(LevelGap.factor(5, 5, true), 1.0)
	assert_almost_eq(LevelGap.factor(10, 5, true), pow(1.1, 5), 0.001, "hits you harder")
	assert_almost_eq(LevelGap.factor(5, 10, false), pow(0.9, 5), 0.001, "takes less")
	assert_eq(LevelGap.factor(2, 9, true), 1.0, "below you: no change")
	assert_eq(LevelGap.factor(40, 1, true), pow(1.1, LevelGap.CAP), "capped")
	assert_eq(LevelGap.factor(0, 9, true), 1.0, "unknown")


func test_an_enemy_above_you_is_out_of_your_league() -> void:
	player.character.level = 3
	spider.level = 3
	player.hurtbox.stats = null  # big hits train Defense, which would change the next one
	var even_taken: int = _hit(player.hurtbox, spider, 400)
	var even_dealt: int = _hit(spider.hurtbox, player, 400)
	spider.level = 8
	var above_taken: int = _hit(player.hurtbox, spider, 400)
	var above_dealt: int = _hit(spider.hurtbox, player, 400)
	assert_almost_eq(float(above_taken) / even_taken, pow(1.1, 5), 0.03)
	assert_almost_eq(float(above_dealt) / even_dealt, pow(0.9, 5), 0.03)
