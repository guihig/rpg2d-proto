extends GutTest
## Casting and interrupting with the real scenes: casts go on through hits, every
## class breaks one with F, the caster stays locked, bosses stagger, nests stall.

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")
const SHADE: PackedScene = preload("res://src/entities/enemies/hollow_shade.tscn")
const WISP: PackedScene = preload("res://src/entities/enemies/wisp.tscn")
const SPIDER: PackedScene = preload("res://src/entities/enemies/cave_spider.tscn")
const CUTTER: PackedScene = preload("res://src/entities/enemies/lampless_cutter.tscn")
const ASHBOUND: PackedScene = preload("res://src/entities/enemies/ashbound.tscn")
const NEST: PackedScene = preload("res://src/entities/enemies/nest/silk_clutch.tscn")
const WARDEN: PackedScene = preload("res://src/entities/enemies/boss/hollow_warden.tscn")
const POOL_SCRIPT: GDScript = preload("res://src/combat/projectiles/projectile_pool.gd")

var level: Node2D
var player: Player
var pool: ProjectilePool
var _old_save_dir: String


func before_each() -> void:
	Engine.time_scale = 1.0
	GameState.reseed(99)
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_interrupts/"


func after_each() -> void:
	Engine.time_scale = 1.0
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir


func _make(class_id: StringName) -> void:
	GameState.new_character(class_id)
	level = Node2D.new()
	add_child_autofree(level)
	pool = POOL_SCRIPT.new()
	pool.size = 80
	level.add_child(pool)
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


## Waits until `enemy` casts (at most `seconds`).
func _until_casting(enemy: Enemy, seconds: float = 3.0) -> void:
	var frames: int = int(seconds * 60.0)
	while frames > 0 and not enemy.caster.is_casting():
		await wait_physics_frames(1)
		frames -= 1
	assert_true(enemy.caster.is_casting(), "%s casts" % enemy.data.id)


func _press(action: StringName) -> void:
	var press: InputEventAction = InputEventAction.new()
	press.action = action
	press.pressed = true
	Input.parse_input_event(press)
	await wait_physics_frames(2)
	press = press.duplicate()
	press.pressed = false
	Input.parse_input_event(press)
	await wait_physics_frames(1)


func test_a_cast_goes_on_through_hits_and_goes_off() -> void:
	await _make(&"warrior")
	var shade: Enemy = _spawn(SHADE, Vector2(80, 0))
	await _until_casting(shade)
	shade.hurtbox.receive(DamageInfo.create(4, &"player"))
	assert_lt(shade.health.current, shade.health.max_health)
	assert_true(shade.caster.is_casting(), "a hit doesn't stop it")
	assert_eq(shade.state_machine.get_current_name(), &"Cast")
	await wait_seconds(shade.caster.time_left() + 0.2)
	assert_lt(pool.free_count(), 80, "the spell went off")


func test_each_class_breaks_a_cast_and_locks_the_caster() -> void:
	for id: StringName in [&"warrior", &"ranger", &"mage", &"rogue", &"summoner", &"druid"]:
		await _make(id)
		var skill: SkillData = player.interrupt.data()
		var shade: Enemy = _spawn(SHADE, Vector2(minf(skill.reach - 4.0, 90.0), 0))
		await _until_casting(shade)
		watch_signals(EventBus)
		assert_eq(player.interrupt.block_reason(), "", "%s" % id)
		await _press(&"interrupt")
		assert_signal_emitted(EventBus, "cast_interrupted", "%s" % id)
		assert_false(shade.caster.is_casting(), "%s" % id)
		assert_true(shade.caster.is_locked(), "%s" % id)
		assert_eq(shade.state_machine.get_current_name(), &"Hurt", "it reels")
		assert_lt(shade.health.current, shade.health.max_health, "and it hurts")
		assert_gt(player.interrupt.cooldown_left(), 0.0)
		assert_eq(pool.free_count(), 80, "no spell")
		await wait_seconds(1.5)
		assert_false(shade.caster.is_casting(), "%s: still locked" % id)
		level.free()


func test_nothing_to_break_costs_nothing() -> void:
	await _make(&"warrior")
	_spawn(SPIDER, Vector2(30, 0))
	assert_eq(player.interrupt.block_reason(), "Nothing to interrupt")
	assert_false(player.interrupt.use())
	assert_eq(player.interrupt.cooldown_left(), 0.0)


func test_out_of_reach_is_not_a_target() -> void:
	await _make(&"warrior")
	var shade: Enemy = _spawn(SHADE, Vector2(100, 0))
	await _until_casting(shade)
	assert_null(player.interrupt.target())


func test_works_in_the_middle_of_an_attack() -> void:
	await _make(&"warrior")
	var shade: Enemy = _spawn(SHADE, Vector2(34, 0))
	await _until_casting(shade)
	player.state_machine.transition_to(&"Attack", {"charged": true})
	await _press(&"interrupt")
	assert_true(shade.caster.is_locked())


func test_a_wisp_mends_its_friends() -> void:
	await _make(&"warrior")
	var spider: Enemy = _spawn(SPIDER, Vector2(150, 60))
	spider.health.take_damage(5)
	var hurt: int = spider.health.current
	var wisp: Enemy = _spawn(WISP, Vector2(100, 0))
	await _until_casting(wisp)
	assert_eq(wisp.caster.spell.kind, SpellData.Kind.MEND)
	await wait_seconds(wisp.caster.time_left() + 0.1)
	assert_gt(spider.health.current, hurt)


func test_a_melee_caster_burns_the_ground_and_a_cutter_throws() -> void:
	await _make(&"warrior")
	var ashbound: Enemy = _spawn(ASHBOUND, Vector2(100, 0))
	await _until_casting(ashbound)
	await wait_seconds(ashbound.caster.time_left() + 0.1)
	assert_gt(get_tree().get_nodes_in_group(GroundHazard.GROUP).size(), 0)
	ashbound.free()
	pool.clear()
	var cutter: Enemy = _spawn(CUTTER, Vector2(100, 0))
	await wait_seconds(0.8)
	assert_false(cutter.caster.is_casting())
	assert_lt(pool.free_count(), 80, "a knife from out of reach")


func test_an_interrupted_boss_stands_open_and_cannot_cast() -> void:
	await _make(&"warrior")
	var boss: Boss = _spawn(WARDEN, Vector2(36, 0))
	await wait_physics_frames(2)
	boss.wake()
	await wait_seconds(boss.boss_data().roar_time + 0.2)
	var fight: Node = boss.get_node(^"StateMachine/Fight")
	fight.attack = "slam"
	fight._start_windup()
	assert_eq(player.interrupt.block_reason(), "Can't be interrupted")
	fight._cancel_attack()
	fight.attack = "spiral"
	fight._start_windup()
	assert_eq(player.interrupt.target(), boss)
	assert_true(player.interrupt.use())
	assert_false(boss.caster.is_casting())
	assert_eq(fight.step, fight.Step.RECOVER)
	assert_false(fight._can_cast("spiral"), "locked")
	assert_true(fight._can_cast("slam"), "it can still hit")
	await wait_seconds(0.5)
	assert_eq(pool.free_count(), 80, "no spiral")


func test_an_interrupted_nest_starts_over() -> void:
	await _make(&"mage")
	var nest: Nest = _spawn(NEST, Vector2(60, 0))
	await _until_casting(nest)
	assert_true(player.interrupt.use())
	await wait_seconds(2.0)
	assert_eq(nest.hatched, 0)


func test_the_plate_shows_the_cast() -> void:
	await _make(&"warrior")
	var shade: Enemy = _spawn(SHADE, Vector2(34, 0))
	await _until_casting(shade)
	await wait_process_frames(2)
	var plate: Nameplate = shade.get_node(^"Nameplate")
	assert_true(plate.visible)
	assert_true(plate._is_your_target())
	assert_gt(plate.size().y, 15.0, "room for the cast bar")
	shade.health.take_damage(999)
	await wait_process_frames(2)
	assert_false(plate.visible)
