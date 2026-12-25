class_name CampSite
extends Node2D
## The hero's camp in the world, drawn from Character.camp: the fire (a RestSpot that burns
## firewood), its pot, and with the kits a tent, a chest and a drying rack. It is a safe
## place: enemies don't see a hero in it who isn't fighting. The Overworld puts it up.

const GROUP: StringName = &"camp_site"
## The spawn marker for waking up here.
const MARKER: StringName = &"HomeCamp"
const WAKE_AT: Vector2 = Vector2(0, 24)
const SHEET: Texture2D = preload("res://assets/tilesets/world_atlas.png")
const FIRE: Rect2 = Rect2(112, 464, 64, 16)
const CHEST: Rect2 = Rect2(64, 2752, 16, 16)
const RACK: Rect2 = Rect2(80, 2752, 32, 32)
const FIRE_FPS: float = 8.0
const FIRE_LIGHT: Color = Color(1.0, 0.7, 0.4)
const CHEST_AT: Vector2 = Vector2(36, -2)
const RACK_AT: Vector2 = Vector2(-38, 11)
const TENT_AT: Vector2 = Vector2(0, -14)
const EMBERS_AT: Vector2 = Vector2(-15, 4)
## How far from the fire you count as being in the camp.
const REACH: float = 60.0

var fire: RestSpot
## The land's Props and Shadows layers, to clear bushes and stones off the ground.
var layers: Array[TileMapLayer] = []
var _camp: HomeCamp
var _flames: Sprite2D
var _screen: StashScreen
## What was cleared away: [layer, cell, source, slot].
var _cleared: Array[Array] = []
var _time: float = 0.0


## The camp `at` is in, or null.
static func around(tree: SceneTree, at: Vector2) -> CampSite:
	var site: CampSite = tree.get_first_node_in_group(GROUP) as CampSite
	if site == null or site.is_queued_for_deletion():
		return null
	return site if site.global_position.distance_to(at) < REACH else null


static func is_part(node: Node) -> bool:
	while node != null:
		if node is CampSite:
			return true
		node = node.get_parent()
	return false


func _ready() -> void:
	add_to_group(GROUP)
	y_sort_enabled = true
	_camp = GameState.ensure_character().camp
	position = _camp.at
	_camp.changed.connect(_on_changed)
	_clear_ground()
	_flames = _sprite(FIRE, Vector2.ZERO)
	_flames.hframes = 4
	_block(Vector2(0, -3), Vector2(10, 6))
	var light: FlickerLight = FlickerLight.new()
	light.radius = 80
	light.tint = FIRE_LIGHT
	light.position = Vector2(0, -6)
	add_child(light)
	fire = RestSpot.new()
	fire.name = "Fire"
	fire.burns_wood = true
	fire.rested.connect(_on_rested)
	add_child(fire)
	if _camp.has_tent():
		_add_tent()
	else:
		_add_spot(EMBERS_AT, "Campfire", "Put out", 14.0).interacted.connect(_pack_up)
	if _camp.is_full():
		_sprite(CHEST, CHEST_AT)
		_block(CHEST_AT + Vector2(0, -4), Vector2(12, 8))
		_add_spot(CHEST_AT, "Camp Chest", "Open", 22.0).interacted.connect(_open_chest)
		_sprite(RACK, RACK_AT)
		_block(RACK_AT + Vector2(0, -3), Vector2(24, 5))


func _process(delta: float) -> void:
	_time += delta
	_flames.frame = int(_time * FIRE_FPS) % 4


func _clear_ground() -> void:
	if layers.is_empty():
		return
	var area: Rect2 = Rect2(_camp.kit.ground.position + position, _camp.kit.ground.size)
	for cell: Vector2i in CampGround.cells_in(area.grow_individual(8, 0, 8, 16), Vector2.ZERO):
		if not CampGround.is_clutter(layers[0], cell):
			continue
		for layer: TileMapLayer in layers:
			var source: int = layer.get_cell_source_id(cell)
			if source >= 0:
				_cleared.append([layer, cell, source, layer.get_cell_atlas_coords(cell)])
				layer.erase_cell(cell)


func _add_tent() -> void:
	var tent: Sprite2D = Sprite2D.new()
	tent.texture = _camp.kit.picture
	tent.position = TENT_AT
	tent.offset = Vector2(0, -tent.texture.get_height() / 2.0)
	add_child(tent)
	var width: float = tent.texture.get_width() - 10.0
	_block(TENT_AT + Vector2(0, -9), Vector2(width, 16))
	var spot: Interactable = _add_spot(TENT_AT + Vector2(0, -2), _camp.kit.display_name, "", 20.0)
	spot.prompt = "Pack up"
	spot.prompt_offset = Vector2(0, -30)
	spot.interacted.connect(_pack_up)


func _add_spot(at: Vector2, title: String, prompt: String, radius: float) -> Interactable:
	var spot: Interactable = Interactable.new()
	spot.title = title
	spot.prompt = prompt
	spot.radius = radius
	spot.position = at
	add_child(spot)
	return spot


## A picture standing with its feet at `at`.
func _sprite(region: Rect2, at: Vector2) -> Sprite2D:
	var atlas: AtlasTexture = AtlasTexture.new()
	atlas.atlas = SHEET
	atlas.region = region
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = atlas
	sprite.position = at
	sprite.offset = Vector2(0, 2.0 - region.size.y / 2.0)
	add_child(sprite)
	return sprite


## Something you bump into, `size` around `at`.
func _block(at: Vector2, size: Vector2) -> void:
	var body: StaticBody2D = StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = at
	var shape: CollisionShape2D = CollisionShape2D.new()
	var box: RectangleShape2D = RectangleShape2D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	add_child(body)


func _on_rested() -> void:
	if not _camp.has_tent():
		return
	_camp.sleep_well()
	var text: String = "Well rested · +%d%% experience" % roundi(HomeCamp.RESTED_XP * 100.0)
	Fx.float_text(get_parent(), global_position + Vector2(0, -44), text, Color("b8e07a"))


func _open_chest(_player: Node2D) -> void:
	if _screen == null:
		_screen = StashScreen.new()
		_screen.name = "ChestScreen"
		_screen.shelf = _camp.chest
		_screen.shelf_name = "Camp chest"
		add_child(_screen)
	_screen.open()


func _pack_up(player: Node2D) -> void:
	var hero: Player = player as Player
	var why: String = hero.meals.problem()
	if why != "":
		Audio.play(&"denied")
		Fx.float_text(get_parent(), global_position + Vector2(0, -28), why, Color(0.8, 0.8, 0.8))
		return
	var tent: bool = _camp.has_tent()
	_camp.pack_up(hero.character)
	Audio.play(&"camp_pack")
	var news: String = "Camp packed up" if tent else "The fire is out"
	Fx.float_text(get_parent(), global_position + Vector2(0, -20), news, Color("ffcd75"))
	SaveManager.save_game()


## Packed up, or put up somewhere else.
func _on_changed() -> void:
	remove_from_group(GROUP)
	for tile: Array in _cleared:
		(tile[0] as TileMapLayer).set_cell(tile[1], tile[2], tile[3])
	queue_free()
