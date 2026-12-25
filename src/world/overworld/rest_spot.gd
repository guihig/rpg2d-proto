class_name RestSpot
extends Node2D
## A campfire to rest at (open world phase 8): in Haven and at the outposts.
## Resting skips the world clock to dawn (at night) or to nightfall (by day),
## heals you, regrows picked herbs and veins and lets emptied camps come back.
## You must have been awake for WorldClock.AWAKE_HOURS since the last rest: otherwise
## resting twice would regrow every vein and start a new raid day at once.
## The pot beside it (CookPot) is for cooking. The hero's own camp (CampSite) has one that
## `burns_wood`: a firewood for every rest. A bed at home (HomeInterior) has no fire.
## The screen fades to black meanwhile (the game is paused).

## Time has passed and the hero is healed.
signal rested

## The hours a rest wakes you at.
const DAWN: float = 6.0
const NIGHTFALL: float = 20.0
const FADE: float = 0.5
## Where the pot stands.
const POT_AT: Vector2 = Vector2(15, 9)

var burns_wood: bool = false
var title: String = "Campfire"
## A bed is no fire: nothing crackles and nobody cooks there.
var has_fire: bool = true
var _interactable: Interactable
var _resting: bool = false


## The hour a rest started now would end at.
static func wake_hour(night: bool) -> float:
	return DAWN if night else NIGHTFALL


func _ready() -> void:
	add_to_group(&"rest_spots")
	_interactable = Interactable.new()
	_interactable.title = title
	_interactable.radius = 28.0
	_interactable.prompt_offset = Vector2(0, -20)
	_interactable.interacted.connect(func(_player: Node2D) -> void: rest())
	add_child(_interactable)
	if has_fire:
		add_child(FireSound.new())
		var pot: CookPot = CookPot.new()
		pot.name = "CookPot"
		pot.position = POT_AT
		add_child(pot)
	_update_prompt()


func _process(_delta: float) -> void:
	_update_prompt()


func is_resting() -> bool:
	return _resting


## Why nobody can rest here now ("" = they can).
func problem() -> String:
	var character: Character = GameState.ensure_character()
	var hours: float = character.clock.hours_awake_left()
	if hours > 0.0:
		return "Not tired yet · %dh" % ceili(hours)
	var player: Player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if player != null and not player.meals.is_calm():
		return "Not during a fight"
	if burns_wood and character.inventory.count_of(HomeCamp.FIREWOOD) == 0:
		return "The fire needs firewood"
	return ""


## Rests here: fades out, moves the clock on, heals, fades back in.
func rest() -> void:
	if _resting:
		return
	var why: String = problem()
	if why != "":
		Audio.play(&"denied")
		Fx.float_text(get_parent(), global_position + Vector2(0, -28), why, Color(0.8, 0.8, 0.8))
		return
	_resting = true
	Audio.play(&"rest")
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 20
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	var black: ColorRect = ColorRect.new()
	black.color = Color(0, 0, 0, 0)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(black)
	add_child(layer)
	get_tree().paused = true
	var tween: Tween = layer.create_tween()
	tween.tween_property(black, ^"color:a", 1.0, FADE)
	tween.tween_callback(pass_time)
	tween.tween_interval(FADE)
	tween.tween_property(black, ^"color:a", 0.0, FADE)
	tween.tween_callback(
		func() -> void:
			get_tree().paused = false
			layer.queue_free()
			_resting = false
	)


## The rest itself (no fade): clock, healing, regrowth, camps.
func pass_time() -> void:
	var clock: WorldClock = GameState.ensure_character().clock
	var night: bool = clock.is_night()
	clock.skip_to(wake_hour(night))
	clock.slept()
	if burns_wood:
		GameState.character.inventory.remove(HomeCamp.FIREWOOD, 1)
	var player: Player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if player != null:
		player.health.heal(player.health.max_health)
	get_tree().call_group(&"gather_nodes", &"regrow_now")
	get_tree().call_group(&"camps", &"rested")
	var text: String = "You rest until dawn" if night else "You rest until nightfall"
	Fx.float_text(get_parent(), global_position + Vector2(0, -28), text, Color("ffcd75"))
	rested.emit()


func _update_prompt() -> void:
	var clock: WorldClock = GameState.ensure_character().clock
	var prompt: String = "Rest until dawn" if clock.is_night() else "Rest until night"
	if clock.hours_awake_left() > 0.0:
		prompt = "Not tired yet"
	if _interactable.prompt != prompt:
		_interactable.prompt = prompt
		_interactable.queue_redraw()
