class_name Player
extends CharacterBody2D
## Player actor. Behavior lives in the StateMachine's states; this script holds
## shared helpers (input, facing, cooldowns), applies the Character (class,
## level, gear, skills) to the components, and awards XP.

const GROUP: StringName = &"player"
## Hold attack this long for a charged attack.
const CHARGE_TIME: float = 0.55
const DODGE_COOLDOWN: float = 0.35
## Talents never cut the dodge cooldown below this share.
const MIN_DODGE_RATIO: float = 0.15
## …nor the Echo's below this one.
const MIN_ECHO_RATIO: float = 0.25
const CHARGE_COLOR: Color = Color(1.0, 0.85, 0.35)
## Skill XP per point of damage dealt / taken.
const SKILL_XP_PER_DAMAGE: int = 4
const DEFENSE_XP_PER_DAMAGE: int = 3
const MOD_SOURCES: Array[StringName] = [
	Character.SOURCE_EQUIPMENT, Character.SOURCE_SKILLS, Character.SOURCE_TALENTS, Meal.SOURCE
]
## Mana regen per second: flat + this fraction of max MP.
const MANA_REGEN_FLAT: float = 1.0
const MANA_REGEN_RATIO: float = 0.05
## Speed (px/s) at which the walk animation plays at its normal rate.
const WALK_PACE: float = 95.0
## How far from the body the weapon is drawn (the hitbox doesn't move).
const WEAPON_REACH: float = 10.0
const WEAPON_REACH_AWAY: float = 17.0
const ECHO_COLOR: Color = Color("8ff7d8")

var facing: Vector2 = Vector2.DOWN
## True when the last attack was started with the mouse (then aim follows it).
var aim_with_mouse: bool = false
## True while the hero plays with the mouse (it moved or clicked last, not a gamepad):
## then every shot goes toward the pointer, whatever key fired it.
var mouse_aims: bool = false
var character: Character
## Closest Interactable in range (updated every physics frame).
var focused_interactable: Interactable
var mana: float = 0.0
## Class-specific charged attacks (summon, bloom, mana costs).
var abilities: ClassAbilities
## The class's active skills on keys 1–3.
var skills: ClassSkills
## The class's interrupt (F).
var interrupt: ClassInterrupt
## Plays the hero sheet's animations and picks its front, back or side view.
var animator: FrameAnimator
## What the talents change about the hero's hits, and about the spirits'.
var blows: HitBonuses = HitBonuses.new()
var spirit_blows: HitBonuses = HitBonuses.new()
## Talent effects that depend on the moment; heals go through it.
var effects: TalentEffects
## Eating, and what the last meal still does.
var meals: PlayerMeals
## Putting up a camp, and being well rested after a night in it.
var camping: PlayerCamping
## The wait between two potions.
var potions: PotionCooldown = PotionCooldown.new()
var _look_key: String = ""
var _dodge_cooldown_left: float = 0.0
var _echo_cooldown_left: float = 0.0
var _guard_left: float = 0.0
var _echo_emitter: PatternEmitter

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
@onready var emitter: PatternEmitter = $Emitter
@onready var state_machine: StateMachine = $StateMachine
@onready var camera: Camera2D = $Camera


func _ready() -> void:
	add_to_group(GROUP)
	health.died.connect(_on_died)
	hurtbox.hurt.connect(_on_hurt)
	weapon_sprite.visible = false

	character = GameState.ensure_character()
	_apply_class()
	character.stats_changed.connect(refresh_stats)
	character.leveled_up.connect(_on_leveled_up)
	character.skill_leveled.connect(_on_skill_leveled)
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.place_reached.connect(_on_place_reached)
	EventBus.item_crafted.connect(_on_item_crafted)
	EventBus.enemy_damaged.connect(_on_enemy_damaged)
	health.heal(health.max_health)
	_echo_emitter = PatternEmitter.new()
	_echo_emitter.name = "EchoEmitter"
	_echo_emitter.team = &"player"
	_echo_emitter.hurtbox_mask = 16
	_echo_emitter.stats = stats
	_echo_emitter.attack_stat = character.class_data.attack_stat
	_echo_emitter.skill = character.class_data.main_skill
	_echo_emitter.source = self
	_echo_emitter.bonuses = blows
	add_child(_echo_emitter)
	abilities = ClassAbilities.new()
	abilities.name = "ClassAbilities"
	abilities.player = self
	add_child(abilities)
	skills = ClassSkills.new()
	skills.name = "ClassSkills"
	skills.player = self
	add_child(skills)
	interrupt = ClassInterrupt.new()
	interrupt.name = "ClassInterrupt"
	interrupt.player = self
	add_child(interrupt)
	effects = TalentEffects.new()
	effects.name = "TalentEffects"
	effects.player = self
	add_child(effects)
	meals = PlayerMeals.new()
	meals.name = "Meals"
	meals.player = self
	add_child(meals)
	camping = PlayerCamping.new()
	camping.name = "Camping"
	camping.player = self
	add_child(camping)
	var steps: Footsteps = Footsteps.new()
	steps.name = "Footsteps"
	steps.player = self
	add_child(steps)
	mana = max_mana()


func _process(_delta: float) -> void:
	# Blink during post-hit i-frames.
	if hurtbox.has_hit_iframes() and not health.is_dead():
		sprite.visible = (Time.get_ticks_msec() / 60) % 2 == 0
	else:
		sprite.visible = true
	if animator != null and not health.is_dead():
		if velocity.length() > 12.0:
			animator.play_walk(clampf(velocity.length() / WALK_PACE, 0.6, 1.4))
		else:
			animator.play_idle()


func _physics_process(delta: float) -> void:
	if _dodge_cooldown_left > 0.0:
		_dodge_cooldown_left -= delta
	if _echo_cooldown_left > 0.0:
		_echo_cooldown_left -= delta
	potions.tick(delta)
	if _guard_left > 0.0:
		_guard_left -= delta
		if _guard_left <= 0.0 and state_machine.get_current_name() != &"Dodge":
			hurtbox.invulnerable = false
			sprite.modulate = Color.WHITE
	if not health.is_dead():
		var regen: float = MANA_REGEN_FLAT + MANA_REGEN_RATIO * max_mana()
		regen *= 1.0 + character.talents.value(&"mana_regen")
		mana = minf(max_mana(), mana + regen * delta)
	_update_interaction_focus()


func _update_interaction_focus() -> void:
	var best: Interactable = null
	# A prompt would cover the float and the line's bars, or the outline of a camp.
	var busy: bool = state_machine.get_current_name() == &"Fish" or camping.is_placing()
	if not health.is_dead() and not busy:
		best = Interactable.closest(get_tree(), global_position)
	if best == focused_interactable:
		return
	if is_instance_valid(focused_interactable):
		focused_interactable.focused = false
	focused_interactable = best
	if best != null:
		best.focused = true


# --- Class / stats ------------------------------------------------------


func is_ranged() -> bool:
	return character.class_data.attack_style == ClassData.AttackStyle.RANGED


func _apply_class() -> void:
	var class_data: ClassData = character.class_data
	for hitbox: Hitbox in [slash_hitbox, spin_hitbox]:
		hitbox.attack_stat = class_data.attack_stat
		hitbox.skill = class_data.main_skill
		hitbox.bonuses = blows
	emitter.stats = stats
	emitter.attack_stat = class_data.attack_stat
	emitter.skill = class_data.main_skill
	emitter.bonuses = blows
	refresh_stats()


## The character's own look: their Appearance wearing their armor, drawn by
## HeroSheet (cached), redrawn only when the look changes.
func _refresh_look() -> void:
	var looks: Array[StringName] = character.looks()
	var key: String = character.appearance.key() + "|" + ",".join(looks)
	if key == _look_key:
		return
	_look_key = key
	FrameAnimator.use_sheet(sprite, HeroSheet.texture_for(character.appearance, looks), 1)
	# Feet 7 px below the body's origin (where the collision circle sits).
	sprite.offset = Vector2(0, 7 - (FrameAnimator.HERO_FOOT - FrameAnimator.HERO_SIZE.y / 2))
	if animator == null:
		animator = FrameAnimator.new()
		animator.name = "Animator"
		animator.sprite = sprite
		add_child(animator)
		animator.face(facing)
		animator.play_idle()


## Re-applies level, gear and skill bonuses to the StatsComponent.
func refresh_stats() -> void:
	stats.set_base(character.stat_block())
	stats.replace_modifiers(MOD_SOURCES, character.modifiers())
	mana = minf(mana, max_mana())
	_refresh_look()


func max_mana() -> int:
	return int(stats.get_stat(&"max_mp"))


## Minion shot with the talents' extra bolts and power.
func boosted_minion_pattern(pattern: BulletPattern) -> BulletPattern:
	return _boosted(
		pattern,
		int(character.talents.value(&"minion_shots")),
		12.0,
		character.talents.value(&"minion_power")
	)


## Class pattern plus talent extra shots (spread widened to fit them).
func boosted_pattern(pattern: BulletPattern, charged: bool) -> BulletPattern:
	var talents: TalentBook = character.talents
	if charged:
		return _boosted(
			pattern,
			int(talents.value(&"extra_charged_shots")),
			10.0,
			talents.value(&"charged_power")
		)
	return _boosted(pattern, int(talents.value(&"extra_shots")), 10.0, 0.0)


func _boosted(
	pattern: BulletPattern, extra: int, degrees_each: float, power: float
) -> BulletPattern:
	if pattern == null or (extra <= 0 and power == 0.0):
		return pattern
	var boosted: BulletPattern = pattern.duplicate()
	boosted.count += extra
	boosted.power *= 1.0 + power
	if boosted.spread_degrees < 360.0:
		boosted.spread_degrees = maxf(boosted.spread_degrees, 0.0) + degrees_each * extra
	return boosted


# --- Input helpers ------------------------------------------------------


func get_input_vector() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")


func update_facing(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return
	facing = direction.normalized()
	if animator != null:
		animator.face(facing)
	# Reaching away from the camera, the weapon is behind the body, held out
	# far enough to clear the head.
	var away: bool = facing.y < -0.5
	weapon_pivot.show_behind_parent = away
	weapon_sprite.position.x = WEAPON_REACH_AWAY if away else WEAPON_REACH


func face_mouse() -> void:
	update_facing(get_global_mouse_position() - global_position)


func can_dodge() -> bool:
	return _dodge_cooldown_left <= 0.0


func start_dodge_cooldown() -> void:
	_dodge_cooldown_left = (
		DODGE_COOLDOWN * maxf(MIN_DODGE_RATIO, 1.0 + character.talents.value(&"dodge_cooldown"))
	)


## Notices which hand is on the controls: the mouse, or a gamepad.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		mouse_aims = true
	elif event is InputEventJoypadButton:
		mouse_aims = false
	elif (
		event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.4
	):
		mouse_aims = false


## Shared by Idle and Move: attacks, dodges, potions. True if handled.
func handle_action_input(state: State, event: InputEvent) -> bool:
	if event.is_action_pressed(&"attack"):
		aim_with_mouse = event is InputEventMouseButton
		if aim_with_mouse:
			face_mouse()
		state.transition_to(&"Charge")
		return true
	if event.is_action_pressed(&"shoot"):
		aim_with_mouse = event is InputEventMouseButton
		if abilities.can_shoot(true):
			if aim_with_mouse:
				face_mouse()
			state.transition_to(&"Attack", {"shoot": true})
		return true
	if event.is_action_pressed(&"dodge") and can_dodge():
		state.transition_to(&"Dodge")
		return true
	if event.is_action_pressed(&"quick_potion"):
		drink_potion()
	elif event.is_action_pressed(&"echo"):
		use_echo()
	elif skills.handle_input(event):
		pass  # keys 1–3
	elif event.is_action_pressed(&"interact") and is_instance_valid(focused_interactable):
		focused_interactable.interact(self)
	else:
		return false
	return true


func set_charge_glow(amount: float) -> void:
	sprite.modulate = Color.WHITE.lerp(CHARGE_COLOR, clampf(amount, 0.0, 1.0))


# --- Items --------------------------------------------------------------


## Uses the usable item in inventory slot `index`. True if consumed.
func use_item(index: int) -> bool:
	var stack: ItemStack = character.inventory.slots[index]
	if stack == null or not stack.item.is_usable() or health.is_dead():
		return false
	if stack.item is MealData:
		return meals.eat(index)
	if stack.item is CampKitData:
		return camping.begin(stack.item)
	if stack.item.heal_amount > 0 and not health.can_heal():
		Fx.float_text(get_parent(), global_position, "HP full", Color(0.8, 0.8, 0.8))
		Audio.play(&"denied")
		return false
	if stack.item.heal_amount > 0 and not potions.is_ready():
		Fx.float_text(get_parent(), global_position, "Not yet", Color(0.8, 0.8, 0.8))
		Audio.play(&"denied")
		return false
	if stack.item.heal_amount > 0:
		potions.start()
	var healed: int = health.heal(effects.potion_heal(stack.item.heal_amount))
	character.inventory.take(index, 1)
	Audio.play(&"potion")
	Fx.float_text(get_parent(), global_position, "+%d" % healed, Color("6ee06e"))
	return true


## Drinks the potion that fits the missing HP best (Inventory.best_heal_slot).
func drink_potion() -> bool:
	var index: int = character.inventory.best_heal_slot(health.max_health - health.current)
	if index >= 0:
		return use_item(index)
	Audio.play(&"denied")
	Fx.float_text(get_parent(), global_position, "No potions", Color(0.8, 0.8, 0.8))
	return false


# --- Echo ---------------------------------------------------------------


func echo_cooldown_left() -> float:
	return maxf(0.0, _echo_cooldown_left)


func echo_cost(echo: EchoData) -> int:
	return roundi(echo.mana_cost * (1.0 - character.talents.value(&"echo_efficiency") * 0.75))


func echo_cooldown(echo: EchoData) -> float:
	var cut: float = character.talents.value(&"echo_efficiency")
	cut += character.talents.value(&"echo_haste")
	return echo.cooldown * maxf(MIN_ECHO_RATIO, 1.0 - cut)


## Fires the equipped Echo's power. False (with a hint) if it can't.
func use_echo() -> bool:
	var echo: EchoData = character.equipped_echo()
	var message: String = ""
	if echo == null:
		message = "No Echo equipped"
	elif _echo_cooldown_left > 0.0:
		message = "%s: %.0fs" % [echo.power_name, ceilf(_echo_cooldown_left)]
	elif mana < echo_cost(echo):
		message = "Not enough mana"
	if message != "" or health.is_dead():
		Audio.play(&"denied")
		Fx.float_text(get_parent(), global_position, message, Color(0.8, 0.8, 0.8))
		return false
	mana -= echo_cost(echo)
	_echo_cooldown_left = echo_cooldown(echo)
	if echo.burst_pattern != null:
		_echo_emitter.fire(echo.burst_pattern, facing)
	guard(echo.guard_time, ECHO_COLOR)
	Fx.shake(0.3)
	Fx.float_text(get_parent(), global_position + Vector2(0, -10), echo.power_name, ECHO_COLOR)
	EventBus.echo_used.emit(echo)
	return true


## Untouchable for `seconds` (tinted); extends a running guard, never shortens.
func guard(seconds: float, tint: Color) -> void:
	_guard_left = maxf(_guard_left, seconds)
	hurtbox.invulnerable = true
	sprite.modulate = tint


func is_guarded() -> bool:
	return _guard_left > 0.0


# --- XP -----------------------------------------------------------------


func _on_place_reached(place_id: StringName) -> void:
	character.quests.record_place(place_id)


func _on_item_crafted(item_id: StringName) -> void:
	character.quests.record_craft(item_id)


func _on_enemy_killed(enemy: Node, _position: Vector2) -> void:
	var killed: Enemy = enemy as Enemy
	if killed == null or killed.data == null or health.is_dead():
		return
	character.quests.record_kill(killed.data.id)
	if killed is Boss:
		character.home.trophies.beat(killed.data.id)
	var heal_ratio: float = character.talents.value(&"heal_on_kill")
	if heal_ratio > 0.0:
		effects.mend(maxf(1.0, health.max_health * heal_ratio))
	var amount: int = character.camp.xp(killed.xp_for(character.level))
	EventBus.xp_gained.emit(amount)
	character.add_xp(amount)


func _on_enemy_damaged(info: DamageInfo) -> void:
	if info.source != self or info.skill == &"":
		return
	var amount: int = roundi(info.amount * SKILL_XP_PER_DAMAGE * info.skill_xp_scale)
	EventBus.skill_xp_gained.emit(info.skill, amount)
	character.add_skill_xp(info.skill, amount)


func _on_leveled_up(level: int) -> void:
	health.heal(health.max_health)
	Fx.float_text(
		get_parent(), global_position + Vector2(0, -6), "LEVEL %d!" % level, Color("ffd23f")
	)
	Fx.shake(0.25)
	EventBus.player_leveled.emit(level)
	SaveManager.save_game()


func _on_skill_leveled(skill: StringName, level: int) -> void:
	var text: String = "%s %d" % [Character.SKILL_NAMES.get(skill, String(skill)), level]
	Fx.float_text(get_parent(), global_position + Vector2(0, -6), text, Color("6fe3ff"))
	EventBus.skill_leveled.emit(skill, level)
	SaveManager.save_game()


# --- Damage -------------------------------------------------------------


func _on_hurt(info: DamageInfo) -> void:
	EventBus.player_damaged.emit(info)
	character.add_skill_xp(&"defense", info.amount * DEFENSE_XP_PER_DAMAGE)
	if not health.is_dead():
		state_machine.transition_to(&"Hurt")


func _on_died() -> void:
	state_machine.transition_to(&"Dead")
