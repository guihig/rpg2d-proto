class_name TalentEffects
extends Node
## Talent effects that depend on the moment, for the Player: damage taken and
## stat changes that switch on and off (e.g. more power at high mana).

const SOURCE_HIGH_MANA: StringName = &"talent_high_mana"
## "High mana" is above this share of max MP.
const HIGH_MANA: float = 0.8

var player: Player
var _high_mana_power: float = 0.0


func _ready() -> void:
	player.character.stats_changed.connect(_refresh)
	_refresh()


func _physics_process(_delta: float) -> void:
	var power: float = 0.0
	if player.mana > HIGH_MANA * player.max_mana():
		power = player.character.talents.value(&"high_mana_power")
	if power == _high_mana_power:
		return
	_high_mana_power = power
	player.stats.remove_modifiers_from(SOURCE_HIGH_MANA)
	if power != 0.0:
		var stat: StringName = player.character.class_data.attack_stat
		player.stats.add_modifier(StatModifier.create(stat, 0.0, power, SOURCE_HIGH_MANA))


func _refresh() -> void:
	player.hurtbox.damage_taken = maxf(0.1, 1.0 + player.character.talents.value(&"damage_taken"))
