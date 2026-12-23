extends GutTest
## One land (docs/OPEN_WORLD.md): regions fade into each other, and every place
## can be walked to from Haven.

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
	var solid: Dictionary[Vector2i, bool] = {}
	var ground: TileMapLayer = world.map.get_node(^"Ground")
	for node: Node in world.map.find_children("*", "TileMapLayer", true, false):
		var layer: TileMapLayer = node as TileMapLayer
		for cell: Vector2i in layer.get_used_cells():
			var data: TileData = layer.get_cell_tile_data(cell)
			if data != null and data.get_collision_polygons_count(0) > 0:
				solid[world.cell_at(layer.to_global(layer.map_to_local(cell)))] = true
	var land: Rect2i = ground.get_used_rect()
	var seen: Dictionary[Vector2i, bool] = {Vector2i(15, 14): true}
	var queue: Array[Vector2i] = [Vector2i(15, 14)]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + d
			if land.has_point(next) and not solid.has(next) and not seen.has(next):
				seen[next] = true
				queue.append(next)
	var places: Dictionary[String, Vector2] = {}
	for marker: Node in world.get_node(^"Spawns").get_children():
		places[marker.name] = (marker as Node2D).global_position
	for group: StringName in [&"camps", &"landmarks", &"gather_nodes", &"rest_spots"]:
		for node: Node in get_tree().get_nodes_in_group(group):
			places[node.name] = (node as Node2D).global_position
			if node is Camp:
				for i: int in (node as Camp).route.size():
					places["%s stop %d" % [node.name, i]] = (node as Camp).route[i]
	assert_gt(places.size(), 100)
	for place: String in places:
		var cell: Vector2i = world.cell_at(places[place])
		var reached: bool = false
		for d: Vector2i in [
			Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN
		]:
			reached = reached or seen.has(cell + d)
		assert_true(reached, "%s at %s can be reached" % [place, cell])


func test_camp_levels_fit_the_land_around_them() -> void:
	await _load_world()
	for node: Node in get_tree().get_nodes_in_group(&"camps"):
		var camp: Camp = node as Camp
		var zone: ZoneData = world.zone_at(camp.global_position)
		assert_between(
			camp.level,
			zone.level_min - 1,
			zone.level_max + 1,
			"%s at %s in %s" % [camp.name, world.cell_at(camp.global_position), zone.id]
		)


func test_an_old_save_inside_a_new_hill_wakes_at_a_waystone() -> void:
	var character: Character = GameState.character
	# The middle of a mountain range that was open ground before.
	character.world_position = Vector2(72, -42) * 16.0
	character.has_world_position = true
	GameState.spawn_point = Overworld.SAVED_SPAWN
	await _load_world()
	var haven: Marker2D = world.get_node(^"Spawns/WaystoneHaven")
	assert_eq(world.player.global_position, haven.global_position)
