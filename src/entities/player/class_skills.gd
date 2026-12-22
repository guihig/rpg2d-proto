class_name ClassSkills
extends Node
## The class's three active skills (keys 1–3, ClassData.skills): cooldowns,
## mana, running buffs and the cast itself. DASH skills run in the SkillDash
## state; the rest happen here at once.

const SLOTS: int = 3
const HINT_COLOR: Color = Color(0.8, 0.8, 0.8)
const BUFF_SOURCE_PREFIX: String = "buff_"

var player: Player
var _cooldowns: Array[float] = [0.0, 0.0, 0.0]
## Buff source -> seconds left.
var _buffs: Dictionary[StringName, float] = {}
var _emitter: PatternEmitter


func _ready() -> void:
	_emitter = PatternEmitter.new()
	_emitter.name = "SkillEmitter"
	_emitter.team = &"player"
	_emitter.hurtbox_mask = 16
	_emitter.stats = player.stats
	_emitter.attack_stat = class_data().attack_stat
	_emitter.skill = class_data().main_skill
	_emitter.source = player
	player.add_child(_emitter)
	player.character.leveled_up.connect(_on_leveled_up)


func _physics_process(delta: float) -> void:
	for i: int in SLOTS:
		_cooldowns[i] = maxf(0.0, _cooldowns[i] - delta)
	for source: StringName in _buffs.keys():
		_buffs[source] -= delta
		if _buffs[source] <= 0.0:
			_buffs.erase(source)
			player.stats.remove_modifiers_from(source)


func class_data() -> ClassData:
	return player.character.class_data


## The skill on key `slot + 1` (null if the class has none there).
func skill(slot: int) -> SkillData:
	var skills: Array[SkillData] = class_data().skills
	return skills[slot] if slot >= 0 and slot < skills.size() else null


func is_unlocked(slot: int) -> bool:
	var data: SkillData = skill(slot)
	return data != null and player.character.level >= data.unlock_level


func cooldown_left(slot: int) -> float:
	return _cooldowns[slot] if slot >= 0 and slot < SLOTS else 0.0


## 1 just cast … 0 ready.
func cooldown_ratio(slot: int) -> float:
	var data: SkillData = skill(slot)
	if data == null or data.cooldown <= 0.0:
		return 0.0
	return clampf(cooldown_left(slot) / data.cooldown, 0.0, 1.0)


func block_reason(slot: int) -> String:
	if player.health.is_dead():
		return "Dead"
	return SkillData.block_reason(
		skill(slot), player.character.level, player.mana, cooldown_left(slot)
	)


func is_buffed(skill_id: StringName) -> bool:
	return _buffs.has(_buff_source(skill_id))


func buff_left(skill_id: StringName) -> float:
	return _buffs.get(_buff_source(skill_id), 0.0)


## Keys 1–3 cast (Player.handle_action_input, from Idle/Move). True if one
## of them was pressed, cast or not.
func handle_input(event: InputEvent) -> bool:
	for slot: int in SLOTS:
		if event.is_action_pressed(StringName("skill_%d" % (slot + 1))):
			use(slot)
			return true
	return false


## Casts the skill on key `slot + 1`. False (with a hint) if it can't.
func use(slot: int) -> bool:
	var reason: String = block_reason(slot)
	if reason != "":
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
			_emitter.fire(data.pattern, player.facing)
			Fx.shake(0.12)
		SkillData.Kind.DASH:
			player.state_machine.transition_to(&"SkillDash", {"skill": data})
		SkillData.Kind.BLINK:
			_blink(data)
		SkillData.Kind.BUFF:
			_buff(data)
		SkillData.Kind.HEAL:
			_heal(data)
		SkillData.Kind.SUMMON:
			for i: int in data.amount:
				player.abilities.summon()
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


func _buff(data: SkillData) -> void:
	var source: StringName = _buff_source(data.id)
	player.stats.remove_modifiers_from(source)
	for mod: StatModifier in data.buff_modifiers(source):
		player.stats.add_modifier(mod)
	_buffs[source] = data.duration


func _heal(data: SkillData) -> void:
	var amount: float = data.amount + player.stats.get_stat(class_data().attack_stat) * data.power
	var healed: int = player.health.heal(roundi(amount))
	Fx.float_text(
		player.get_parent(), player.global_position + Vector2(0, -10), "+%d" % healed, data.color
	)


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
