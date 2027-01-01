class_name ClassSkills
extends Node
## The class's three active skills (keys 1–3, ClassData.skills): cooldowns,
## mana, running buffs and the cast itself. DASH skills run in the SkillDash
## state; the rest happen here at once.

const SLOTS: int = 3
const HINT_COLOR: Color = Color(0.8, 0.8, 0.8)
## Pause between a burst's last wave and its after-wave.
const AFTER_WAVE_DELAY: float = 0.18
const BUFF_SOURCE_PREFIX: String = "buff_"

var player: Player
var _cooldowns: Array[float] = [0.0, 0.0, 0.0]
## Buff source -> seconds left.
var _buffs: Dictionary[StringName, float] = {}
## One per key, so a skill never cuts off another one's later waves.
var _emitters: Array[PatternEmitter] = []
## Same, for SkillData.extra_pattern and the after-wave.
var _extra_emitters: Array[PatternEmitter] = []
## Seconds until each key's after-wave (0 = none coming).
var _after_left: Array[float] = [0.0, 0.0, 0.0]
var _after_aim: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var _after_pattern: Array[BulletPattern] = [null, null, null]


func _ready() -> void:
	for slot: int in SLOTS:
		_emitters.append(make_emitter("SkillEmitter%d" % (slot + 1)))
		_extra_emitters.append(make_emitter("ExtraEmitter%d" % (slot + 1)))
	player.character.leveled_up.connect(_on_leveled_up)


func _physics_process(delta: float) -> void:
	for i: int in SLOTS:
		_cooldowns[i] = maxf(0.0, _cooldowns[i] - delta)
		if _after_left[i] > 0.0:
			_after_left[i] -= delta
			if _after_left[i] <= 0.0 and not player.health.is_dead():
				_extra_emitters[i].fire(_after_pattern[i], _after_aim[i])
	for source: StringName in _buffs.keys():
		_buffs[source] -= delta
		if _buffs[source] <= 0.0:
			_buffs.erase(source)
			player.stats.remove_modifiers_from(source)


func class_data() -> ClassData:
	return player.character.class_data


## The skill on key `slot + 1` as the talents tune it (null if there is none).
func skill(slot: int) -> SkillData:
	var skills: Array[SkillData] = class_data().skills
	if slot < 0 or slot >= skills.size():
		return null
	return player.character.talents.tuned_skill(skills[slot])


func is_unlocked(slot: int) -> bool:
	var data: SkillData = skill(slot)
	if data == null or _is_sealed(slot):
		return false
	return player.character.level >= data.unlock_level


func cooldown_left(slot: int) -> float:
	return _cooldowns[slot] if slot >= 0 and slot < SLOTS else 0.0


## 1 just cast … 0 ready.
func cooldown_ratio(slot: int) -> float:
	var data: SkillData = skill(slot)
	if data == null or data.cooldown <= 0.0:
		return 0.0
	return clampf(cooldown_left(slot) / data.cooldown, 0.0, 1.0)


## A talent took this skill away (it reads "Sealed", not a level, on the HUD).
func is_sealed(slot: int) -> bool:
	return _is_sealed(slot)


func block_reason(slot: int) -> String:
	if player.health.is_dead():
		return "Dead"
	if _is_sealed(slot):
		return "Sealed by a talent"
	return SkillData.block_reason(
		skill(slot), player.character.level, player.mana, cooldown_left(slot)
	)


func is_buffed(skill_id: StringName) -> bool:
	return _buffs.has(_buff_source(skill_id))


func buff_left(skill_id: StringName) -> float:
	return _buffs.get(_buff_source(skill_id), 0.0)


## True when `event` starts pressing `action`. A gamepad trigger sends events all
## the way down; only the one that crosses the threshold counts.
static func is_press(event: InputEvent, action: StringName) -> bool:
	if not event.is_action_pressed(action):
		return false
	return not (event is InputEventJoypadMotion) or Input.is_action_just_pressed(action)


## Keys 1–3 cast (Player.handle_action_input, from Idle/Move). True if one
## of them was pressed, cast or not.
func handle_input(event: InputEvent) -> bool:
	for slot: int in SLOTS:
		if is_press(event, StringName("skill_%d" % (slot + 1))):
			use(slot)
			return true
	return false


## Casts the skill on key `slot + 1`. False (with a hint) if it can't.
func use(slot: int) -> bool:
	var reason: String = block_reason(slot)
	if reason != "":
		Audio.play(&"denied")
		Fx.float_text(player.get_parent(), player.global_position, reason, HINT_COLOR)
		return false
	var data: SkillData = skill(slot)
	if player.aim_with_mouse:
		player.face_mouse()
	player.mana -= data.mana_cost
	_cooldowns[slot] = data.cooldown
	if data.guard_time > 0.0:
		player.guard(data.guard_time, data.color)
	match data.kind:
		SkillData.Kind.BURST:
			_emitters[slot].fire(data.pattern, player.facing)
			_plan_after_wave(slot, data)
			Fx.shake(0.12)
		SkillData.Kind.DASH:
			player.state_machine.transition_to(&"SkillDash", {"skill": data, "slot": slot})
		SkillData.Kind.BLINK:
			_blink(data)
		SkillData.Kind.HEAL:
			_heal(data)
		SkillData.Kind.SUMMON:
			for i: int in data.amount:
				player.abilities.summon()
	if data.duration > 0.0 and not data.buffs.is_empty():
		_buff(data)
	if data.cast_heal > 0.0:
		_restore(data.cast_heal * player.health.max_health, data.color)
	if data.kind != SkillData.Kind.DASH:  # a dash fires it where it ends
		fire_extra(slot, data)
	if data.kind != SkillData.Kind.HEAL:
		Fx.float_text(
			player.get_parent(),
			player.global_position + Vector2(0, -10),
			data.display_name,
			data.color
		)
	EventBus.skill_used.emit(data)
	return true


## Teleports along facing; walls stop it (move_and_collide), enemies don't.
func _blink(data: SkillData) -> void:
	Fx.spark(player.get_parent(), player.global_position)
	player.move_and_collide(player.facing * data.distance)
	Fx.spark(player.get_parent(), player.global_position)
	guard_step(data.color)


func _buff(data: SkillData) -> void:
	var source: StringName = _buff_source(data.id)
	player.stats.remove_modifiers_from(source)
	for mod: StatModifier in data.buff_modifiers(source):
		player.stats.add_modifier(mod)
	_buffs[source] = data.duration


func _heal(data: SkillData) -> void:
	var amount: float = data.amount + player.stats.get_stat(class_data().attack_stat) * data.power
	_restore(amount, data.color)


func _restore(amount: float, color: Color) -> void:
	var healed: int = player.effects.mend(amount)
	Fx.float_text(
		player.get_parent(), player.global_position + Vector2(0, -10), "+%d" % healed, color
	)


## Takes `seconds` off every cooldown.
func hurry(seconds: float) -> void:
	for i: int in SLOTS:
		_cooldowns[i] = maxf(0.0, _cooldowns[i] - seconds)


## Untouchable for a moment after a dash or blink (talents).
func guard_step(tint: Color) -> void:
	var seconds: float = player.character.talents.value(&"step_guard")
	if seconds > 0.0:
		player.guard(seconds, tint)


## Fires the skill's extra pattern from where the player stands now.
func fire_extra(slot: int, data: SkillData) -> void:
	if data.extra_pattern != null:
		_extra_emitters[slot].fire(data.extra_pattern, player.facing)


func _plan_after_wave(slot: int, data: SkillData) -> void:
	if data.after_power <= 0.0:
		return
	var wave: BulletPattern = data.pattern.duplicate()
	wave.waves = 1
	wave.power *= data.after_power
	_after_pattern[slot] = wave
	_after_aim[slot] = player.facing
	_after_left[slot] = data.pattern.duration() + AFTER_WAVE_DELAY


func _is_sealed(slot: int) -> bool:
	return slot == 0 and player.character.talents.value(&"skill_1_sealed") > 0.0


## An emitter that shoots for the hero.
func make_emitter(node_name: String) -> PatternEmitter:
	var emitter: PatternEmitter = PatternEmitter.new()
	emitter.name = node_name
	emitter.team = &"player"
	emitter.hurtbox_mask = 16
	emitter.stats = player.stats
	emitter.attack_stat = class_data().attack_stat
	emitter.skill = class_data().main_skill
	emitter.source = player
	emitter.bonuses = player.blows
	player.add_child(emitter)
	return emitter


func _buff_source(skill_id: StringName) -> StringName:
	return StringName(BUFF_SOURCE_PREFIX + String(skill_id))


func _on_leveled_up(level: int) -> void:
	for slot: int in SLOTS:
		var data: SkillData = skill(slot)
		if data != null and data.unlock_level == level:
			Fx.float_text(
				player.get_parent(),
				player.global_position + Vector2(0, -20),
				"New skill: %s [%d]" % [data.display_name, slot + 1],
				data.color
			)
			EventBus.skill_unlocked.emit(data)
