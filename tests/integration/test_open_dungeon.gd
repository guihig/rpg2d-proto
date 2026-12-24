extends GutTest
## The Hollow as an open instance: bosses wait in their lairs, kills last for
## the run, the Regent's gate opens after any two of the three others.

const HOLLOW: PackedScene = preload("res://src/world/dungeons/hollow.tscn")
const ID: StringName = &"hollow"
const LAYOUT: GDScript = preload("res://tools/content/hollow_layout.gd")

var hollow: OpenDungeon
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_open_dungeon/"
	GameState.reseed(5)
	GameState.new_character(&"warrior")
	GameState.spawn_point = &"Default"
	await _enter()


func after_each() -> void:
	get_tree().paused = false
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir


func _enter() -> void:
	if is_instance_valid(hollow):
		hollow.free()
	hollow = HOLLOW.instantiate()
	add_child_autofree(hollow)
	await wait_physics_frames(3)


func _lair(boss_id: StringName) -> BossLair:
	for lair: BossLair in hollow.lairs():
		if (lair.get_meta(&"boss_data") as BossData).id == boss_id:
			return lair
	return null


func _gate() -> SealGate:
	return get_tree().get_first_node_in_group(&"seal_gates") as SealGate


## Walks in and kills the boss.
func _slay(boss_id: StringName) -> void:
	var lair: BossLair = _lair(boss_id)
	hollow.player.global_position = lair.room_rect.get_center() + Vector2(0, 60)
	await wait_physics_frames(5)
	lair.boss.health.take_damage(99999)
	await wait_physics_frames(4)


func test_four_bosses_wait_unhurt_until_you_step_in() -> void:
	assert_eq(hollow.lairs().size(), 4)
	var lair: BossLair = _lair(&"threadmother")
	assert_true(lair.boss.held)
	assert_true(lair.boss.hurtbox.invulnerable)
	assert_false(lair.is_locked)
	hollow.player.global_position = lair.room_rect.get_center() + Vector2(0, 60)
	await wait_physics_frames(5)
	assert_true(lair.boss.awake)
	assert_true(lair.is_locked, "no way out")
	lair.boss.health.take_damage(99999)
	await wait_physics_frames(4)
	assert_false(lair.is_locked)
	assert_true(hollow.is_boss_dead(&"threadmother"))


func test_gate_opens_after_any_two_lieutenants() -> void:
	assert_false(_gate().is_open())
	await _slay(&"lantern_eater")
	assert_false(_gate().is_open(), "one is not enough")
	await _slay(&"drowned_bellringer")
	assert_true(_gate().is_open())
	assert_eq(hollow.living_lieutenants(), 1)


func test_living_lieutenants_strengthen_the_regent() -> void:
	for id: StringName in [&"lantern_eater", &"threadmother"]:
		hollow.runs().mark(ID, DungeonRuns.boss_key(id))
	var lair: BossLair = _lair(&"pale_regent")
	var normal: int = lair.boss.health.max_health
	hollow.player.global_position = lair.room_rect.get_center() + Vector2(0, 60)
	await wait_physics_frames(5)
	assert_almost_eq(float(lair.boss.health.max_health), normal * 1.3, 2.0)


func test_a_dead_boss_stays_dead_and_drops_one_thing_per_run() -> void:
	await _slay(&"threadmother")
	var drops: int = 0
	for node: Node in hollow.find_children("*", "Area2D", true, false):
		if node is ItemPickup and (node as ItemPickup).stack != null:
			drops += 1
	assert_eq(drops, 1)
	await _enter()
	assert_true(_lair(&"threadmother").is_cleared)
	assert_null(_lair(&"threadmother").boss)
	assert_not_null(_lair(&"lantern_eater").boss)


func test_coming_back_after_the_regent_starts_a_new_run() -> void:
	hollow.runs().mark(ID, DungeonRuns.boss_key(&"pale_regent"))
	GameState.spawn_point = &"WaystoneVillage"
	await _enter()
	assert_true(hollow.is_boss_dead(&"pale_regent"), "waking inside keeps the run")
	GameState.spawn_point = &"Default"
	await _enter()
	assert_false(hollow.is_boss_dead(&"pale_regent"))
	assert_eq(hollow.runs().number(ID), 2)


func test_camps_stay_cleared_for_the_run() -> void:
	var camp: Camp
	for node: Node in hollow.get_node(^"World").get_children():
		if node is Camp and not (node as Camp).is_patrol():
			camp = node as Camp
			break
	assert_true(camp.once)
	camp.spawn()
	await wait_physics_frames(2)
	for enemy: Enemy in camp.alive():
		enemy.health.take_damage(9999)
	await wait_physics_frames(20)
	assert_eq(camp.phase, Camp.Phase.CLEARED)
	var camp_name: StringName = camp.name
	await _enter()
	assert_eq((hollow.get_node("World/" + camp_name) as Camp).phase, Camp.Phase.CLEARED)


func test_you_wake_up_inside_at_a_waystone() -> void:
	assert_eq(hollow.respawn_scene(), hollow.scene_file_path)
	var marker: StringName = hollow.respawn_point(hollow.player.global_position)
	assert_not_null(hollow.get_node_or_null("Spawns/%s" % marker), String(marker))


func test_village_has_a_shop_a_stash_and_quests() -> void:
	for path: String in ["Trader", "StashChest", "RunStone"]:
		assert_not_null(hollow.get_node_or_null("World/" + path), path)
	assert_gt(hollow.shop.stock.size(), 0)
	var givers: int = 0
	for node: Node in hollow.get_node(^"World").get_children():
		if node is Npc and (node as Npc).current_quest() != null:
			givers += 1
	assert_gt(givers, 0, "someone offers a quest")


func test_map_page_lists_bosses_and_their_loot() -> void:
	var screen: DungeonMapScreen
	for node: Node in hollow.get_children():
		if node is DungeonMapScreen:
			screen = node
	assert_eq(hollow.bosses().size(), 4)
	for boss: BossData in hollow.bosses():
		assert_eq(screen.loot_of(boss).size(), boss.loot_table.entries.size())
	var item: ItemData = hollow.bosses()[0].loot_table.entries[0].item
	assert_false(screen.owns(item))
	GameState.character.inventory.add(item, 1)
	assert_true(screen.owns(item))


func test_every_area_can_be_reached() -> void:
	var map: TileMapLayer = hollow.find_children("Rock", "TileMapLayer", true, false)[0]
	var grid: AStarGrid2D = AStarGrid2D.new()
	grid.region = Rect2i(Vector2i.ZERO, LAYOUT.SIZE)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	for layer: Node in map.get_parent().find_children("*", "TileMapLayer", true, false):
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
	var from: Vector2i = Vector2i((hollow.player.global_position / 16.0).floor())
	for lair: Array in LAYOUT.LAIRS:
		assert_gt(grid.get_id_path(from, lair[5]).size(), 0, "a way to %s" % lair[1])
	for camp: Array in LAYOUT.CAMPS:
		var beside: Vector2i = camp[0] + Vector2i(1, 0)  # (a fire is solid)
		assert_gt(grid.get_id_path(from, beside).size(), 0, "a way to the camp %s" % camp[0])


func test_nest_hatches_up_to_its_limit() -> void:
	var nest: Nest = (
		(load("res://src/entities/enemies/nest/silk_clutch.tscn") as PackedScene).instantiate()
	)
	nest.position = hollow.player.position + Vector2(40, 0)
	hollow.get_node(^"World").add_child(nest)
	await wait_physics_frames(1)
	for i: int in 6:
		nest.hatch()
		await wait_physics_frames(2)
	assert_eq(nest.living_brood(), nest.max_brood)
	await wait_physics_frames(1)
	for child: Enemy in nest._brood:
		child.free()
	assert_eq(nest.living_brood(), 0, "freed ones are forgotten")
	nest.queue_free()
	await wait_physics_frames(1)


func test_ground_hazard_warns_then_strikes_and_goes() -> void:
	var player: Player = hollow.player
	var hazard: GroundHazard = GroundHazard.new()
	hazard.delay = 0.3
	hazard.damage = 5
	hazard.position = player.position
	player.get_parent().add_child(hazard)
	var before: int = player.health.current
	await wait_seconds(0.15)
	assert_eq(player.health.current, before, "only a warning yet")
	assert_true(hazard.is_dangerous())
	await wait_seconds(0.3)
	assert_lt(player.health.current, before)
	await wait_seconds(0.6)
	assert_false(is_instance_valid(hazard))


func test_boss_hits_give_less_skill_xp() -> void:
	var player: Player = hollow.player
	var info: DamageInfo = DamageInfo.create(100, &"player")
	info.source = player
	info.skill = &"melee"
	info.skill_xp_scale = _lair(&"threadmother").boss.data.skill_xp_scale
	var before: int = GameState.character.skill_xp[&"melee"]
	EventBus.enemy_damaged.emit(info)
	assert_eq(GameState.character.skill_xp[&"melee"] - before, 100)
