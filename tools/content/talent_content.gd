extends RefCounted
## What the talent wheel's talents do, and the Echoes, for
## tools/build_content.gd. talent_wheel_layout.gd places the talents.
## Numbers are first drafts: tune them here, then rebuild the content.
## Calls back into the builder for _save/_icon/_pattern.

const DIR: String = "res://data/talents/"
## Skills unlock at these levels (keys 1–3), and so do talents about them.
const SKILL_LEVELS: Array[int] = [1, 3, 5]

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Small talents of a wedge, in the order the layout cycles through them.
func small(wedge: StringName) -> Array[TalentData]:
	var defs: Dictionary = {
		&"might": ["power", "defense", "max_hp"],
		&"wild": ["max_hp", "power", "defense"],
		&"spirit": ["spirits", "max_mp", "power"],
		&"arcane": ["power", "max_mp", "haste"],
		&"hunt": ["crit_chance", "move_speed", "power"],
		&"shadow": ["crit_multiplier", "crit_chance", "move_speed"],
	}
	var kinds: Dictionary = {
		"power": ["+2% power", "sword", {"mods": {&"power": Vector2(0, 0.02)}}],
		"defense": ["+1 defense", "shield", {"mods": {&"defense": Vector2(1, 0)}}],
		"max_hp": ["+3 max HP", "heart", {"mods": {&"max_hp": Vector2(3, 0)}}],
		"max_mp": ["+2 max MP", "drop", {"mods": {&"max_mp": Vector2(2, 0)}}],
		"crit_chance": ["+1% crit chance", "star", {"mods": {&"crit_chance": Vector2(0.01, 0)}}],
		"crit_multiplier":
		["+4% crit damage", "sword", {"mods": {&"crit_multiplier": Vector2(0.04, 0)}}],
		"move_speed": ["+1% move speed", "boot", {"mods": {&"move_speed": Vector2(0, 0.01)}}],
		"haste": ["Skill cooldowns -1%", "bolt", {"specials": {&"skill_cooldown": -0.01}}],
		"spirits": ["Spirits deal +3% damage", "ghost", {"specials": {&"minion_power": 0.03}}],
	}
	var result: Array[TalentData] = []
	for id: String in defs[wedge]:
		var def: Array = kinds[id]
		var small_id: StringName = StringName("small_%s" % id)
		result.append(_talent(small_id, TalentData.Kind.SMALL, [def[0], def[0], def[1], def[2]]))
	return result


func start(class_id: StringName, class_title: String) -> TalentData:
	return _talent(
		StringName("start_%s" % class_id),
		TalentData.Kind.START,
		[class_title, "Every %s starts here." % class_title, "star", {}]
	)


## Seven majors (three inner, four outer) of a wedge, then its two capstones.
func named(wedge: StringName) -> Array[TalentData]:
	var result: Array[TalentData] = []
	var defs: Array = _wedge_defs()[wedge]
	for i: int in defs.size():
		var kind: TalentData.Kind = TalentData.Kind.MAJOR if i < 7 else TalentData.Kind.CAPSTONE
		var id: String = String(defs[i][0]).to_snake_case().replace("'", "")
		result.append(_talent(StringName("%s_%s" % [wedge, id]), kind, defs[i]))
	return result


## A class's ten own talents: five petals of two (inner, outer).
func class_talents(class_id: StringName) -> Array[TalentData]:
	var result: Array[TalentData] = []
	for def: Array in _class_defs()[class_id]:
		var id: String = String(def[0]).to_snake_case()
		result.append(
			_talent(StringName("%s_%s" % [class_id, id]), TalentData.Kind.CLASS, def, class_id)
		)
	return result


## `def`: [name, description, glyph or skill slot (0–2), effects]. Effects:
## mods/changes/buffs (name -> Vector2(flat, percent)), specials, kinds, extra
## (a pattern). An empty def[3] on a named talent = not made yet.
func _talent(
	id: StringName, kind: TalentData.Kind, def: Array, class_id: StringName = &""
) -> TalentData:
	var talent: TalentData = TalentData.new()
	var effects: Dictionary = def[3]
	talent.id = id
	talent.kind = kind
	talent.display_name = def[0]
	talent.description = def[1]
	talent.finished = not effects.is_empty() or kind == TalentData.Kind.START
	if def[2] is int:
		var skill: SkillData = _builder._skills.for_class(class_id)[def[2]]
		talent.skill_id = skill.id
		talent.glyph = &""
		talent.level_required = SKILL_LEVELS[def[2]]
	else:
		talent.glyph = StringName(def[2])
	for stat: StringName in effects.get("mods", {}):
		var change: Vector2 = effects.mods[stat]
		talent.modifiers.append(StatModifier.create(stat, change.x, change.y))
	talent.specials.assign(effects.get("specials", {}))
	talent.skill_kinds.assign(effects.get("kinds", []))
	talent.skill_changes.assign(effects.get("changes", {}))
	talent.skill_buffs.assign(effects.get("buffs", {}))
	if effects.has("extra"):
		talent.extra_pattern = _builder._pattern(effects.extra)
	return _builder._save(talent, DIR + "%s.tres" % id)


## Bristle's ring (TalentEffects fires it).
func build_thorns() -> void:
	_builder._save(
		_builder._pattern(_burst(8, 360.0, 120.0, 0.45, &"thorn")),
		"res://data/patterns/bristle.tres"
	)


## A ring or fan for `extra`; `power` keeps these below the skill itself.
func _burst(
	count: int, spread: float, speed: float, lifetime: float, look: StringName
) -> Dictionary:
	return {
		"look": look,
		"count": count,
		"spread_degrees": spread,
		"speed": speed,
		"damage": 2,
		"lifetime": lifetime,
		"power": 0.6,
		"windup": 0.0,
	}


func _wedge_defs() -> Dictionary:
	return {
		&"might":
		[
			[
				"Plated Heart",
				"+4 defense and +4 max HP.",
				"shield",
				{"mods": {&"defense": Vector2(4, 0), &"max_hp": Vector2(4, 0)}}
			],
			[
				"Red Harvest",
				"Heal 3% of max HP on every kill.",
				"heart",
				{"specials": {&"heal_on_kill": 0.03}}
			],
			[
				"Far Rumble",
				"Burst skills reach 30% farther.",
				"bolt",
				{"kinds": [SkillData.Kind.BURST], "changes": {&"pattern.lifetime": Vector2(0, 0.3)}}
			],
			[
				"Running Start",
				"Dash skills hit 40% harder.",
				"boot",
				{"kinds": [SkillData.Kind.DASH], "changes": {&"power": Vector2(0, 0.4)}}
			],
			[
				"Long Shout",
				"Buff skills last 20% longer.",
				"star",
				{"kinds": [SkillData.Kind.BUFF], "changes": {&"duration": Vector2(0, 0.2)}}
			],
			[
				"Bullet Breaker",
				"Melee swings cut bullets in a 40% wider area.",
				"sword",
				{"specials": {&"cut_radius": 0.4}}
			],
			[
				"Heavier Hand",
				"Charged attacks deal 25% more damage.",
				"sword",
				{"specials": {&"charged_power": 0.25}}
			],
			[
				"Iron Vow",
				"+50% defense, but you can no longer crit.",
				"shield",
				{"mods": {&"defense": Vector2(0, 0.5), &"crit_chance": Vector2(0, -10)}}
			],
			[
				"Unmoved",
				"Take 30% less damage, but dodging is twice as slow to recharge.",
				"shield",
				{"specials": {&"damage_taken": -0.3, &"dodge_cooldown": 1.0}}
			],
		],
		&"wild":
		[
			["Deep Roots", "+12 max HP.", "heart", {"mods": {&"max_hp": Vector2(12, 0)}}],
			[
				"Bristle",
				"Getting hit fires a ring of 8 thorns (every 2 s).",
				"leaf",
				{"specials": {&"thorns": 1.0}}
			],
			[
				"Green Hands",
				"Skills and talents heal 30% more.",
				"heart",
				{"specials": {&"heal_power": 0.3}}
			],
			["Potion Lore", "Potions heal 40% more.", "drop", {"specials": {&"potion_heal": 0.4}}],
			[
				"Slow Breath",
				"Regain 1% of max HP per second when unhurt for 4 s.",
				"leaf",
				{"specials": {&"rest_regen": 0.01}}
			],
			[
				"Weathered",
				"+6 defense while below half HP.",
				"shield",
				{"specials": {&"low_hp_defense": 6.0}}
			],
			[
				"Full Bloom",
				"Burst skills fire 2 more bullets.",
				"leaf",
				{
					"kinds": [SkillData.Kind.BURST],
					"changes":
					{&"pattern.count": Vector2(2, 0), &"pattern.spread_degrees": Vector2(20, 0)}
				}
			],
			[
				"Evergreen",
				"Healing past full HP becomes a shield of up to 25% of max HP, but potions heal half as much.",
				"leaf",
				{"specials": {&"overheal": 0.25, &"potion_heal": -0.5}}
			],
			[
				"Planted",
				"+35% power while standing still, but -15% move speed.",
				"leaf",
				{"mods": {&"move_speed": Vector2(0, -0.15)}, "specials": {&"still_power": 0.35}}
			],
		],
		&"spirit":
		[
			[
				"Second Voice",
				"Spirits deal 20% more damage.",
				"ghost",
				{"specials": {&"minion_power": 0.2}}
			],
			[
				"Echo Friend",
				"Your Echo recharges 25% faster.",
				"star",
				{"specials": {&"echo_haste": 0.25}}
			],
			["Quiet Offering", "Kills restore 2 MP.", "drop", {"specials": {&"mana_on_kill": 2.0}}],
			[
				"Eager Dead",
				"Spirits shoot 20% faster.",
				"ghost",
				{"specials": {&"minion_haste": 0.2}}
			],
			[
				"Soul Lantern",
				"Buff skills cost no mana.",
				"drop",
				{"kinds": [SkillData.Kind.BUFF], "changes": {&"mana_cost": Vector2(0, -1)}}
			],
			[
				"Guardian Shade",
				"Take 8% less damage while a spirit, hound or treant is with you.",
				"shield",
				{"specials": {&"company_guard": 0.08}}
			],
			[
				"Long Leash",
				"Spirits see and shoot 30% farther.",
				"ghost",
				{"specials": {&"minion_reach": 0.3}}
			],
			[
				"One Loyal Shade",
				"Any class: one spirit always fights beside you, but you deal 15% less damage.",
				"ghost",
				{"specials": {&"loyal_shade": 1.0, &"damage_dealt": -0.15}}
			],
			[
				"Shared Life",
				"Spirits heal you for 5% of the damage they deal, but never crit.",
				"heart",
				{"specials": {&"spirit_leech": 0.05}}
			],
		],
		&"arcane":
		[
			["Deep Well", "+10 max MP.", "drop", {"mods": {&"max_mp": Vector2(10, 0)}}],
			[
				"Quick Study",
				"Skill cooldowns -8%.",
				"bolt",
				{"specials": {&"skill_cooldown": -0.08}}
			],
			["Clear Mind", "+40% mana regen.", "drop", {"specials": {&"mana_regen": 0.4}}],
			[
				"Afterwave",
				"Burst skills fire one more wave at half damage.",
				"bolt",
				{"kinds": [SkillData.Kind.BURST], "changes": {&"after_power": Vector2(0.5, 0)}}
			],
			[
				"Slipstream",
				"Blinks and dashes go 25% farther.",
				"boot",
				{
					"kinds": [SkillData.Kind.DASH, SkillData.Kind.BLINK],
					"changes": {&"distance": Vector2(0, 0.25)}
				}
			],
			[
				"Overcharge",
				"Charged attacks charge 20% faster.",
				"star",
				{"specials": {&"charge_time": -0.2}}
			],
			[
				"Bright Edge",
				"+15% power while above 80% mana.",
				"star",
				{"specials": {&"high_mana_power": 0.15}}
			],
			[
				"Borrowed Hours",
				"Skill cooldowns -35%, but every skill costs 4 more MP.",
				"bolt",
				{
					"specials": {&"skill_cooldown": -0.35},
					"kinds":
					[
						SkillData.Kind.BURST,
						SkillData.Kind.DASH,
						SkillData.Kind.BLINK,
						SkillData.Kind.BUFF,
						SkillData.Kind.HEAL,
						SkillData.Kind.SUMMON
					],
					"changes": {&"mana_cost": Vector2(4, 0)}
				}
			],
			[
				"Single Focus",
				"Skill 3 recharges twice as fast, but skill 1 is sealed.",
				"star",
				{"specials": {&"skill_3_cooldown": -0.5, &"skill_1_sealed": 1.0}}
			],
		],
		&"hunt":
		[
			[
				"Long Sight",
				"Bullets fly 20% farther.",
				"bolt",
				{"specials": {&"bullet_reach": 0.2}}
			],
			["Light Step", "+6% move speed.", "boot", {"mods": {&"move_speed": Vector2(0, 0.06)}}],
			[
				"Sharp Sight",
				"+6% crit chance.",
				"star",
				{"mods": {&"crit_chance": Vector2(0.06, 0)}}
			],
			[
				"Clean Through",
				"Bullets pierce one more foe.",
				"bolt",
				{"specials": {&"extra_pierce": 1.0}}
			],
			[
				"Open Ground",
				"+15% damage to foes 5 tiles away or more.",
				"bolt",
				{"specials": {&"far_foes": 0.15}}
			],
			[
				"Walking Fire",
				"No slowdown while attacking or charging.",
				"boot",
				{"specials": {&"free_moving": 1.0}}
			],
			["Marked Prey", "+20% damage to bosses.", "sword", {"specials": {&"boss_foes": 0.2}}],
			[
				"Far Hunter",
				"+35% damage to foes 5 tiles away or more, but -35% to closer ones.",
				"bolt",
				{"specials": {&"far_foes": 0.35, &"close_foes": -0.35}}
			],
			[
				"Never Still",
				"+25% power while moving, but -25% while standing.",
				"boot",
				{"specials": {&"moving_power": 0.25, &"still_power": -0.25}}
			],
		],
		&"shadow":
		[
			[
				"Cruel Edge",
				"+25% crit damage.",
				"sword",
				{"mods": {&"crit_multiplier": Vector2(0.25, 0)}}
			],
			["Slip Step", "Dodge cooldown -25%.", "boot", {"specials": {&"dodge_cooldown": -0.25}}],
			[
				"First Cut",
				"+30% damage to foes at full HP.",
				"sword",
				{"specials": {&"unhurt_foes": 0.3}}
			],
			[
				"Chain of Knives",
				"Kills take 0.5 s off every skill cooldown.",
				"bolt",
				{"specials": {&"kill_haste": 0.5}}
			],
			[
				"Ghost Step",
				"Untouchable 0.2 s longer after dashes and blinks.",
				"ghost",
				{"specials": {&"step_guard": 0.2}}
			],
			[
				"Fast Hands",
				"Basic attacks are 12% faster.",
				"sword",
				{"specials": {&"attack_speed": 0.12}}
			],
			["Deep Pockets", "+20% gold from foes.", "star", {"specials": {&"gold_find": 0.2}}],
			[
				"All or Nothing",
				"Crits deal 60% more damage, but other hits deal 25% less.",
				"sword",
				{"specials": {&"crit_hits": 0.6, &"other_hits": -0.25}}
			],
			[
				"Paper Thin",
				"Dodge recharges 80% faster, but max HP is 35% lower.",
				"ghost",
				{"mods": {&"max_hp": Vector2(0, -0.35)}, "specials": {&"dodge_cooldown": -0.8}}
			],
		],
	}


func _class_defs() -> Dictionary:
	return {
		&"warrior":
		[
			["Toughness", "+4 defense.", "shield", {"mods": {&"defense": Vector2(4, 0)}}],
			[
				"Unstoppable",
				"Dodge cooldown -50%.",
				"boot",
				{"specials": {&"dodge_cooldown": -0.5}}
			],
			["Heavy Swings", "+12% attack.", "sword", {"mods": {&"attack": Vector2(0, 0.12)}}],
			[
				"Whirlwind",
				"Your charged spin hits everything twice.",
				"sword",
				{"specials": {&"spin_double": 1.0}}
			],
			[
				"Momentum",
				"Shield Rush cooldown -20%.",
				0,
				{"changes": {&"cooldown": Vector2(0, -0.2)}}
			],
			[
				"Breakthrough",
				"Shield Rush goes 40% farther and ends in a ring of 8 shards.",
				0,
				{
					"changes": {&"distance": Vector2(0, 0.4)},
					"extra": _burst(8, 360.0, 140.0, 0.32, &"stone")
				}
			],
			[
				"Stonebreaker",
				"Quake shards +2 damage.",
				1,
				{"changes": {&"pattern.damage": Vector2(2, 0)}}
			],
			[
				"Second Tremor",
				"Quake bursts twice.",
				1,
				{"changes": {&"pattern.waves": Vector2(1, 0)}}
			],
			[
				"Lasting Cry",
				"Battle Cry lasts 4 s longer.",
				2,
				{"changes": {&"duration": Vector2(4, 0)}}
			],
			[
				"Rallying Roar",
				"Battle Cry also heals 15% of max HP and gives +15% move speed.",
				2,
				{
					"changes": {&"cast_heal": Vector2(0.15, 0)},
					"buffs": {&"move_speed": Vector2(0, 0.15)}
				}
			],
		],
		&"druid":
		[
			["Thick Hide", "+4 defense.", "shield", {"mods": {&"defense": Vector2(4, 0)}}],
			["Thornguard", "+12 max HP.", "heart", {"mods": {&"max_hp": Vector2(12, 0)}}],
			["Wild Growth", "+4 magic.", "star", {"mods": {&"magic": Vector2(4, 0)}}],
			[
				"Overgrowth",
				"Bloom fires 6 more thorns.",
				"leaf",
				{"specials": {&"extra_charged_shots": 6.0}}
			],
			["Deep Bloom", "Bloom heals 50% more.", "heart", {"specials": {&"bloom_heal": 0.5}}],
			[
				"Sheltering Leaves",
				"Rejuvenate also gives +3 defense for 5 s.",
				1,
				{"changes": {&"duration": Vector2(5, 0)}, "buffs": {&"defense": Vector2(3, 0)}}
			],
			[
				"Long Thorns",
				"Bramble Ring +2 damage.",
				0,
				{"changes": {&"pattern.damage": Vector2(2, 0)}}
			],
			[
				"Double Ring",
				"Bramble Ring fires a second, turned ring.",
				0,
				{
					"changes":
					{
						&"pattern.waves": Vector2(1, 0),
						&"pattern.rotation_per_wave_degrees": Vector2(12.8, 0)
					}
				}
			],
			[
				"Old Bark",
				"Barkskin lasts 4 s longer.",
				2,
				{"changes": {&"duration": Vector2(4, 0)}}
			],
			[
				"Living Wall",
				"Barkskin also fires a ring of 14 thorns.",
				2,
				{"extra": _burst(14, 360.0, 90.0, 0.8, &"thorn")}
			],
		],
		&"summoner":
		[
			[
				"Lingering Spirits",
				"Spirits last 60% longer.",
				"ghost",
				{"specials": {&"minion_duration": 0.6}}
			],
			["Legion", "Hold one more spirit.", "ghost", {"specials": {&"extra_minions": 1.0}}],
			["Dark Pact", "+4 magic.", "star", {"mods": {&"magic": Vector2(4, 0)}}],
			[
				"Empowered Spirits",
				"Spirits fire an extra bolt, but each bolt deals 30% less damage.",
				"ghost",
				{"specials": {&"minion_shots": 1.0, &"minion_power": -0.3}}
			],
			[
				"Quick Call",
				"Call the Pack cooldown -20%.",
				1,
				{"changes": {&"cooldown": Vector2(0, -0.2)}}
			],
			[
				"Full Pack",
				"Call the Pack binds one more spirit.",
				1,
				{"changes": {&"amount": Vector2(1, 0)}}
			],
			[
				"Sharp Whispers",
				"Spirit Lash +2 damage.",
				0,
				{"changes": {&"pattern.damage": Vector2(2, 0)}}
			],
			[
				"Wide Lash",
				"Spirit Lash fires 2 more bolts.",
				0,
				{
					"changes":
					{&"pattern.count": Vector2(2, 0), &"pattern.spread_degrees": Vector2(20, 0)}
				}
			],
			[
				"Lasting Ward",
				"Soul Ward lasts 4 s longer.",
				2,
				{"changes": {&"duration": Vector2(4, 0)}}
			],
			[
				"Ward of Names",
				"Soul Ward also heals 20% of max HP and gives +15% move speed.",
				2,
				{
					"changes": {&"cast_heal": Vector2(0.2, 0)},
					"buffs": {&"move_speed": Vector2(0, 0.15)}
				}
			],
		],
		&"mage":
		[
			["Arcane Mind", "+4 magic.", "star", {"mods": {&"magic": Vector2(4, 0)}}],
			[
				"Twin Bolts",
				"Basic attacks fire an extra bolt.",
				"bolt",
				{"specials": {&"extra_shots": 1.0}}
			],
			[
				"Warding",
				"+6 defense and +12 max HP.",
				"shield",
				{"mods": {&"defense": Vector2(6, 0), &"max_hp": Vector2(12, 0)}}
			],
			[
				"Echo Attunement",
				"Echo recharges 40% faster and costs 30% less mana.",
				"star",
				{"specials": {&"echo_efficiency": 0.4}}
			],
			[
				"Kindling",
				"Ember Bolt +2 damage.",
				0,
				{"changes": {&"pattern.damage": Vector2(2, 0)}}
			],
			[
				"Wide Flame",
				"Ember Bolt fires 3 bolts in a fan, but its cooldown is 25% longer.",
				0,
				{
					"changes":
					{
						&"pattern.count": Vector2(2, 0),
						&"pattern.spread_degrees": Vector2(24, 0),
						&"cooldown": Vector2(0, 0.25)
					}
				}
			],
			[
				"Short Steps",
				"Blink cooldown -20%.",
				1,
				{"changes": {&"cooldown": Vector2(0, -0.2)}}
			],
			[
				"Rift Burst",
				"Blink leaves a ring of 10 bolts where you land.",
				1,
				{"extra": _burst(10, 360.0, 130.0, 0.45, &"arcane")}
			],
			[
				"Deep Reserves",
				"+10 max MP and +40% mana regen.",
				"drop",
				{"mods": {&"max_mp": Vector2(10, 0)}, "specials": {&"mana_regen": 0.4}}
			],
			[
				"Turning Sky",
				"Arcane Storm fires 2 more rings.",
				2,
				{"changes": {&"pattern.waves": Vector2(2, 0)}}
			],
		],
		&"ranger":
		[
			["Keen Eye", "+8% crit chance.", "star", {"mods": {&"crit_chance": Vector2(0.08, 0)}}],
			[
				"Deadly Aim",
				"+40% crit damage.",
				"sword",
				{"mods": {&"crit_multiplier": Vector2(0.4, 0)}}
			],
			[
				"Split Shot",
				"Basic attacks fire 2 extra arrows.",
				"bolt",
				{"specials": {&"extra_shots": 2.0}}
			],
			[
				"Volley Master",
				"Charged volleys fire 2 extra arrows.",
				"bolt",
				{"specials": {&"extra_charged_shots": 2.0}}
			],
			[
				"Spring Heel",
				"Vault cooldown -20%.",
				1,
				{"changes": {&"cooldown": Vector2(0, -0.2)}}
			],
			[
				"Parting Volley",
				"Vault ends with a fan of 5 arrows.",
				1,
				{"extra": _burst(5, 50.0, 250.0, 0.55, &"arrow")}
			],
			[
				"Barbed Tips",
				"Piercing Shot +2 damage.",
				0,
				{"changes": {&"pattern.damage": Vector2(2, 0)}}
			],
			[
				"Triple Lance",
				"Piercing Shot fires 3 arrows in a narrow fan.",
				0,
				{
					"changes":
					{&"pattern.count": Vector2(2, 0), &"pattern.spread_degrees": Vector2(16, 0)}
				}
			],
			[
				"Storm Front",
				"Arrow Storm fires 1 more fan.",
				2,
				{"changes": {&"pattern.waves": Vector2(1, 0)}}
			],
			[
				"Endless Rain",
				"Arrow Storm cooldown -30%, and its arrows pierce 2 more foes.",
				2,
				{"changes": {&"cooldown": Vector2(0, -0.3), &"pattern.pierce": Vector2(2, 0)}}
			],
		],
		&"rogue":
		[
			["Keen Edge", "+10% crit chance.", "star", {"mods": {&"crit_chance": Vector2(0.1, 0)}}],
			[
				"Lethality",
				"+50% crit damage.",
				"sword",
				{"mods": {&"crit_multiplier": Vector2(0.5, 0)}}
			],
			["Quickness", "+10% move speed.", "boot", {"mods": {&"move_speed": Vector2(0, 0.1)}}],
			[
				"Flurry",
				"Basic stabs are 30% faster.",
				"sword",
				{"specials": {&"attack_speed": 0.3}}
			],
			[
				"Honed Knives",
				"Knife Fan +2 damage.",
				0,
				{"changes": {&"pattern.damage": Vector2(2, 0)}}
			],
			[
				"Storm of Knives",
				"Knife Fan throws a second ring.",
				0,
				{
					"changes":
					{
						&"pattern.waves": Vector2(1, 0),
						&"pattern.rotation_per_wave_degrees": Vector2(22.5, 0)
					}
				}
			],
			[
				"Thick Smoke",
				"Smoke Veil's speed lasts 3 s longer, and it heals 15% of max HP.",
				1,
				{"changes": {&"duration": Vector2(3, 0), &"cast_heal": Vector2(0.15, 0)}}
			],
			[
				"Unseen Edge",
				"Smoke Veil also gives +20% crit chance.",
				1,
				{"buffs": {&"crit_chance": Vector2(0.2, 0)}}
			],
			[
				"Red Focus",
				"Killer Instinct lasts 3 s longer.",
				2,
				{"changes": {&"duration": Vector2(3, 0)}}
			],
			[
				"Shadow Dance",
				"Untouchable 0.4 s longer after a shadowstep.",
				"ghost",
				{"specials": {&"dash_guard": 0.4}}
			],
		],
	}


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


func _mod(stat: StringName, flat: float, percent: float = 0.0) -> StatModifier:
	return StatModifier.create(stat, flat, percent)
