extends "res://tools/content/dungeon_content.gd"
## Behind the Eye's own content for tools/build_content.gd: suture guards, tear slingers,
## memory monks, stray notions and the half thoughts they come loose from, its four bosses with
## their attack patterns, Corvin Ash's shop and Listener Tamsin Gale's quests. Items:
## eye_items.gd; the map: eye_layout.gd.
##
## Balance: Giantsfall's second dungeon, for levels 38-39 in tier 5 gear, a step past the
## Firebox.

const LEVELS: Dictionary[StringName, int] = {
	&"suture_guard": 38,
	&"tear_slinger": 38,
	&"memory_monk": 38,
	&"stray_notion": 38,
	&"half_thought": 38,
	&"the_iris": 38,
	&"old_grudge": 38,
	&"the_forgotten": 38,
	&"the_last_thought": 39,
}
const SHOP: Array[StringName] = [&"marrow_tonic", &"heartbeat_draught", &"boiler_draught"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"suture_guard":
	[
		"Suture Guard",
		112,
		{&"attack": 60, &"defense": 33, &"move_speed": 45.0},
		{
			"steady": true,
			"aggro_range": 118.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.45
		},
		[48, 86, 0.55],
		[12, {&"giant_bone": 1, &"skyiron_ore": 1}],
	],
	&"tear_slinger":
	[
		"Tear Slinger",
		100,
		{&"attack": 23, &"defense": 16, &"move_speed": 50.0},
		{
			"aggro_range": 168.0,
			"leash_range": 263.0,
			"attack_range": 155.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 108.0
		},
		[48, 86, 0.65],
		[13, {&"browmoss": 1, &"giant_bone": 1}],
	],
	&"memory_monk":
	[
		"Memory Monk",
		104,
		{&"attack": 22, &"defense": 15, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 255.0,
			"attack_range": 147.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[50, 88, 0.6],
		[11, {&"giant_marrow": 1, &"browmoss": 1}],
	],
	&"stray_notion":
	[
		"Stray Notion",
		68,
		{&"attack": 45, &"defense": 17, &"move_speed": 86.0},
		{"aggro_range": 136.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[13, 30, 0.3],
		[18, {&"giant_bone": 1}],
	],
	&"half_thought":
	[
		"Half Thought",
		96,
		{&"defense": 18},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"giant_marrow": 1, &"skyiron_ore": 2}],
	],
}
const GLINT_TINT: Color = Color(1.0, 0.95, 0.7)
const TEAR_TINT: Color = Color(0.6, 0.85, 1.0)
## Atlas regions of the stray glints and the tears that land on the floor.
const GLINT_ART: Rect2 = Rect2(96, 6448, 32, 32)
const TEAR_ART: Rect2 = Rect2(64, 6448, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"eye_1_notions":
	[
		"Loose Ends",
		[],
		[
			[KILL, &"half_thought", 4, "Half thoughts finished"],
			[KILL, &"stray_notion", 10, "Stray notions caught"]
		],
		[
			"We came in to listen. You can hear it thinking, in here, if you keep very quiet.",
			"But it never finishes a thought. They come apart, and the bits run about. Notions.",
			"Finish four half thoughts and catch ten notions, and we can hear ourselves listen.",
		],
		[
			"They are all over the Optic Way, west, and the Echo Chamber, east.",
		],
		[
			"Ten. Nib counted them. Nib counts everything twice, in case one was a notion.",
		],
		2100,
		7200,
		ItemData.Rarity.RARE,
	],
	&"eye_2_three":
	[
		"Three Things on Its Mind",
		[&"eye_1_notions"],
		[
			[KILL, &"the_iris", 1, "The Iris (north-west)"],
			[KILL, &"old_grudge", 1, "The Old Grudge (north-east)"],
			[KILL, &"the_forgotten", 1, "The Forgotten (south-west)"]
		],
		[
			"Three things keep it from its last thought. The Iris, which keeps all it ever saw.",
			"The Old Grudge, which will not let go. And the Forgotten, which takes everything.",
			"Put two of them to rest and the Last Fold opens. Then you can get to the middle.",
		],
		[
			"The Lens Room is past the Folds, the Grudge Pit past the Old Paths.",
			"The Blank is down past the Optic Way, south-west. Don't stay in it long.",
		],
		[
			"I heard the Fold open. Like a sigh. It has been holding that in for a long time.",
		],
		2700,
		9600,
		ItemData.Rarity.EPIC,
	],
	&"eye_3_thought":
	[
		"Penny for It",
		[&"eye_2_three"],
		[[KILL, &"the_last_thought", 1, "The Last Thought finished"]],
		[
			"In the middle of the mind is the last thing it thought, as it fell. Still thinking it.",
			"It is too bright to listen to. It drowns out everything else, the whole land over.",
			"Help it finish. A thought that is finished can rest. So can the rest of us.",
		],
		[
			"Through the Last Fold, down from the Sutures to the middle of the mind.",
		],
		[
			"Quiet. Real quiet. I can hear the sea through the bone. I'd forgotten it was there.",
			"Take this. It was left where the thought had been. Like a word on the tip of the tongue.",
		],
		3600,
		12600,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Listener Tamsin Gale")


func build_enemies() -> void:
	_pattern(
		"tear_toss",
		{
			"count": 3,
			"spread_degrees": 24.0,
			"waves": 2,
			"wave_delay": 0.2,
			"speed": 166.0,
			"damage": 17,
			"windup": 0.45
		}
	)
	_pattern(
		"monk_murmur",
		{
			"count": 3,
			"spread_degrees": 30.0,
			"waves": 2,
			"wave_delay": 0.24,
			"speed": 132.0,
			"damage": 17
		}
	)
	_pattern(
		"monk_recall",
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
	_iris()
	_grudge()
	_forgotten()
	_thought()


## The giant's iris: a ring of muscle and colour as wide as a room. It still opens to the light
## and shuts against it, and anything it looks at, it keeps.
func _iris() -> void:
	var boss: BossData = _tier_5_boss(&"the_iris", "The Iris", 77800, 26, 26.0)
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
		"iris_glare",
		{
			"count": 5,
			"spread_degrees": 50.0,
			"waves": 3,
			"wave_delay": 0.26,
			"speed": 130.0,
			"damage": 17
		}
	)
	boss.ring_pattern = _pattern(
		"iris_flash",
		{
			"count": 22,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.46,
			"rotation_per_wave_degrees": 8.0,
			"speed": 72.0,
			"damage": 17
		}
	)
	boss.spiral_pattern = _pattern(
		"iris_swirl",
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
	boss.slam_radius = 56.0
	boss.slam_damage = 43
	boss.slam_windup = 0.85
	boss.charge_speed = 250.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.5
	boss.charge_damage = 41
	boss.hazard_count = 5
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 2.4
	boss.hazard_slow = 0.4
	boss.hazard_damage = 23
	boss.hazard_spread = 84.0
	boss.hazard_tint = GLINT_TINT
	boss.hazard_region = GLINT_ART
	_finish(boss)


## Something the giant never forgave. It has been muttering about it in the back of the skull for
## longer than there have been years, and it would like a word.
func _grudge() -> void:
	var boss: BossData = _tier_5_boss(&"old_grudge", "The Old Grudge", 72400, 22, 42.0)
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
		"grudge_spite",
		{
			"count": 7,
			"spread_degrees": 72.0,
			"waves": 3,
			"wave_delay": 0.24,
			"speed": 136.0,
			"damage": 17
		}
	)
	boss.ring_pattern = _pattern(
		"grudge_outburst",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 9.0,
			"speed": 84.0,
			"damage": 17
		}
	)
	boss.spiral_pattern = _pattern(
		"grudge_mutter",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 84.0,
			"damage": 16
		}
	)
	boss.slam_radius = 48.0
	boss.slam_damage = 39
	boss.charge_speed = 300.0
	boss.charge_windup = 0.6
	boss.charge_time = 0.45
	boss.charge_damage = 39
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.6
	boss.hazard_damage = 23
	boss.hazard_spread = 80.0
	boss.hazard_tint = TEAR_TINT
	boss.hazard_region = TEAR_ART
	_finish(boss)


## Everything the giant forgot, coiled in the dark: a long pale shape that wipes clean what it
## touches. It does not remember being anything else.
func _forgotten() -> void:
	var boss: BossData = _tier_5_boss(&"the_forgotten", "The Forgotten", 72400, 20, 56.0)
	boss.stats.attack = 12
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["charge", "fan", "slam"]),
		PackedStringArray(["charge", "hazard", "summon", "charge", "slam"]),
		PackedStringArray(["charge", "hazard", "fan", "charge", "ring", "summon", "slam"]),
	]
	boss.phase_cooldowns = [1.3, 1.1, 0.95]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3]
	boss.fan_pattern = _pattern(
		"forgotten_fog",
		{
			"count": 5,
			"spread_degrees": 46.0,
			"waves": 3,
			"wave_delay": 0.2,
			"speed": 154.0,
			"damage": 17
		}
	)
	boss.ring_pattern = _pattern(
		"forgotten_coil",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 2,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 10.0,
			"speed": 96.0,
			"damage": 17
		}
	)
	boss.slam_radius = 46.0
	boss.slam_damage = 38
	boss.slam_windup = 0.7
	boss.charge_speed = 300.0
	boss.charge_windup = 0.75
	boss.charge_time = 0.5
	boss.charge_damage = 36
	boss.summon_scene = "res://src/entities/enemies/stray_notion.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 4
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 2.0
	boss.hazard_slow = 0.35
	boss.hazard_damage = 23
	boss.hazard_spread = 70.0
	boss.hazard_tint = GLINT_TINT
	boss.hazard_region = GLINT_ART
	_finish(boss)


## The last thing the giant thought, as it fell. It has been thinking it ever since, in the middle
## of the mind, and it is very bright.
func _thought() -> void:
	var boss: BossData = _tier_5_boss(&"the_last_thought", "The Last Thought", 70300, 26, 26.0)
	boss.stats.attack = 12
	boss.gold_min = 860
	boss.gold_max = 1240
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "fan", "hazard", "slam"]),
		PackedStringArray(["summon", "spiral", "hazard", "ring", "slam"]),
		PackedStringArray(["hazard", "spiral", "ring", "summon", "fan", "slam"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.1, 0.25]
	boss.fan_pattern = _pattern(
		"thought_sparks",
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
		"thought_ring",
		{
			"count": 24,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.5,
			"rotation_per_wave_degrees": 7.5,
			"speed": 70.0,
			"damage": 15
		}
	)
	boss.spiral_pattern = _pattern(
		"thought_spiral",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 13,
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
	boss.summon_scene = "res://src/entities/enemies/stray_notion.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.4
	boss.hazard_damage = 23
	boss.hazard_spread = 84.0
	boss.hazard_tint = TEAR_TINT
	boss.hazard_region = TEAR_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"eye_trader",
		"Ash's Odds & Ends",
		"Things people forgot they had, tonics for the head. Speak up: I listen for a living.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 5)
