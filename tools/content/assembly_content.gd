extends "res://tools/content/dungeon_content.gd"
## The Assembly's own content for tools/build_content.gd: line hands, rivet gunners,
## inspectors, scrapmites and the parts bins they climb out of, its three bosses with their
## attack patterns, Penny Spanner's shop and Shift Captain Dorrit Hale's quests. Items:
## assembly_items.gd; the map: assembly_layout.gd.
##
## Balance: the Brass Reach's first dungeon, for levels 33-34 in tier 5 gear.

const LEVELS: Dictionary[StringName, int] = {
	&"line_hand": 33,
	&"rivet_gunner": 33,
	&"inspector": 33,
	&"scrapmite": 33,
	&"parts_bin": 33,
	&"mother_press": 33,
	&"the_timekeeper": 33,
	&"the_prototype": 34,
}
const SHOP: Array[StringName] = [&"steam_tonic", &"boiler_draught", &"wickwater"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"line_hand":
	[
		"Line Hand",
		108,
		{&"attack": 54, &"defense": 31, &"move_speed": 45.0},
		{
			"steady": true,
			"aggro_range": 118.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.45
		},
		[44, 80, 0.55],
		[12, {&"cogwork": 2, &"galvan_ore": 1}],
	],
	&"rivet_gunner":
	[
		"Rivet Gunner",
		96,
		{&"attack": 21, &"defense": 15, &"move_speed": 50.0},
		{
			"aggro_range": 168.0,
			"leash_range": 263.0,
			"attack_range": 155.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 108.0
		},
		[44, 80, 0.65],
		[13, {&"cogwork": 1, &"obdurite_ore": 1}],
	],
	&"inspector":
	[
		"Inspector",
		100,
		{&"attack": 20, &"defense": 14, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 255.0,
			"attack_range": 147.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[46, 82, 0.6],
		[11, {&"mainspring": 1, &"oilthistle": 1}],
	],
	&"scrapmite":
	[
		"Scrapmite",
		66,
		{&"attack": 41, &"defense": 16, &"move_speed": 86.0},
		{"aggro_range": 136.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[12, 28, 0.3],
		[18, {&"cogwork": 1}],
	],
	&"parts_bin":
	[
		"Parts Bin",
		92,
		{&"defense": 17},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"cogwork": 2, &"mainspring": 1}],
	],
}
const OIL_TINT: Color = Color(0.7, 0.55, 1.0)
const RIVET_TINT: Color = Color(1.0, 0.5, 0.3)
## Atlas regions of the oil and the hot rivets that land on the floor.
const OIL_ART: Rect2 = Rect2(64, 7744, 32, 32)
const RIVET_ART: Rect2 = Rect2(96, 7744, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"assembly_1_bins":
	[
		"Sort It Out",
		[],
		[
			[KILL, &"parts_bin", 4, "Parts bins tipped over"],
			[KILL, &"scrapmite", 10, "Scrapmites put back"]
		],
		[
			"The line's short of brass, so it's taking whatever it finds. Spanners. Kettles. Us.",
			"The bins on the floor have started building little ones of their own. Scrapmites.",
			"Tip four bins and stamp on ten of what climbs out, and we can get to the switches.",
		],
		[
			"There are bins all over the Sorting Floor, west, and down the Long Line.",
		],
		[
			"Ten. Tick counted. Tick counts everything. Thank you; I'll put the kettle on.",
		],
		1600,
		5600,
		ItemData.Rarity.RARE,
	],
	&"assembly_2_two":
	[
		"Management",
		[&"assembly_1_bins"],
		[
			[KILL, &"mother_press", 1, "Mother Press (north-west)"],
			[KILL, &"the_timekeeper", 1, "The Timekeeper (north-east)"]
		],
		[
			"Two of them run the floor. Mother Press makes the parts: she'll make one out of you.",
			"The Timekeeper keeps the shifts, and nobody has clocked off in sixty years.",
			"Stop either one and the test floor door opens. Stop both and I'll buy you a pie.",
		],
		[
			"The Press Room is up past the Sorting Floor; the Time Office past the Drawing Office.",
		],
		[
			"I felt the floor stop shaking. First time since I was a girl. Here, have your pie.",
		],
		2100,
		7400,
		ItemData.Rarity.EPIC,
	],
	&"assembly_3_proto":
	[
		"Number One",
		[&"assembly_2_two"],
		[[KILL, &"the_prototype", 1, "The Prototype stopped"]],
		[
			"Behind the test floor is the First Bench. The Makers' first machine is on it.",
			"They never finished it. It's been finishing itself, with the line, with the city.",
			"It wants to stand up. If it stands up, I don't think the Reach stays standing.",
		],
		[
			"Through the test floor door, south. Don't let it pick you up. It's short of parts.",
		],
		[
			"It's stopped. It's... smaller than I thought. Lying there, it looks like it's sleeping.",
			"Take this. It came off the bench. Somebody ought to have it who will finish things.",
		],
		2900,
		9800,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Shift Captain Dorrit Hale")


func build_enemies() -> void:
	_pattern(
		"rivet_volley",
		{
			"count": 3,
			"spread_degrees": 22.0,
			"waves": 2,
			"wave_delay": 0.2,
			"speed": 170.0,
			"damage": 17,
			"windup": 0.45
		}
	)
	_pattern(
		"inspector_flash",
		{
			"count": 3,
			"spread_degrees": 30.0,
			"waves": 2,
			"wave_delay": 0.24,
			"speed": 134.0,
			"damage": 17
		}
	)
	_pattern(
		"inspector_stamp",
		{
			"count": 12,
			"spread_degrees": 360.0,
			"waves": 5,
			"wave_delay": 0.34,
			"rotation_per_wave_degrees": 15.0,
			"speed": 80.0,
			"damage": 19
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id], 5)


func build_bosses() -> void:
	_press()
	_timekeeper()
	_prototype()


## The great press that stamped out every plate in the Reach. She has run out of brass.
func _press() -> void:
	var boss: BossData = _tier_5_boss(&"mother_press", "Mother Press", 76000, 26, 26.0)
	boss.stats.attack = 13
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["slam", "ring", "hazard"]),
		PackedStringArray(["fan", "slam", "hazard", "ring", "spiral"]),
		PackedStringArray(["hazard", "slam", "spiral", "ring", "fan", "charge"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3]
	boss.fan_pattern = _pattern(
		"press_offcuts",
		{
			"count": 5,
			"spread_degrees": 50.0,
			"waves": 3,
			"wave_delay": 0.26,
			"speed": 132.0,
			"damage": 17
		}
	)
	boss.ring_pattern = _pattern(
		"press_stamp",
		{
			"count": 22,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.46,
			"rotation_per_wave_degrees": 8.0,
			"speed": 74.0,
			"damage": 17
		}
	)
	boss.spiral_pattern = _pattern(
		"press_flywheel",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 18,
			"wave_delay": 0.11,
			"rotation_per_wave_degrees": 15.0,
			"speed": 80.0,
			"damage": 17
		}
	)
	boss.slam_radius = 62.0
	boss.slam_damage = 44
	boss.slam_windup = 0.9
	boss.charge_speed = 230.0
	boss.charge_windup = 0.75
	boss.charge_time = 0.5
	boss.charge_damage = 40
	boss.hazard_count = 5
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 2.4
	boss.hazard_slow = 0.4
	boss.hazard_damage = 21
	boss.hazard_spread = 84.0
	boss.hazard_tint = OIL_TINT
	boss.hazard_region = OIL_ART
	_finish(boss)


## The punch clock, grown arms. Every shift starts when he says, and he has not said stop.
func _timekeeper() -> void:
	var boss: BossData = _tier_5_boss(&"the_timekeeper", "The Timekeeper", 70000, 20, 44.0)
	boss.stats.attack = 13
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "spiral", "ring"]),
		PackedStringArray(["spiral", "fan", "hazard", "ring", "fan"]),
		PackedStringArray(["fan", "spiral", "hazard", "charge", "ring", "spiral"]),
	]
	boss.phase_cooldowns = [1.3, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"timekeeper_ticks",
		{
			"count": 7,
			"spread_degrees": 72.0,
			"waves": 3,
			"wave_delay": 0.24,
			"speed": 138.0,
			"damage": 17
		}
	)
	boss.ring_pattern = _pattern(
		"timekeeper_chime",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 9.0,
			"speed": 86.0,
			"damage": 17
		}
	)
	boss.spiral_pattern = _pattern(
		"timekeeper_hands",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 86.0,
			"damage": 16
		}
	)
	boss.slam_radius = 48.0
	boss.slam_damage = 38
	boss.charge_speed = 300.0
	boss.charge_windup = 0.6
	boss.charge_time = 0.45
	boss.charge_damage = 38
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.6
	boss.hazard_damage = 21
	boss.hazard_spread = 80.0
	boss.hazard_tint = RIVET_TINT
	boss.hazard_region = RIVET_ART
	_finish(boss)


## The first machine the Makers built, never finished. It has been finishing itself out of
## the line, and out of the city, for sixty years.
func _prototype() -> void:
	var boss: BossData = _tier_5_boss(&"the_prototype", "The Prototype", 84000, 24, 32.0)
	boss.stats.attack = 12
	boss.gold_min = 700
	boss.gold_max = 1000
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "ring"]),
		PackedStringArray(["summon", "spiral", "hazard", "ring", "slam"]),
		PackedStringArray(["hazard", "spiral", "charge", "ring", "summon", "fan", "slam"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"proto_sparks",
		{
			"count": 7,
			"spread_degrees": 70.0,
			"waves": 3,
			"wave_delay": 0.3,
			"speed": 118.0,
			"damage": 16
		}
	)
	boss.ring_pattern = _pattern(
		"proto_cogs",
		{
			"count": 24,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.46,
			"rotation_per_wave_degrees": 7.5,
			"speed": 72.0,
			"damage": 16
		}
	)
	boss.spiral_pattern = _pattern(
		"proto_steam",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 80.0,
			"damage": 16
		}
	)
	boss.slam_radius = 60.0
	boss.slam_damage = 40
	boss.slam_windup = 0.9
	boss.charge_speed = 240.0
	boss.charge_windup = 0.75
	boss.charge_time = 0.5
	boss.charge_damage = 36
	boss.summon_scene = "res://src/entities/enemies/scrapmite.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 2.0
	boss.hazard_slow = 0.25
	boss.hazard_damage = 21
	boss.hazard_spread = 84.0
	boss.hazard_tint = OIL_TINT
	boss.hazard_region = OIL_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"assembly_trader",
		"Spanner's Spares",
		"Nuts, bolts, tonics and tea. Nothing is new and everything works; that is the promise.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 5)
