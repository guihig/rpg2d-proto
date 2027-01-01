extends GutTest
## What holds for every open dungeon: a village, bosses in any order, a gate that
## opens after enough of them, and a way to every place.

const LAYOUTS: Array[GDScript] = [
	preload("res://tools/content/burrows_layout.gd"),
	preload("res://tools/content/hollow_layout.gd"),
	preload("res://tools/content/heart_layout.gd"),
	preload("res://tools/content/cistern_layout.gd"),
	preload("res://tools/content/tombs_layout.gd"),
	preload("res://tools/content/belfry_layout.gd"),
	preload("res://tools/content/gullet_layout.gd"),
	preload("res://tools/content/hive_layout.gd"),
	preload("res://tools/content/vault_layout.gd"),
	preload("res://tools/content/kiln_layout.gd"),
	preload("res://tools/content/barrow_layout.gd"),
	preload("res://tools/content/hall_layout.gd"),
	preload("res://tools/content/breath_layout.gd"),
	preload("res://tools/content/winter_layout.gd"),
	preload("res://tools/content/liner_layout.gd"),
	preload("res://tools/content/drain_layout.gd"),
	preload("res://tools/content/chrysalis_layout.gd"),
	preload("res://tools/content/noonfall_layout.gd"),
	preload("res://tools/content/lantern_layout.gd"),
	preload("res://tools/content/assembly_layout.gd"),
	preload("res://tools/content/firebox_layout.gd"),
	preload("res://tools/content/well_layout.gd"),
	preload("res://tools/content/eye_layout.gd"),
	preload("res://tools/content/loft_layout.gd"),
	preload("res://tools/content/nights_layout.gd"),
	preload("res://tools/content/gyre_layout.gd"),
	preload("res://tools/content/dark_layout.gd"),
]

var dungeon: OpenDungeon
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_all_dungeons/"
	GameState.reseed(5)
	GameState.new_character(&"warrior")
	GameState.spawn_point = &"Default"


func after_each() -> void:
	get_tree().paused = false
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir


func _enter(layout: GDScript) -> void:
	if is_instance_valid(dungeon):
		dungeon.free()
	dungeon = (load("res://src/world/dungeons/%s.tscn" % layout.ID) as PackedScene).instantiate()
	add_child_autofree(dungeon)
	await wait_physics_frames(3)


func test_bosses_match_the_layout() -> void:
	for layout: GDScript in LAYOUTS:
		await _enter(layout)
		assert_eq(dungeon.lairs().size(), layout.LAIRS.size(), layout.ID)
		assert_eq(dungeon.living_lieutenants(), layout.LIEUTENANTS.size())
		for lair: BossLair in dungeon.lairs():
			assert_true(lair.boss.held, "%s waits" % lair.name)
			assert_gt(lair.get_node(^"Barriers").get_child_count(), 0, "%s can close" % lair.name)
			assert_eq(lair.boss.level, lair.boss.data.level, "%s is as tuned" % lair.name)


func test_village_has_a_shop_a_stash_and_quests() -> void:
	for layout: GDScript in LAYOUTS:
		await _enter(layout)
		for path: String in ["Trader", "StashChest", "RunStone"]:
			assert_not_null(dungeon.get_node_or_null("World/" + path), path)
		assert_gt(dungeon.shop.stock.size(), 0)
		var givers: int = 0
		for node: Node in dungeon.get_node(^"World").get_children():
			if node is Npc and (node as Npc).current_quest() != null:
				givers += 1
		assert_gt(givers, 0, "someone in %s offers a quest" % layout.TITLE)


func test_gate_opens_after_any_bosses_enough() -> void:
	for layout: GDScript in LAYOUTS:
		for skipped: String in layout.LIEUTENANTS:
			await _enter(layout)
			dungeon.runs().start_new(StringName(layout.ID))
			var gate: SealGate = dungeon.get_node(^"World/SealGate")
			gate.refresh(dungeon.runs(), dungeon.dungeon_id)
			assert_false(gate.is_open(), layout.ID)
			for id: String in layout.LIEUTENANTS:
				if id != skipped:
					dungeon.runs().mark(dungeon.dungeon_id, DungeonRuns.boss_key(id))
			gate.refresh(dungeon.runs(), dungeon.dungeon_id)
			assert_true(gate.is_open(), "%s without %s" % [layout.ID, skipped])


func test_every_area_can_be_reached() -> void:
	for layout: GDScript in LAYOUTS:
		await _enter(layout)
		var grid: AStarGrid2D = _grid(layout)
		var from: Vector2i = Vector2i((dungeon.player.global_position / 16.0).floor())
		for lair: Array in layout.LAIRS:
			assert_gt(grid.get_id_path(from, lair[5]).size(), 0, "a way to %s" % lair[1])
		for camp: Array in layout.CAMPS:
			var beside: Vector2i = camp[0] + Vector2i(1, 0)  # (a fire is solid)
			assert_gt(grid.get_id_path(from, beside).size(), 0, "a way to the camp %s" % camp[0])
		for npc: Array in layout.NPCS:
			assert_gt(grid.get_id_path(from, npc[2]).size(), 0, "a way to %s" % npc[1])


func test_long_loot_lists_hide_what_is_not_for_you() -> void:
	await _enter(LAYOUTS[2])
	var screen: DungeonMapScreen
	for node: Node in dungeon.get_children():
		if node is DungeonMapScreen:
			screen = node
	var warden: BossData = dungeon.bosses()[-1]
	assert_eq(warden.id, &"hollow_warden")
	var mine: Array[Array] = screen.loot_of(warden).filter(
		func(line: Array) -> bool: return line[1]
	)
	assert_gt(screen.loot_of(warden).size(), DungeonMapScreen.LONG_LIST)
	var height: float = mine.size() * DungeonMapScreen.row_height(mine.size())
	assert_lte(DungeonMapScreen.LIST_Y + height, DungeonMapScreen.LIST_END, "fits the page")


func test_mounds_and_clutches_hatch_their_own() -> void:
	await _enter(LAYOUTS[0])
	for pair: Array in [["gnawer_mound", &"gnawer"], ["ember_clutch", &"cinder_imp"]]:
		var path: String = "res://src/entities/enemies/nest/%s.tscn" % pair[0]
		var nest: Nest = (load(path) as PackedScene).instantiate()
		nest.position = dungeon.player.position + Vector2(40, 0)
		dungeon.get_node(^"World").add_child(nest)
		await wait_physics_frames(1)
		nest.hatch()
		await wait_physics_frames(2)
		assert_eq(nest._brood[0].data.id, pair[1])
		nest.queue_free()
		await wait_physics_frames(1)


## The solid tiles of the map.
func _grid(layout: GDScript) -> AStarGrid2D:
	var grid: AStarGrid2D = AStarGrid2D.new()
	grid.region = Rect2i(Vector2i.ZERO, layout.SIZE)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	for layer: Node in dungeon.get_node(^"World/Map").find_children("*", "TileMapLayer"):
		var tiles: TileMapLayer = layer as TileMapLayer
		if tiles.tile_set.get_physics_layers_count() == 0:
			continue
		for cell: Vector2i in tiles.get_used_cells():
			var data: TileData = tiles.get_cell_tile_data(cell)
			if (
				data != null
				and data.get_collision_polygons_count(0) > 0
				and grid.is_in_boundsv(cell)
			):
				grid.set_point_solid(cell)
	return grid
