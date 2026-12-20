extends GutTest


class RecordingState:
	extends State
	var entered_from: StringName = &"<none>"
	var entered_data: Dictionary = {}
	var exited: int = 0
	var updates: int = 0

	func enter(previous: StringName, data: Dictionary) -> void:
		entered_from = previous
		entered_data = data

	func exit() -> void:
		exited += 1

	func update(_delta: float) -> void:
		updates += 1


var sm: StateMachine
var idle: RecordingState
var move: RecordingState


func before_each() -> void:
	sm = StateMachine.new()
	idle = RecordingState.new()
	idle.name = "Idle"
	move = RecordingState.new()
	move.name = "Move"
	sm.add_child(idle)
	sm.add_child(move)
	add_child_autofree(sm)


func test_starts_in_first_state_when_no_initial_set() -> void:
	assert_eq(sm.current, idle)
	assert_eq(idle.entered_from, &"")


func test_states_get_actor() -> void:
	assert_eq(idle.actor, self)


func test_transition_calls_exit_and_enter_with_data() -> void:
	watch_signals(sm)
	sm.transition_to(&"Move", {"dir": Vector2.RIGHT})
	assert_eq(sm.current, move)
	assert_eq(idle.exited, 1)
	assert_eq(move.entered_from, &"Idle")
	assert_eq(move.entered_data, {"dir": Vector2.RIGHT})
	assert_signal_emitted_with_parameters(sm, "state_changed", [&"Idle", &"Move"])


func test_state_can_request_transition() -> void:
	idle.transition_to(&"Move")
	assert_eq(sm.get_current_name(), &"Move")


func test_stale_state_request_is_ignored() -> void:
	sm.transition_to(&"Move")
	idle.transition_to(&"Move")  # Idle is no longer active
	assert_eq(move.exited, 0)


func test_unknown_state_keeps_current() -> void:
	sm.transition_to(&"Nope")
	assert_push_error("unknown state")
	assert_eq(sm.current, idle)


func test_only_current_state_updates() -> void:
	sm._process(0.016)
	assert_eq(idle.updates, 1)
	assert_eq(move.updates, 0)
