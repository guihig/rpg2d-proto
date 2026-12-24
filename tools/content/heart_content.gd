extends "res://tools/content/dungeon_content.gd"
## The Warden's Heart's own content for tools/build_content.gd: the Ashbound, the
## marrow pipers and the clutches that hatch cinder imps, its four bosses with
## their attack patterns (the Hollow Warden is the last), the war camp's
## quartermaster and Captain Isaura's quest. Items: heart_items.gd; the map:
## heart_layout.gd.
##
## Balance: the raid, tuned for levels 8-9 in rare and epic gear, once per
## in-game day. A lieutenant is meant to take about a minute, the Warden about a
## minute and a half with all three dead (+30% HP for each one left alive).

const LEVELS: Dictionary[StringName, int] = {
	&"ashbound": 8,
	&"marrow_piper": 8,
	&"ember_clutch": 8,
	&"cinder_maw": 8,
	&"ashen_vow": 8,
	&"marrow_choir": 8,
	&"hollow_warden": 9,
}
const SHOP: Array[StringName] = [&"health_potion", &"greater_potion", &"iron_ore", &"delvers_pack"]
## Atlas region of what grows on the ground in the Choir's fight.
const BONE_ART: Rect2 = Rect2(32, 1280, 32, 32)
const LAVA_TINT: Color = Color(1.0, 0.45, 0.1)


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Captain Isaura")


func build_enemies() -> void:
	var potions: LootTable = load("res://data/loot_tables/potions.tres")
	var gear: LootTable = load("res://data/loot_tables/gear_fine.tres")
	var loot: LootTable = LootTable.new()
	loot.nothing_weight = 15
	loot.entries = [
		_builder.call(&"_sub", potions, 3),
		_builder.call(&"_sub", gear, 2),
		_builder.call(&"_entry", &"spirit_shard", 1),
	]
	loot = _save(loot, "res://data/loot_tables/ashbound.tres")

	var ashbound: EnemyData = _enemy(&"ashbound", "Ashbound", 24, loot)
	ashbound.stats = _stats(
		{&"max_hp": 72, &"attack": 4, &"defense": 4, &"move_speed": 60.0, &"crit_multiplier": 1.5}
	)
	ashbound.gold_min = 5
	ashbound.gold_max = 11
	ashbound.aggro_range = 110.0
	ashbound.leash_range = 230.0
	ashbound.attack_range = 54.0
	ashbound.attack_cooldown = 1.4
	_store(ashbound)

	var piper: EnemyData = _enemy(&"marrow_piper", "Marrow Piper", 26, loot)
	piper.stats = _stats(
		{&"max_hp": 54, &"attack": 3, &"defense": 2, &"move_speed": 38.0, &"crit_multiplier": 1.5}
	)
	piper.gold_min = 5
	piper.gold_max = 11
	piper.aggro_range = 140.0
	piper.leash_range = 240.0
	piper.attack_range = 135.0
	piper.attack_cooldown = 1.8
	piper.preferred_distance = 95.0
	piper.patterns = [
		_pattern("piper_scale", {"count": 1, "waves": 6, "wave_delay": 0.13, "speed": 115.0}),
		_pattern(
			"piper_round",
			{
				"count": 6,
				"spread_degrees": 360.0,
				"waves": 3,
				"wave_delay": 0.22,
				"rotation_per_wave_degrees": 20.0,
				"speed": 66.0
			}
		),
	]
	_store(piper)

	var embers: LootTable = LootTable.new()
	embers.entries = [_builder.call(&"_sub", potions, 1)]
	var clutch: EnemyData = _enemy(
		&"ember_clutch",
		"Ember Clutch",
		20,
		_save(embers, "res://data/loot_tables/ember_clutch.tres")
	)
	clutch.stats = _stats({&"max_hp": 130, &"defense": 4, &"crit_multiplier": 1.5})
	clutch.gold_chance = 0.0
	clutch.aggro_range = 150.0
	_store(clutch)


func build_bosses() -> void:
	_maw()
	_vow()
	_choir()
	_warden()


## A raid boss: harder hits, better pay.
func _raid_boss(id: StringName, title: String, hp: int, defense: int, speed: float) -> BossData:
	var boss: BossData = _boss(id, title, hp, defense, speed)
	boss.stats.attack = 4
	boss.xp = 260
	boss.gold_min = 40
	boss.gold_max = 70
	return boss


## Dives (blinks) and comes up elsewhere; what it spits stays and burns.
func _maw() -> void:
	var boss: BossData = _raid_boss(&"cinder_maw", "The Cinder Maw", 7000, 4, 10.0)
	boss.phase_thresholds = [0.5]
	boss.phase_attacks = [
		PackedStringArray(["hazard", "fan", "blink", "ring", "fan"]),
		PackedStringArray(["blink", "hazard", "spiral", "blink", "fan", "hazard", "summon"]),
	]
	boss.phase_cooldowns = [1.2, 0.85]
	boss.phase_speed_bonus = [0.0, 0.0]
	boss.fan_pattern = _pattern(
		"maw_spit", {"count": 5, "spread_degrees": 44.0, "waves": 3, "speed": 112.0, "damage": 5}
	)
	boss.ring_pattern = _pattern(
		"maw_ring", {"count": 18, "spread_degrees": 360.0, "waves": 2, "speed": 68.0, "damage": 5}
	)
	boss.spiral_pattern = _pattern(
		"maw_spiral",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 14,
			"wave_delay": 0.1,
			"rotation_per_wave_degrees": 11.0,
			"speed": 76.0,
			"damage": 5
		}
	)
	boss.summon_scene = "res://src/entities/enemies/cinder_imp.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 5
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 5.0
	boss.hazard_damage = 5
	boss.hazard_spread = 74.0
	boss.hazard_tint = LAVA_TINT
	boss.blink_distance = 80.0
	_finish(boss)


## A duel: every blow is announced, and every one lands hard.
func _vow() -> void:
	var boss: BossData = _raid_boss(&"ashen_vow", "The Ashen Vow", 8500, 9, 52.0)
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["charge", "slam", "fan", "charge"]),
		PackedStringArray(["charge", "charge", "slam", "summon", "fan"]),
		PackedStringArray(["blink", "slam", "charge", "blink", "charge", "ring"]),
	]
	boss.phase_cooldowns = [1.15, 0.95, 0.7]
	boss.phase_speed_bonus = [0.0, 0.2, 0.45]
	boss.fan_pattern = _pattern(
		"vow_sweep", {"count": 9, "spread_degrees": 100.0, "speed": 105.0, "damage": 6}
	)
	boss.ring_pattern = _pattern(
		"vow_ring", {"count": 16, "spread_degrees": 360.0, "speed": 80.0, "damage": 6}
	)
	boss.slam_radius = 46.0
	boss.slam_damage = 10
	boss.slam_windup = 0.7
	boss.charge_speed = 270.0
	boss.charge_windup = 0.55
	boss.charge_time = 0.45
	boss.charge_damage = 9
	boss.summon_scene = "res://src/entities/enemies/ashbound.tscn"
	boss.summon_count = 1
	boss.max_adds = 1
	boss.blink_distance = 60.0
	_finish(boss)


## Fills the room with notes: find the gaps, and keep off the bones.
func _choir() -> void:
	var boss: BossData = _raid_boss(&"marrow_choir", "The Marrow Choir", 8500, 5, 20.0)
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "fan", "spiral", "fan"]),
		PackedStringArray(["spiral", "hazard", "ring", "summon", "fan"]),
		PackedStringArray(["spiral", "ring", "hazard", "spiral", "fan"]),
	]
	boss.phase_cooldowns = [1.1, 0.95, 0.75]
	boss.phase_speed_bonus = [0.0, 0.0, 0.3]
	boss.fan_pattern = _pattern(
		"choir_verse",
		{
			"count": 3,
			"spread_degrees": 20.0,
			"waves": 5,
			"wave_delay": 0.2,
			"speed": 108.0,
			"damage": 4
		}
	)
	boss.ring_pattern = _pattern(
		"choir_chord",
		{
			"count": 16,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.45,
			"rotation_per_wave_degrees": 11.25,
			"speed": 60.0,
			"damage": 4
		}
	)
	boss.spiral_pattern = _pattern(
		"choir_canon",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.14,
			"rotation_per_wave_degrees": 9.0,
			"speed": 66.0,
			"damage": 4
		}
	)
	boss.summon_scene = "res://src/entities/enemies/marrow_piper.tscn"
	boss.summon_count = 1
	boss.max_adds = 1
	boss.hazard_count = 5
	boss.hazard_radius = 20.0
	boss.hazard_lasts = 1.2
	boss.hazard_damage = 6
	boss.hazard_spread = 66.0
	boss.hazard_tint = Color(0.8, 0.7, 1.0)
	boss.hazard_region = BONE_ART
	_finish(boss)


func _warden() -> void:
	var boss: BossData = _raid_boss(&"hollow_warden", "The Hollow Warden", 11000, 6, 36.0)
	# The world map says when the raid is open again (WorldClock.is_locked).
	boss.lockout_id = &"warden_heart"
	boss.xp = 480
	boss.gold_min = 90
	boss.gold_max = 150
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "ring", "fan"]),
		PackedStringArray(["summon", "spiral", "slam", "hazard", "fan", "ring"]),
		PackedStringArray(["charge", "spiral", "hazard", "charge", "ring", "slam", "fan"]),
	]
	boss.phase_cooldowns = [1.3, 1.0, 0.75]
	boss.phase_speed_bonus = [0.0, 0.0, 0.6]
	boss.fan_pattern = _pattern(
		"warden_fan",
		{
			"count": 7,
			"spread_degrees": 70.0,
			"speed": 95.0,
			"damage": 5,
			"waves": 2,
			"wave_delay": 0.3,
			"windup": 0.0
		}
	)
	boss.ring_pattern = _pattern(
		"warden_ring",
		{
			"count": 16,
			"spread_degrees": 360.0,
			"speed": 60.0,
			"damage": 5,
			"waves": 3,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 11.25,
			"windup": 0.0
		}
	)
	boss.spiral_pattern = _pattern(
		"warden_spiral",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"speed": 70.0,
			"damage": 5,
			"waves": 14,
			"wave_delay": 0.1,
			"rotation_per_wave_degrees": 14.0,
			"windup": 0.0
		}
	)
	boss.slam_radius = 50.0
	boss.slam_damage = 10
	boss.slam_windup = 0.8
	boss.charge_speed = 230.0
	boss.charge_windup = 0.6
	boss.charge_time = 0.45
	boss.charge_damage = 9
	boss.summon_scene = "res://src/entities/enemies/ashbound.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 6
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.5
	boss.hazard_damage = 6
	boss.hazard_spread = 80.0
	boss.hazard_tint = Color(0.75, 0.45, 1.0)
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"heart_quartermaster",
		"The Last Wagon",
		"Sign for it. If you don't come back, I need to know what to write off.",
		SHOP,
		items
	)


func build_quests() -> void:
	var kill: QuestObjective.Kind = QuestObjective.Kind.KILL
	var vigil: QuestData = _quest(&"heart_1_vigil", "Three Chambers")
	vigil.objectives = [
		_builder.call(&"_objective", kill, &"cinder_maw", 1, "The Cinder Maw (north-west)"),
		_builder.call(&"_objective", kill, &"ashen_vow", 1, "The Ashen Vow (north-east)"),
		_builder.call(&"_objective", kill, &"marrow_choir", 1, "The Marrow Choir (south-east)"),
	]
	vigil.offer_lines = [
		"Forty of us came down here. You're looking at who's left.",
		"The Heart has three chambers, and something keeps each one beating.",
		"Stop any two and the Warden's gate gives. Stop all three, and it will be weak.",
		"Once a day it beats, and everything stands up again. So don't dawdle.",
	]
	vigil.reminder_lines = ["Maw north-west, Vow north-east, Choir south-east. Any order."]
	vigil.complete_lines = ["All three. I'll write it down, so somebody believes it."]
	vigil.reward_gold = 200
	vigil.reward_xp = 500
	vigil.reward_gear_rarity = ItemData.Rarity.EPIC
	_save(vigil, "res://data/quests/heart_1_vigil.tres")
