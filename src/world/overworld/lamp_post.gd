class_name LampPost
extends Node2D
## A street lamp of the Duskmere that went out: anyone may light it (layout LAMPS; the pole
## itself is the scenery picture `dusklamp_out`, this draws the flame over it). It burns until
## the in-game day is over (a WorldClock lockout), and while the hero stands in its light,
## out of a fight, it mends them a little. Each one lit counts for quests as reaching the
## place PLACE.

const SHEET: Texture2D = preload("res://assets/tilesets/scenery.png")
## The head of the lit pole (scenery_sheet.gd `dusklamp`), and where it hangs over the foot.
const HEAD: Rect2 = Rect2(288, 3216, 48, 24)
const HEAD_AT: Vector2 = Vector2(0, -60)
const LIGHT_AT: Vector2 = Vector2(0, -56)
const PLACE: StringName = &"lit_lamp"
const GLOW: Color = Color(1.0, 0.8, 0.5)
const LIGHT_RADIUS: int = 112
## How near its light mends, how often (seconds), and which share of the hero's life.
const REACH: float = 72.0
const BEAT: float = 1.0
const MEND: float = 0.015

@export var id: StringName

var _flame: Sprite2D
var _light: PointLight2D
var _interactable: Interactable
var _wait: float = 0.0


static func lock_for(lamp_id: StringName) -> StringName:
	return StringName("lamp_%s" % lamp_id)


func _ready() -> void:
	add_to_group(&"lamp_posts")
	_flame = Sprite2D.new()
	_flame.texture = SHEET
	_flame.region_enabled = true
	_flame.region_rect = HEAD
	_flame.position = HEAD_AT
	add_child(_flame)
	CaveLighting.unshaded(_flame)
	_light = CaveLighting.make_light(LIGHT_RADIUS, GLOW, 1.2)
	_light.position = LIGHT_AT
	add_child(_light)
	_interactable = Interactable.new()
	_interactable.title = "Cold lamp"
	_interactable.prompt = "Light"
	_interactable.radius = 26.0
	_interactable.prompt_offset = Vector2(0, -24)
	_interactable.interacted.connect(func(_player: Node2D) -> void: kindle())
	add_child(_interactable)
	_show_state()


func is_lit() -> bool:
	return GameState.ensure_character().clock.is_locked(lock_for(id))


func kindle() -> void:
	if is_lit():
		return
	GameState.ensure_character().clock.lock(lock_for(id))
	Audio.play_at(&"lamp_lit", global_position)
	Fx.float_text(get_parent(), global_position + Vector2(0, -34), "It burns", GLOW)
	EventBus.place_reached.emit(PLACE)
	_show_state()


func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = BEAT
	_show_state()
	if not is_lit():
		return
	var player: Player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if player == null or player.global_position.distance_to(global_position) > REACH:
		return
	var life: HealthComponent = player.health
	if not life.is_dead() and life.current < life.max_health and player.meals.is_calm():
		life.heal(maxi(1, roundi(life.max_health * MEND)))


func _show_state() -> void:
	var lit: bool = is_lit()
	_flame.visible = lit
	_light.enabled = lit
	_interactable.enabled = not lit
