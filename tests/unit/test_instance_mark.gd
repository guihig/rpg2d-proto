extends GutTest
## Dungeon and raid entrances are marked on the world map and the minimap (InstanceMark).

const GATE: PackedScene = preload("res://src/world/travel_gate.tscn")


func _gate(title: String, levels: Vector2i, raid: bool, at: Vector2) -> TravelGate:
	var gate: TravelGate = GATE.instantiate() as TravelGate
	gate.title = title
	gate.instance_levels = levels
	gate.raid = raid
	gate.position = at
	add_child_autofree(gate)
	return gate


func test_an_entrance_joins_the_group_and_names_itself() -> void:
	var gate: TravelGate = _gate("Noonfall", Vector2i(29, 30), false, Vector2.ZERO)
	var door: TravelGate = _gate("Shed", Vector2i.ZERO, false, Vector2(100, 0))
	assert_true(gate.is_in_group(InstanceMark.GROUP))
	assert_false(door.is_in_group(InstanceMark.GROUP), "other doors are not marked")
	assert_eq(InstanceMark.label(gate), "Noonfall · Dungeon · 29–30")
	gate.raid = true
	assert_eq(InstanceMark.label(gate), "Noonfall · Raid · 29–30")


func test_the_pointer_picks_the_nearest_mark() -> void:
	var near: TravelGate = _gate("Near", Vector2i(1, 2), false, Vector2(0, 0))
	_gate("Far", Vector2i(1, 2), false, Vector2(64, 0))
	var place: Callable = func(at: Vector2) -> Vector2: return at / 16.0
	var gates: Array[Node] = get_tree().get_nodes_in_group(InstanceMark.GROUP)
	assert_eq(InstanceMark.hovered(gates, Vector2(1, 1), place), near)
	assert_eq(InstanceMark.hovered(gates, Vector2(20, 20), place), null, "nothing far away")


func test_every_dungeon_door_in_every_land_is_marked() -> void:
	var marked: int = 0
	for land: StringName in Lands.ALL:
		var text: String = FileAccess.get_file_as_string(Lands.scene(land))
		for block: String in text.split("\n\n"):
			if not block.contains('target_scene = "res://src/world/dungeons/'):
				continue
			assert_true(block.contains("instance_levels = Vector2i("), block.get_slice("\n", 0))
			marked += 1
	assert_eq(marked, 18, "every open dungeon and raid has a door outside")
