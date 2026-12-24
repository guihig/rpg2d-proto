extends RefCounted
## The six classes' active skills (keys 1–3) for tools/build_content.gd:
## data/skills/<id>.tres, three per class, unlocking at levels 1, 3 and 5, and
## each class's interrupt (F, from level 1, no mana).
## Icons sit in the atlas at cols 12–15 from row 4, in this order, the interrupts
## last (assets/_source/art/skills.txt). Calls back into the builder for _icon/_save.

const UNLOCKS: Array[int] = [1, 3, 5]
const ICON_COL: int = 12
const ICON_ROW: int = 4

var _builder: Object
var _by_class: Dictionary = {}
var _interrupts: Dictionary[StringName, SkillData] = {}


func _init(builder: Object) -> void:
	_builder = builder
	var index: int = 0
	var all_defs: Dictionary = _defs()
	for class_id: StringName in all_defs:
		var skills: Array[SkillData] = []
		var defs: Array = all_defs[class_id]
		for i: int in defs.size():
			skills.append(_skill(defs[i], UNLOCKS[i], index))
			index += 1
		_by_class[class_id] = skills
	for def: Dictionary in _interrupt_defs():
		var class_id: StringName = def.class_id
		def.erase("class_id")
		def["kind"] = SkillData.Kind.INTERRUPT
		_interrupts[class_id] = _skill(def, 1, index)
		index += 1


func for_class(class_id: StringName) -> Array[SkillData]:
	var skills: Array[SkillData] = []
	skills.assign(_by_class.get(class_id, []))
	return skills


func interrupt_for(class_id: StringName) -> SkillData:
	return _interrupts[class_id]


## Each class breaks casts its own way (SkillData.Means). The warrior stuns, up
## close; the mage and the rogue just do it; the summoner spends a bound spirit,
## so it is ready often; the hound has to get there; the treant has to be up and
## near, and reaches any caster around it.
func _interrupt_defs() -> Array[Dictionary]:
	return [
		{
			"class_id": &"warrior",
			"id": &"shield_bash",
			"display_name": "Shield Bash",
			"description":
			"Stun a foe for 2.5 s, casting or not. Broken spells stay locked for 4 s.",
			"means": SkillData.Means.STUN,
			"stun_time": 2.5,
			"cooldown": 10.0,
			"reach": 44.0,
			"lock_time": 4.0,
			"power": 1.5,
			"color": Color("ffcd75"),
		},
		{
			"class_id": &"ranger",
			"id": &"hounds_leap",
			"display_name": "Hound's Leap",
			"description": "Your hound leaps at a caster: no spells for 4 s. It must be alive.",
			"means": SkillData.Means.HOUND,
			"pet_name": "Your hound",
			"pet_health": 24,
			"pet_health_per_level": 9,
			"pet_rest": 15.0,
			"cooldown": 12.0,
			"reach": 170.0,
			"lock_time": 4.0,
			"power": 1.0,
			"color": Color("d8f08a"),
		},
		{
			"class_id": &"mage",
			"id": &"spellbreak",
			"display_name": "Spellbreak",
			"description": "Shatter a spell as it forms. No spells for 6 seconds.",
			"cooldown": 16.0,
			"reach": 170.0,
			"lock_time": 6.0,
			"power": 0.5,
			"color": Color("c3a6ff"),
		},
		{
			"class_id": &"rogue",
			"id": &"throat_jab",
			"display_name": "Throat Jab",
			"description": "Step in and strike with the hilt. No spells for 3 seconds.",
			"cooldown": 8.0,
			"reach": 56.0,
			"distance": 40.0,
			"guard_time": 0.15,
			"lock_time": 3.0,
			"power": 1.0,
			"color": Color("dfe6ff"),
		},
		{
			"class_id": &"summoner",
			"id": &"spirit_snare",
			"display_name": "Spirit Snare",
			"description":
			"Spend a bound spirit to silence a caster for 5 s. None bound, no snare.",
			"means": SkillData.Means.SPIRIT,
			"cooldown": 8.0,
			"reach": 160.0,
			"lock_time": 5.0,
			"power": 1.0,
			"color": Color("8ff7d8"),
		},
		{
			"class_id": &"druid",
			"id": &"rootbind",
			"display_name": "Rootbind",
			"description":
			"Raise a treant (8 mana, 45 s). While it stands, its roots silence for 4 s.",
			"means": SkillData.Means.TREANT,
			"pet_name": "The treant",
			"pet_health": 40,
			"pet_health_per_level": 14,
			"pet_rest": 10.0,
			"call_cost": 8,
			"duration": 45.0,
			"cooldown": 10.0,
			"reach": 130.0,
			"lock_time": 4.0,
			"power": 1.0,
			"color": Color("9be564"),
		},
	]


func _skill(def: Dictionary, unlock: int, index: int) -> SkillData:
	var skill: SkillData = SkillData.new()
	skill.unlock_level = unlock
	skill.icon = _builder._icon(ICON_COL + index % 4, ICON_ROW + int(index / 4.0))
	for key: String in def:
		if key == "pattern":
			var pattern: BulletPattern = BulletPattern.new()
			pattern.windup = 0.0
			for field: String in def[key]:
				pattern.set(field, def[key][field])
			skill.pattern = pattern
		elif key == "buffs":
			var buffs: Dictionary[StringName, Vector2] = {}
			buffs.assign(def[key])
			skill.buffs = buffs
		else:
			skill.set(key, def[key])
	return _builder._save(skill, "res://data/skills/%s.tres" % skill.id)


func _defs() -> Dictionary:
	var k: Dictionary = {
		"burst": SkillData.Kind.BURST,
		"dash": SkillData.Kind.DASH,
		"blink": SkillData.Kind.BLINK,
		"buff": SkillData.Kind.BUFF,
		"heal": SkillData.Kind.HEAL,
		"summon": SkillData.Kind.SUMMON,
	}
	return {
		&"warrior": _warrior(k),
		&"ranger": _ranger(k),
		&"mage": _mage(k),
		&"rogue": _rogue(k),
		&"summoner": _summoner(k),
		&"druid": _druid(k),
	}


func _warrior(k: Dictionary) -> Array:
	return [
		{
			"id": &"shield_rush",
			"display_name": "Shield Rush",
			"description": "Charge forward, striking everything in your path.",
			"kind": k.dash,
			"cooldown": 5.0,
			"distance": 72.0,
			"power": 2.0,
			"guard_time": 0.22,
			"color": Color("ffcd75"),
		},
		{
			"id": &"quake",
			"display_name": "Quake",
			"description": "Slam the ground: a ring of stone shards bursts around you.",
			"kind": k.burst,
			"cooldown": 8.0,
			"color": Color("c9a37a"),
			"pattern":
			{
				"look": &"stone",
				"count": 12,
				"spread_degrees": 360.0,
				"speed": 140.0,
				"damage": 3,
				"lifetime": 0.32,
				"pierce": 3,
			},
		},
		{
			"id": &"battle_cry",
			"display_name": "Battle Cry",
			"description": "+40% attack and +3 defense for 8 seconds.",
			"kind": k.buff,
			"cooldown": 22.0,
			"duration": 8.0,
			"buffs": {&"attack": Vector2(0, 0.4), &"defense": Vector2(3, 0)},
			"color": Color("ff8f5a"),
		},
	]


func _ranger(k: Dictionary) -> Array:
	return [
		{
			"id": &"piercing_shot",
			"display_name": "Piercing Shot",
			"description": "A heavy arrow that flies through a whole line of foes.",
			"kind": k.burst,
			"cooldown": 3.0,
			"mana_cost": 2,
			"color": Color("d8f08a"),
			"pattern":
			{"look": &"arrow", "speed": 330.0, "damage": 4, "lifetime": 0.6, "pierce": 5},
		},
		{
			"id": &"vault",
			"display_name": "Vault",
			"description": "Leap back out of reach, untouchable while airborne.",
			"kind": k.dash,
			"cooldown": 6.0,
			"distance": -80.0,
			"guard_time": 0.35,
			"color": Color("9be564"),
		},
		{
			"id": &"arrow_storm",
			"display_name": "Arrow Storm",
			"description": "Three quick fans of arrows.",
			"kind": k.burst,
			"cooldown": 12.0,
			"mana_cost": 6,
			"color": Color("ffd23f"),
			"pattern":
			{
				"look": &"arrow",
				"count": 7,
				"spread_degrees": 60.0,
				"speed": 260.0,
				"damage": 2,
				"lifetime": 0.55,
				"pierce": 1,
				"waves": 3,
				"wave_delay": 0.12,
			},
		},
	]


func _mage(k: Dictionary) -> Array:
	return [
		{
			"id": &"ember_bolt",
			"display_name": "Ember Bolt",
			"description": "A slow, burning bolt that hits hard and passes through.",
			"kind": k.burst,
			"cooldown": 2.5,
			"mana_cost": 4,
			"color": Color("ff8f5a"),
			"pattern":
			{"look": &"ember", "speed": 150.0, "damage": 6, "lifetime": 1.0, "pierce": 2},
		},
		{
			"id": &"blink",
			"display_name": "Blink",
			"description": "Vanish and reappear a few steps ahead.",
			"kind": k.blink,
			"cooldown": 6.0,
			"mana_cost": 4,
			"distance": 72.0,
			"guard_time": 0.3,
			"color": Color("c3a6ff"),
		},
		{
			"id": &"arcane_storm",
			"display_name": "Arcane Storm",
			"description": "Four turning rings of arcane bolts.",
			"kind": k.burst,
			"cooldown": 14.0,
			"mana_cost": 10,
			"color": Color("8fb8ff"),
			"pattern":
			{
				"look": &"arcane",
				"count": 10,
				"spread_degrees": 360.0,
				"speed": 110.0,
				"damage": 2,
				"lifetime": 0.7,
				"waves": 4,
				"wave_delay": 0.15,
				"rotation_per_wave_degrees": 18.0,
			},
		},
	]


func _rogue(k: Dictionary) -> Array:
	return [
		{
			"id": &"knife_fan",
			"display_name": "Knife Fan",
			"description": "Throw knives in every direction.",
			"kind": k.burst,
			"cooldown": 4.0,
			"color": Color("dfe6ff"),
			"pattern":
			{
				"look": &"knife",
				"count": 8,
				"spread_degrees": 360.0,
				"speed": 210.0,
				"damage": 2,
				"lifetime": 0.3,
				"pierce": 1,
			},
		},
		{
			"id": &"smoke_veil",
			"display_name": "Smoke Veil",
			"description": "Untouchable for a second, then +30% speed for 4 seconds.",
			"kind": k.buff,
			"cooldown": 14.0,
			"duration": 4.0,
			"guard_time": 1.0,
			"buffs": {&"move_speed": Vector2(0, 0.3)},
			"color": Color(0.55, 0.5, 0.8),
		},
		{
			"id": &"killer_instinct",
			"display_name": "Killer Instinct",
			"description": "+40% crit chance and harder crits for 6 seconds.",
			"kind": k.buff,
			"cooldown": 20.0,
			"duration": 6.0,
			"buffs": {&"crit_chance": Vector2(0.4, 0), &"crit_multiplier": Vector2(0.5, 0)},
			"color": Color("e0584a"),
		},
	]


func _summoner(k: Dictionary) -> Array:
	return [
		{
			"id": &"spirit_lash",
			"display_name": "Spirit Lash",
			"description": "Three spirit bolts in a fan.",
			"kind": k.burst,
			"cooldown": 2.5,
			"mana_cost": 3,
			"color": Color("c3a6ff"),
			"pattern":
			{
				"look": &"spirit",
				"count": 3,
				"spread_degrees": 24.0,
				"speed": 190.0,
				"damage": 2,
				"lifetime": 0.6,
			},
		},
		{
			"id": &"call_the_pack",
			"display_name": "Call the Pack",
			"description": "Bind two spirits at once.",
			"kind": k.summon,
			"cooldown": 18.0,
			"mana_cost": 12,
			"amount": 2,
			"color": Color("c3a6ff"),
		},
		{
			"id": &"soul_ward",
			"display_name": "Soul Ward",
			"description": "+4 defense and +25% magic for 10 seconds.",
			"kind": k.buff,
			"cooldown": 20.0,
			"mana_cost": 8,
			"duration": 10.0,
			"guard_time": 0.6,
			"buffs": {&"defense": Vector2(4, 0), &"magic": Vector2(0, 0.25)},
			"color": Color("8ff7d8"),
		},
	]


func _druid(k: Dictionary) -> Array:
	return [
		{
			"id": &"bramble_ring",
			"display_name": "Bramble Ring",
			"description": "A slow ring of thorns that tears through crowds.",
			"kind": k.burst,
			"cooldown": 6.0,
			"mana_cost": 4,
			"color": Color("9be564"),
			"pattern":
			{
				"look": &"leaf",
				"count": 14,
				"spread_degrees": 360.0,
				"speed": 90.0,
				"damage": 2,
				"lifetime": 0.8,
				"pierce": 2,
			},
		},
		{
			"id": &"rejuvenate",
			"display_name": "Rejuvenate",
			"description": "Heal 8 plus twice your magic.",
			"kind": k.heal,
			"cooldown": 14.0,
			"mana_cost": 6,
			"amount": 8,
			"power": 2.0,
			"color": Color("9be564"),
		},
		{
			"id": &"barkskin",
			"display_name": "Barkskin",
			"description": "+5 defense and +20% magic for 10 seconds.",
			"kind": k.buff,
			"cooldown": 24.0,
			"mana_cost": 6,
			"duration": 10.0,
			"buffs": {&"defense": Vector2(5, 0), &"magic": Vector2(0, 0.2)},
			"color": Color("c9a37a"),
		},
	]
