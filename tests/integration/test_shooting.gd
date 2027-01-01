extends GutTest
## Shooting in a scene: arrows leave the bag, melee classes shoot with C, nobody is
## helpless without arrows, and wand bolts bend toward foes.

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")
const SPIDER: PackedScene = preload("res://src/entities/enemies/cave_spider.tscn")

var level: Node2D
var player: Player
var pool: ProjectilePool


func after_each() -> void:
	Engine.time_scale = 1.0


func _start(class_id: StringName) -> void:
	GameState.reseed(77)
	GameState.new_character(class_id)
	if is_instance_valid(level):
		level.free()  # a second hero in one test
	level = Node2D.new()
	add_child_autofree(level)
	player = PLAYER.instantiate()
	player.position = Vector2(100, 100)
	level.add_child(player)
	pool = ProjectilePool.new()
	pool.size = 20
	level.add_child(pool)
	await wait_physics_frames(2)
	player.update_facing(Vector2.RIGHT)


func _press(action: StringName) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	player.handle_action_input(player.state_machine.current, event)


func _flying() -> Array[Projectile]:
	var out: Array[Projectile] = []
	for child: Node in pool.get_children():
		if (child as Projectile).active:
			out.append(child)
	return out


func test_warrior_shoots_one_arrow_with_c() -> void:
	await _start(&"warrior")
	var had: int = Quiver.count(player.character)
	_press(&"shoot")
	assert_eq(player.state_machine.get_current_name(), &"Attack")
	await wait_physics_frames(3)
	assert_eq(Quiver.count(player.character), had - 1)
	assert_eq(_flying().size(), 1)
	assert_eq(_flying()[0].look, &"arrow")
	assert_eq(_flying()[0].damage_type, DamageCalc.PHYSICAL)
	assert_eq(_flying()[0].skill, &"ranged", "trains Ranged")


func test_without_arrows_c_does_nothing_and_the_sword_still_works() -> void:
	await _start(&"warrior")
	player.character.inventory.clear()
	_press(&"shoot")
	assert_eq(player.state_machine.get_current_name(), &"Idle")
	player.state_machine.transition_to(&"Attack", {"charged": false})
	await wait_physics_frames(2)
	assert_true(player.slash_hitbox.monitoring)


func test_a_ranger_without_arrows_fights_with_the_spear() -> void:
	await _start(&"ranger")
	player.character.inventory.clear()
	var spider: Enemy = SPIDER.instantiate()
	spider.position = player.position + Vector2(16, 0)
	level.add_child(spider)
	await wait_physics_frames(2)
	for charged: bool in [false, true]:
		var before: int = spider.health.current
		player.update_facing(spider.position - player.position)
		player.state_machine.transition_to(&"Attack", {"charged": charged})
		await wait_seconds(0.3)
		assert_lt(spider.health.current, before, "charged %s" % charged)
	assert_eq(_flying().size(), 0)


func test_a_volley_takes_two_arrows() -> void:
	await _start(&"ranger")
	var had: int = Quiver.count(player.character)
	player.state_machine.transition_to(&"Attack", {"charged": true})
	await wait_physics_frames(3)
	assert_eq(Quiver.count(player.character), had - 2)
	assert_eq(_flying().size(), 3)


func test_a_casters_staff_spell_needs_no_wand() -> void:
	await _start(&"mage")
	player.character.unequip(EquipmentData.Slot.RANGED)
	player.state_machine.transition_to(&"Attack", {"charged": true})
	await wait_physics_frames(3)
	assert_gt(_flying().size(), 5, "the nova")


func test_wand_bolts_bend_toward_a_foe_and_arrows_do_not() -> void:
	for id: StringName in [&"mage", &"ranger"]:
		await _start(id)
		var spider: Enemy = SPIDER.instantiate()
		spider.position = player.position + Vector2(70, 26)
		level.add_child(spider)
		await wait_physics_frames(1)
		player.update_facing(Vector2.RIGHT)
		player.state_machine.transition_to(&"Attack", {"charged": false})
		await wait_physics_frames(10)
		var shot: Projectile = _flying()[0]
		if id == &"mage":
			assert_gt(shot.velocity.y, 1.0, "bends down toward it")
		else:
			assert_eq(shot.velocity.y, 0.0, "flies straight")


func test_an_arrow_sticks_in_a_wall_and_a_spell_bursts() -> void:
	for id: StringName in [&"ranger", &"mage"]:
		await _start(id)
		var wall: StaticBody2D = StaticBody2D.new()
		var shape: CollisionShape2D = CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		shape.shape.size = Vector2(16, 80)
		wall.add_child(shape)
		wall.position = player.position + Vector2(50, 0)
		level.add_child(wall)
		player.state_machine.transition_to(&"Attack", {"charged": false})
		var mark: ShotMark = null
		for i: int in 40:
			await wait_physics_frames(1)
			for child: Node in level.get_children():
				if child is ShotMark:
					mark = child
			if mark != null:
				break
		assert_not_null(mark, "%s" % id)
		var expected: ShotMark.Kind = (
			ShotMark.Kind.STUCK if id == &"ranger" else ShotMark.Kind.BURST
		)
		assert_eq(mark.kind, expected, "%s" % id)


func test_with_the_mouse_a_key_shot_flies_toward_the_pointer() -> void:
	await _start(&"ranger")
	var motion: InputEventMouseMotion = InputEventMouseMotion.new()
	player._input(motion)
	assert_true(player.mouse_aims, "the mouse moved: shots follow it")
	player.update_facing(Vector2.RIGHT)
	_press(&"shoot")  # a key, not a click
	await wait_physics_frames(3)
	var pointer: Vector2 = player.get_global_mouse_position() - player.global_position
	assert_almost_eq(player.facing.angle(), pointer.angle(), 0.01)
	var pad: InputEventJoypadButton = InputEventJoypadButton.new()
	player._input(pad)
	assert_false(player.mouse_aims, "a gamepad aims with the facing again")
