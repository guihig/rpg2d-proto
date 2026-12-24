class_name GatherNode
extends Node2D
## A herb patch or ore vein in the open world (GatherData says which). Use it
## (interact) to harvest: items go to the bag, Gathering XP to the character.
## A harvested node shows its spent look and grows back after
## `data.respawn_time` seconds of game time (not saved: a reload regrows it).
## Night-only herbs (moonpetals) stay closed by day and glow at night.

const TEXTURE: Texture2D = preload("res://assets/tilesets/world_atlas.png")
const GOOD_COLOR: Color = Color("b8e07a")
const BAD_COLOR: Color = Color(0.8, 0.8, 0.8)
const GLOW_COLOR: Color = Color(0.6, 0.85, 1.0)

@export var data: GatherData

## Seconds until it grows back (0 = ready).
var regrow_left: float = 0.0
var _sprite: Sprite2D
var _atlas: AtlasTexture
var _interactable: Interactable
var _glow: FlickerLight
var _open: bool = true


func _ready() -> void:
	add_to_group(&"gather_nodes")
	_atlas = AtlasTexture.new()
	_atlas.atlas = TEXTURE
	_sprite = Sprite2D.new()
	_sprite.texture = _atlas
	_sprite.offset = Vector2(0, -6)
	add_child(_sprite)
	_interactable = Interactable.new()
	_interactable.prompt = data.verb
	_interactable.title = data.display_name
	_interactable.prompt_offset = Vector2(0, -20)
	_interactable.interacted.connect(_on_interacted)
	add_child(_interactable)
	if data.night_only:
		_glow = FlickerLight.new()
		_glow.radius = 36
		_glow.tint = GLOW_COLOR
		_glow.strength = 0.9
		_glow.position = Vector2(0, -6)
		add_child(_glow)
	_open = data.is_open(_night())
	_show_state()


func is_ready() -> bool:
	return regrow_left <= 0.0


## Harvests for `character` (the player's). Returns how many items it gave.
func harvest(character: Character) -> int:
	if not is_ready():
		return 0
	var night: bool = _night()
	match data.check(character, night):
		GatherData.Result.CLOSED:
			_say("It only opens at night", BAD_COLOR)
			return 0
		GatherData.Result.LOW_SKILL:
			_say("Needs Gathering %d" % data.skill_level, BAD_COLOR)
			return 0
		GatherData.Result.BAG_FULL:
			_say("Your bag is full", BAD_COLOR)
			return 0
	var count: int = data.gather(character, GameState.rng, night)
	_say("+%d %s" % [count, data.item.display_name], GOOD_COLOR)
	EventBus.skill_xp_gained.emit(GatherData.SKILL, data.xp)
	EventBus.item_picked_up.emit(data.item)
	regrow_left = data.respawn_time
	Audio.play(&"gather_ore" if data.verb == "Mine" else &"gather_herb")
	_show_state()
	return count


## Whether it can be picked now (grown back, and open at this hour).
func can_pick() -> bool:
	return is_ready() and _open


## Grows back at once (time passed while you rested).
func regrow_now() -> void:
	regrow_left = 0.0
	_show_state()


func _process(delta: float) -> void:
	if regrow_left > 0.0:
		regrow_left -= delta
		if regrow_left <= 0.0:
			_show_state()
	if data.night_only and data.is_open(_night()) != _open:
		_open = not _open
		_show_state()


func _on_interacted(_player: Node2D) -> void:
	harvest(GameState.ensure_character())


func _show_state() -> void:
	var ready: bool = is_ready()
	_atlas.region = data.region if ready else data.spent_region
	if ready and not _open:
		_atlas.region = data.closed_region
	_interactable.enabled = ready
	if _glow != null:
		_glow.visible = ready and _open


func _night() -> bool:
	return GameState.ensure_character().clock.is_night()


func _say(text: String, color: Color) -> void:
	if color == BAD_COLOR:
		Audio.play(&"denied")
	Fx.float_text(get_parent(), global_position + Vector2(0, -24), text, color)
