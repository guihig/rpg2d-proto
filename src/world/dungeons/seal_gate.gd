class_name SealGate
extends Node2D
## The gate to a dungeon's last boss: bars that open once `needed` of the
## bosses in `seals` are dead, in any order. A post per boss stands beside the
## gate and lights up when its boss falls. The OpenDungeon calls refresh().

const SHEET: Texture2D = preload("res://assets/tilesets/world_atlas.png")
const POST_OUT: Rect2 = Rect2(192, 992, 16, 32)
const POST_LIT: Rect2 = Rect2(208, 992, 16, 32)
const LIT_COLOR: Color = Color(0.45, 1.0, 0.9)

## What its prompt calls it.
@export var title: String = "Sealed gate"
## Boss ids (EnemyData.id).
@export var seals: Array[StringName] = []
@export var needed: int = 2
## Bars, in cells, from this node's position.
@export var cells: Vector2i = Vector2i(3, 1)
## Where the posts stand, from this node's position (one per seal).
@export var posts: PackedVector2Array = PackedVector2Array()

var broken: int = 0
var _barrier: Barrier
var _sprites: Array[Sprite2D] = []
var _lights: Array[PointLight2D] = []
var _interactable: Interactable


func _ready() -> void:
	add_to_group(&"seal_gates")
	y_sort_enabled = true
	_barrier = Barrier.new()
	_barrier.cells = cells
	add_child(_barrier)
	for i: int in seals.size():
		var post: Sprite2D = Sprite2D.new()
		var region: AtlasTexture = AtlasTexture.new()
		region.atlas = SHEET
		region.region = POST_OUT
		post.texture = region
		post.position = posts[i] if i < posts.size() else Vector2.ZERO
		post.offset = Vector2(0, -12)
		add_child(post)
		_sprites.append(post)
		var light: PointLight2D = CaveLighting.make_light(40, LIT_COLOR, 0.8)
		light.position = post.position + Vector2(0, -18)
		light.enabled = false
		add_child(light)
		_lights.append(light)
	_interactable = Interactable.new()
	_interactable.title = title
	_interactable.prompt = "Look"
	_interactable.radius = 30.0
	_interactable.position = Vector2(cells * Barrier.TILE) / 2.0 + Vector2(0, 12)
	_interactable.prompt_offset = Vector2(0, -22)
	_interactable.interacted.connect(func(_player: Node2D) -> void: _explain())
	add_child(_interactable)


func is_open() -> bool:
	return broken >= needed


## Shows which seals are broken; `run` and `dungeon` say what is dead.
func refresh(run: DungeonRuns, dungeon: StringName) -> void:
	var was_shut: bool = _barrier.closed
	broken = 0
	for i: int in seals.size():
		var fallen: bool = run.is_done(dungeon, DungeonRuns.boss_key(seals[i]))
		broken += int(fallen)
		(_sprites[i].texture as AtlasTexture).region = POST_LIT if fallen else POST_OUT
		_lights[i].enabled = fallen
	_barrier.set_closed(not is_open())
	if was_shut and is_open():
		Audio.play(&"gate_open")
	_interactable.enabled = not is_open()


func _explain() -> void:
	var text: String = "%d of %d lamps lit. The gate needs %d." % [broken, seals.size(), needed]
	Fx.float_text(
		get_parent(), _interactable.global_position + Vector2(0, -30), text, Color(0.8, 0.9, 0.9)
	)
