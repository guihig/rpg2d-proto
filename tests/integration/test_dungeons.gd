extends GutTest
## The dungeons as places you get to: spawns, flags, gates that wait for a boss,
## light, and quest givers in town.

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


func test_entering_flag_is_set() -> void:
	assert_false(GameState.character.has_flag(&"reached_hollow"))
	await _load(HOLLOW)
	assert_true(GameState.character.has_flag(&"reached_hollow"))


func test_the_stairs_to_the_hollow_wait_for_the_last_boss() -> void:
	var dungeon: Dungeon = await _load(BURROWS)
	var stairs: TravelGate = dungeon.get_node(^"World/StairsDown")
	assert_true(stairs.locked)
	assert_false(dungeon.get_node(^"World/WaystoneEntrance").locked, "the way out is open")
	var pit: BossLair = dungeon.get_node(^"World/SpoilPit")
	dungeon.player.global_position = pit.room_rect.get_center() + Vector2(0, 60)
	await wait_physics_frames(5)
	pit.boss.health.take_damage(99999)
	await wait_physics_frames(4)
	assert_false(stairs.locked)
	var below: Node = (load(stairs.target_scene) as PackedScene).instantiate()
	assert_not_null(below.get_node_or_null(NodePath("Spawns/" + stairs.target_spawn)))
	below.free()


func test_hollow_mouth_in_whisperwood_is_open() -> void:
	var hub: Level = await _load(HUB)
	var gate: TravelGate = hub.get_node(^"World/HollowEntrance")
	assert_false(gate.locked, "walking there is the gate")
	assert_eq((hub as Overworld).zone_at(gate.global_position).id, &"whisperwood")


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
	# A cave's rock face, the Cistern, the Tombs, the Belfry, the Gullet,
	# the Honeyed Door, the Rootvault, the Kiln, the Muster Barrow, the Hall,
	# the Breathing Hole and the Long Winter.
	var faces: Array = [
		Vector2i(0, 1),
		Vector2i(1, 104),
		Vector2i(9, 104),
		Vector2i(1, 156),
		Vector2i(9, 156),
		Vector2i(1, 220),
		Vector2i(9, 220),
		Vector2i(1, 244),
		Vector2i(1, 284),
		Vector2i(9, 284),
		Vector2i(1, 324),
		Vector2i(9, 324),
		Vector2i(1, 372),
		Vector2i(9, 372),
		Vector2i(1, 412),
		Vector2i(9, 412),
		Vector2i(1, 444),
		Vector2i(9, 444),
		Vector2i(1, 491),
		Vector2i(9, 491),
		Vector2i(1, 275)
	]
	var ids: Array[String] = ["burrows", "hollow", "heart", "cistern", "tombs", "belfry", "gullet"]
	ids.append_array(
		[
			"hive",
			"vault",
			"kiln",
			"barrow",
			"hall",
			"breath",
			"winter",
			"liner",
			"drain",
			"chrysalis"
		]
	)
	for id: String in ids:
		var map: Node = (
			(load("res://src/world/dungeons/%s_map.tscn" % id) as PackedScene).instantiate()
		)
		add_child_autofree(map)
		assert_true(map.get_node(^"Darkness") is CaveLighting, "%s is dark" % id)
		var torches: TileMapLayer = map.get_node(^"Torches")
		var lights: Node = map.get_node(^"TorchLights")
		assert_gt(lights.get_child_count(), 0, "%s has torch lights" % id)
		# (campfires have one too)
		assert_gte(lights.get_child_count(), torches.get_used_cells().size(), "a light per torch")
		var ground: TileMapLayer = map.get_node(^"Ground")
		for cell: Vector2i in torches.get_used_cells():
			assert_has(faces, ground.get_cell_atlas_coords(cell), "torch hangs on cliff rock")


func test_the_raid_is_darker_than_the_first_dungeon() -> void:
	var heart: Node = (load("res://src/world/dungeons/heart_map.tscn") as PackedScene).instantiate()
	var burrows: Node = (
		(load("res://src/world/dungeons/burrows_map.tscn") as PackedScene).instantiate()
	)
	add_child_autofree(heart)
	add_child_autofree(burrows)
	var raid: Color = (heart.get_node(^"Darkness") as CaveLighting).color
	var cave: Color = (burrows.get_node(^"Darkness") as CaveLighting).color
	assert_lt(raid.get_luminance(), cave.get_luminance() * 0.75)
