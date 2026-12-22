class_name FrameAnimator
extends Node
## Plays frame ranges on a Sprite2D (hframes/vframes sheet). `row_offset` is
## added to every frame, so one sheet can hold many characters, one per row.
## Times count game time (delta), so it pauses with the game.

const HEROES_PATH: String = "res://assets/sprites/characters.png"
## Hero/townsfolk sheet layout (tools/content/art_puppets.gd): native pixel
## frames (PuppetRenderer.W×H, about 18 px tall), shown at HERO_SCALE.
const HERO_FRAMES: int = 8
const HERO_SIZE: Vector2i = Vector2i(PuppetRenderer.W, PuppetRenderer.H)
const HERO_SCALE: float = 1.0
## Row of the frame the feet stand on.
const HERO_FOOT: int = PuppetRenderer.FOOT
const IDLE_FIRST: int = 0
const IDLE_COUNT: int = 2
const WALK_FIRST: int = 2
const WALK_COUNT: int = 4
const ATTACK_FIRST: int = 6
const ATTACK_COUNT: int = 2

@export var sprite: Sprite2D
@export var first: int = 0
@export var count: int = 1
@export var fps: float = 4.0
@export var row_offset: int = 0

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
		play(IDLE_FIRST, IDLE_COUNT, 2.0)


func play_walk() -> void:
	if _hold <= 0.0:
		play(WALK_FIRST, WALK_COUNT, 9.0)


## Wind-up then strike, once, over `duration` seconds (then idle/walk resume).
func play_attack(duration: float) -> void:
	first = -1  # force a restart even if an attack is already showing
	play(ATTACK_FIRST, ATTACK_COUNT, ATTACK_COUNT / maxf(duration, 0.05))
	_hold = duration


func _process(delta: float) -> void:
	_time += delta
	if _hold > 0.0:
		_hold -= delta
		if _hold <= 0.0:
			_time = minf(_time, (count - 0.01) / fps)  # stay on the strike frame
	_apply()


func _apply() -> void:
	if sprite == null or count <= 0:
		return
	var index: int = row_offset + first + int(_time * fps) % count
	if index < sprite.hframes * sprite.vframes:
		sprite.frame = index
