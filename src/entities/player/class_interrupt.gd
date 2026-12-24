class_name ClassInterrupt
extends Node
## The class's interrupt (F, right mouse button, left stick click;
## ClassData.interrupt): breaks the spell an enemy is casting and locks its spells
## for a while. It can be used in the middle of anything, and it is only spent
## when there is a cast to break.

const ACTION: StringName = &"interrupt"
## Shown on the HUD and beside the cast bar it would break.
const KEY: String = "F"
const HINT_COLOR: Color = Color(0.8, 0.8, 0.8)
const BROKEN_COLOR: Color = Color("ff6a5a")
## A leaping interrupt stops this far from the target.
const LEAP_GAP: float = 16.0
## An enemy right where you look counts as this many px closer.
const AIM_BONUS: float = 40.0

var player: Player
var _cooldown: float = 0.0


func _physics_process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)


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


## The enemy it would interrupt now: one in reach with a cast that can be broken,
## the closest, leaning toward where the hero looks.
func target() -> Enemy:
	return _pick(true)


func block_reason() -> String:
	if player.health.is_dead():
		return "Dead"
	if _cooldown > 0.0:
		return "%s: %.0fs" % [data().display_name, ceilf(_cooldown)]
	if target() != null:
		return ""
	return "Can't be interrupted" if _pick(false) != null else "Nothing to interrupt"


## Breaks the target's cast. False (with a hint) if it can't.
func use() -> bool:
	var reason: String = block_reason()
	if reason != "":
		Fx.float_text(player.get_parent(), player.global_position, reason, HINT_COLOR)
		return false
	var skill: SkillData = data()
	var enemy: Enemy = target()
	var spell: SpellData = enemy.caster.spell
	_cooldown = skill.cooldown
	player.update_facing(enemy.global_position - player.global_position)
	if skill.distance > 0.0:
		_leap(enemy, skill)
	InterruptFlash.strike(player.get_parent(), player.global_position, enemy, skill.color)
	# Damage first: a casting enemy doesn't flinch, so the reel comes last.
	_hit(enemy, skill)
	enemy.interrupt(skill.lock_time)
	Fx.float_text(
		player.get_parent(),
		player.global_position + Vector2(0, -10),
		skill.display_name,
		skill.color
	)
	Fx.hitstop(0.07)
	Fx.shake(0.25)
	EventBus.skill_used.emit(skill)
	EventBus.cast_interrupted.emit(enemy, spell)
	return true


func _pick(breakable: bool) -> Enemy:
	var reach: float = player.character.class_data.interrupt.reach
	var best: Enemy = null
	var best_score: float = INF
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP):
		var enemy: Enemy = node as Enemy
		if enemy.health.is_dead() or not enemy.caster.is_casting():
			continue
		if enemy.caster.can_be_interrupted() != breakable or enemy.hurtbox.invulnerable:
			continue
		var gap: Vector2 = enemy.global_position - player.global_position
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
