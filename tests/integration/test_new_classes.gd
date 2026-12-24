extends GutTest
## Rogue shadowstep, Summoner spirits and Druid bloom on a real Player.

const ROOM: PackedScene = preload("res://src/world/test_room.tscn")

var level: Level
var player: Player


func _spawn(class_id: StringName) -> void:
	GameState.reseed(9)
	GameState.new_character(class_id)
	GameState.spawn_point = &"Default"
	level = ROOM.instantiate()
	add_child_autofree(level)
	await wait_physics_frames(2)
	player = level.player
	player.facing = Vector2.RIGHT


func _charged_attack() -> void:
	player.state_machine.transition_to(&"Attack", {"charged": true})


func test_rogue_shadowstep_dashes_untouchably() -> void:
	await _spawn(&"rogue")
	var start: Vector2 = player.global_position
	_charged_attack()
	await wait_physics_frames(2)
	assert_true(player.hurtbox.invulnerable)
	assert_true(player.spin_hitbox.monitoring, "hits what it passes through")
	await wait_seconds(0.35)
	assert_gt(player.global_position.x - start.x, 30.0, "dashed forward")
	await wait_seconds(0.3)
	assert_false(player.hurtbox.invulnerable)


func test_rogue_stabs_faster_than_warrior_slashes() -> void:
	await _spawn(&"rogue")
	player.state_machine.transition_to(&"Attack", {"charged": false})
	var attack: Node = player.state_machine.current
	assert_lt(attack.get(&"_duration"), 0.26)


func test_summoner_binds_spirits_up_to_the_cap() -> void:
	await _spawn(&"summoner")
	var cost: int = player.character.class_data.charged_mana_cost
	player.mana = player.max_mana()
	for i: int in 3:
		_charged_attack()
		await wait_seconds(0.4)
	var minions: Array[Minion] = player.abilities.minions()
	assert_eq(minions.size(), player.character.class_data.max_minions, "oldest replaced at cap")
	assert_lt(player.mana, player.max_mana() - cost * 2.0, "each bind cost mana")


func test_summoner_without_mana_just_shoots() -> void:
	await _spawn(&"summoner")
	player.mana = 0.0
	_charged_attack()
	await wait_seconds(0.4)
	assert_eq(player.abilities.minions().size(), 0)


func test_spirits_shoot_enemies_and_fade() -> void:
	await _spawn(&"summoner")
	player.mana = player.max_mana()
	_charged_attack()
	await wait_physics_frames(2)
	var minion: Minion = player.abilities.minions()[0]
	var enemy: Node2D = load("res://src/entities/enemies/cave_spider.tscn").instantiate()
	level.get_node(^"World").add_child(enemy)
	enemy.global_position = player.global_position + Vector2(70, 0)
	var hp: int = enemy.health.current
	await wait_seconds(1.5)
	assert_true(
		not is_instance_valid(enemy) or enemy.health.current < hp, "the spirit hurt the enemy"
	)
	minion.lifetime = 0.0
	await wait_seconds(0.2)
	assert_eq(player.abilities.minions().size(), 0, "faded")


func test_druid_bloom_heals_and_fires_thorns() -> void:
	await _spawn(&"druid")
	player.health.take_damage(15)
	var hurt: int = player.health.current
	player.mana = player.max_mana()
	var pool: ProjectilePool = ProjectilePool.find(get_tree())
	var free_before: int = pool.free_count()
	_charged_attack()
	await wait_physics_frames(2)
	assert_gt(player.health.current, hurt)
	assert_lt(pool.free_count(), free_before - 5, "thorn ring")


func test_new_class_talents_apply() -> void:
	await _spawn(&"summoner")
	var character: Character = player.character
	character.level = 10
	for id: StringName in [&"summoner_legion", &"summoner_empowered_spirits"]:
		assert_true(character.talents.learn(character.talents.wheel.keys.find(id)), id)
	assert_eq(player.abilities.max_minions(), 3)
	var boosted: BulletPattern = player.boosted_minion_pattern(character.class_data.minion_pattern)
	assert_eq(boosted.count, 2)


func test_holding_attack_summons_through_input() -> void:
	await _spawn(&"summoner")
	var press: InputEventAction = InputEventAction.new()
	press.action = &"attack"
	press.pressed = true
	Input.parse_input_event(press)
	await wait_seconds(Player.CHARGE_TIME + 0.15)
	var release: InputEventAction = InputEventAction.new()
	release.action = &"attack"
	Input.parse_input_event(release)
	await wait_seconds(0.2)
	assert_eq(player.abilities.minions().size(), 1)
