class_name TalentEffects
extends Node
## Talent effects that depend on the moment, for the Player: stat changes that
## switch on and off, what a kill or a hit taken sets off, slow healing, the
## shade that stays, and the HitBonuses of the hero's and the spirits' hits.

const SOURCE_POWER: StringName = &"talent_moment_power"
const SOURCE_DEFENSE: StringName = &"talent_moment_defense"
## "High mana" is above this share of max MP, "low HP" below this one.
const HIGH_MANA: float = 0.8
const LOW_HP: float = 0.5
## Slow Breath waits this long after the last hit.
const REST_DELAY: float = 4.0
const THORNS_PAUSE: float = 2.0
const THORNS_PATH: String = "res://data/patterns/bristle.tres"
## A lost loyal shade is back after this long.
const SHADE_REST: float = 10.0

var player: Player
var _power: float = 0.0
var _defense: float = 0.0
var _since_hurt: float = REST_DELAY
var _thorns_left: float = 0.0
var _shade_left: float = 0.0
## Healing too small to give yet.
var _pending_heal: float = 0.0
var _thorns: PatternEmitter


func _ready() -> void:
	_thorns = player.skills.make_emitter("ThornsEmitter")
	player.blows.origin = player
	player.character.stats_changed.connect(_refresh)
	player.hurtbox.hurt.connect(_on_hurt)
	player.spirit_blows.landed.connect(_on_spirit_hit)
	EventBus.enemy_killed.connect(_on_enemy_killed)
	_refresh()


func _physics_process(delta: float) -> void:
	_since_hurt += delta
	_thorns_left = maxf(0.0, _thorns_left - delta)
	if player.health.is_dead():
		return
	_update_moment()
	if _since_hurt >= REST_DELAY and player.health.current < player.health.max_health:
		mend_slowly(_value(&"rest_regen") * player.health.max_health * delta)
	_keep_shade(delta)
	player.hurtbox.damage_taken = _damage_taken()


## Heals `amount`, more with healing talents. Returns the HP (and shield) gained.
func mend(amount: float) -> int:
	return player.health.heal(roundi(amount * (1.0 + _value(&"heal_power"))))


## Same for trickles: fractions add up until they are worth a point.
func mend_slowly(amount: float) -> void:
	_pending_heal += amount * (1.0 + _value(&"heal_power"))
	if _pending_heal >= 1.0:
		player.health.heal(floori(_pending_heal))
		_pending_heal = fmod(_pending_heal, 1.0)


## What a potion heals: talents for potions, not those for healing skills.
func potion_heal(amount: int) -> int:
	return maxi(1, roundi(amount * maxf(0.1, 1.0 + _value(&"potion_heal"))))


## Someone who fights beside the hero: a spirit, the hound or the treant.
func has_company() -> bool:
	return player.interrupt.companion != null or not player.abilities.minions().is_empty()


func _value(special: StringName) -> float:
	return player.character.talents.value(special)


func _update_moment() -> void:
	var power: float = 0.0
	if player.mana > HIGH_MANA * player.max_mana():
		power += _value(&"high_mana_power")
	if _is_still():
		power += _value(&"still_power")
	else:
		power += _value(&"moving_power")
	if power != _power:
		_power = power
		_swap_modifier(SOURCE_POWER, player.character.class_data.attack_stat, 0.0, power)
	var defense: float = 0.0
	if player.health.current < LOW_HP * player.health.max_health:
		defense = _value(&"low_hp_defense")
	if defense != _defense:
		_defense = defense
		_swap_modifier(SOURCE_DEFENSE, &"defense", defense, 0.0)


func _is_still() -> bool:
	var state: StringName = player.state_machine.get_current_name()
	if state == &"Dodge" or state == &"SkillDash":
		return false
	return player.get_input_vector() == Vector2.ZERO


func _swap_modifier(source: StringName, stat: StringName, flat: float, percent: float) -> void:
	player.stats.remove_modifiers_from(source)
	if flat != 0.0 or percent != 0.0:
		player.stats.add_modifier(StatModifier.create(stat, flat, percent, source))


func _damage_taken() -> float:
	var share: float = 1.0 + _value(&"damage_taken")
	if _value(&"company_guard") > 0.0 and has_company():
		share -= _value(&"company_guard")
	return maxf(0.1, share)


## One Loyal Shade: a spirit for any class, that never fades. One that is spent
## on an interrupt comes back.
func _keep_shade(delta: float) -> void:
	var shade: Minion = player.abilities.loyal_shade()
	if _value(&"loyal_shade") <= 0.0:
		if shade != null:
			shade.queue_free()
		_shade_left = 0.0
	elif shade != null:
		_shade_left = SHADE_REST
	else:
		_shade_left -= delta
		if _shade_left <= 0.0:
			player.abilities.call_loyal_shade()


func _refresh() -> void:
	var blows: HitBonuses = player.blows
	blows.damage = _value(&"damage_dealt")
	blows.crits = _value(&"crit_hits")
	blows.other_hits = _value(&"other_hits")
	blows.far_foes = _value(&"far_foes")
	blows.close_foes = _value(&"close_foes")
	blows.unhurt_foes = _value(&"unhurt_foes")
	blows.bosses = _value(&"boss_foes")
	blows.reach = _value(&"bullet_reach")
	blows.pierce = int(_value(&"extra_pierce"))
	player.spirit_blows.never_crits = _value(&"spirit_leech") > 0.0
	player.health.set_overheal(_value(&"overheal"))
	player.hurtbox.damage_taken = _damage_taken()


func _on_hurt(_info: DamageInfo) -> void:
	_since_hurt = 0.0
	if _value(&"thorns") > 0.0 and _thorns_left <= 0.0:
		_thorns_left = THORNS_PAUSE
		_thorns.fire(load(THORNS_PATH) as BulletPattern, player.facing)


func _on_spirit_hit(info: DamageInfo) -> void:
	mend_slowly(info.amount * _value(&"spirit_leech"))


func _on_enemy_killed(_enemy: Node, _position: Vector2) -> void:
	if player.health.is_dead():
		return
	player.mana = minf(player.max_mana(), player.mana + _value(&"mana_on_kill"))
	player.skills.hurry(_value(&"kill_haste"))
