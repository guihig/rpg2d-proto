extends RefCounted
## Talent branches and Echoes for tools/build_content.gd (split out to keep
## that file small). Calls back into the builder for _save/_icon/_pattern.

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


func warrior_talents() -> Array[TalentData]:
	return [
		_talent(
			&"warrior_toughness", "Toughness", "+2 defense per rank.", 3, 2, [_mod(&"defense", 2)]
		),
		_talent(
			&"warrior_heavy_swings",
			"Heavy Swings",
			"+8% attack per rank.",
			3,
			3,
			[_mod(&"attack", 0, 0.08)]
		),
		_talent(
			&"warrior_whirlwind",
			"Whirlwind",
			"Your charged spin hits everything twice.",
			1,
			4,
			[],
			&"spin_double",
			1.0
		),
		_talent(
			&"warrior_second_wind",
			"Second Wind",
			"Heal 3% of max HP per rank on every kill.",
			2,
			5,
			[],
			&"heal_on_kill",
			0.03
		),
		_talent(
			&"warrior_unstoppable",
			"Unstoppable",
			"Dodge cooldown -50%.",
			1,
			7,
			[],
			&"dodge_cooldown",
			-0.5
		),
	]


func ranger_talents() -> Array[TalentData]:
	return [
		_talent(
			&"ranger_keen_eye",
			"Keen Eye",
			"+4% crit chance per rank.",
			3,
			2,
			[_mod(&"crit_chance", 0.04)]
		),
		_talent(
			&"ranger_fleet_foot",
			"Fleet Foot",
			"+5% move speed per rank.",
			3,
			3,
			[_mod(&"move_speed", 0, 0.05)]
		),
		_talent(
			&"ranger_split_shot",
			"Split Shot",
			"Basic shots fire 2 extra arrows.",
			1,
			4,
			[],
			&"extra_shots",
			2.0
		),
		_talent(
			&"ranger_deadly_aim",
			"Deadly Aim",
			"+20% crit damage per rank.",
			2,
			5,
			[_mod(&"crit_multiplier", 0.2)]
		),
		_talent(
			&"ranger_volley_master",
			"Volley Master",
			"Charged volleys fire 2 extra arrows.",
			1,
			7,
			[],
			&"extra_charged_shots",
			2.0
		),
	]


func mage_talents() -> Array[TalentData]:
	return [
		_talent(
			&"mage_arcane_mind", "Arcane Mind", "+2 magic per rank.", 3, 2, [_mod(&"magic", 2)]
		),
		_talent(
			&"mage_deep_reserves",
			"Deep Reserves",
			"+5 max MP and +25% mana regen per rank.",
			3,
			3,
			[_mod(&"max_mp", 5)],
			&"mana_regen",
			0.25
		),
		_talent(
			&"mage_twin_bolts",
			"Twin Bolts",
			"Basic bolts fire an extra bolt.",
			1,
			4,
			[],
			&"extra_shots",
			1.0
		),
		_talent(
			&"mage_warding",
			"Warding",
			"+3 defense and +5 max HP per rank.",
			2,
			5,
			[_mod(&"defense", 3), _mod(&"max_hp", 5)]
		),
		_talent(
			&"mage_echo_attunement",
			"Echo Attunement",
			"Echo powers recharge 40% faster and cost 30% less mana.",
			1,
			7,
			[],
			&"echo_efficiency",
			0.4
		),
	]


func rogue_talents() -> Array[TalentData]:
	return [
		_talent(
			&"rogue_keen_edge",
			"Keen Edge",
			"+5% crit chance per rank.",
			3,
			2,
			[_mod(&"crit_chance", 0.05)]
		),
		_talent(
			&"rogue_quickness",
			"Quickness",
			"+5% move speed per rank.",
			3,
			3,
			[_mod(&"move_speed", 0, 0.05)]
		),
		_talent(
			&"rogue_shadow_dance",
			"Shadow Dance",
			"Stay untouchable 0.4s longer after a shadowstep.",
			1,
			4,
			[],
			&"dash_guard",
			0.4
		),
		_talent(
			&"rogue_lethality",
			"Lethality",
			"+25% crit damage per rank.",
			2,
			5,
			[_mod(&"crit_multiplier", 0.25)]
		),
		_talent(
			&"rogue_flurry", "Flurry", "Basic stabs are 30% faster.", 1, 7, [], &"attack_speed", 0.3
		),
	]


func summoner_talents() -> Array[TalentData]:
	return [
		_talent(
			&"summoner_soul_well", "Soul Well", "+5 max MP per rank.", 3, 2, [_mod(&"max_mp", 5)]
		),
		_talent(
			&"summoner_dark_pact", "Dark Pact", "+2 magic per rank.", 3, 3, [_mod(&"magic", 2)]
		),
		_talent(
			&"summoner_legion",
			"Legion",
			"One more spirit at a time.",
			1,
			4,
			[],
			&"extra_minions",
			1.0
		),
		_talent(
			&"summoner_lingering",
			"Lingering Spirits",
			"Spirits last 50% longer per rank.",
			2,
			5,
			[],
			&"minion_duration",
			0.5
		),
		_talent(
			&"summoner_empowered",
			"Empowered Spirits",
			"Spirits fire an extra bolt.",
			1,
			7,
			[],
			&"minion_shots",
			1.0
		),
	]


func druid_talents() -> Array[TalentData]:
	return [
		_talent(
			&"druid_bark_skin", "Bark Skin", "+2 defense per rank.", 3, 2, [_mod(&"defense", 2)]
		),
		_talent(
			&"druid_wild_growth", "Wild Growth", "+2 magic per rank.", 3, 3, [_mod(&"magic", 2)]
		),
		_talent(
			&"druid_rejuvenation",
			"Rejuvenation",
			"Bloom heals 50% more.",
			1,
			4,
			[],
			&"bloom_heal",
			0.5
		),
		_talent(
			&"druid_thornguard", "Thornguard", "+6 max HP per rank.", 2, 5, [_mod(&"max_hp", 6)]
		),
		_talent(
			&"druid_overgrowth",
			"Overgrowth",
			"Bloom fires 6 more thorns.",
			1,
			7,
			[],
			&"extra_charged_shots",
			6.0
		),
	]


func build_echoes() -> EchoData:
	var echo: EchoData = EchoData.new()
	echo.id = &"wisp_echo"
	echo.display_name = "Wisp Echo"
	echo.icon = _builder._icon(0, 9)
	echo.rarity = ItemData.Rarity.LEGENDARY
	echo.stack_size = 1
	echo.value = 250
	echo.slot = EquipmentData.Slot.ECHO
	echo.weapon_type = &"echo"
	echo.description = "A drifting light, bound to you by three shards. It remembers fighting."
	echo.modifiers = [_mod(&"max_mp", 10), _mod(&"max_hp", 5), _mod(&"move_speed", 0, 0.08)]
	echo.power_name = "Spirit Burst"
	echo.power_description = "Release a ring of spirit bolts and shrug off hits for a moment."
	echo.mana_cost = 8
	echo.cooldown = 8.0
	echo.guard_time = 0.4
	echo.burst_pattern = (
		_builder
		. _save(
			(
				_builder
				. _pattern(
					{
						"count": 16,
						"spread_degrees": 360.0,
						"speed": 150.0,
						"damage": 2,
						"lifetime": 0.6,
						"waves": 2,
						"wave_delay": 0.12,
						"rotation_per_wave_degrees": 11.25,
						"pierce": 1,
						"windup": 0.0,
					}
				)
			),
			"res://data/patterns/wisp_echo_burst.tres"
		)
	)
	return _builder._save(echo, "res://data/items/wisp_echo.tres")


func _talent(
	id: StringName,
	name: String,
	description: String,
	max_rank: int,
	level_required: int,
	mods: Array,
	special: StringName = &"",
	special_value: float = 0.0
) -> TalentData:
	var talent: TalentData = TalentData.new()
	talent.id = id
	talent.display_name = name
	talent.description = description
	talent.max_rank = max_rank
	talent.level_required = level_required
	var typed: Array[StatModifier] = []
	typed.assign(mods)
	talent.modifiers = typed
	talent.special = special
	talent.special_value = special_value
	return _builder._save(talent, "res://data/talents/%s.tres" % id)


func _mod(stat: StringName, flat: float, percent: float = 0.0) -> StatModifier:
	return StatModifier.create(stat, flat, percent)
