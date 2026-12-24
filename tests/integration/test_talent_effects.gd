extends "res://tests/integration/talent_case.gd"
## The talents of the Wild and Spirit wedges that depend on
## the moment, on a real Player with real enemies.

# --- Wild ---------------------------------------------------------------


func test_bristle_answers_a_hit_every_two_seconds() -> void:
	await _make(&"warrior", [&"wild_bristle"])
	_hurt_player(5)
	await wait_physics_frames(3)
	assert_eq(_in_flight(), 8)
	_hurt_player(5)
	await wait_physics_frames(3)
	assert_eq(_in_flight(), 8, "not again yet")
	await wait_seconds(2.1)
	_hurt_player(5)
	await wait_physics_frames(3)
	assert_eq(_in_flight(), 8, "the first ring is gone, a new one flies")


func test_green_hands_heals_more_but_not_with_potions() -> void:
	await _make(&"druid", [&"wild_green_hands"])
	player.health.current = 1
	assert_eq(player.effects.mend(10.0), 13)
	assert_eq(player.effects.potion_heal(20), 20)


func test_potion_lore() -> void:
	await _make(&"warrior", [&"wild_potion_lore"])
	player.health.current = 1
	var potion: ItemData = load("res://data/items/health_potion.tres")
	player.character.inventory.add(potion, 1)
	assert_true(player.drink_potion())
	assert_eq(player.health.current, 1 + roundi(potion.heal_amount * 1.4))


func test_slow_breath_waits_for_peace() -> void:
	await _make(&"warrior", [&"wild_slow_breath"])
	_hurt_player(60)
	var low: int = player.health.current
	await wait_seconds(3.0)
	assert_eq(player.health.current, low)
	await wait_seconds(3.2)
	assert_gt(player.health.current, low)


func test_weathered_hardens_when_low() -> void:
	await _make(&"warrior", [&"wild_weathered"])
	var defense: float = player.stats.get_stat(&"defense")
	player.health.current = 5
	await wait_physics_frames(2)
	assert_eq(player.stats.get_stat(&"defense"), defense + 6.0)
	player.health.heal(9999)
	await wait_physics_frames(2)
	assert_eq(player.stats.get_stat(&"defense"), defense)


func test_evergreen_shield_fills_blocks_and_goes_with_the_talent() -> void:
	await _make(&"warrior", [&"wild_evergreen"])
	var full: int = player.health.max_health
	player.health.shield = 0
	player.health.current = full - 5
	player.effects.mend(8.0)
	assert_eq(player.health.current, full)
	assert_eq(player.health.shield, 3)
	player.effects.mend(9999.0)
	assert_eq(player.health.shield, roundi(full * 0.25))
	player.health.take_damage(player.health.shield + 4)
	assert_eq(player.health.shield, 0)
	assert_eq(player.health.current, full - 4)
	assert_eq(player.effects.potion_heal(20), 10)
	player.effects.mend(9999.0)
	player.character.talents.reset()
	assert_eq(player.health.shield, 0)


func test_planted_and_never_still_follow_your_feet() -> void:
	await _make(&"warrior", [&"wild_planted"])
	var still: float = _attack()
	Input.action_press(&"move_right")
	await wait_physics_frames(3)
	var base: float = _attack()
	assert_almost_eq(still, base * 1.35, base * 0.02)
	Input.action_release(&"move_right")
	await _make(&"warrior", [&"hunt_never_still"])
	still = _attack()
	Input.action_press(&"move_right")
	await wait_physics_frames(3)
	assert_almost_eq(_attack() / still, 1.25 / 0.75, 0.02)


# --- Spirit -------------------------------------------------------------


func test_quiet_offering_and_chain_of_knives_pay_for_kills() -> void:
	await _make(&"warrior", [&"spirit_quiet_offering", &"shadow_chain_of_knives"])
	assert_true(player.skills.use(1))
	player.mana = 1.0
	var left: float = player.skills.cooldown_left(1)
	EventBus.enemy_killed.emit(null, Vector2.ZERO)
	assert_eq(player.mana, 3.0)
	assert_almost_eq(player.skills.cooldown_left(1), left - 0.5, 0.001)


func test_soul_lantern_makes_buffs_free() -> void:
	await _make(&"warrior", [&"spirit_soul_lantern", &"arcane_borrowed_hours"])
	assert_eq(player.skills.skill(2).mana_cost, 0, "Battle Cry")
	assert_gt(player.skills.skill(0).mana_cost, 0)


func test_echo_friend() -> void:
	await _make(&"warrior")
	var echo: EchoData = ItemDB.get_item(&"wisp_echo")
	var before: float = player.echo_cooldown(echo)
	await _make(&"warrior", [&"spirit_echo_friend"])
	assert_almost_eq(player.echo_cooldown(echo), before * 0.75, 0.001)


func test_guardian_shade_needs_company() -> void:
	await _make(&"summoner", [&"spirit_guardian_shade"])
	assert_eq(player.hurtbox.damage_taken, 1.0)
	player.abilities.summon()
	await wait_physics_frames(2)
	assert_almost_eq(player.hurtbox.damage_taken, 0.92, 0.001)
	await _make(&"ranger", [&"spirit_guardian_shade"])
	await wait_physics_frames(3)
	assert_almost_eq(player.hurtbox.damage_taken, 0.92, 0.001, "the hound counts")


func test_eager_dead_and_long_leash_tune_spirits() -> void:
	await _make(&"summoner", [&"spirit_eager_dead", &"spirit_long_leash"])
	var spirit: Minion = player.abilities.summon()
	assert_eq(spirit.haste, 0.2)
	var plain: BulletPattern = player.character.class_data.minion_pattern
	assert_almost_eq(spirit.pattern.lifetime, plain.lifetime * 1.3, 0.001)
	var enemy: Enemy = _dummy(Vector2(155, 0))
	assert_eq(spirit._nearest_enemy(), enemy, "past the usual 130 px")


func test_a_warrior_keeps_one_loyal_shade() -> void:
	await _make(&"warrior", [&"spirit_one_loyal_shade"])
	assert_eq(player.abilities.minions().size(), 1)
	var enemy: Enemy = _dummy(Vector2(60, 0))
	var life: int = enemy.health.current
	await wait_seconds(1.2)
	assert_lt(enemy.health.current, life, "it shoots")
	assert_almost_eq(player.blows.damage, -0.15, 0.001)
	assert_eq(player.spirit_blows.damage, 0.0, "its own hits are not weaker")
	player.abilities.loyal_shade().queue_free()
	await wait_physics_frames(3)
	assert_null(player.abilities.loyal_shade(), "takes a while to come back")
	player.effects._shade_left = 0.01
	await wait_physics_frames(3)
	assert_not_null(player.abilities.loyal_shade())
	player.character.talents.reset()
	await wait_physics_frames(3)
	assert_eq(player.abilities.minions().size(), 0)


func test_the_loyal_shade_takes_no_summoner_slot() -> void:
	await _make(&"summoner", [&"spirit_one_loyal_shade"])
	for i: int in 5:
		player.abilities.summon()
	await wait_physics_frames(2)
	assert_eq(player.abilities.minions().size(), player.abilities.max_minions() + 1)
	assert_not_null(player.abilities.loyal_shade())


func test_shared_life_heals_and_never_crits() -> void:
	await _make(&"summoner", [&"spirit_shared_life"])
	player.health.current = 1
	assert_true(player.spirit_blows.never_crits)
	assert_false(player.blows.never_crits)
	var enemy: Enemy = _dummy(Vector2(50, 0))
	player.abilities.summon()
	player.abilities.summon()
	await wait_seconds(3.0)
	var dealt: int = 5000 - enemy.health.current
	assert_gt(dealt, 20)
	assert_almost_eq(player.health.current - 1, floori(dealt * 0.05), 1)
