extends GutTest
## Haven inside the open world (overworld.tscn): NPCs open their menus,
## spawns and gates work.

const HUB: PackedScene = preload("res://src/world/overworld/overworld.tscn")

var hub: Level
var _old_save_dir: String


func before_each() -> void:
	_old_save_dir = SaveManager.save_dir
	SaveManager.save_dir = "user://test_saves_hub/"
	GameState.new_character(&"warrior")
	GameState.spawn_point = &"Default"


func after_each() -> void:
	get_tree().paused = false
	SaveManager.delete_save()
	SaveManager.save_dir = _old_save_dir
	GameState.spawn_point = &"Default"


func _load_hub() -> void:
	hub = HUB.instantiate()
	add_child_autofree(hub)
	await wait_physics_frames(2)


func test_player_spawns_at_requested_marker() -> void:
	GameState.spawn_point = &"FromBurrows"
	await _load_hub()
	var marker: Marker2D = hub.get_node(^"Spawns/FromBurrows")
	assert_eq(hub.player.global_position, marker.global_position)
	assert_eq(GameState.spawn_point, &"Default", "spawn request is consumed")


func test_unknown_spawn_falls_back_to_default() -> void:
	GameState.spawn_point = &"Nowhere"
	await _load_hub()
	assert_eq(hub.player.global_position, hub.get_node(^"Spawns/Default").global_position)


func test_merchant_opens_shop_and_pauses() -> void:
	await _load_hub()
	var merchant: Npc = hub.get_node(^"World/Merchant")
	merchant.interactable.interact(hub.player)
	var shop: ShopScreen = hub.get_node(^"ShopScreen")
	assert_true(shop.is_open())
	assert_true(get_tree().paused)
	var inventory: InventoryScreen = hub.get_node(^"InventoryScreen")
	inventory.open()
	assert_false(inventory.is_open(), "only one menu at a time")
	shop.close()
	assert_false(get_tree().paused)


func test_forge_opens_craft_screen_and_crafts() -> void:
	await _load_hub()
	var character: Character = GameState.ensure_character()
	character.inventory.add(ItemDB.get_item(&"iron_ore"), 5)
	character.add_gold(10)
	hub.get_node(^"World/Forge").interactable.interact(hub.player)
	var craft: CraftScreen = hub.get_node(^"CraftScreen")
	assert_true(craft.is_open())
	assert_true(get_tree().paused)
	await wait_process_frames(2)
	var focused: Button = craft.get_viewport().gui_get_focus_owner() as Button
	assert_not_null(focused, "the first recipe has focus")
	assert_string_contains(focused.text, "Iron Sword", "warrior recipes come first")
	focused.pressed.emit()
	assert_eq(character.inventory.count_of(&"iron_sword"), 1)
	assert_eq(character.inventory.count_of(&"iron_ore"), 0)
	assert_gt(character.skill_xp[&"smithing"], 0)
	craft.close()
	assert_false(get_tree().paused)


func test_stash_chest_opens_stash() -> void:
	await _load_hub()
	hub.get_node(^"World/StashChest").interactable.interact(hub.player)
	var stash: StashScreen = hub.get_node(^"StashScreen")
	assert_true(stash.is_open())
	stash.close()


func test_elder_talks() -> void:
	await _load_hub()
	hub.get_node(^"World/Elder").interactable.interact(hub.player)
	assert_true(DialogueBox.is_showing(get_tree()))
	assert_true(get_tree().paused)
	var box: DialogueBox = get_tree().get_first_node_in_group(DialogueBox.GROUP)
	box.queue_free()


func test_gate_is_reachable_from_its_spawn() -> void:
	GameState.spawn_point = &"FromBurrows"
	await _load_hub()
	await wait_physics_frames(2)
	assert_eq(hub.player.focused_interactable, hub.get_node(^"World/BurrowsEntrance/Interactable"))


func test_townsfolk_use_the_animated_sheet() -> void:
	await _load_hub()
	var smith: Npc = hub.get_node(^"World/Smith")
	assert_eq(smith.sprite.hframes, FrameAnimator.HERO_FRAMES)
	assert_eq(hub.player.sprite.hframes, FrameAnimator.HERO_FRAMES)
	assert_not_null(hub.player.animator)


func test_town_wall_blocks_the_player_at_banners_and_gates() -> void:
	await _load_hub()
	var player: Player = hub.player
	for x: int in [5, 9, 20]:  # wall, banner, banner (15 is the north gate now)
		player.global_position = Vector2(x * 16 + 8, 64)
		for i: int in 40:
			player.velocity = Vector2(0, -120)
			player.move_and_slide()
		assert_gte(player.global_position.y, 32.0, "wall at column %d stops the player" % x)


func test_gate_doors_draw_behind_and_caves_y_sort() -> void:
	await _load_hub()
	var cave: TravelGate = hub.get_node(^"World/BurrowsEntrance")
	assert_eq(
		(cave.get_node(^"Sprite") as Sprite2D).z_index,
		hub.player.z_index,
		"outdoor caves y-sort with the world (z -1 would hide them under the ground)"
	)
	var hollow: Level = (load("res://src/world/dungeons/hollow.tscn") as PackedScene).instantiate()
	add_child_autofree(hollow)
	await wait_physics_frames(1)
	var door: TravelGate = hollow.get_node(^"World/HeartDoor")
	assert_lt((door.get_node(^"Sprite") as Sprite2D).z_index, 0, "doors sit in the wall")
	assert_true(door.locked, "the old door to the Heart is sealed (the raid is on Ashen Ridge)")
	assert_string_contains(door.locked_message, "Obsidian Gate")


func test_equipping_armor_changes_the_player_look() -> void:
	await _load_hub()
	var player: Player = hub.player
	var before: Texture2D = player.sprite.texture
	var character: Character = player.character
	character.unequip(EquipmentData.Slot.HEAD)
	await wait_process_frames(1)
	assert_ne(player.sprite.texture, before, "no helm, new look")
	assert_eq(player.sprite.hframes, PuppetRenderer.FRAMES)


func test_inventory_shows_armor_slots() -> void:
	await _load_hub()
	var inventory: InventoryScreen = hub.get_node(^"InventoryScreen")
	inventory.open()
	assert_eq(inventory._equip_buttons.size(), InventoryScreen.EQUIP_SLOTS.size())
	assert_true(inventory._equip_buttons.has(EquipmentData.Slot.CHEST))
	inventory.close()
