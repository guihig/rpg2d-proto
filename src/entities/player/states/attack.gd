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
## Walking speed kept while attacking (attacks never root you in place).
const MOVE_FACTOR: float = 0.9
const HEAVY_MOVE_FACTOR: float = 0.65
const SHADOWSTEP_TIME: float = 0.2
const SHADOWSTEP_SPEED: float = 340.0
const SHADOW_COLOR: Color = Color(0.55, 0.5, 0.8, 0.7)
## Melee swings cut enemy bullets this close, in the slash's arc (a bit wider)
## or all around for the spin, during this share of the swing.
const CUT_RADIUS: float = 24.0
const CUT_ARC_BONUS: float = 0.4
const CUT_WINDOW: float = 0.7

var _time: float = 0.0
var _duration: float = 0.0
var _hitbox: Hitbox
var _tween: Tween
## Whirlwind talent: the spin hits everything a second time halfway through.
var _second_pulse: bool = false
var _dashing: bool = false
var _move_factor: float = MOVE_FACTOR
## Attack pressed during this attack: start the next one right after.
var _queued: bool = false
## Arc (radians) in which this swing cuts enemy bullets; negative: none.
var _cut_arc: float = -1.0
var _power_before: float = 1.0


func enter(_previous: StringName, data: Dictionary) -> void:
	var charged: bool = data.get("charged", false)
	_time = 0.0
	_hitbox = null
	_dashing = false
	_second_pulse = false
	_queued = false
	_cut_arc = -1.0
	_move_factor = HEAVY_MOVE_FACTOR if charged else MOVE_FACTOR
	if player.character.talents.value(&"free_moving") > 0.0:
		_move_factor = 1.0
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
	var kind: String = "charged" if charged else "attack"
	Audio.play(StringName("%s_%s" % [kind, player.character.class_data.id]))
	if player.animator != null:
		player.animator.play_attack(_duration)


func _enter_melee(charged: bool) -> void:
	var speed: float = player.character.class_data.attack_speed
	speed *= 1.0 + player.character.talents.value(&"attack_speed")
	_duration = SPIN_TIME if charged else SLASH_TIME / speed
	_second_pulse = charged and player.character.talents.value(&"spin_double") > 0.0
	_hitbox = player.spin_hitbox if charged else player.slash_hitbox
	_power_up(charged)
	_hitbox.activate()
	_cut_arc = TAU if charged else SLASH_ARC + CUT_ARC_BONUS
	var base_angle: float = player.facing.angle()
	_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if charged:
		player.weapon_pivot.rotation = base_angle
		_tween.tween_property(player.weapon_pivot, "rotation", base_angle + TAU, _duration)
		Fx.shake(0.2)
	else:
		player.weapon_pivot.rotation = base_angle - SLASH_ARC / 2.0
		_tween.tween_property(
			player.weapon_pivot, "rotation", base_angle + SLASH_ARC / 2.0, _duration * 0.6
		)
		_nudge(player.facing * LUNGE_SPEED)


func _enter_ranged(charged: bool) -> void:
	var class_data: ClassData = player.character.class_data
	var pattern: BulletPattern = player.boosted_pattern(
		class_data.charged_pattern if charged else class_data.basic_pattern, charged
	)
	var speed: float = 1.0 + player.character.talents.value(&"attack_speed")
	_duration = CHARGED_SHOT_TIME if charged else SHOT_TIME / speed
	player.weapon_pivot.rotation = player.facing.angle()
	if pattern != null:
		player.emitter.fire(pattern, player.facing)
	_nudge(-player.facing * RECOIL_SPEED)
	if charged:
		Fx.shake(0.15)
		if class_data.charged_action == &"bloom":
			player.abilities.bloom()


## Rogue: dash through enemies along `facing`, untouchable, hitting all of them.
func _enter_shadowstep() -> void:
	_duration = SHADOWSTEP_TIME
	_dashing = true
	_hitbox = player.spin_hitbox
	_power_up(true)
	_hitbox.activate()
	player.weapon_pivot.rotation = player.facing.angle()
	player.movement.set_velocity(player.facing * SHADOWSTEP_SPEED)
	var talents: TalentBook = player.character.talents
	var after: float = talents.value(&"dash_guard") + talents.value(&"step_guard")
	player.guard(SHADOWSTEP_TIME + after, SHADOW_COLOR)
	Fx.shake(0.12)


## Summoner: bind a spirit minion.
func _enter_summon() -> void:
	_duration = CHARGED_SHOT_TIME
	player.weapon_pivot.rotation = player.facing.angle()
	player.abilities.summon()


## Sets this swing's damage; exit() puts the hitbox back.
func _power_up(charged: bool) -> void:
	_power_before = _hitbox.power
	if charged:
		_hitbox.power *= 1.0 + player.character.talents.value(&"charged_power")


func _cut_bullets() -> void:
	var pool: ProjectilePool = ProjectilePool.find(player.get_tree())
	if pool == null:
		return
	var radius: float = CUT_RADIUS * (1.0 + player.character.talents.value(&"cut_radius"))
	for spot: Vector2 in pool.cut(
		player.global_position, player.facing, radius, _cut_arc, &"enemy"
	):
		Fx.spark(player.get_parent(), spot)
		Audio.play_at(&"cut_bullet", spot)


## Lunge / recoil only when standing still; walking input wins otherwise.
func _nudge(velocity: Vector2) -> void:
	if player.get_input_vector() == Vector2.ZERO:
		player.movement.set_velocity(velocity)


func exit() -> void:
	if _tween:
		_tween.kill()
	if _hitbox != null:
		_hitbox.deactivate()
		_hitbox.power = _power_before
	player.weapon_sprite.visible = false


func physics_update(delta: float) -> void:
	_time += delta
	if _second_pulse and _time >= _duration * 0.5 and _hitbox != null:
		_second_pulse = false
		_hitbox.pulse()
	if _cut_arc > 0.0 and _time <= _duration * CUT_WINDOW:
		_cut_bullets()
	var input: Vector2 = player.get_input_vector()
	if _dashing:
		player.movement.set_velocity(player.facing * SHADOWSTEP_SPEED)
	elif input != Vector2.ZERO:
		player.movement.accelerate_towards(input * _move_factor, delta)
	else:
		player.movement.decelerate(delta)
	player.movement.move(player)
	if _time >= _duration:
		if _queued:
			transition_to(&"Charge")
		else:
			transition_to(&"Move" if input != Vector2.ZERO else &"Idle")


func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"attack"):
		_queued = true
		player.aim_with_mouse = event is InputEventMouseButton
	# Dodge cancels any attack except a shadowstep in progress.
	elif event.is_action_pressed(&"dodge") and player.can_dodge() and not _dashing:
		transition_to(&"Dodge")
