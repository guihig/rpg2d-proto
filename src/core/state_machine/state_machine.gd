class_name StateMachine
extends Node
## Node-based finite state machine. Child State nodes are registered by node name.
## Only the active state receives update/physics_update/handle_input, and only
## the active state's transition requests are honored (stale requests are dropped).

signal state_changed(from: StringName, to: StringName)

@export var initial_state: State
## Node the states control. Defaults to this node's parent.
@export var actor: Node

var current: State
var _states: Dictionary[StringName, State] = {}


func _ready() -> void:
	if actor == null:
		actor = get_parent()
	for child: Node in get_children():
		if child is State:
			var state: State = child
			_states[state.name] = state
			state.actor = actor
			state.transition_requested.connect(_on_transition_requested)
	if initial_state == null and not _states.is_empty():
		initial_state = _states.values()[0]
	if initial_state == null:
		push_warning("StateMachine '%s' has no states" % name)
		return
	# Components on the actor may not be ready yet (children ready before parents).
	if actor != null and not actor.is_node_ready():
		await actor.ready
	current = initial_state
	current.enter(&"", {})


func has_state(state_name: StringName) -> bool:
	return _states.has(state_name)


func get_current_name() -> StringName:
	return current.name if current else &""


func transition_to(state_name: StringName, data: Dictionary = {}) -> void:
	var next: State = _states.get(state_name)
	if next == null:
		push_error("StateMachine '%s': unknown state '%s'" % [name, state_name])
		return
	var previous: StringName = get_current_name()
	if current:
		current.exit()
	current = next
	current.enter(previous, data)
	state_changed.emit(previous, state_name)


func _on_transition_requested(from: State, to_state: StringName, data: Dictionary) -> void:
	if from != current:
		return
	transition_to(to_state, data)


func _process(delta: float) -> void:
	if current:
		current.update(delta)


func _physics_process(delta: float) -> void:
	if current:
		current.physics_update(delta)


func _unhandled_input(event: InputEvent) -> void:
	if current:
		current.handle_input(event)
