extends PlayerState
## Melee: slash (arc in front) or charged spin (full circle).
## Ranged: a shot from the bow, crossbow or wand toward `facing`, or the class's
## charged pattern. Casters and the ranger tap for it, everyone can press shoot (C).
## Without a ranged weapon or arrows they fight with the main weapon like the rest.
## ClassData.charged_action swaps the charged attack: shadowstep (dash strike,
## untouchable), summon (bind a spirit), bloom (heal + charged pattern).
## data: {"charged": bool, "shoot": bool}

const SLASH_TIME: float = 0.26
const SPIN_TIME: float = 0.42
const SLASH_ARC: float = 2.2
const LUNGE_SPEED: float = 60.0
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
## Same for the shoot key.
var _shot_queued: bool = false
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
	_shot_queued = false
	_cut_arc = -1.0
	_move_factor = HEAVY_MOVE_FACTOR if charged else MOVE_FACTOR
	if player.character.talents.value(&"free_moving") > 0.0:
		_move_factor = 1.0
	var action: StringName = player.character.class_data.charged_action
	if charged and not player.abilities.pay_charged_cost():
		charged = false
	var shoot: bool = data.get("shoot", false)
	var sound: String = (
		"%s_%s" % ["charged" if charged else "attack", player.character.class_data.id]
	)
	player.abilities.hold(EquipmentData.Slot.WEAPON)
	if charged and action == &"shadowstep":
		_enter_shadowstep()
	elif charged and action == &"summon":
		_enter_summon()
	elif charged and player.is_ranged() and _can_charge():
		_enter_charged_shot()
	elif not charged and (shoot or player.is_ranged()) and player.abilities.can_shoot():
		sound = _enter_shot(sound)
	else:
		_enter_melee(charged)
	player.weapon_sprite.visible = player.weapon_sprite.texture != null
	Audio.play(StringName(sound))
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


## The ranger's volley needs a bow and arrows; casters' charged spells need nothing.
func _can_charge() -> bool:
	return player.character.class_data.attack_stat == &"magic" or player.abilities.can_shoot()


## One shot of the ranged weapon. Returns what it sounds like: casters have a sound
## of their own, bows and crossbows theirs.
func _enter_shot(sound: String) -> String:
	var class_data: ClassData = player.character.class_data
	var weapon: EquipmentData = Quiver.weapon(player.character)
	var speed: float = 1.0 + player.character.talents.value(&"attack_speed")
	_duration = class_data.shot_time * weapon.shot_time / speed
	_fire(class_data.basic_pattern, false, 1)
	return "shot_%s" % weapon.weapon_type if weapon.uses_arrows() else sound


func _enter_charged_shot() -> void:
	var class_data: ClassData = player.character.class_data
	_duration = CHARGED_SHOT_TIME
	_fire(class_data.charged_pattern, true, class_data.charged_arrows)
	Fx.shake(0.15)
	if class_data.charged_action == &"bloom":
		player.abilities.bloom()


## Shoots `base` with the ranged weapon in hand, taking up to `arrows` for it. The
## casters' charged spells come from their staff, rod or totem instead.
func _fire(base: BulletPattern, charged: bool, arrows: int) -> void:
	var hero: Character = player.character
	var pattern: BulletPattern = base
	if not charged or Quiver.needs_arrows(hero):
		var ammo: AmmoData = Quiver.take(hero, arrows) if Quiver.needs_arrows(hero) else null
		pattern = Shots.build(base, Quiver.weapon(hero), ammo, Quiver.upgrade_damage(hero))
		player.abilities.hold(EquipmentData.Slot.RANGED)
	# A warrior's or rogue's shots train Ranged, not Melee.
	var ranged: bool = Quiver.needs_arrows(hero)
	player.emitter.skill = &"ranged" if ranged else hero.class_data.main_skill
	if player.mouse_aims or player.aim_with_mouse:
		player.face_mouse()
	player.weapon_pivot.rotation = player.facing.angle()
	if pattern != null:
		player.emitter.fire(player.boosted_pattern(pattern, charged), player.facing)
	_nudge(-player.facing * RECOIL_SPEED)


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
		if _shot_queued and player.abilities.can_shoot():
			transition_to(&"Attack", {"shoot": true})
		elif _queued:
			transition_to(&"Charge")
		else:
			transition_to(&"Move" if input != Vector2.ZERO else &"Idle")


func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"attack"):
		_queued = true
		_shot_queued = false
		player.aim_with_mouse = event is InputEventMouseButton
	elif event.is_action_pressed(&"shoot"):
		_shot_queued = true
		player.aim_with_mouse = event is InputEventMouseButton
	# Dodge cancels any attack except a shadowstep in progress.
	elif event.is_action_pressed(&"dodge") and player.can_dodge() and not _dashing:
		transition_to(&"Dodge")
