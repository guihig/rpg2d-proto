extends GutTest
## Eating as a player, cooking at a campfire's pot, and what beasts leave for it.

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")

var hero: Character
var player: Player
var world: Node2D
var _old_character: Character


func before_each() -> void:
	_old_character = GameState.character
	hero = GameState.new_character(&"warrior")
	hero.inventory.clear()
	world = Node2D.new()
	add_child_autofree(world)
	player = PLAYER.instantiate()
	world.add_child(player)


func after_each() -> void:
	get_tree().paused = false
	GameState.character = _old_character


func _carry(id: StringName) -> int:
	hero.inventory.add(ItemDB.get_item(id), 1)
	return hero.inventory.find(id)


func test_a_meal_heals_slowly_and_leaves_its_bonus() -> void:
	var before: int = player.health.max_health
	player.health.current = 5
	assert_true(player.use_item(_carry(&"grilled_dace")))
	assert_eq(hero.inventory.count_of(&"grilled_dace"), 0)
	assert_eq(player.stats.get_stat(&"max_hp"), before + 4.0)
	assert_lt(player.health.current, 10, "not all at once")
	for i: int in 9:
		player.meals._physics_process(1.0)
	assert_gte(player.health.current, 5 + floori(before * 0.3))
	assert_false(player.meals.is_eating())


func test_nobody_eats_in_a_fight() -> void:
	var slot: int = _carry(&"boar_roast")
	EventBus.enemy_damaged.emit(DamageInfo.new())
	assert_false(player.use_item(slot))
	assert_eq(hero.inventory.count_of(&"boar_roast"), 1)
	player.meals._physics_process(PlayerMeals.CALM + 0.1)
	assert_true(player.use_item(slot))


func test_a_hit_ends_the_healing_and_death_the_meal() -> void:
	player.use_item(_carry(&"boar_roast"))
	assert_true(player.meals.is_eating())
	player.hurtbox.hurt.emit(DamageInfo.new())
	assert_false(player.meals.is_eating())
	assert_true(hero.meal.is_active(), "the bonus stays")
	player.health.died.emit()
	assert_false(hero.meal.is_active())


func test_every_campfire_has_a_pot_that_cooks() -> void:
	var fire: RestSpot = RestSpot.new()
	world.add_child(fire)
	var pot: CookPot = fire.get_node(^"CookPot")
	assert_true(pot.open())
	var screen: CraftScreen = pot.get_node(^"CookScreen")
	assert_eq(screen.book.skill, &"cooking")
	hero.inventory.add(ItemDB.get_item(&"boar_meat"), 2)
	hero.inventory.add(ItemDB.get_item(&"salt"), 1)
	watch_signals(EventBus)
	for i: int in screen._recipes.size():
		if screen._recipes[i].output.id == &"boar_roast":
			screen._craft(i)
	assert_eq(hero.inventory.count_of(&"boar_roast"), 1)
	assert_signal_emitted_with_parameters(EventBus, "item_crafted", [&"boar_roast"])
	screen.close()


func test_beasts_leave_food() -> void:
	var boar: EnemyData = load("res://data/enemies/thornback_boar.tres").duplicate()
	boar.food_chance = 1.0
	var enemy: Enemy = load("res://src/entities/enemies/thornback_boar.tscn").instantiate()
	enemy.data = boar
	world.add_child(enemy)
	enemy.health.died.emit()
	await wait_physics_frames(3)
	var meat: Array = world.get_children().filter(
		func(n: Node) -> bool:
			var drop: ItemPickup = n as ItemPickup
			return drop != null and drop.stack != null and drop.stack.item.id == &"boar_meat"
	)
	assert_eq(meat.size(), 1)
