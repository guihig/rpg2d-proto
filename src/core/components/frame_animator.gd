class_name FrameAnimator
extends Node
## Plays frame ranges on a Sprite2D (hframes/vframes sheet). `row_offset` is
## added to every frame, so one sheet can hold many characters, one per row.
## Times count game time (delta), so it pauses with the game.

const HEROES_PATH: String = "res://assets/sprites/characters.png"
## Hero/townsfolk sheet layout (tools/content/art_heroes.gd).
const HERO_FRAMES: int = 6
const HERO_SIZE: Vector2i = Vector2i(16, 24)
const IDLE_FIRST: int = 0
const IDLE_COUNT: int = 2
const WALK_FIRST: int = 2
const WALK_COUNT: int = 4

@export var sprite: Sprite2D
@export var first: int = 0
@export var count: int = 1
@export var fps: float = 4.0
@export var row_offset: int = 0

var _time: float = 0.0


## Puts the character at `row` of the hero sheet on `target`.
static func use_hero_sheet(target: Sprite2D, row: int) -> void:
	var sheet: Texture2D = load(HEROES_PATH)
	target.texture = sheet
	target.region_enabled = false
	target.hframes = HERO_FRAMES
	target.vframes = maxi(1, sheet.get_height() / HERO_SIZE.y)
	target.frame = row * HERO_FRAMES


## The first frame of a hero, as a texture (title portrait, icons).
static func hero_portrait(row: int) -> AtlasTexture:
	var texture: AtlasTexture = AtlasTexture.new()
	texture.atlas = load(HEROES_PATH)
	texture.region = Rect2(Vector2(0, row * HERO_SIZE.y), HERO_SIZE)
	return texture


func _ready() -> void:
	_apply()


## Switches to another range (no-op if it is already playing).
func play(new_first: int, new_count: int, new_fps: float) -> void:
	if new_first == first and new_count == count:
		fps = new_fps
		return
	first = new_first
	count = new_count
	fps = new_fps
	_time = 0.0
	_apply()


func play_idle() -> void:
	play(IDLE_FIRST, IDLE_COUNT, 2.0)


func play_walk() -> void:
	play(WALK_FIRST, WALK_COUNT, 9.0)


func _process(delta: float) -> void:
	_time += delta
	_apply()


func _apply() -> void:
	if sprite == null or count <= 0:
		return
	var index: int = row_offset + first + int(_time * fps) % count
	if index < sprite.hframes * sprite.vframes:
		sprite.frame = index
