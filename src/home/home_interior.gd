class_name HomeInterior
extends Level
## The hero's house inside (home.tscn), put together from Character.home when you walk in:
## floors and walls from the rooms (HomePlan), what every room comes with (a bed, a hearth,
## a forge…), the furniture you placed and the trophies on their frames. It isn't a land:
## Continue starts outside the door.

const SAY_COLOR: Color = Color("ffcd75")
const TILE: int = 16
## The ground painted around the rooms, so the camera has space to follow.
const GROUNDS: Rect2i = Rect2i(-14, -15, 40, 28)
const BEAM: Color = Color("6b4630")
const BEAM_LIT: Color = Color("9a6a44")
const DAY: Color = Color(0.95, 0.9, 0.84)
const NIGHT: Color = Color(0.66, 0.58, 0.66)
const FIRE_LIGHT: Color = Color(1.0, 0.7, 0.4)
const LAMP_LIGHT: Color = Color(1.0, 0.86, 0.62)
const ATLAS: Texture2D = preload("res://assets/tilesets/world_atlas.png")
const FLAMES: Rect2 = Rect2(112, 464, 64, 16)
const FIRE_FPS: float = 8.0
const CHEST: Rect2 = Rect2(80, 112, 16, 16)
const FORGE: Rect2 = Rect2(32, 96, 16, 16)
const CAULDRON: Rect2 = Rect2(160, 480, 16, 16)
const WORKBENCH: Rect2 = Rect2(240, 1984, 16, 16)
## The piece of a boss's picture that is on its trophy, around its head.
const HEAD: Vector2i = Vector2i(24, 24)
const FRAME_PITCH: float = 32.0
const FURNITURE_AHEAD: float = 22.0

var plan: HomePlan
var home: Homestead
var bed: RestSpot
var _catalog: HomeCatalog
var _character: Character
## The ground everything takes that can't be moved.
var _fixed: Array[Rect2] = []
var _furniture: Node2D
var _frames: Array[Sprite2D] = []
var _flames: Array[Sprite2D] = []
var _windows: Array[Sprite2D] = []
var _light: CanvasModulate
var _night: bool = false
var _time: float = 0.0

@onready var _plans: HomeScreen = $HomeScreen
@onready var _stash_screen: StashScreen = $StashScreen
@onready var _craft_screen: CraftScreen = $CraftScreen


func _ready() -> void:
	_character = GameState.ensure_character()
	home = _character.home
	_catalog = HomeCatalog.open()
	_light = CanvasModulate.new()
	add_child(_light)
	_build()
	super._ready()
	_plans.furniture_taken.connect(place)
	home.changed.connect(_on_changed)
	_look_out()


func _process(delta: float) -> void:
	_time += delta
	for fire: Sprite2D in _flames:
		fire.frame = int(_time * FIRE_FPS) % 4
	if _character.clock.is_night() != _night:
		_look_out()


## Waking after a defeat happens outside, by the door.
func respawn_point(_at: Vector2) -> StringName:
	return HomePlot.MARKER


# --- Pieces for anything around the home --------------------------------------------


## `picture` standing with its feet at `at`.
static func standing(picture: Texture2D, at: Vector2) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = picture
	sprite.position = at
	sprite.offset = Vector2(0, -picture.get_height() / 2.0)
	return sprite


## Something you bump into, `size` around `at`.
static func block(parent: Node, at: Vector2, size: Vector2) -> void:
	var body: StaticBody2D = StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = at
	var shape: CollisionShape2D = CollisionShape2D.new()
	var box: RectangleShape2D = RectangleShape2D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	parent.add_child(body)


# --- Building ----------------------------------------------------------------------------


func _build() -> void:
	var rooms: Array[HomeRoomData] = []
	for room: HomeRoomData in _catalog.rooms:
		if home.has_room(room.id):
			rooms.append(room)
	plan = HomePlan.new(rooms)
	_clear_doorways()
	_paint(map.get_node(^"Ground") as TileMapLayer)
	for room: HomeRoomData in rooms:
		var corner: Vector2 = Vector2(room.floor_area.position) * TILE
		match room.id:
			Homestead.CABIN:
				_add_cabin(corner)
			Homestead.KITCHEN:
				_add_kitchen(corner)
			Homestead.WORKSHOP:
				_add_workshop(corner)
			Homestead.STOREROOM:
				_add_storeroom(corner)
			Homestead.HALL:
				_add_hall(corner)
	_show_furniture()


## A new room may have its door where something stood: that goes back into storage.
func _clear_doorways() -> void:
	for i: int in range(home.placed.size() - 1, -1, -1):
		var piece: FurnitureData = _catalog.piece(home.placed[i][0])
		var area: Rect2 = Rect2(piece.ground.position + home.placed[i][1], piece.ground.size)
		if plan.problem(area, []) != "":
			home.pick_up(i)


func _on_changed() -> void:
	_show_furniture()


func _paint(ground: TileMapLayer) -> void:
	ground.tile_set = _tiles()
	for cell: Vector2i in HomePlan.cells_of(GROUNDS):
		var name: StringName = &"void"
		if plan.floors.has(cell):
			var odd: int = posmod(cell.x * 7 + cell.y * 13, 5)
			name = [&"planks_a", &"planks_b", &"planks_a", &"planks_c", &"planks_b"][odd]
			if plan.floors[cell]:
				name = &"slabs_a" if odd < 3 else &"slabs_b"
		elif plan.walls.has(cell):
			var foot: bool = plan.walls[cell][1]
			if plan.walls[cell][0]:
				name = &"stone_foot" if foot else &"stone_top"
			else:
				name = &"plaster_foot" if foot else &"plaster_top"
		ground.set_cell(cell, 0, HomeSheet.tile(name))
	var beams: Node2D = Node2D.new()
	beams.name = "Beams"
	beams.z_index = -1
	beams.draw.connect(_draw_beams.bind(beams))
	map.add_child(beams)


func _tiles() -> TileSet:
	var tiles: TileSet = TileSet.new()
	tiles.tile_size = Vector2i(TILE, TILE)
	tiles.add_physics_layer()
	tiles.set_physics_layer_collision_layer(0, 1)
	tiles.set_physics_layer_collision_mask(0, 0)
	var source: TileSetAtlasSource = TileSetAtlasSource.new()
	source.texture = load(HomeSheet.PATH)
	source.texture_region_size = Vector2i(TILE, TILE)
	tiles.add_source(source, 0)
	var half: float = TILE / 2.0
	for name: StringName in HomeSheet.TILES:
		var slot: Vector2i = HomeSheet.tile(name)
		source.create_tile(slot)
		if name in HomeSheet.SOLID:
			var data: TileData = source.get_tile_data(slot, 0)
			data.add_collision_polygon(0)
			data.set_collision_polygon_points(
				0,
				0,
				[
					Vector2(-half, -half),
					Vector2(half, -half),
					Vector2(half, half),
					Vector2(-half, half)
				]
			)
	return tiles


## Wooden beams where the rooms end: seen from above, they are the tops of the walls.
func _draw_beams(on: Node2D) -> void:
	for cell: Vector2i in HomePlan.cells_of(GROUNDS):
		if plan.floors.has(cell) or plan.walls.has(cell):
			continue
		var at: Vector2 = Vector2(cell) * TILE
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if not (plan.floors.has(cell + side) or plan.walls.has(cell + side)):
				continue
			var strip: Rect2 = Rect2(at, Vector2(TILE, 5))
			if side == Vector2i.DOWN:
				strip.position.y += TILE - 5
			elif side == Vector2i.LEFT:
				strip.size = Vector2(5, TILE)
			elif side == Vector2i.RIGHT:
				strip = Rect2(at + Vector2(TILE - 5, 0), Vector2(5, TILE))
			on.draw_rect(strip, BEAM)
			strip.size = strip.size.min(Vector2(TILE, 2) if side.x == 0 else Vector2(2, TILE))
			on.draw_rect(strip, BEAM_LIT)


# --- What comes with the rooms ------------------------------------------------------------


func _add_cabin(corner: Vector2) -> void:
	_fixture(&"bed", corner + Vector2(22, 38), Vector2(30, 34))
	bed = RestSpot.new()
	bed.name = "Bed"
	bed.title = "Your bed"
	bed.has_fire = false
	bed.position = corner + Vector2(22, 24)
	bed.rested.connect(_on_rested)
	$World.add_child(bed)
	_fixture(&"desk", corner + Vector2(134, 16), Vector2(28, 10))
	_spot(corner + Vector2(134, 14), "Plans", "Open").interacted.connect(
		func(_player: Node2D) -> void: _plans.open_at(home.land, true)
	)
	_add_station(CHEST, corner + Vector2(164, 14), "Stash", _open_stash)
	_add_window(corner + Vector2(60, -7))
	_glow(corner + Vector2(88, 40), LAMP_LIGHT, 110, 0.55)
	(map.get_node(^"Ground") as TileMapLayer).set_cell(Vector2i(5, 7), 0, HomeSheet.tile(&"mat"))
	_spot(corner + Vector2(88, 118), "", "Go out").interacted.connect(_leave)


func _add_kitchen(corner: Vector2) -> void:
	var at: Vector2 = corner + Vector2(40, 12)
	_fixture(&"hearth", at, Vector2(44, 12))
	var fire: Sprite2D = standing(_part(FLAMES), at + Vector2(0, 1))
	fire.offset.y -= 3.0
	fire.hframes = 4
	$World.add_child(fire)
	_flames.append(fire)
	_glow(at + Vector2(0, -8), FIRE_LIGHT, 96, 0.9)
	var sound: FireSound = FireSound.new()
	sound.position = at
	$World.add_child(sound)
	_spot(at, "Hearth", "Cook").interacted.connect(_open_book.bind(load(CookPot.RECIPES)))
	_add_window(corner + Vector2(82, -7))


func _add_workshop(corner: Vector2) -> void:
	var plot: HomePlotData = _catalog.plot(home.land)
	_add_station(FORGE, corner + Vector2(26, 14), "Forge", _open_book.bind(plot.forge))
	_add_station(WORKBENCH, corner + Vector2(70, 14), "Workbench", _open_book.bind(plot.workbench))
	_add_station(CAULDRON, corner + Vector2(114, 14), "Cauldron", _open_book.bind(plot.cauldron))
	_glow(corner + Vector2(26, 8), FIRE_LIGHT, 80, 0.8)
	_add_window(corner + Vector2(92, -7))


func _add_storeroom(corner: Vector2) -> void:
	for i: int in 3:
		_fixture(&"shelves", corner + Vector2(20 + i * 36, 12), Vector2(30, 12))
	_spot(corner + Vector2(56, 14), "Shelves", "Open").interacted.connect(_open_stash)
	_glow(corner + Vector2(56, 40), LAMP_LIGHT, 72, 0.5)


func _add_hall(corner: Vector2) -> void:
	for i: int in TrophyWall.FRAMES:
		var at: Vector2 = corner + Vector2(FRAME_PITCH * (i + 0.5), 0)
		$World.add_child(standing(HomeSheet.picture(&"frame"), at))
		var trophy: Sprite2D = Sprite2D.new()
		trophy.position = at + Vector2(0, 0.5)
		trophy.offset = Vector2(0, -16.5)
		$World.add_child(trophy)
		_frames.append(trophy)
		_hang(i)
		var spot: Interactable = _spot(at + Vector2(0, 8), _trophy_name(i), "Change")
		spot.radius = 15.0
		spot.prompt_offset = Vector2(0, 8)
		spot.interacted.connect(_turn_frame.bind(i, spot))
	_glow(corner + Vector2(96, 30), LAMP_LIGHT, 110, 0.6)


## A picture against the wall, on ground nothing else can take.
func _fixture(piece: StringName, at: Vector2, size: Vector2) -> void:
	$World.add_child(standing(HomeSheet.picture(piece), at))
	_take(at, size)


## A thing from the world's atlas that you use.
func _add_station(region: Rect2, at: Vector2, title: String, use: Callable) -> void:
	$World.add_child(standing(_part(region), at))
	_take(at, Vector2(14, 10))
	_spot(at, title, "Open" if title == "Stash" else "Use").interacted.connect(use)


func _take(at: Vector2, size: Vector2) -> void:
	block($World, at - Vector2(0, size.y / 2.0), size)
	_fixed.append(Rect2(at - Vector2(size.x / 2.0, size.y), size + Vector2(0, 6)))


func _spot(at: Vector2, title: String, prompt: String) -> Interactable:
	var spot: Interactable = Interactable.new()
	spot.title = title
	spot.prompt = prompt
	spot.position = at
	$World.add_child(spot)
	return spot


func _part(region: Rect2) -> AtlasTexture:
	var atlas: AtlasTexture = AtlasTexture.new()
	atlas.atlas = ATLAS
	atlas.region = region
	return atlas


func _add_window(at: Vector2) -> void:
	var window: Sprite2D = Sprite2D.new()
	window.position = at
	window.offset = Vector2(0, -8)
	$World.add_child(window)
	_windows.append(window)


func _glow(at: Vector2, tint: Color, radius: int, strength: float) -> void:
	var light: FlickerLight = FlickerLight.new()
	light.radius = radius
	light.tint = tint
	light.strength = strength
	light.position = at
	$World.add_child(light)


## Day or night through the windows.
func _look_out() -> void:
	_night = _character.clock.is_night()
	_light.color = NIGHT if _night else DAY
	for window: Sprite2D in _windows:
		window.texture = HomeSheet.picture(&"window_night" if _night else &"window")


# --- Trophies ----------------------------------------------------------------------------


func _hang(index: int) -> void:
	_frames[index].texture = trophy(home.trophies.frames[index])


## A boss's head for the wall, or null.
static func trophy(boss: StringName) -> Texture2D:
	var row: int = BossSheet.BOSSES.find(boss)
	if row < 0:
		return null
	var atlas: AtlasTexture = AtlasTexture.new()
	atlas.atlas = load(BossSheet.PATH)
	var corner: Vector2i = Vector2i((BossSheet.CELL - HEAD.x) / 2, BossSheet.TOPS[row] + 2)
	corner.y += row * BossSheet.VIEWS * BossSheet.CELL
	atlas.region = Rect2(Vector2(corner), Vector2(HEAD))
	return atlas


func _trophy_name(index: int) -> String:
	var boss: StringName = home.trophies.frames[index]
	return "Empty frame" if boss == &"" else String(boss).capitalize()


func _turn_frame(_player: Node2D, index: int, spot: Interactable) -> void:
	if home.trophies.beaten.is_empty():
		Audio.play(&"denied")
		_say("Beat a boss first")
		return
	home.trophies.turn(index)
	_hang(index)
	spot.title = _trophy_name(index)
	spot.queue_redraw()
	Audio.play(&"home_place")
	SaveManager.save_game()


# --- Furniture ------------------------------------------------------------------------------


func _show_furniture() -> void:
	if _furniture != null:
		_furniture.queue_free()
	_furniture = Node2D.new()
	_furniture.y_sort_enabled = true
	$World.add_child(_furniture)
	for i: int in home.placed.size():
		var piece: FurnitureData = _catalog.piece(home.placed[i][0])
		var at: Vector2 = home.placed[i][1]
		var sprite: Sprite2D = standing(piece.picture, at)
		_furniture.add_child(sprite)
		if piece.flat:
			sprite.z_index = -1
		else:
			block(_furniture, at + piece.ground.get_center(), piece.ground.size - Vector2(2, 2))
		if piece.light > 0:
			var lamp: FlickerLight = FlickerLight.new()
			lamp.radius = piece.light
			lamp.tint = LAMP_LIGHT
			lamp.strength = 0.8
			lamp.position = at + Vector2(0, -26)
			_furniture.add_child(lamp)
		var spot: Interactable = Interactable.new()
		spot.title = piece.display_name
		spot.prompt = "Move"
		spot.radius = 9.0 if piece.flat else 18.0
		spot.position = at + piece.ground.get_center()
		spot.prompt_offset = Vector2(0, -piece.picture.get_height() + 6)
		spot.interacted.connect(_take_up.bind(i))
		_furniture.add_child(spot)


## Where `piece` may stand ("" = here).
func problem(piece: FurnitureData, at: Vector2) -> String:
	var taken: Array[Rect2] = []
	for entry: Array in home.placed:
		var other: FurnitureData = _catalog.piece(entry[0])
		if other.flat == piece.flat:
			taken.append(Rect2(other.ground.position + entry[1], other.ground.size))
	if not piece.flat:
		taken.append_array(_fixed)
		taken.append(Rect2(player.global_position - Vector2(6, 6), Vector2(12, 10)))
	return plan.problem(Rect2(piece.ground.position + at, piece.ground.size), taken)


## Shows the outline of a piece from storage, to be put down.
func place(id: StringName) -> void:
	var piece: FurnitureData = _catalog.piece(id)
	var placer: SitePlacer = SitePlacer.new()
	placer.name = "SitePlacer"
	placer.player = player
	placer.picture = piece.picture
	placer.picture_at = Vector2.ZERO
	placer.ground = piece.ground
	placer.ahead = FURNITURE_AHEAD
	placer.step = 4.0
	placer.judge = _judge.bind(piece)
	placer.placed.connect(_put_down.bind(id))
	placer.cancelled.connect(_say.bind("%s is in storage" % piece.display_name))
	player.camping.hold(placer)


func _judge(at: Vector2, piece: FurnitureData) -> String:
	return problem(piece, at)


func _put_down(at: Vector2, id: StringName) -> void:
	home.put_down(id, at)
	Audio.play(&"home_place")
	SaveManager.save_game()


func _take_up(_player: Node2D, index: int) -> void:
	var id: StringName = home.placed[index][0]
	home.pick_up(index)
	Audio.play(&"home_place")
	place(id)


# --- Using things ------------------------------------------------------------------------------


func _open_stash(_player: Node2D) -> void:
	_stash_screen.open()


func _open_book(_player: Node2D, book: RecipeBook) -> void:
	_craft_screen.open_book(book)


func _on_rested() -> void:
	_character.camp.sleep_well()
	_say("Well rested · +%d%% experience" % roundi(HomeCamp.RESTED_XP * 100.0))


func _leave(_player: Node2D) -> void:
	if SceneRouter.is_busy():
		return
	Audio.play(&"door")
	GameState.spawn_point = HomePlot.MARKER
	SaveManager.save_game()
	SceneRouter.change_scene(Lands.scene(home.land))


func _say(text: String) -> void:
	Fx.float_text($World, player.global_position + Vector2(0, -20), text, SAY_COLOR)
