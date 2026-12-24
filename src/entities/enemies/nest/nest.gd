class_name Nest
extends Enemy
## A thing that hatches enemies while the player is near, until it is broken.
## It never moves or attacks. What it hatched stays around (up to `max_brood`
## at a time) but goes when the camp around it goes to sleep.

@export var brood_scene: PackedScene
@export var max_brood: int = 3
## Seconds between two hatchings (the first comes after a third of it).
@export var hatch_time: float = 5.0
## It runs dry after this many.
@export var hatch_limit: int = 8

var hatched: int = 0
var _brood: Array[Enemy] = []


func _ready() -> void:
	super._ready()
	tree_exiting.connect(_on_leaving)


func living_brood() -> int:
	_brood = _brood.filter(
		func(e: Variant) -> bool:
			# (one that hatched this frame has no parts yet)
			return is_instance_valid(e) and not (e.is_node_ready() and e.health.is_dead())
	)
	return _brood.size()


## Hatches one at its side, if there is room for it.
func hatch() -> void:
	if hatched >= hatch_limit or living_brood() >= max_brood:
		return
	hatched += 1
	Audio.play_at(&"hatch", global_position)
	var child: Enemy = brood_scene.instantiate() as Enemy
	child.level = level
	child.position = position + direction_to_target().rotated(randf_range(-0.7, 0.7)) * 18.0
	get_parent().add_child.call_deferred(child)
	_brood.append(child)


func _on_hurt(info: DamageInfo) -> void:
	# It can't flinch or chase.
	info.skill_xp_scale = data.skill_xp_scale
	EventBus.enemy_damaged.emit(info)


func _on_interrupted() -> void:
	state_machine.current.call(&"set_back")
	acted.emit(&"hurt", REEL_TIME)


func can_be_stunned() -> bool:
	return false


func _on_stunned(_seconds: float) -> void:
	pass  # starting over is all it can do


func _on_leaving() -> void:
	if health.is_dead():
		return
	living_brood()
	for child: Enemy in _brood:
		child.queue_free()
