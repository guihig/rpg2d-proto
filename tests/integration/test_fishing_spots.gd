extends GutTest
## Casting at a ripple with real input, and where the maps put their ripples.

const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")
const MAPS: Array[String] = [
	"res://src/world/overworld/overworld.tscn",
	"res://src/world/overworld/amberlands.tscn",
	"res://src/world/overworld/skerrows.tscn",
	"res://src/world/overworld/greenmaw.tscn",
	"res://src/world/overworld/russet_marches.tscn",
	"res://src/world/overworld/rimelands.tscn",
	"res://src/world/overworld/undertide.tscn",
	"res://src/world/overworld/duskmere.tscn",
	"res://src/world/overworld/midwater.tscn",
	"res://src/world/dungeons/cistern.tscn",
]

var hero: Character
var player: Player
var world: Node2D
var water: FishingWater
var _old_character: Character


func before_each() -> void:
	_old_character = GameState.character
	hero = GameState.new_character(&"warrior")
	hero.inventory.clear()
	world = Node2D.new()
	add_child_autofree(world)
	player = PLAYER.instantiate()
	world.add_child(player)
	water = FishingWater.new()
	water.data = load("res://data/gathering/fish_dace.tres").duplicate()
	(water.data as FishingData).fight_chance = 0.0
	(water.data as FishingData).find_chance = 0.0
	(water.data as FishingData).others = []
	water.count = 1
	water.spots = PackedVector2Array([Vector2(32, 0), Vector2(200, 0), Vector2(400, 0)])
	water.stands = PackedVector2Array([Vector2.ZERO, Vector2(168, 0), Vector2(368, 0)])
	world.add_child(water)


func after_each() -> void:
	_press(false)
	GameState.character = _old_character


func _press(down: bool) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = &"interact"
	event.pressed = down
	Input.parse_input_event(event)


func _tap() -> void:
	_press(true)
	await wait_physics_frames(3)
	_press(false)
	await wait_physics_frames(2)


func _ripple() -> Ripple:
	return water.get_child(0)


## Casts and waits until `phase`; the Fish state, or null if it ended first.
func _cast_until(phase: int) -> Node:
	player.global_position = _ripple().stand
	await wait_physics_frames(3)
	await _tap()
	for i: int in 480:
		var state: Node = player.state_machine.current
		if state.name != &"Fish":
			return null
		if state.phase == phase:
			return state
		await wait_physics_frames(1)
	return null


func test_a_press_when_the_float_dips_lands_a_fish() -> void:
	var state: Node = await _cast_until(2)
	assert_not_null(state, "a bite")
	assert_null(player.focused_interactable, "no prompt over the float")
	await _tap()
	assert_eq(hero.inventory.count_of(water.data.item.id), 1)
	await wait_physics_frames(40)
	assert_eq(player.state_machine.get_current_name(), &"Idle")
	assert_not_null(player.focused_interactable)


func test_too_soon_and_too_late_give_nothing() -> void:
	assert_not_null(await _cast_until(1))
	await _tap()
	assert_eq(player.state_machine.get_current_name(), &"Idle", "too soon")
	assert_not_null(await _cast_until(2))
	await wait_physics_frames(50)
	assert_eq(player.state_machine.get_current_name(), &"Idle", "too late")
	assert_eq(hero.inventory.count_of(water.data.item.id), 0)


func test_a_hit_ends_the_cast() -> void:
	assert_not_null(await _cast_until(1))
	var info: DamageInfo = DamageInfo.new()
	info.amount = 1
	player.hurtbox.hurt.emit(info)
	await wait_physics_frames(2)
	assert_ne(player.state_machine.get_current_name(), &"Fish")


func test_other_fish_in_the_same_water_keep_apart() -> void:
	var other: FishingWater = FishingWater.new()
	other.data = load("res://data/gathering/fish_herring.tres")
	other.count = 1
	other.spots = water.spots
	other.stands = water.stands
	add_child_autofree(other)
	for _round: int in 20:
		var ripple: Ripple = other.get_child(0)
		for mine: Node in water.get_children():
			var gap: float = ripple.global_position.distance_to((mine as Ripple).global_position)
			assert_gte(gap, FishingWater.APART)
		other._move(ripple)


func test_a_big_one_is_pulled_in() -> void:
	(water.data as FishingData).fight_chance = 0.9999
	var state: Node = await _cast_until(2)
	assert_not_null(state)
	_press(true)
	await wait_physics_frames(2)
	assert_eq(state.phase, 3)
	for i: int in 1500:
		if player.state_machine.current != state or state.phase != 3:
			break
		_press(not state._fight.bolting and state._fight.strain < 0.6)
		await wait_physics_frames(1)
	assert_eq(hero.inventory.count_of(water.data.item.id), 3)


func test_a_ripple_moves_when_it_is_fished_out() -> void:
	var ripple: Ripple = _ripple()
	var first: Vector2 = ripple.global_position
	assert_between(ripple.catches_left, 3, 5)
	while ripple.catches_left > 0:
		ripple.land(hero, (water.data as FishingData).bite(hero, GameState.rng))
	assert_false(ripple.is_ready())
	ripple._process(Ripple.AWAY_TIME + 0.1)
	assert_true(ripple.is_ready())
	assert_ne(ripple.global_position, first)
	assert_between(ripple.catches_left, 3, 5)


func test_every_map_has_water_you_can_reach() -> void:
	for path: String in MAPS:
		var state: SceneState = (load(path) as PackedScene).get_state()
		var waters: int = 0
		for n: int in state.get_node_count():
			if not String(state.get_node_name(n)).begins_with("Fishing"):
				continue
			waters += 1
			var props: Dictionary = {}
			for p: int in state.get_node_property_count(n):
				props[state.get_node_property_name(n, p)] = state.get_node_property_value(n, p)
			assert_gte(props.spots.size(), props.count, "%s %s" % [path, state.get_node_name(n)])
			assert_eq(props.spots.size(), props.stands.size())
			for i: int in props.spots.size():
				assert_lt(props.spots[i].distance_to(props.stands[i]), Ripple.REACH - 8.0)
		assert_gt(waters, 1, path)
