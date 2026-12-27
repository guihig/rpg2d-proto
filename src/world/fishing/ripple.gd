class_name Ripple
extends GatherNode
## Rings on the water where fish bite. Casting there starts the player's Fish state.
## After a few catches it fades, and its FishingWater moves it to another spot.

## The rings are gone; the water should place it again.
signal spent

const RINGS: Array[Rect2] = [
	Rect2(0, 2320, 16, 16),
	Rect2(16, 2320, 16, 16),
	Rect2(32, 2320, 16, 16),
	Rect2(48, 2320, 16, 16)
]
const EMBER_RINGS: Array[Rect2] = [
	Rect2(64, 2320, 16, 16),
	Rect2(80, 2320, 16, 16),
	Rect2(96, 2320, 16, 16),
	Rect2(112, 2320, 16, 16)
]
const FRAME_TIME: float = 0.22
## Pause between two rounds of rings.
const REST_FRAMES: int = 2
const REACH: float = 46.0
const AWAY_TIME: float = 5.0
const CLOSED_ALPHA: float = 0.35
const FIND_COLOR: Color = Color("ffcd75")

## Where someone can stand to fish here (global), for the bots.
var stand: Vector2 = Vector2.ZERO
var catches_left: int = 1
var _time: float = 0.0


func _ready() -> void:
	super._ready()
	z_index = -1
	_sprite.offset = Vector2.ZERO
	_interactable.prompt = data.verb
	_interactable.radius = REACH
	_interactable.prompt_offset = Vector2(0, -12)
	_time = randf() * FRAME_TIME * RINGS.size()


## Lands a catch for `character`. Null if nothing came of it.
func land(character: Character, on: FishingData.Bite) -> FishingData.Haul:
	var water: FishingData = data
	var haul: FishingData.Haul = water.land(character, GameState.rng, on, is_night())
	if haul == null:
		return null
	var text: String = "+%d gold" % haul.gold
	if haul.item != null:
		text = "+%d %s" % [haul.count, haul.item.display_name]
		if haul.find:
			text = "%s!" % haul.item.display_name
		EventBus.item_picked_up.emit(haul.item)
		EventBus.loot_gained.emit(ItemStack.new(haul.item, haul.count))
	else:
		EventBus.gold_gained.emit(haul.gold)
	_say(text, FIND_COLOR if haul.find else GOOD_COLOR)
	EventBus.skill_xp_gained.emit(data.skill, haul.xp)
	Audio.play(&"drop_rare" if haul.find else HARVESTS[data.skill])
	catches_left -= 1
	harvested.emit()
	if catches_left <= 0:
		exhaust()
	return haul


func exhaust() -> void:
	regrow_left = AWAY_TIME
	_show_state()
	create_tween().tween_property(_sprite, "modulate:a", 0.0, 0.6)


## Rings again, at `at` (global), for a new round of catches.
func appear(at: Vector2, stand_at: Vector2) -> void:
	global_position = at
	stand = stand_at
	var span: Vector2i = (data as FishingData).catches
	catches_left = GameState.rng.randi_range(span.x, span.y)
	regrow_left = 0.0
	if is_node_ready():
		_show_state()


## Rest moves no fish.
func regrow_now() -> void:
	pass


func _process(delta: float) -> void:
	if regrow_left > 0.0:
		regrow_left -= delta
		if regrow_left <= 0.0:
			spent.emit()
		return
	if data.night_only and data.is_open(is_night()) != _open:
		_open = not _open
		_show_state()
	_time += delta
	var frames: Array[Rect2] = EMBER_RINGS if (data as FishingData).hot else RINGS
	var frame: int = int(_time / FRAME_TIME) % (frames.size() + REST_FRAMES)
	_sprite.visible = frame < frames.size()
	if _sprite.visible:
		_atlas.region = frames[frame]


func _on_interacted(user: Node2D) -> void:
	var player: Player = user as Player
	if player != null and is_ready() and _allows(player.character):
		player.state_machine.transition_to(&"Fish", {"ripple": self})


func why_not(character: Character) -> String:
	match data.check(character, is_night()):
		GatherData.Result.CLOSED:
			return "They only bite at night"
		GatherData.Result.WEAK_TOOL:
			return "Your rod would burn. It takes obsidian"
	return super.why_not(character)


func _show_state() -> void:
	_interactable.enabled = is_ready()
	if is_ready():
		_sprite.modulate.a = 1.0 if _open else CLOSED_ALPHA
	if _glow != null:
		_glow.visible = is_ready() and _open
