class_name Overworld
extends Level
## One land of the open world (docs/OPEN_WORLD.md): a seamless map with a town
## inside it, built by tools/build_world.gd. Its regions fade into each other
## (RegionField): light and fog follow the mix around you, and only the name
## changes. Wires the town's merchant, stash, forge, cauldron and workbench, shows zone banners,
## tints the light by region and by the time of day (DayNight), remembers where
## the player stands (saved, for Continue) and picks the waystone to wake at
## after a death.

## Spawn point name meaning "the saved position" (Continue).
const SAVED_SPAWN: StringName = &"Saved"
## How fast the outdoor light follows the regions around you (per second).
const TINT_SPEED: float = 1.2
## The middle of the hero's body from its feet, for the clearing in the fog.
const HERO_MIDDLE: Vector2 = Vector2(0, -10)
## How much more of another region than the current one must be around you
## before the name changes (so walking along a border doesn't flicker).
const NAME_MARGIN: float = 0.15
const NIGHT_TEXT: String = "Night falls · enemies grow bolder"
const DAWN_TEXT: String = "Day breaks"

## Which land this is (Lands).
@export var land: StringName = Lands.HOME
@export var merchant_shop: ShopData
@export var forge_recipes: RecipeBook
@export var cauldron_recipes: RecipeBook
@export var workbench_recipes: RecipeBook
## The town first: zones listed first win where they overlap.
@export var zones: Array[ZoneData] = []

var zone: ZoneData
## The light and fog of the regions around the player, mixed.
var region_tint: Color = Color.WHITE
var region_fog: float = 0.0
var region_snow: float = 0.0
var region_sea: float = 0.0
var region_clouds: float = 0.0
var region_dusk: float = 0.0
var _regions: RegionField
var _banner: ZoneBanner
var _tint: CanvasModulate
var _fog: ZoneFog
var _snow: ZoneSnow
var _sea: ZoneSea
var _clouds: ZoneClouds
var _day_night: DayNight

@onready var _merchant: Npc = $World/Merchant
@onready var _stash_chest: Npc = $World/StashChest
@onready var _forge: Npc = $World/Forge
@onready var _cauldron: Npc = $World/Cauldron
@onready var _workbench: Npc = $World/Workbench
@onready var _shop_screen: ShopScreen = $ShopScreen
@onready var _stash_screen: StashScreen = $StashScreen
@onready var _craft_screen: CraftScreen = $CraftScreen


func _ready() -> void:
	var character: Character = GameState.ensure_character()
	_regions = RegionField.new(zones)
	var resume: bool = GameState.spawn_point == SAVED_SPAWN and character.has_world_position
	resume = resume and character.land == land
	character.land = land
	_mark_camp(character.camp)
	_mark_home(character.home)
	super._ready()
	if resume:
		var saved: Vector2 = character.world_position
		if not is_open(saved):  # the map was rebuilt since: wake close by
			var stone: Node2D = $Spawns.get_node_or_null(NodePath(respawn_point(saved)))
			saved = player.global_position if stone == null else stone.global_position
		player.global_position = saved
		player.camera.reset_smoothing()
	_banner = ZoneBanner.new()
	add_child(_banner)
	_tint = CanvasModulate.new()
	_tint.name = "ZoneTint"
	add_child(_tint)
	_fog = ZoneFog.new()
	_fog.name = "ZoneFog"
	add_child(_fog)
	_snow = ZoneSnow.new()
	_snow.name = "ZoneSnow"
	add_child(_snow)
	_sea = ZoneSea.new()
	_sea.name = "ZoneSea"
	add_child(_sea)
	_clouds = ZoneClouds.new()
	_clouds.name = "ZoneClouds"
	add_child(_clouds)
	_day_night = DayNight.new()
	_day_night.name = "DayNight"
	add_child(_day_night)
	_day_night.night_changed.connect(_on_night_changed)
	var minimap: Minimap = Minimap.new()
	minimap.name = "Minimap"
	minimap.map_path = Lands.picture(land)
	minimap.map_origin = ($WorldMapScreen as WorldMapScreen).map_origin
	add_child(minimap)
	_merchant.interacted.connect(func(_npc: Npc) -> void: _shop_screen.open_shop(merchant_shop))
	_stash_chest.interacted.connect(func(_npc: Npc) -> void: _stash_screen.open())
	_forge.interacted.connect(func(_npc: Npc) -> void: _craft_screen.open_book(forge_recipes))
	_cauldron.interacted.connect(func(_npc: Npc) -> void: _craft_screen.open_book(cauldron_recipes))
	_workbench.interacted.connect(
		func(_npc: Npc) -> void: _craft_screen.open_book(workbench_recipes)
	)
	# Waking after a defeat: full health (the Player heals on _ready too).
	if player.health.current < player.health.max_health:
		player.health.heal(player.health.max_health)
	_scatter_wood()
	_open_camp(character)
	_update_zone()
	_day_night.update()
	if zone != null:
		_tint.color = light_color()
		_fog.target = region_fog
		_fog.settle()
		_snow.target = region_snow
		_snow.settle()
		_sea.target = region_sea
		_sea.settle()
		_clouds.target = region_clouds
		_clouds.settle()


## Dungeons and the house keep their own light: no rim from out here.
func _exit_tree() -> void:
	HitFeedback.rim = 0.0


func _physics_process(delta: float) -> void:
	if zone != null:
		_tint.color = _tint.color.lerp(light_color(), minf(1.0, delta * TINT_SPEED))
		HitFeedback.set_rim(get_tree(), HitFeedback.rim_for(_tint.color), _tint.color)
		_fog.target = region_fog
		_snow.target = region_snow
		_sea.target = region_sea
		_clouds.target = region_clouds
	var view: Vector2 = get_viewport().get_visible_rect().size
	var corner: Vector2 = player.camera.get_screen_center_position() - view / 2.0
	_fog.follow(corner, delta, player.global_position + HERO_MIDDLE - corner)
	_snow.follow(corner, delta)
	_sea.follow(corner, _day_night.daylight(), delta)
	_clouds.follow(corner, _day_night.daylight(), delta)
	if player.health.is_dead():
		return
	var character: Character = GameState.ensure_character()
	character.world_position = player.global_position
	character.has_world_position = true
	_update_zone()


## The outdoor light to blend to: the regions' tint under the sky's color.
func light_color() -> Color:
	return region_tint * _day_night.sky()


func is_night() -> bool:
	return _day_night.night


## The cell (map coordinates) under a world position.
func cell_at(at: Vector2) -> Vector2i:
	return Vector2i((at / 16.0).floor())


## The town around a world position, or the strongest region there.
func zone_at(at: Vector2) -> ZoneData:
	var town: ZoneData = _town_at(at)
	return town if town != null else _regions.regions[_regions.strongest(at / 16.0)]


func _town_at(at: Vector2) -> ZoneData:
	for town: ZoneData in zones:
		if town.has_cell(cell_at(at)):
			return town
	return null


## Whether you can stand at a world position (on the map, no solid tile).
func is_open(at: Vector2) -> bool:
	if not (map.get_node(^"Ground") as TileMapLayer).get_used_rect().has_point(cell_at(at)):
		return false
	for node: Node in map.find_children("*", "TileMapLayer", true, false):
		var layer: TileMapLayer = node as TileMapLayer
		var data: TileData = layer.get_cell_tile_data(layer.local_to_map(layer.to_local(at)))
		if data != null and data.get_collision_polygons_count(0) > 0:
			return false
	return true


## After a death here: the discovered waystone nearest to `at`.
func respawn_point(at: Vector2) -> StringName:
	var stone: StringName = Waystone.nearest_marker(get_tree(), at, super.respawn_point(at))
	var marker: Node2D = $Spawns.get_node_or_null(NodePath(stone))
	if marker == null:
		return stone
	var best: StringName = stone
	var near: float = marker.global_position.distance_to(at)
	# Asked now, not by their markers: they may have been put up a moment ago.
	var character: Character = GameState.ensure_character()
	var beds: Dictionary[StringName, Vector2] = {}
	if character.camp.has_tent() and character.camp.land == land:
		beds[CampSite.MARKER] = character.camp.at
	var plot: HomePlot = $World.get_node_or_null(^"HomePlot") as HomePlot
	if plot != null and plot.has_house():
		beds[HomePlot.MARKER] = plot.position + HomePlot.WAKE_AT
	for bed: StringName in beds:
		if beds[bed].distance_to(at) < near:
			near = beds[bed].distance_to(at)
			best = bed
	return best


## The front of the hero's house, if it stands in this land.
func _mark_home(home: Homestead) -> void:
	var plot: HomePlot = $World.get_node_or_null(^"HomePlot") as HomePlot
	if plot == null or not home.has_house() or home.land != land:
		return
	var marker: Marker2D = Marker2D.new()
	marker.name = HomePlot.MARKER
	marker.position = plot.position + HomePlot.WAKE_AT
	$Spawns.add_child(marker)


# --- The hero's camp ------------------------------------------------------


## Shows the camp in Character.camp (just put up, or still there from before).
func show_camp() -> void:
	var site: CampSite = CampSite.new()
	site.name = "HomeCamp"
	site.layers.assign([map.get_node(^"Props"), map.get_node(^"Shadows")])
	$World.add_child(site, true)


## Where a hero wakes up in their own tent.
func _mark_camp(camp: HomeCamp) -> void:
	if not camp.has_tent() or camp.land != land:
		return
	var marker: Marker2D = Marker2D.new()
	marker.name = CampSite.MARKER
	marker.position = camp.at + CampSite.WAKE_AT
	$Spawns.add_child(marker)


## The camp from last time. If the map was rebuilt and something stands there now, it is
## packed up.
func _open_camp(character: Character) -> void:
	var camp: HomeCamp = character.camp
	if not camp.is_up() or camp.land != land:
		return
	var ground: Rect2 = Rect2(camp.kit.ground.position + camp.at, camp.kit.ground.size)
	var free: bool = not HomePlot.covers(get_tree(), camp.at)
	if free and CampGround.new(self).room(ground) == "":
		show_camp()
	else:
		camp.pack_up(character)


## Branches to pick up beside the stumps and logs of this land, and trunks to chop.
func _scatter_wood() -> void:
	var props: TileMapLayer = map.get_node(^"Props")
	for at: Vector2 in Deadwood.spots(props, is_open):
		_lay(Deadwood.new(), at)
	for at: Vector2 in FallenTree.spots(props, is_open):
		_lay(FallenTree.new(), at)


func _lay(wood: GatherNode, at: Vector2) -> void:
	if _town_at(at) != null or HomePlot.covers(get_tree(), at):
		wood.free()
		return
	wood.position = at
	$World.add_child(wood)


func _on_night_changed(night: bool) -> void:
	_banner.show_text(NIGHT_TEXT if night else DAWN_TEXT)


func _update_zone() -> void:
	var at: Vector2 = player.global_position
	var shares: PackedFloat32Array = _regions.weights(at / 16.0)
	region_tint = Color(0, 0, 0)
	region_fog = 0.0
	region_snow = 0.0
	region_sea = 0.0
	region_clouds = 0.0
	region_dusk = 0.0
	var best: int = 0
	var here: float = 0.0
	for i: int in shares.size():
		var region: ZoneData = _regions.regions[i]
		region_tint += region.tint * shares[i]
		region_fog += region.fog * shares[i]
		region_snow += region.snow * shares[i]
		region_sea += region.sea * shares[i]
		region_clouds += region.clouds * shares[i]
		region_dusk += region.dusk * shares[i]
		if shares[i] > shares[best]:
			best = i
		if region == zone:
			here = shares[i]
	region_tint.a = 1.0
	if _day_night != null:
		_day_night.dusk = region_dusk
	var now: ZoneData = _town_at(at)
	if now == null:
		if here > 0.0 and shares[best] < here + NAME_MARGIN:
			return
		now = _regions.regions[best]
	if now == zone:
		return
	zone = now
	_banner.show_text(zone.banner_text())
	EventBus.zone_entered.emit(zone.id)
	EventBus.place_reached.emit(zone.id)
