extends GutTest
## Loads the real hub scene: NPCs open their menus, spawns and gates work.

const HUB: PackedScene = preload("res://src/world/hub/hub.tscn")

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
	GameState.spawn_point = &"FromDungeon"
	await _load_hub()
	var marker: Marker2D = hub.get_node(^"Spawns/FromDungeon")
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
	GameState.spawn_point = &"FromDungeon"
	await _load_hub()
	await wait_physics_frames(2)
	assert_eq(hub.player.focused_interactable, hub.get_node(^"World/CaveGate/Interactable"))
