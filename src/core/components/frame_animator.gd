class_name FrameAnimator
extends Node
## Plays frame ranges on a Sprite2D (hframes/vframes sheet). `row_offset` is
## added to every frame, so one sheet can hold many characters, one per row.
## Times count game time (delta), so it pauses with the game.

const HEROES_PATH: String = "res://assets/sprites/characters.png"
## Hero/townsfolk sheet layout: HeroSheet frames, one row per character, a
## front, back and side block of HeroMotion.FRAMES columns each.
const HERO_FRAMES: int = HeroSheet.FRAMES
const HERO_SIZE: Vector2i = Vector2i(HeroSheet.W, HeroSheet.H)
const HERO_SCALE: float = 1.0
## Row of the frame the feet stand on.
const HERO_FOOT: int = HeroSheet.FOOT
const IDLE_FPS: float = 5.0
const WALK_FPS: float = 14.0
## A blink replaces the first idle frame once in this many breaths.
const BLINK_EVERY: int = 3
## How much longer one axis must be before a character turns to it, so
## diagonal walking doesn't flicker between two views.
const TURN_BIAS: float = 1.2

@export var sprite: Sprite2D
@export var first: int = 0
@export var count: int = 1
@export var fps: float = 4.0
@export var row_offset: int = 0

## Which way a hero looks (HeroPieces.FRONT, BACK or SIDE).
var view: int = HeroPieces.FRONT

var _time: float = 0.0
## While > 0, a one-shot (the attack) plays and idle/walk requests wait.
var _hold: float = 0.0


## Puts the character at `row` of the prebaked hero sheet on `target`.
static func use_hero_sheet(target: Sprite2D, row: int) -> void:
	var sheet: Texture2D = load(HEROES_PATH)
	use_sheet(target, sheet, maxi(1, sheet.get_height() / HERO_SIZE.y))
	target.frame = row * HERO_FRAMES


## Shows a hero-layout `sheet` (HERO_FRAMES per row, `rows` rows) on `target`.
static func use_sheet(target: Sprite2D, sheet: Texture2D, rows: int) -> void:
	target.texture = sheet
	target.region_enabled = false
	target.scale = Vector2.ONE * HERO_SCALE
	target.hframes = HERO_FRAMES
	target.vframes = rows
	target.frame = 0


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
	if _hold <= 0.0:
		play(HeroMotion.IDLE_FIRST, HeroMotion.IDLE_COUNT, IDLE_FPS)


## `pace` 1 is a normal walk; slower or faster feet follow the real speed.
func play_walk(pace: float = 1.0) -> void:
	if _hold <= 0.0:
		play(HeroMotion.WALK_FIRST, HeroMotion.WALK_COUNT, WALK_FPS * pace)


## Wind-up, strike and settle, once, over `duration` seconds (then idle/walk
## resume).
func play_attack(duration: float) -> void:
	_play_once(HeroMotion.ATTACK_FIRST, HeroMotion.ATTACK_COUNT, duration)


func play_roll(duration: float) -> void:
	_play_once(HeroMotion.ROLL_FIRST, HeroMotion.ROLL_COUNT, duration)


func play_hurt(duration: float) -> void:
	_play_once(HeroMotion.HURT, 1, duration)


## Turns a hero toward `direction`: the front view walking down, the back view
## walking up, the side view (mirrored for left) otherwise.
func face(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return
	var size: Vector2 = direction.abs()
	if size.x > size.y * TURN_BIAS or (view == HeroPieces.SIDE and size.y <= size.x * TURN_BIAS):
		view = HeroPieces.SIDE
	else:
		view = HeroPieces.FRONT if direction.y > 0.0 else HeroPieces.BACK
	if sprite != null:
		sprite.flip_h = view == HeroPieces.SIDE and direction.x < 0.0
	_apply()


func _play_once(new_first: int, new_count: int, duration: float) -> void:
	first = -1  # restart even if the same one is already showing
	play(new_first, new_count, new_count / maxf(duration, 0.05))
	_hold = duration


func _process(delta: float) -> void:
	_time += delta
	if _hold > 0.0:
		_hold -= delta
		if _hold <= 0.0:
			_time = minf(_time, (count - 0.01) / fps)  # stay on the last frame
	_apply()


func _apply() -> void:
	if sprite == null or count <= 0:
		return
	var step: int = int(_time * fps)
	var frame: int = first + step % count
	if sprite.hframes == HERO_FRAMES:
		if first == HeroMotion.IDLE_FIRST and step % (count * BLINK_EVERY) == count:
			frame = HeroMotion.BLINK
		frame += view * HeroMotion.FRAMES
	if row_offset + frame < sprite.hframes * sprite.vframes:
		sprite.frame = row_offset + frame
