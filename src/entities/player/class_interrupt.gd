class_name ClassInterrupt
extends Node
## The class's interrupt (F, right mouse button, left stick click;
## ClassData.interrupt): breaks the spell an enemy is casting and locks its spells
## for a while. It can be used in the middle of anything, and it is only spent
## when there is something to hit. How it is done is the class's own
## (SkillData.Means): the mage and the rogue do it themselves, the warrior stuns,
## and the others send someone, who has to be alive: a bound spirit, the hound, or
## the treant (with none up, F raises it).

const ACTION: StringName = &"interrupt"
## Shown on the HUD and beside the cast bar it would break.
const KEY: String = "F"
const HINT_COLOR: Color = Color(0.8, 0.8, 0.8)
const BROKEN_COLOR: Color = Color("ff6a5a")
## A leaping interrupt stops this far from the target.
const LEAP_GAP: float = 16.0
## An enemy right where you look counts as this many px closer.
const AIM_BONUS: float = 40.0
## Whoever was sent has this long to arrive.
const SEND_TIME: float = 1.2
## Cooldown when the cast was over before they got there.
const MISSED_COOLDOWN: float = 2.0
## wait_left() while there is nobody to send and no telling when.
const NOBODY: float = 999.0

var player: Player
## The Ranger's hound or the Druid's treant (null = none up).
var companion: Companion
var _cooldown: float = 0.0
## Seconds until a fallen companion can be back.
var _rest_left: float = 0.0
## > 0 while someone is on the way to the target.
var _sent_left: float = 0.0


func _ready() -> void:
	if _means() == SkillData.Means.HOUND:
		_bring_companion.call_deferred()


func _physics_process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	_sent_left = maxf(0.0, _sent_left - delta)
	_rest_left = maxf(0.0, _rest_left - delta)
	if _means() == SkillData.Means.HOUND and companion == null and _rest_left <= 0.0:
		if player.is_inside_tree() and not player.health.is_dead():
			_bring_companion()


func _unhandled_input(event: InputEvent) -> void:
	if ClassSkills.is_press(event, ACTION):
		if event is InputEventMouseButton:
			player.face_mouse()
		use()
		get_viewport().set_input_as_handled()


## The class's interrupt with the talents' cooldown cuts.
func data() -> SkillData:
	return player.character.talents.tuned_skill(player.character.class_data.interrupt)


func cooldown_left() -> float:
	return _cooldown


## 1 just used … 0 ready.
func cooldown_ratio() -> float:
	return clampf(_cooldown / maxf(data().cooldown, 0.01), 0.0, 1.0)


## Seconds until it could break a cast: the cooldown, or longer when the one who
## does it is down.
func wait_left() -> float:
	if has_agent():
		return _cooldown
	if _means() == SkillData.Means.HOUND:
		return maxf(_cooldown, _rest_left)
	return NOBODY


## Someone to do it: the hero, a bound spirit, or a living companion.
func has_agent() -> bool:
	match _means():
		SkillData.Means.SPIRIT:
			return not player.abilities.minions().is_empty()
		SkillData.Means.HOUND, SkillData.Means.TREANT:
			return companion != null
	return true


## Seconds until a fallen companion is back (or can be raised again).
func rest_left() -> float:
	return _rest_left


## The Druid with no treant up, able to raise one now.
func can_raise() -> bool:
	return (
		_means() == SkillData.Means.TREANT
		and companion == null
		and _rest_left <= 0.0
		and not player.health.is_dead()
		and player.mana >= data().call_cost
	)


## The enemy whose cast it would break now: one in reach, the closest, leaning
## toward where the hero looks.
func target() -> Enemy:
	return _pick(true) if has_agent() and _sent_left <= 0.0 else null


func block_reason() -> String:
	if player.health.is_dead():
		return "Dead"
	if not has_agent():
		return _missing_reason()
	if _cooldown > 0.0:
		return "%s: %.0fs" % [data().display_name, ceilf(_cooldown)]
	if target() != null or _stun_target() != null:
		return ""
	return "Can't be interrupted" if _pick(false) != null else "Nothing to interrupt"


## Breaks the target's cast, or sends whoever does it. False (with a hint) if it
## can't.
func use() -> bool:
	if can_raise():
		player.mana -= data().call_cost
		_bring_companion()
		return true
	var reason: String = block_reason()
	if reason != "":
		Audio.play(&"denied")
		_say(reason, HINT_COLOR)
		return false
	var skill: SkillData = data()
	var enemy: Enemy = target()
	if enemy == null:
		enemy = _stun_target()
	_cooldown = skill.cooldown
	player.update_facing(enemy.global_position - player.global_position)
	EventBus.skill_used.emit(skill)
	_say(skill.display_name, skill.color)
	match skill.means:
		SkillData.Means.SPIRIT:
			_sent_left = SEND_TIME
			var spirit: Minion = _nearest_spirit(enemy)
			spirit.snared.connect(_on_struck.bind(spirit))
			spirit.snare(enemy)
		SkillData.Means.HOUND, SkillData.Means.TREANT:
			_sent_left = SEND_TIME
			companion.send_at(enemy)
		_:
			if skill.distance > 0.0:
				_leap(enemy, skill)
			_land(enemy, player.global_position)
	return true


## Whoever was sent got there: if the spell is still being cast, it breaks.
func _on_struck(enemy: Enemy, by: Node2D) -> void:
	_sent_left = 0.0
	if enemy.health.is_dead():
		return
	if enemy.caster.can_be_interrupted():
		_land(enemy, by.global_position)
		return
	_cooldown = minf(_cooldown, MISSED_COOLDOWN)
	_say("Too late", HINT_COLOR)


func _land(enemy: Enemy, from: Vector2) -> void:
	var skill: SkillData = data()
	var spell: SpellData = enemy.caster.spell if enemy.caster.can_be_interrupted() else null
	InterruptFlash.strike(player.get_parent(), from, enemy, skill.color)
	# Damage first: a casting enemy doesn't flinch, so the reel comes last.
	_hit(enemy, skill)
	if spell != null:
		enemy.interrupt(skill.lock_time)
	if skill.stun_time > 0.0:
		enemy.stun(skill.stun_time)
	Fx.hitstop(0.07)
	Fx.shake(0.25)
	if spell != null:
		EventBus.cast_interrupted.emit(enemy, spell)


func _means() -> SkillData.Means:
	return player.character.class_data.interrupt.means


func _missing_reason() -> String:
	match _means():
		SkillData.Means.SPIRIT:
			return "No spirit bound"
		SkillData.Means.HOUND:
			return "Your hound is down: %.0fs" % ceilf(_rest_left)
	if _rest_left > 0.0:
		return "No treant: %.0fs" % ceilf(_rest_left)
	return "Not enough mana"


func _bring_companion() -> void:
	if companion != null:
		return
	var skill: SkillData = data()
	var raised: bool = skill.means == SkillData.Means.TREANT
	if raised:
		var treant: Treant = Treant.new()
		treant.lifetime = skill.duration
		companion = treant
		_say(skill.pet_name, skill.color)
		Audio.play(&"treant_rise")
	else:
		companion = Hound.new()
	companion.player = player
	companion.max_health = skill.pet_health + skill.pet_health_per_level * player.character.level
	companion.struck.connect(_on_struck.bind(companion))
	companion.fell.connect(_on_companion_fell)
	player.get_parent().add_child(companion)
	companion.global_position = player.global_position + player.facing * (20.0 if raised else -18.0)


func _on_companion_fell() -> void:
	var skill: SkillData = data()
	_say("%s is gone" % skill.pet_name, BROKEN_COLOR)
	companion = null
	_rest_left = skill.pet_rest


func _nearest_spirit(enemy: Enemy) -> Minion:
	var best: Minion = null
	for spirit: Minion in player.abilities.minions():
		var gap: float = spirit.global_position.distance_to(enemy.global_position)
		if best == null or gap < best.global_position.distance_to(enemy.global_position):
			best = spirit
	return best


## Where its reach counts from: the treant's roots, else the hero.
func _origin() -> Vector2:
	if _means() == SkillData.Means.TREANT and companion != null:
		return companion.global_position
	return player.global_position


func _pick(breakable: bool) -> Enemy:
	return _closest(
		func(enemy: Enemy) -> bool:
			return enemy.caster.is_casting() and enemy.caster.can_be_interrupted() == breakable
	)


## A stun needs no cast: any enemy in reach will do, but not a boss or a nest.
func _stun_target() -> Enemy:
	if _means() != SkillData.Means.STUN:
		return null
	return _closest(func(enemy: Enemy) -> bool: return enemy.can_be_stunned())


func _closest(fits: Callable) -> Enemy:
	var reach: float = player.character.class_data.interrupt.reach
	var origin: Vector2 = _origin()
	var best: Enemy = null
	var best_score: float = INF
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP):
		var enemy: Enemy = node as Enemy
		if enemy.health.is_dead() or enemy.hurtbox.invulnerable or not fits.call(enemy):
			continue
		var gap: Vector2 = enemy.global_position - origin
		if gap.length() > reach + enemy.body_radius():
			continue
		var score: float = gap.length() - AIM_BONUS * gap.normalized().dot(player.facing)
		if score < best_score:
			best = enemy
			best_score = score
	return best


func _leap(enemy: Enemy, skill: SkillData) -> void:
	var gap: Vector2 = enemy.global_position - player.global_position
	var step: float = minf(gap.length() - LEAP_GAP - enemy.body_radius(), skill.distance)
	if step <= 0.0:
		return
	player.move_and_collide(gap.normalized() * step)
	player.guard(skill.guard_time, skill.color)


func _hit(enemy: Enemy, skill: SkillData) -> void:
	var class_data: ClassData = player.character.class_data
	var amount: float = player.stats.get_stat(class_data.attack_stat) * skill.power
	var info: DamageInfo = DamageInfo.create(maxi(1, roundi(amount)), &"player")
	info.source = player
	info.skill = class_data.main_skill
	enemy.hurtbox.receive(info)


func _say(text: String, color: Color) -> void:
	Fx.float_text(player.get_parent(), player.global_position + Vector2(0, -10), text, color)
