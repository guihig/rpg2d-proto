extends GutTest
## Echo power on a real Player: mana, cooldown, guard, burst; talent hooks.

const ROOM: PackedScene = preload("res://src/world/test_room.tscn")

var level: Level
var player: Player


func before_each() -> void:
	GameState.reseed(5)
	GameState.new_character(&"mage")
	GameState.spawn_point = &"Default"
	level = ROOM.instantiate()
	add_child_autofree(level)
	await wait_physics_frames(2)
	player = level.player


func _equip_echo() -> EchoData:
	var echo: EchoData = ItemDB.get_item(&"wisp_echo")
	var character: Character = player.character
	character.inventory.add_stack(ItemStack.new(echo, 1))
	var index: int = -1
	for i: int in character.inventory.slots.size():
		var stack: ItemStack = character.inventory.slots[i]
		if stack != null and stack.item == echo:
			index = i
	assert_true(character.equip_from_inventory(index))
	await wait_physics_frames(1)
	return echo


func test_no_echo_does_nothing() -> void:
	assert_false(player.use_echo())


func test_echo_passive_raises_max_mana() -> void:
	var before: int = player.max_mana()
	await _equip_echo()
	assert_eq(player.max_mana(), before + 10)


func test_echo_costs_mana_starts_cooldown_and_guards() -> void:
	var echo: EchoData = await _equip_echo()
	player.mana = player.max_mana()
	var pool: ProjectilePool = ProjectilePool.find(get_tree())
	var free_before: int = pool.free_count()
	watch_signals(EventBus)
	assert_true(player.use_echo())
	assert_signal_emitted(EventBus, "echo_used")
	assert_almost_eq(player.mana, float(player.max_mana() - echo.mana_cost), 0.5)
	assert_true(player.hurtbox.invulnerable, "guard while the burst goes off")
	assert_gt(player.echo_cooldown_left(), 0.0)
	assert_false(player.use_echo(), "on cooldown")
	await wait_physics_frames(2)
	assert_lt(pool.free_count(), free_before, "burst bullets out")
	await wait_seconds(echo.guard_time + 0.1)
	assert_false(player.hurtbox.invulnerable)


func test_needs_mana() -> void:
	await _equip_echo()
	player.mana = 1.0
	assert_false(player.use_echo())


func test_mana_regenerates() -> void:
	await _equip_echo()
	player.mana = 0.0
	await wait_seconds(0.5)
	assert_gt(player.mana, 0.0)


func test_echo_attunement_cuts_cost_and_cooldown() -> void:
	var echo: EchoData = await _equip_echo()
	var character: Character = player.character
	character.level = 10
	var talents: TalentBook = character.talents
	assert_true(talents.learn(talents.wheel.keys.find(&"mage_echo_attunement")))
	assert_lt(player.echo_cost(echo), echo.mana_cost)
	assert_almost_eq(player.echo_cooldown(echo), echo.cooldown * 0.6, 0.001)


func test_extra_shot_talents_widen_patterns() -> void:
	var character: Character = player.character
	var basic: BulletPattern = character.class_data.basic_pattern
	assert_eq(player.boosted_pattern(basic, false), basic, "unchanged without talents")
	character.level = 4
	character.talents.learn(character.talents.wheel.keys.find(&"mage_twin_bolts"))
	assert_eq(player.boosted_pattern(basic, false).count, basic.count + 1)
	assert_eq(basic.count, character.class_data.basic_pattern.count, "original untouched")
