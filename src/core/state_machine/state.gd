class_name State
extends Node
## Base state. Subclass it, name the node after the state ("Idle", "Move"…) and
## add it as a child of a StateMachine. Request changes with transition_to().

signal transition_requested(from: State, to_state: StringName, data: Dictionary)

## The node this state controls (set by the StateMachine before enter()).
var actor: Node


func enter(_previous: StringName, _data: Dictionary) -> void:
	pass


func exit() -> void:
	pass


func update(_delta: float) -> void:
	pass


func physics_update(_delta: float) -> void:
	pass


func handle_input(_event: InputEvent) -> void:
	pass


func transition_to(state_name: StringName, data: Dictionary = {}) -> void:
	transition_requested.emit(self, state_name, data)
