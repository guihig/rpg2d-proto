extends GutTest
## Generated dungeons: rooms lock and clear, gates wait for rooms, flags, and
## quest givers in town.

const BURROWS: PackedScene = preload("res://src/world/dungeons/burrows.tscn")
const HOLLOW: PackedScene = preload("res://src/world/dungeons/hollow.tscn")
const HUB: PackedScene = preload("res://src/world/overworld/overworld.tscn")

var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_dungeons/"
	GameState.new_character(&"warrior")
	GameState.spawn_point = &"Default"


func after_each() -> void:
	get_tree().paused = false
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir


func _load(scene: PackedScene) -> Node:
	var level: Node = scene.instantiate()
	add_child_autofree(level)
	await wait_physics_frames(3)
	return level


func _kill_all(room: EncounterRoom) -> void:
	for node: Node in room.get_node(^"Enemies").get_children():
		if node is Enemy:
			(node as Enemy).health.take_damage(9999)


func test_dungeons_load_with_rooms_and_spawns() -> void:
	for scene: PackedScene in [BURROWS, HOLLOW]:
		var dungeon: Dungeon = await _load(scene)
		assert_eq(dungeon.rooms().size(), 4)
		assert_gt(dungeon.rooms()[1].living_enemies(), 0, "rooms have enemies")
		assert_true(dungeon.rooms()[0].is_cleared, "entrance is safe")
		assert_not_null(dungeon.get_node_or_null(^"Spawns/Default"))
		dungeon.queue_free()
		await wait_physics_frames(1)


func test_entering_flag_is_set() -> void:
	assert_false(GameState.character.has_flag(&"reached_hollow"))
	await _load(HOLLOW)
	assert_true(GameState.character.has_flag(&"reached_hollow"))


func test_room_locks_on_entry_and_opens_when_cleared() -> void:
	var dungeon: Dungeon = await _load(BURROWS)
	var room: EncounterRoom = dungeon.get_node(^"World/Nest")
	var barriers: Array[Node] = room.get_node(^"Barriers").get_children()
	assert_gt(barriers.size(), 0, "corridor mouths have barriers")
	watch_signals(room)
	dungeon.player.global_position = room.room_rect.get_center()
	await wait_physics_frames(4)
	assert_true(room.is_locked)
	assert_true((barriers[0] as Barrier).closed)
	_kill_all(room)
	await wait_physics_frames(3)
	assert_true(room.is_cleared)
	assert_false(room.is_locked)
	assert_false((barriers[0] as Barrier).closed)
	assert_signal_emitted(room, "cleared")


func test_exit_gates_wait_for_the_last_room() -> void:
	var dungeon: Dungeon = await _load(BURROWS)
	var stairs: TravelGate = dungeon.get_node(^"World/StairsDown")
	assert_true(stairs.locked)
	_kill_all(dungeon.get_node(^"World/DeepNest"))
	await wait_physics_frames(3)
	assert_false(stairs.locked)
	assert_false(dungeon.get_node(^"World/WaystoneEntrance").locked, "entrance waystone is open")


func test_hollow_mouth_in_whisperwood_is_open() -> void:
	var hub: Level = await _load(HUB)
	var gate: TravelGate = hub.get_node(^"World/HollowEntrance")
	assert_false(gate.locked, "walking there is the gate")
	var wood: ZoneData = load("res://data/zones/whisperwood.tres")
	assert_true(Rect2(wood.rect.position * 16, wood.rect.size * 16).has_point(gate.position))


func test_elder_offers_then_completes_quest() -> void:
	var hub: Level = await _load(HUB)
	var elder: Npc = hub.get_node(^"World/Elder")
	var quest: QuestData = QuestDB.get_quest(&"elder_1_brood")
	assert_eq(elder.current_quest(), quest)
	elder.interactable.interact(hub.player)
	var box: DialogueBox = get_tree().get_first_node_in_group(DialogueBox.GROUP)
	assert_not_null(box, "offer dialogue")
	box._close()
	assert_eq(GameState.character.quest_state(quest), QuestLog.Status.ACTIVE, "accepted")
	for i: int in 6:
		GameState.character.quests.record_kill(&"cave_spider")
	await wait_physics_frames(2)
	elder.interactable.interact(hub.player)
	box = get_tree().get_first_node_in_group(DialogueBox.GROUP)
	box._close()
	assert_eq(GameState.character.quest_state(quest), QuestLog.Status.DONE)
	assert_gte(GameState.character.gold, quest.reward_gold)


func test_dungeon_maps_are_dark_with_torch_lights() -> void:
	for id: String in ["burrows", "hollow", "heart"]:
		var map: Node = (
			(load("res://src/world/dungeons/%s_map.tscn" % id) as PackedScene).instantiate()
		)
		add_child_autofree(map)
		assert_true(map.get_node(^"Darkness") is CaveLighting, "%s is dark" % id)
		var torches: TileMapLayer = map.get_node(^"Torches")
		var lights: Node = map.get_node(^"TorchLights")
		assert_gt(lights.get_child_count(), 0, "%s has torch lights" % id)
		assert_eq(lights.get_child_count(), torches.get_used_cells().size(), "a light per torch")
		var ground: TileMapLayer = map.get_node(^"Ground")
		for cell: Vector2i in torches.get_used_cells():
			assert_eq(
				ground.get_cell_atlas_coords(cell), Vector2i(0, 1), "torch hangs on cliff rock"
			)


func test_boss_arena_is_darker_than_the_caves() -> void:
	var heart: Node = (load("res://src/world/dungeons/heart_map.tscn") as PackedScene).instantiate()
	var burrows: Node = (
		(load("res://src/world/dungeons/burrows_map.tscn") as PackedScene).instantiate()
	)
	add_child_autofree(heart)
	add_child_autofree(burrows)
	var arena: Color = (heart.get_node(^"Darkness") as CaveLighting).color
	var cave: Color = (burrows.get_node(^"Darkness") as CaveLighting).color
	assert_lt(arena.get_luminance(), cave.get_luminance() * 0.6)
