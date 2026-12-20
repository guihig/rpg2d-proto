extends PlayerState
## Melee: slash (arc in front) or charged spin (full circle).
## Ranged: fires the class's basic or charged BulletPattern toward `facing`.
## ClassData.charged_action swaps the charged attack: shadowstep (dash strike,
## untouchable), summon (bind a spirit), bloom (heal + charged pattern).
## data: {"charged": bool}

const SLASH_TIME: float = 0.26
const SPIN_TIME: float = 0.42
const SLASH_ARC: float = 2.2
const LUNGE_SPEED: float = 60.0
const SHOT_TIME: float = 0.2
const CHARGED_SHOT_TIME: float = 0.34
const RECOIL_SPEED: float = 35.0
const SHADOWSTEP_TIME: float = 0.2
const SHADOWSTEP_SPEED: float = 340.0
const SHADOW_COLOR: Color = Color(0.55, 0.5, 0.8, 0.7)

var _time: float = 0.0
var _duration: float = 0.0
var _hitbox: Hitbox
var _tween: Tween
## Whirlwind talent: the spin hits everything a second time halfway through.
var _second_pulse: bool = false
var _dashing: bool = false


func enter(_previous: StringName, data: Dictionary) -> void:
	var charged: bool = data.get("charged", false)
	_time = 0.0
	_hitbox = null
	_dashing = false
	_second_pulse = false
	player.weapon_sprite.visible = player.weapon_sprite.texture != null
	var action: StringName = player.character.class_data.charged_action
	if charged and not player.abilities.pay_charged_cost():
		charged = false
	if charged and action == &"shadowstep":
		_enter_shadowstep()
	elif charged and action == &"summon":
		_enter_summon()
	elif player.is_ranged():
		_enter_ranged(charged)
	else:
		_enter_melee(charged)


func _enter_melee(charged: bool) -> void:
	var speed: float = player.character.class_data.attack_speed
	speed *= 1.0 + player.character.talents.value(&"attack_speed")
	_duration = SPIN_TIME if charged else SLASH_TIME / speed
	_second_pulse = charged and player.character.talents.value(&"spin_double") > 0.0
	_hitbox = player.spin_hitbox if charged else player.slash_hitbox
	_hitbox.activate()
	var base_angle: float = player.facing.angle()
	_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if charged:
		player.weapon_pivot.rotation = base_angle
		_tween.tween_property(player.weapon_pivot, "rotation", base_angle + TAU, _duration)
		player.movement.set_velocity(Vector2.ZERO)
		Fx.shake(0.2)
	else:
		player.weapon_pivot.rotation = base_angle - SLASH_ARC / 2.0
		_tween.tween_property(
			player.weapon_pivot, "rotation", base_angle + SLASH_ARC / 2.0, _duration * 0.6
		)
		player.movement.set_velocity(player.facing * LUNGE_SPEED)


func _enter_ranged(charged: bool) -> void:
	var class_data: ClassData = player.character.class_data
	var pattern: BulletPattern = player.boosted_pattern(
		class_data.charged_pattern if charged else class_data.basic_pattern, charged
	)
	_duration = CHARGED_SHOT_TIME if charged else SHOT_TIME
	player.weapon_pivot.rotation = player.facing.angle()
	if pattern != null:
		player.emitter.fire(pattern, player.facing)
	player.movement.set_velocity(-player.facing * RECOIL_SPEED)
	if charged:
		Fx.shake(0.15)
		if class_data.charged_action == &"bloom":
			player.abilities.bloom()


## Rogue: dash through enemies along `facing`, untouchable, hitting all of them.
func _enter_shadowstep() -> void:
	_duration = SHADOWSTEP_TIME
	_dashing = true
	_hitbox = player.spin_hitbox
	_hitbox.activate()
	player.weapon_pivot.rotation = player.facing.angle()
	player.movement.set_velocity(player.facing * SHADOWSTEP_SPEED)
	player.guard(SHADOWSTEP_TIME + player.character.talents.value(&"dash_guard"), SHADOW_COLOR)
	Fx.shake(0.12)


## Summoner: bind a spirit minion.
func _enter_summon() -> void:
	_duration = CHARGED_SHOT_TIME
	player.weapon_pivot.rotation = player.facing.angle()
	player.movement.set_velocity(Vector2.ZERO)
	player.abilities.summon()


func exit() -> void:
	if _tween:
		_tween.kill()
	if _hitbox != null:
		_hitbox.deactivate()
	player.weapon_sprite.visible = false


func physics_update(delta: float) -> void:
	_time += delta
	if _second_pulse and _time >= _duration * 0.5 and _hitbox != null:
		_second_pulse = false
		_hitbox.pulse()
	if _dashing:
		player.movement.set_velocity(player.facing * SHADOWSTEP_SPEED)
	else:
		player.movement.decelerate(delta)
	player.movement.move(player)
	if _time >= _duration:
		transition_to(&"Move" if player.get_input_vector() != Vector2.ZERO else &"Idle")


func handle_input(event: InputEvent) -> void:
	# Dodge-cancel the recovery half of an attack.
	if event.is_action_pressed(&"dodge") and player.can_dodge() and _time > _duration * 0.5:
		transition_to(&"Dodge")
