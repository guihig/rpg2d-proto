extends "res://tools/content/dungeon_content.gd"
## The Beating Dark's own content for tools/build_content.gd: valve wardens, clot slingers,
## pulse singers, clotmites and the bleeding veins they come out of, its four bosses with
## their attack patterns, the Pulsehold's shop and Pulsekeeper Odile Thrum's quests. Items:
## dark_items.gd; the map: dark_layout.gd.
##
## Balance: the raid of tier 5, for levels 39-40, a step past Behind the Eye. The Stowaway
## holds Giantsfall's legendaries.

const LEVELS: Dictionary[StringName, int] = {
	&"valve_warden": 39,
	&"clot_slinger": 39,
	&"pulse_singer": 39,
	&"clotmite": 39,
	&"bleeding_vein": 39,
	&"the_valve": 39,
	&"the_murmur": 39,
	&"clot_king": 39,
	&"the_stowaway": 40,
}
const SHOP: Array[StringName] = [&"marrow_tonic", &"heartbeat_draught", &"boiler_draught"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"valve_warden":
	[
		"Valve Warden",
		104,
		{&"attack": 63, &"defense": 35, &"move_speed": 45.0},
		{
			"steady": true,
			"aggro_range": 118.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.45
		},
		[42, 76, 0.55],
		[12, {&"giant_bone": 2, &"skyiron_ore": 1}],
	],
	&"clot_slinger":
	[
		"Clot Slinger",
		92,
		{&"attack": 24, &"defense": 17, &"move_speed": 50.0},
		{
			"aggro_range": 168.0,
			"leash_range": 263.0,
			"attack_range": 155.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 108.0
		},
		[42, 76, 0.65],
		[13, {&"giant_marrow": 1, &"giant_bone": 1}],
	],
	&"pulse_singer":
	[
		"Pulse Singer",
		96,
		{&"attack": 23, &"defense": 16, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 255.0,
			"attack_range": 147.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[44, 78, 0.6],
		[11, {&"browmoss": 2, &"giant_marrow": 1}],
	],
	&"clotmite":
	[
		"Clotmite",
		64,
		{&"attack": 47, &"defense": 18, &"move_speed": 86.0},
		{"aggro_range": 136.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[12, 26, 0.3],
		[18, {&"giant_bone": 1}],
	],
	&"bleeding_vein":
	[
		"Bleeding Vein",
		88,
		{&"defense": 18},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"giant_marrow": 2, &"skyiron_ore": 1}],
	],
}
const JET_TINT: Color = Color(1.0, 0.45, 0.45)
const MURMUR_TINT: Color = Color(0.85, 0.6, 0.9)
const CLOT_TINT: Color = Color(0.55, 0.12, 0.2)
const SKY_TINT: Color = Color(0.55, 0.75, 1.0)
## Atlas regions of the clotted blood and the spilled sky that land on the floor.
const CLOT_ART: Rect2 = Rect2(128, 5840, 32, 32)
const SKY_ART: Rect2 = Rect2(160, 5840, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"dark_1_veins":
	[
		"Stop the Bleeding",
		[],
		[
			[KILL, &"bleeding_vein", 4, "Bleeding veins tied off"],
			[KILL, &"clotmite", 10, "Clotmites cleared"]
		],
		[
			"Feel that? Every beat. We've lived in it so long we stand in time with it without trying.",
			"But the veins have started to bleed into the chambers, and the clots crawl out of them.",
			"Tie off four of the veins and clear ten clotmites, and the beat will come back even.",
		],
		[
			"The veins open in the Left Chamber, the Right Chamber, the Bloodways and the Drum.",
		],
		[
			"Even again. Listen. Ba-dum. You never forget it once you've heard it right.",
		],
		2400,
		8200,
		ItemData.Rarity.EPIC,
	],
	&"dark_2_three":
	[
		"Out of Rhythm",
		[&"dark_1_veins"],
		[
			[KILL, &"the_valve", 1, "The Valve (north-west)"],
			[KILL, &"the_murmur", 1, "The Murmur (north-east)"],
			[KILL, &"clot_king", 1, "The Clot King (east)"]
		],
		[
			"Three things keep us from the top chamber. The Valve, which opens when it likes.",
			"The Murmur, which walks about saying the beat wrong. The Clot King, in its vein.",
			"Two of them gone and the Heartstrings let you up. There's someone up there. Driving.",
		],
		[
			"The Valve is past the Left Chamber; the Murmur walks the Outer Wall.",
			"The Clot King sits in the Blocked Vein, east of the Bloodways.",
		],
		[
			"The strings went slack. I felt it in my teeth. Go on up, if you're going.",
		],
		3000,
		10800,
		ItemData.Rarity.EPIC,
	],
	&"dark_3_stowaway":
	[
		"The Passenger",
		[&"dark_2_three"],
		[[KILL, &"the_stowaway", 1, "The Stowaway"]],
		[
			"It came down with the giant. In it. It's been keeping the heart going so it had a ride.",
			"The giant's been dead three hundred years and its heart's still beating. That's why.",
			"Let the heart stop. We'll be all right. It's earned a rest, and so have we.",
		],
		[
			"Up the Heartstrings to the Top of the Heart. Mind the sky. It leaks.",
		],
		[
			"It's quiet. I've never heard quiet. It's very loud.",
			"This was in its hands. It was holding on to it like a ticket.",
		],
		4000,
		14000,
		ItemData.Rarity.LEGENDARY,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Pulsekeeper Odile Thrum")


func build_enemies() -> void:
	_pattern(
		"slinger_clots",
		{
			"count": 3,
			"spread_degrees": 24.0,
			"waves": 2,
			"wave_delay": 0.2,
			"speed": 166.0,
			"damage": 16,
			"windup": 0.45
		}
	)
	_pattern(
		"singer_hum",
		{
			"count": 3,
			"spread_degrees": 30.0,
			"waves": 2,
			"wave_delay": 0.24,
			"speed": 132.0,
			"damage": 16
		}
	)
	_pattern(
		"singer_lull",
		{
			"count": 12,
			"spread_degrees": 360.0,
			"waves": 5,
			"wave_delay": 0.34,
			"rotation_per_wave_degrees": 15.0,
			"speed": 80.0,
			"damage": 18
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id], 4)


func build_bosses() -> void:
	_valve()
	_murmur()
	_clot()
	_stowaway()


## The great valve between the chambers: four flaps of gristle as tall as a house. It opens,
## and everything goes through; it slams, and nothing does.
func _valve() -> void:
	var boss: BossData = _tier_5_boss(&"the_valve", "The Valve", 88000, 24, 30.0)
	boss.stats.attack = 13
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "slam", "hazard"]),
		PackedStringArray(["fan", "ring", "hazard", "slam", "spiral"]),
		PackedStringArray(["hazard", "spiral", "ring", "slam", "fan", "charge"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3]
	boss.fan_pattern = _pattern(
		"valve_flaps",
		{
			"count": 5,
			"spread_degrees": 50.0,
			"waves": 3,
			"wave_delay": 0.26,
			"speed": 130.0,
			"damage": 16
		}
	)
	boss.ring_pattern = _pattern(
		"valve_jet",
		{
			"count": 22,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.46,
			"rotation_per_wave_degrees": 8.0,
			"speed": 72.0,
			"damage": 16
		}
	)
	boss.spiral_pattern = _pattern(
		"valve_churn",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 18,
			"wave_delay": 0.11,
			"rotation_per_wave_degrees": 15.0,
			"speed": 80.0,
			"damage": 16
		}
	)
	boss.slam_radius = 56.0
	boss.slam_damage = 40
	boss.slam_windup = 0.85
	boss.charge_speed = 250.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.5
	boss.charge_damage = 38
	boss.hazard_count = 5
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 2.4
	boss.hazard_slow = 0.4
	boss.hazard_damage = 20
	boss.hazard_spread = 84.0
	boss.hazard_tint = JET_TINT
	boss.hazard_region = SKY_ART
	_finish(boss)


## The heart's murmur: a skip in the beat that learned to talk. It walks the chambers whispering
## the wrong rhythm, and the heart half listens.
func _murmur() -> void:
	var boss: BossData = _tier_5_boss(&"the_murmur", "The Murmur", 83000, 20, 44.0)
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
		"murmur_whisper",
		{
			"count": 7,
			"spread_degrees": 72.0,
			"waves": 3,
			"wave_delay": 0.24,
			"speed": 136.0,
			"damage": 16
		}
	)
	boss.ring_pattern = _pattern(
		"murmur_skip",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 9.0,
			"speed": 84.0,
			"damage": 16
		}
	)
	boss.spiral_pattern = _pattern(
		"murmur_rounds",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 84.0,
			"damage": 15
		}
	)
	boss.slam_radius = 48.0
	boss.slam_damage = 36
	boss.charge_speed = 300.0
	boss.charge_windup = 0.6
	boss.charge_time = 0.45
	boss.charge_damage = 36
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.6
	boss.hazard_damage = 20
	boss.hazard_spread = 80.0
	boss.hazard_tint = MURMUR_TINT
	boss.hazard_region = CLOT_ART
	_finish(boss)


## A clot that grew a crown: everything that ever stuck in the giant's blood, rolled into one
## and ruling the vein it blocks. Its children come off it in lumps.
func _clot() -> void:
	var boss: BossData = _tier_5_boss(&"clot_king", "The Clot King", 78000, 18, 40.0)
	boss.stats.attack = 12
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["charge", "fan", "slam"]),
		PackedStringArray(["charge", "hazard", "summon", "charge", "slam"]),
		PackedStringArray(["charge", "hazard", "fan", "charge", "ring", "summon", "slam"]),
	]
	boss.phase_cooldowns = [1.3, 1.1, 0.95]
	boss.phase_speed_bonus = [0.0, 0.25, 0.5]
	boss.fan_pattern = _pattern(
		"clot_reach",
		{
			"count": 5,
			"spread_degrees": 46.0,
			"waves": 3,
			"wave_delay": 0.2,
			"speed": 154.0,
			"damage": 16
		}
	)
	boss.ring_pattern = _pattern(
		"clot_burst",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 2,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 10.0,
			"speed": 96.0,
			"damage": 16
		}
	)
	boss.slam_radius = 46.0
	boss.slam_damage = 34
	boss.slam_windup = 0.7
	boss.charge_speed = 300.0
	boss.charge_windup = 0.65
	boss.charge_time = 0.5
	boss.charge_damage = 34
	boss.summon_scene = "res://src/entities/enemies/clotmite.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 4
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 2.0
	boss.hazard_slow = 0.35
	boss.hazard_damage = 20
	boss.hazard_spread = 70.0
	boss.hazard_tint = CLOT_TINT
	boss.hazard_region = CLOT_ART
	_finish(boss)


## Whatever rode down from the sky inside the giant. It has been working the heart ever since,
## to keep its ride alive; the beat is its. It would like to go home.
func _stowaway() -> void:
	var boss: BossData = _tier_5_boss(&"the_stowaway", "The Stowaway", 96000, 24, 26.0)
	boss.stats.attack = 13
	boss.lockout_id = &"the_stowaway"
	boss.xp = 4600
	boss.gold_min = 1000
	boss.gold_max = 1500
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "fan", "hazard", "slam"]),
		PackedStringArray(["summon", "spiral", "hazard", "ring", "slam"]),
		PackedStringArray(["hazard", "spiral", "ring", "charge", "summon", "fan", "slam"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.15, 0.35]
	boss.fan_pattern = _pattern(
		"stowaway_tongues",
		{
			"count": 7,
			"spread_degrees": 70.0,
			"waves": 3,
			"wave_delay": 0.3,
			"speed": 116.0,
			"damage": 15
		}
	)
	boss.ring_pattern = _pattern(
		"stowaway_flare",
		{
			"count": 24,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.46,
			"rotation_per_wave_degrees": 7.5,
			"speed": 70.0,
			"damage": 15
		}
	)
	boss.spiral_pattern = _pattern(
		"stowaway_wheel",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 78.0,
			"damage": 15
		}
	)
	boss.slam_radius = 60.0
	boss.slam_damage = 40
	boss.slam_windup = 0.9
	boss.charge_speed = 240.0
	boss.charge_windup = 0.75
	boss.charge_time = 0.5
	boss.charge_damage = 36
	boss.summon_scene = "res://src/entities/enemies/clotmite.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 6
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.4
	boss.hazard_damage = 20
	boss.hazard_spread = 84.0
	boss.hazard_tint = SKY_TINT
	boss.hazard_region = SKY_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"dark_trader",
		"Thrum & Daughter",
		"Tonics to keep you in time. We take coin; the heart takes everything else.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 5)
