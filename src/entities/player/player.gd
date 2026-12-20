class_name Player
extends CharacterBody2D
## Player actor. Behavior lives in the StateMachine's states; this script holds
## shared helpers (input, facing, cooldowns) and wires components together.

const GROUP: StringName = &"player"
## Hold attack this long for a charged (spin) attack.
const CHARGE_TIME: float = 0.55
const DODGE_COOLDOWN: float = 0.35
const CHARGE_COLOR: Color = Color(1.0, 0.85, 0.35)

var facing: Vector2 = Vector2.DOWN
var _dodge_cooldown_left: float = 0.0

@onready var stats: StatsComponent = $Stats
@onready var health: HealthComponent = $Health
@onready var movement: VelocityComponent = $Velocity
@onready var knockback: KnockbackComponent = $Knockback
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var sprite: Sprite2D = $Sprite
@onready var weapon_pivot: Node2D = $WeaponPivot
@onready var weapon_sprite: Sprite2D = $WeaponPivot/WeaponSprite
@onready var slash_hitbox: Hitbox = $WeaponPivot/SlashHitbox
@onready var spin_hitbox: Hitbox = $SpinHitbox
@onready var state_machine: StateMachine = $StateMachine
@onready var camera: Camera2D = $Camera


func _ready() -> void:
	add_to_group(GROUP)
	health.died.connect(_on_died)
	hurtbox.hurt.connect(_on_hurt)
	weapon_sprite.visible = false


func _process(_delta: float) -> void:
	# Blink during post-hit i-frames.
	if hurtbox.has_hit_iframes() and not health.is_dead():
		sprite.visible = (Time.get_ticks_msec() / 60) % 2 == 0
	else:
		sprite.visible = true


func _physics_process(delta: float) -> void:
	if _dodge_cooldown_left > 0.0:
		_dodge_cooldown_left -= delta


func get_input_vector() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")


func update_facing(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return
	facing = direction.normalized()
	if absf(direction.x) > 0.01:
		sprite.flip_h = direction.x < 0.0


func face_mouse() -> void:
	update_facing(get_global_mouse_position() - global_position)


func can_dodge() -> bool:
	return _dodge_cooldown_left <= 0.0


func start_dodge_cooldown() -> void:
	_dodge_cooldown_left = DODGE_COOLDOWN


## Shared by Idle and Move: start attacks/dodges. Returns true if it transitioned.
func handle_action_input(state: State, event: InputEvent) -> bool:
	if event.is_action_pressed(&"attack"):
		if event is InputEventMouseButton:
			face_mouse()
		state.transition_to(&"Charge")
		return true
	if event.is_action_pressed(&"dodge") and can_dodge():
		state.transition_to(&"Dodge")
		return true
	return false


func set_charge_glow(amount: float) -> void:
	sprite.modulate = Color.WHITE.lerp(CHARGE_COLOR, clampf(amount, 0.0, 1.0))


func _on_hurt(info: DamageInfo) -> void:
	EventBus.player_damaged.emit(info)
	if not health.is_dead():
		state_machine.transition_to(&"Hurt")


func _on_died() -> void:
	state_machine.transition_to(&"Dead")
