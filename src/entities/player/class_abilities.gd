class_name ClassAbilities
extends Node
## Charged-attack powers beyond the default spin / volley, driven by
## ClassData.charged_action: mana costs, Summoner spirits, Druid bloom.
## The Attack state calls these; the Rogue's shadowstep lives in that state.

const BLOOM_COLOR: Color = Color("9be564")
const SUMMON_COLOR: Color = Color("c3a6ff")

var player: Player


func class_data() -> ClassData:
	return player.character.class_data


## Takes the charged attack's mana. False (with a hint) if there isn't enough.
func pay_charged_cost() -> bool:
	var cost: int = class_data().charged_mana_cost
	if cost <= 0:
		return true
	if player.mana < cost:
		Fx.float_text(
			player.get_parent(), player.global_position, "Not enough mana", Color(0.8, 0.8, 0.8)
		)
		return false
	player.mana -= cost
	return true


func minions() -> Array[Minion]:
	var result: Array[Minion] = []
	for node: Node in player.get_tree().get_nodes_in_group(Minion.GROUP):
		var minion: Minion = node as Minion
		if minion != null and minion.player == player and not minion.is_queued_for_deletion():
			result.append(minion)
	return result


func max_minions() -> int:
	return class_data().max_minions + int(player.character.talents.value(&"extra_minions"))


## Binds a new spirit; at the cap the oldest one is released first.
func summon() -> Minion:
	var current: Array[Minion] = minions().filter(
		func(spirit: Minion) -> bool: return not spirit.loyal
	)
	while current.size() >= max_minions() and not current.is_empty():
		current.pop_front().queue_free()
	var minion: Minion = _make_spirit(class_data(), false)
	Fx.float_text(
		player.get_parent(), player.global_position + Vector2(0, -10), "Bind", SUMMON_COLOR
	)
	return minion


## The spirit that always stays (One Loyal Shade), or null.
func loyal_shade() -> Minion:
	for spirit: Minion in minions():
		if spirit.loyal:
			return spirit
	return null


## Any class can have one: it is the Summoner's spirit with the hero's own power.
func call_loyal_shade() -> void:
	_make_spirit(GameState.get_class_data(&"summoner"), true)


func _make_spirit(data: ClassData, loyal: bool) -> Minion:
	var talents: TalentBook = player.character.talents
	var minion: Minion = Minion.new()
	minion.player = player
	minion.loyal = loyal
	minion.pattern = player.boosted_minion_pattern(data.minion_pattern)
	minion.lifetime = data.minion_lifetime * (1.0 + talents.value(&"minion_duration"))
	minion.haste = talents.value(&"minion_haste")
	minion.reach = talents.value(&"minion_reach")
	minion.texture = data.minion_texture
	minion.orbit_offset = randf() * TAU
	player.get_parent().add_child(minion)
	minion.global_position = player.global_position
	return minion


## Heals bloom_heal + attack stat (talents scale it). Returns HP restored.
func bloom() -> int:
	var data: ClassData = class_data()
	var amount: float = data.bloom_heal + player.stats.get_stat(data.attack_stat)
	amount *= 1.0 + player.character.talents.value(&"bloom_heal")
	var healed: int = player.effects.mend(amount)
	Fx.float_text(
		player.get_parent(), player.global_position + Vector2(0, -10), "+%d" % healed, BLOOM_COLOR
	)
	return healed
