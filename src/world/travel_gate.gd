class_name TravelGate
extends Node2D
## Door/portal to another level. Interact → fade to `target_scene`, placing the
## player at the Marker2D named `target_spawn` under the new level's Spawns.
## Animated when `texture` is a strip of `frames`: a door swings open while the
## player is near (and closes behind them), a waystone pulses.

## How close the player must be for a door to open.
const OPEN_RADIUS: float = 48.0
const DOOR_FPS: float = 10.0
const LOOP_FPS: float = 5.0
## A looping gate (a waystone) glows: a soft teal light that pulses with it.
const GLOW_COLOR: Color = Color(0.45, 1.0, 0.9)
const GLOW_RADIUS: int = 40

## Empty = a sealed door: always locked, it shows `locked_message`.
@export_file("*.tscn") var target_scene: String
@export var target_spawn: StringName = &"Default"
@export var prompt: String = "Enter"
@export var title: String = ""
@export var texture: Texture2D
## Frames side by side in `texture` (1 = a still image).
@export var frames: int = 1
## true: the frames loop (a glow); false: a door that opens near the player.
@export var loop: bool = false
## Doors and stairs sit in the wall/floor (drawn behind characters). Off for
## free-standing entrances outdoors (cave mouths, the raid gate): those
## y-sort with the world, since z -1 would put them under the ground tiles.
@export var behind: bool = true
## Locked until this EncounterRoom is cleared (optional).
@export var unlock_room: NodePath
## Locked until the character has this flag (optional).
@export var required_flag: StringName = &""
## Shown when a locked gate is used.
@export var locked_message: String = "Sealed."
## The levels of the dungeon or raid behind an entrance (0 when it is not one): the gate
## then shows on the world map and the minimap (InstanceMark). Written by the land builder.
@export var instance_levels: Vector2i = Vector2i.ZERO
## True when that instance is a raid (one run a day).
@export var raid: bool = false

var locked: bool = false
var _sprite: Sprite2D
var _open: float = 0.0
var _time: float = 0.0
var _glow: PointLight2D

@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	_sprite = get_node_or_null(^"Sprite")
	if _sprite != null and texture != null:
		_sprite.texture = texture
		_sprite.hframes = maxi(1, frames)
	if not loop and behind:
		# Doors and stairs are part of the wall/floor: always behind characters,
		# even when a player standing at the wall ties with the gate's y.
		_sprite.z_index = -1
	if loop and frames > 1:
		_glow = CaveLighting.make_light(GLOW_RADIUS, GLOW_COLOR, 0.8)
		_glow.position = Vector2(0, -8)
		add_child(_glow)
	if instance_levels != Vector2i.ZERO:
		add_to_group(InstanceMark.GROUP)
	interactable.prompt = prompt
	interactable.title = title
	interactable.interacted.connect(_on_interacted)
	if target_scene == "":
		_set_locked(true)
	if required_flag != &"" and not GameState.ensure_character().has_flag(required_flag):
		_set_locked(true)
	var room: EncounterRoom = get_node_or_null(unlock_room) as EncounterRoom
	if room != null and not room.is_cleared:
		_set_locked(true)
		room.cleared.connect(_set_locked.bind(false))


func _process(delta: float) -> void:
	if _sprite == null or frames <= 1:
		return
	if loop:
		if not locked:
			_time += delta
		_sprite.frame = int(_time * LOOP_FPS) % frames
		if _glow != null:
			_glow.enabled = not locked
			_glow.energy = 0.7 + 0.25 * sin(_time * TAU * LOOP_FPS / frames)
		return
	var target: float = 0.0
	if not locked and _player_near():
		target = frames - 1.0
		if _open <= 0.0:
			Audio.play_at(&"door", global_position)
	_open = move_toward(_open, target, delta * DOOR_FPS)
	_sprite.frame = roundi(_open)


## True while the door is (partly) open.
func is_open() -> bool:
	return _open > 0.0


func _player_near() -> bool:
	var player: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
	return player != null and player.global_position.distance_to(global_position) < OPEN_RADIUS


func unlock() -> void:
	_set_locked(false)


func _set_locked(value: bool) -> void:
	locked = value
	modulate = Color(0.55, 0.55, 0.65) if value else Color.WHITE
	interactable.prompt = "Sealed" if value else prompt
	interactable.queue_redraw()


func _on_interacted(_player: Node2D) -> void:
	if locked:
		Audio.play(&"locked")
		Fx.float_text(
			get_parent(), global_position + Vector2(0, -26), locked_message, Color(0.8, 0.8, 0.8)
		)
		return
	travel()


func travel() -> void:
	if SceneRouter.is_busy() or target_scene == "":
		return
	Audio.play(&"travel")
	GameState.spawn_point = target_spawn
	SaveManager.save_game()
	SceneRouter.change_scene(target_scene)
