class_name Overworld
extends Level
## The open world (docs/OPEN_WORLD.md): one seamless map with Haven inside it,
## built by tools/build_world.gd. Wires Haven's merchant, stash, forge and
## Wren's cauldron, shows zone banners, tints the light per zone and by the
## time of day (DayNight), remembers where the player stands (saved, for
## Continue) and picks the waystone to wake at after a death.

## Spawn point name meaning "the saved position" (Continue).
const SAVED_SPAWN: StringName = &"Saved"
## How fast the outdoor light blends to a new zone's tint (per second).
const TINT_SPEED: float = 1.2
const NIGHT_TEXT: String = "Night falls · enemies grow bolder"
const DAWN_TEXT: String = "Day breaks"

@export var merchant_shop: ShopData
@export var forge_recipes: RecipeBook
@export var cauldron_recipes: RecipeBook
## Haven first: zones listed first win where they overlap.
@export var zones: Array[ZoneData] = []

var zone: ZoneData
var _banner: ZoneBanner
var _tint: CanvasModulate
var _fog: ZoneFog
var _day_night: DayNight

@onready var _merchant: Npc = $World/Merchant
@onready var _stash_chest: Npc = $World/StashChest
@onready var _forge: Npc = $World/Forge
@onready var _cauldron: Npc = $World/Cauldron
@onready var _shop_screen: ShopScreen = $ShopScreen
@onready var _stash_screen: StashScreen = $StashScreen
@onready var _craft_screen: CraftScreen = $CraftScreen


func _ready() -> void:
	var character: Character = GameState.ensure_character()
	var resume: bool = GameState.spawn_point == SAVED_SPAWN and character.has_world_position
	super._ready()
	if resume:
		player.global_position = character.world_position
		player.camera.reset_smoothing()
	_banner = ZoneBanner.new()
	add_child(_banner)
	_tint = CanvasModulate.new()
	_tint.name = "ZoneTint"
	add_child(_tint)
	_fog = ZoneFog.new()
	_fog.name = "ZoneFog"
	add_child(_fog)
	_day_night = DayNight.new()
	_day_night.name = "DayNight"
	add_child(_day_night)
	_day_night.night_changed.connect(_on_night_changed)
	var minimap: Minimap = Minimap.new()
	minimap.name = "Minimap"
	minimap.map_origin = ($WorldMapScreen as WorldMapScreen).map_origin
	add_child(minimap)
	_merchant.interacted.connect(func(_npc: Npc) -> void: _shop_screen.open_shop(merchant_shop))
	_stash_chest.interacted.connect(func(_npc: Npc) -> void: _stash_screen.open())
	_forge.interacted.connect(func(_npc: Npc) -> void: _craft_screen.open_book(forge_recipes))
	_cauldron.interacted.connect(func(_npc: Npc) -> void: _craft_screen.open_book(cauldron_recipes))
	# Waking after a defeat: full health (the Player heals on _ready too).
	if player.health.current < player.health.max_health:
		player.health.heal(player.health.max_health)
	_update_zone()
	if zone != null:
		_tint.color = light_color()
		_fog.target = zone.fog
		_fog.settle()


func _physics_process(delta: float) -> void:
	if zone != null:
		_tint.color = _tint.color.lerp(light_color(), minf(1.0, delta * TINT_SPEED))
		_fog.target = zone.fog
	var view: Vector2 = get_viewport().get_visible_rect().size
	_fog.follow(player.camera.get_screen_center_position() - view / 2.0, delta)
	if player.health.is_dead():
		return
	var character: Character = GameState.ensure_character()
	character.world_position = player.global_position
	character.has_world_position = true
	_update_zone()


## The outdoor light to blend to: the zone's tint under the sky's color.
func light_color() -> Color:
	var tint: Color = Color.WHITE if zone == null else zone.tint
	return tint * _day_night.sky()


func is_night() -> bool:
	return _day_night.night


## The cell (map coordinates) under a world position.
func cell_at(at: Vector2) -> Vector2i:
	return Vector2i((at / 16.0).floor())


func zone_at(at: Vector2) -> ZoneData:
	return ZoneData.find(zones, cell_at(at))


## After a death here: the discovered waystone nearest to `at`.
func respawn_point(at: Vector2) -> StringName:
	var best: Waystone = null
	for node: Node in get_tree().get_nodes_in_group(&"waystones"):
		var stone: Waystone = node as Waystone
		if stone == null or not stone.is_discovered():
			continue
		if (
			best == null
			or at.distance_to(stone.global_position) < at.distance_to(best.global_position)
		):
			best = stone
	return super.respawn_point(at) if best == null else Waystone.marker_for(best.id)


func _on_night_changed(night: bool) -> void:
	_banner.show_text(NIGHT_TEXT if night else DAWN_TEXT)


func _update_zone() -> void:
	var now: ZoneData = zone_at(player.global_position)
	if now == null or now == zone:
		return
	zone = now
	_banner.show_text(zone.banner_text())
	EventBus.zone_entered.emit(zone.id)
	EventBus.place_reached.emit(zone.id)
