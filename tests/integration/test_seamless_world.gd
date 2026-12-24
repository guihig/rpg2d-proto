extends GutTest
## One land (docs/OPEN_WORLD.md): regions fade into each other, and every place
## can be walked to from Haven.

const LandChecks = preload("res://tests/integration/land_checks.gd")
const WORLD: PackedScene = preload("res://src/world/overworld/overworld.tscn")

var world: Overworld
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_seamless/"
	GameState.new_character(&"warrior")
	GameState.spawn_point = &"Default"


func after_each() -> void:
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir
	GameState.spawn_point = &"Default"


func _load_world() -> void:
	world = WORLD.instantiate()
	add_child_autofree(world)
	await wait_physics_frames(2)


func test_light_and_fog_never_jump() -> void:
	await _load_world()
	var field: RegionField = RegionField.new(world.zones)
	# Walks across the whole map, a cell at a time.
	for line: Array in [
		[Vector2(-60, 30), Vector2.RIGHT, 240],
		[Vector2(-60, -60), Vector2.RIGHT, 240],
		[Vector2(-30, 50), Vector2.UP, 150],
		[Vector2(110, 50), Vector2.UP, 150],
	]:
		var before: PackedFloat32Array = field.weights(line[0])
		var biggest: float = 0.0
		for step: int in range(1, line[2]):
			var now: PackedFloat32Array = field.weights(line[0] + line[1] * step)
			var total: float = 0.0
			for i: int in now.size():
				biggest = maxf(biggest, absf(now[i] - before[i]))
				total += now[i]
			assert_almost_eq(total, 1.0, 0.001)
			before = now
		assert_lt(biggest, 0.2, "one step never changes the region much (from %s)" % line[0])


func test_regions_keep_their_middle_pure() -> void:
	await _load_world()
	var field: RegionField = RegionField.new(world.zones)
	assert_almost_eq(field.weights(Vector2(15, 10))[0], 1.0, 0.001, "Haven has meadow light")
	assert_eq(field.regions[field.strongest(Vector2(0, -64))].id, &"whisperwood")


func test_the_name_does_not_flicker_on_a_border() -> void:
	await _load_world()
	var changes: Array[StringName] = []
	var note: Callable = func(id: StringName) -> void: changes.append(id)
	EventBus.zone_entered.connect(note)
	# North out of the meadow, shuffling back and forth on the way.
	for step: int in 60:
		var y: float = -10.0 - step + (2.0 if step % 2 == 0 else 0.0)
		world.player.global_position = Vector2(14.5, y) * 16.0
		world._update_zone()
	EventBus.zone_entered.disconnect(note)
	assert_eq(changes, [&"hearthmeadow", &"whisperwood"] as Array[StringName])


func test_everything_can_be_walked_to_from_haven() -> void:
	await _load_world()
	var places: Array[String] = []
	assert_eq(LandChecks.unreached(world, Vector2i(15, 14), places), [] as Array[String])
	assert_gt(places.size(), 100)


func test_camp_levels_fit_the_land_around_them() -> void:
	await _load_world()
	assert_eq(LandChecks.misplaced_camps(world), [] as Array[String])


func test_an_old_save_inside_a_new_hill_wakes_at_a_waystone() -> void:
	var character: Character = GameState.character
	# The middle of a mountain range that was open ground before.
	character.world_position = Vector2(72, -42) * 16.0
	character.has_world_position = true
	GameState.spawn_point = Overworld.SAVED_SPAWN
	await _load_world()
	var haven: Marker2D = world.get_node(^"Spawns/WaystoneHaven")
	assert_eq(world.player.global_position, haven.global_position)
