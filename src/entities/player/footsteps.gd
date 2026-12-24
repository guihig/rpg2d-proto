class_name Footsteps
extends Node
## A soft step for every stretch the hero walks, by the kind of ground there.

const STRIDE: float = 24.0
## Slower than this is standing (px per second).
const WALKING: float = 20.0

var player: Player
var _walked: float = 0.0


func _physics_process(delta: float) -> void:
	var speed: float = player.velocity.length()
	var state: StringName = player.state_machine.get_current_name()
	if speed < WALKING or state == &"Dodge" or state == &"SkillDash" or state == &"Dead":
		_walked = STRIDE * 0.6  # the first step comes soon
		return
	_walked += speed * delta
	if _walked >= STRIDE:
		_walked = 0.0
		Audio.play(StringName("step_%s" % Audio.scape.ground()))
