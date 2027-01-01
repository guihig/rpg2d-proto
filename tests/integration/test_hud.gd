extends GutTest
## The HUD on a real Player: lantern flames, slots, signs and the boss plaque.

const HUD: PackedScene = preload("res://src/ui/hud/hud.tscn")
const PLAYER: PackedScene = preload("res://src/entities/player/player.tscn")
const WARDEN: PackedScene = preload("res://src/entities/enemies/boss/hollow_warden.tscn")
const PICKUP: PackedScene = preload("res://src/items/pickup/item_pickup.tscn")
const POOL_SCRIPT: GDScript = preload("res://src/combat/projectiles/projectile_pool.gd")

var level: Node2D
var player: Player
var overlay: Control
var bar: HeroBar


func before_each() -> void:
	GameState.reseed(5)
	GameState.new_character(&"warrior")
	level = Node2D.new()
	add_child_autofree(level)
	var pool: ProjectilePool = POOL_SCRIPT.new()
	pool.size = 10
	level.add_child(pool)
	player = PLAYER.instantiate()
	player.position = Vector2(100, 100)
	level.add_child(player)
	var hud: CanvasLayer = HUD.instantiate()
	level.add_child(hud)
	overlay = hud.get_node(^"Overlay")
	bar = overlay.get_node(^"HeroBar")
	await wait_physics_frames(2)


func test_flame_height_follows_the_amount() -> void:
	assert_eq(HeroBar.flame_rows(1.0), HeroBar.FLAME_ROWS)
	assert_eq(HeroBar.flame_rows(0.5), HeroBar.FLAME_ROWS / 2)
	assert_eq(HeroBar.flame_rows(0.0), 0, "out")
	assert_eq(HeroBar.flame_rows(0.001), 1, "alive is never dark")
	assert_eq(HeroBar.flame_rows(0.999), HeroBar.FLAME_ROWS - 1, "hurt is never full")


func test_flames_catch_up_with_life_and_mana() -> void:
	player.health.take_damage(player.health.max_health / 2)
	player.mana = 0.0
	var life: float = HeroBar.life_ratio(player)
	assert_lt(life, 1.0)
	await wait_seconds(0.7)
	assert_almost_eq(bar._life, HeroBar.life_ratio(player), 0.01)
	assert_almost_eq(bar._mana, HeroBar.mana_ratio(player), 0.01)


func test_cooldown_label_counts_whole_seconds() -> void:
	assert_eq(HeroBar.seconds_label(0.0), "")
	assert_eq(HeroBar.seconds_label(0.2), "1")
	assert_eq(HeroBar.seconds_label(4.01), "5")


func test_potion_count_sums_every_healing_stack() -> void:
	var inventory: Inventory = player.character.inventory
	var before: int = HeroBar.potion_count(inventory)
	inventory.add(ItemDB.get_item(&"health_potion"), 3)
	inventory.add(ItemDB.get_item(&"iron_ore"), 4)
	assert_eq(HeroBar.potion_count(inventory), before + 3)


func test_the_bar_fades_while_the_hero_is_behind_it() -> void:
	player.camera.enabled = false
	await wait_process_frames(2)
	var at: Vector2 = player.get_global_transform_with_canvas().origin
	player.global_position += HeroBar.AREA.get_center() - at
	await wait_seconds(0.4)
	assert_almost_eq(bar.modulate.a, HudArt.COVERED_ALPHA, 0.01)
	player.global_position += Vector2(0, -120)
	await wait_seconds(0.4)
	assert_almost_eq(bar.modulate.a, 1.0, 0.01)


func test_boss_plaque_shows_only_for_an_awake_living_boss() -> void:
	assert_false(BossPlaque.is_shown_for(null))
	var boss: Boss = WARDEN.instantiate()
	boss.position = Vector2(400, 100)
	level.add_child(boss)
	boss.held = true
	await wait_physics_frames(1)
	assert_false(BossPlaque.is_shown_for(boss), "asleep")
	boss.awake = true
	assert_true(BossPlaque.is_shown_for(boss))
	await wait_process_frames(2)
	assert_true((overlay.get_node(^"BossPlaque") as Control).visible)


func test_quest_rows_list_goals_under_the_title() -> void:
	var character: Character = player.character
	assert_eq(overlay.quest_rows(character).size(), 0)
	var quest: QuestData = QuestDB.all_quests()[0]
	character.quests.accept(quest)
	var rows: Array[Array] = overlay.quest_rows(character)
	assert_eq(rows.size(), 1 + quest.objectives.size())
	assert_string_starts_with(rows[0][0], quest.title)


func test_signs_fit_on_the_sheet() -> void:
	var sheet: Rect2i = Rect2i(Vector2i.ZERO, HudSheet.SIZE)
	assert_eq(Vector2i(HudArt.SHEET.get_size()), HudSheet.SIZE)
	for region: Rect2i in [
		HudSheet.PLAQUE,
		HudSheet.PLANK,
		HudSheet.LANTERN,
		HudSheet.SLOT,
		HudSheet.LEVEL_TAG,
		HudSheet.SIGN,
		HudSheet.MAP_RING
	]:
		assert_true(sheet.encloses(region), str(region))


func test_the_loot_feed_shows_what_you_pick_up() -> void:
	var feed: LootFeed = overlay.get_node(^"LootFeed")
	var ore: ItemData = ItemDB.get_item(&"iron_ore")
	var pickup: ItemPickup = PICKUP.instantiate()
	pickup.stack = ItemStack.new(ore, 3)
	pickup.position = player.position + Vector2(40, 0)
	level.add_child(pickup)
	pickup._on_body_entered(player)
	EventBus.gold_gained.emit(25)
	assert_eq(feed.entries.rows.size(), 2)
	assert_eq(LootFeed.row_text(feed.entries.rows[0]), ore.display_name)
	assert_eq(feed.entries.rows[0].count, 3)
	assert_eq(LootFeed.row_text(feed.entries.rows[1]), "+25 gold")
