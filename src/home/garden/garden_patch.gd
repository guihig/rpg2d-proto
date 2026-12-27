class_name GardenPatch
extends GatherNode
## A garden bed on the hero's plot (GardenBed is what grows in it). One key does what it
## needs next: plant (GardenScreen), water (held, like working a vein: the player's Work
## state) or harvest.

const WATERING: String = "res://data/gathering/watering.tres"
const SOIL: Dictionary[bool, Rect2] = {false: Rect2(0, 2880, 32, 16), true: Rect2(32, 2880, 32, 16)}
const SPROUT: Rect2 = Rect2(0, 2864, 16, 16)
const SOIL_EDGE: Vector2 = Vector2(0, -8)
## Where the two plants stand, from the bed's middle.
const PLANTS: Array[Vector2] = [Vector2(-7, 4), Vector2(7, 4)]
const DROP: Color = Color("5fb0ec")

var bed: GardenBed
var land: StringName
var _soil: AtlasTexture
var _crop: AtlasTexture
var _plants: Array[Sprite2D] = []
var _hero: Character


func _init() -> void:
	data = load(WATERING)


func _ready() -> void:
	_hero = GameState.ensure_character()
	y_sort_enabled = true
	_soil = AtlasTexture.new()
	_soil.atlas = TEXTURE
	_sprite = Sprite2D.new()
	_sprite.texture = _soil
	# Sorted by its far edge, so everybody stands on it and nobody under it.
	_sprite.position = SOIL_EDGE
	_sprite.offset = -SOIL_EDGE
	add_child(_sprite)
	_crop = AtlasTexture.new()
	_crop.atlas = TEXTURE
	for at: Vector2 in PLANTS:
		var plant: Sprite2D = Sprite2D.new()
		plant.texture = _crop
		plant.position = at
		plant.offset = Vector2(0, -7)
		plant.flip_h = at.x > 0.0
		add_child(plant)
		_plants.append(plant)
	_interactable = Interactable.new()
	_interactable.radius = 20.0
	_interactable.prompt_offset = Vector2(0, -20)
	_interactable.interacted.connect(_on_interacted)
	add_child(_interactable)
	_add_bar()
	_show_state()


## What the Work state asks: can it be watered.
func is_ready() -> bool:
	var now: float = _hero.clock.time
	return stage() in [GardenBed.Stage.SPROUT, GardenBed.Stage.YOUNG] and not bed.is_wet(now)


func stage() -> GardenBed.Stage:
	return bed.stage(_hero.clock.time)


## Nobody else gathers here: the clock grows it, resting does nothing more.
func can_pick() -> bool:
	return false


func regrow_now() -> void:
	_show_state()


## The end of the work: the soil is wet.
func harvest(_character: Character) -> int:
	if not is_ready():
		return 0
	bed.water(_hero.clock.time)
	_show_state()
	return 0


func struck(blow: int) -> void:
	Audio.play_at(&"garden_water", global_position, 0.0, 0.94 + 0.06 * blow)
	for i: int in 3:
		var at: Vector2 = global_position + Vector2(randf_range(-12, 12), randf_range(-4, 4))
		Fx.spark(get_parent(), at, DROP)


## Takes the ripe crop.
func pick() -> void:
	var seeds: SeedData = bed.seeds
	var got: Garden.Harvest = _hero.home.garden.harvest(_hero, land, bed, GameState.rng)
	if got == null:
		_say("Your bag is full", BAD_COLOR)
		return
	Audio.play(&"garden_harvest")
	if got.prize:
		Audio.play(&"drop_rare")
	var text: String = "+%d %s" % [got.count, seeds.crop.display_name]
	_say("Prize harvest! " + text if got.prize else text, GEM_COLOR if got.prize else GOOD_COLOR)
	EventBus.skill_xp_gained.emit(Garden.SKILL, got.xp)
	EventBus.item_picked_up.emit(seeds.crop)
	EventBus.loot_gained.emit(ItemStack.new(seeds.crop, got.count))
	if got.compost:
		EventBus.item_picked_up.emit(ItemDB.get_item(Garden.COMPOST))
		EventBus.loot_gained.emit(ItemStack.new(ItemDB.get_item(Garden.COMPOST), 1))
	EventBus.place_reached.emit(StringName("grown_%s" % seeds.crop.id))
	if seeds.only_there:
		EventBus.place_reached.emit(&"grown_herb")
	_show_state()
	harvested.emit()


func _process(_delta: float) -> void:
	_show_state()


func _on_interacted(user: Node2D) -> void:
	match stage():
		GardenBed.Stage.EMPTY:
			_open_seeds()
		GardenBed.Stage.RIPE:
			pick()
		_:
			if is_ready() and user is Player:
				(user as Player).state_machine.transition_to(&"Work", {"node": self})


func _open_seeds() -> void:
	var screen: GardenScreen = get_node_or_null(^"GardenScreen") as GardenScreen
	if screen == null:
		screen = GardenScreen.new()
		screen.name = "GardenScreen"
		screen.closed.connect(_show_state)
		add_child(screen)
	screen.open_at(land, bed)


func _show_state() -> void:
	var now: float = _hero.clock.time
	var at: GardenBed.Stage = bed.stage(now)
	_soil.region = SOIL[bed.is_wet(now)]
	for plant: Sprite2D in _plants:
		plant.visible = at != GardenBed.Stage.EMPTY
	var prompt: String = "Plant"
	var title: String = "Garden bed"
	if at != GardenBed.Stage.EMPTY:
		title = bed.seeds.plant_name
		_crop.region = SPROUT
		prompt = "%s (hold)" % data.verb
	match at:
		GardenBed.Stage.YOUNG:
			_crop.region = bed.seeds.young
		GardenBed.Stage.RIPE:
			_crop.region = bed.seeds.ripe
			prompt = "Harvest"
	if at in [GardenBed.Stage.SPROUT, GardenBed.Stage.YOUNG]:
		title += " · %dh" % ceili(bed.hours_left(now))
		if bed.is_wet(now):
			prompt = "Watered"
	_interactable.enabled = not _bar.visible
	if _interactable.prompt != prompt or _interactable.title != title:
		_interactable.prompt = prompt
		_interactable.title = title
		_interactable.queue_redraw()
