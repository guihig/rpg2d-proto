extends "res://tools/content/dungeon_content.gd"
## The Long Winter's own content for tools/build_content.gd: Winter's porters, cold
## draughts, frost painters, lost mittens and the lost property they crawl out of, its
## four bosses with their attack patterns, the kitchen's shop and Agnes's quests.
## Items: winter_items.gd; the map: winter_layout.gd.
##
## Balance: the raid of tier 3, for levels 25-26 in epic gear of tier 3. Bot fights
## last 16-72 s, Winter 24-85 s; the ranger needs the most tries (docs/DEV_NOTES.md).

const LEVELS: Dictionary[StringName, int] = {
	&"porter": 25,
	&"draught": 25,
	&"frostpainter": 25,
	&"mitten": 25,
	&"lost_property": 25,
	&"white_hound": 25,
	&"kind_host": 25,
	&"quarter_to_spring": 25,
	&"winter_guest": 26,
}
const SHOP: Array[StringName] = [&"rimewine", &"aurora_elixir", &"brine_tonic"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"porter":
	[
		"Winter's Porter",
		78,
		{&"attack": 42, &"defense": 22, &"move_speed": 43.0},
		{
			"steady": true,
			"aggro_range": 116.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.5
		},
		[30, 56, 0.55],
		[12, {&"kingsilver_ore": 2, &"jacinth": 1}],
	],
	&"draught":
	[
		"Cold Draught",
		73,
		{&"attack": 16, &"defense": 10, &"move_speed": 45.0},
		{
			"aggro_range": 162.0,
			"leash_range": 257.0,
			"attack_range": 149.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[32, 60, 0.65],
		[11, {&"spirit_shard": 2, &"skybloom": 1}],
	],
	&"frostpainter":
	[
		"Frost Painter",
		69,
		{&"attack": 15, &"defense": 11, &"move_speed": 50.0},
		{
			"aggro_range": 166.0,
			"leash_range": 261.0,
			"attack_range": 153.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 106.0
		},
		[26, 50, 0.55],
		[13, {&"skybloom": 1, &"hushmoss": 1}],
	],
	&"mitten":
	[
		"Lost Mitten",
		48,
		{&"attack": 32, &"defense": 12, &"move_speed": 80.0},
		{"aggro_range": 136.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[8, 20, 0.3],
		[18, {&"spider_silk": 1}],
	],
	&"lost_property":
	[
		"Lost Property",
		68,
		{&"defense": 13},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"kingsilver_ore": 2}],
	],
}
const TEA_TINT: Color = Color(1.0, 0.82, 0.55)
const HOUR_TINT: Color = Color(0.7, 0.8, 1.0)
const SNOW_TINT: Color = Color(0.95, 0.98, 1.0)
## Atlas region of the frost flowers that open under Winter's guests.
const FLOWERS_ART: Rect2 = Rect2(96, 5360, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"winter_1_lost":
	[
		"Lost Property",
		[],
		[
			[KILL, &"lost_property", 4, "Heaps of lost property sorted"],
			[KILL, &"porter", 6, "Porters let go"]
		],
		[
			"Shh. He's only through the wall. Forty years he's been here, and still his luggage comes.",
			"The porters bring it in. And anything anybody ever lost in the snow turns up after it, cross.",
			"My mitten came back. It bit me. Sort out four of the heaps, and let some porters go.",
		],
		[
			"The heaps are in the parlor, the pantry, the garden and the guest wing. Sort them first.",
		],
		[
			"Is that my other mitten? ...Put it on the stove. The lid, quickly. Thank you.",
		],
		950,
		3300,
		ItemData.Rarity.RARE,
	],
	&"winter_2_house":
	[
		"The Household Staff",
		[&"winter_1_lost"],
		[
			[KILL, &"white_hound", 1, "Heel, the White Hound (north-west)"],
			[KILL, &"kind_host", 1, "The Kind Host (north-east)"],
			[KILL, &"quarter_to_spring", 1, "Quarter to Spring (south-east)"]
		],
		[
			"Three of them keep him comfortable. The dog came with him. It was told to stay, so it does.",
			"The clock's ours. It stopped at a quarter to spring and it's been trying to strike ever since.",
			"And the host. He's still smiling, still pouring. That's my father. Put the pot down for him.",
		],
		[
			"Heel north-west, Father north-east, the clock south-east. Two of them, and the door gives.",
		],
		[
			"Did he sit down? In the end? ...Good. He never once sat down, that whole evening.",
		],
		1300,
		4600,
		ItemData.Rarity.EPIC,
	],
	&"winter_3_guest":
	[
		"It's Getting Late",
		[&"winter_2_house"],
		[[KILL, &"winter_guest", 1, "Winter shown the door"]],
		[
			"Nobody's ever asked him. That's the whole trouble, up here. A whole country too polite to ask.",
			"You're not from here. You could say it. Say: my, look at the time.",
			"He won't like it. He'll say one more cup. Don't let him finish saying it.",
		],
		[
			"Through the parlor. When he draws breath, stop him. Don't take the tea.",
		],
		[
			"He asked for his hat? He *thanked* us? Oh, forty years. I'm going to sit in that chair.",
			"Leave the door open. No, leave it! Can't you smell it? That's mud. That's April, that is.",
		],
		1800,
		6600,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Agnes, the daughter of the house")


func build_enemies() -> void:
	_pattern(
		"painter_strokes",
		{
			"count": 2,
			"spread_degrees": 14.0,
			"waves": 3,
			"wave_delay": 0.16,
			"rotation_per_wave_degrees": 8.0,
			"speed": 160.0,
			"damage": 15,
			"windup": 0.45
		}
	)
	_pattern(
		"draught_nip",
		{
			"count": 3,
			"spread_degrees": 26.0,
			"waves": 2,
			"wave_delay": 0.24,
			"speed": 126.0,
			"damage": 13
		}
	)
	_pattern(
		"draught_whistle",
		{
			"count": 7,
			"spread_degrees": 360.0,
			"waves": 6,
			"wave_delay": 0.22,
			"rotation_per_wave_degrees": 16.0,
			"speed": 82.0,
			"damage": 15
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id], 3)


func build_bosses() -> void:
	_hound()
	_host()
	_clock()
	_guest()


## It was told to stay. It is very good at that.
func _hound() -> void:
	var boss: BossData = _tier_3_boss(&"white_hound", "Heel, the White Hound", 44000, 14, 60.0)
	boss.stats.attack = 12
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["charge", "slam", "charge"]),
		PackedStringArray(["ring", "charge", "fan", "charge", "slam"]),
		PackedStringArray(["charge", "charge", "ring", "slam", "fan", "charge"]),
	]
	boss.phase_cooldowns = [1.25, 1.0, 0.8]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"hound_icicles",
		{
			"count": 5,
			"spread_degrees": 44.0,
			"waves": 3,
			"wave_delay": 0.24,
			"speed": 138.0,
			"damage": 15
		}
	)
	boss.ring_pattern = _pattern(
		"hound_howl",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 9.0,
			"speed": 80.0,
			"damage": 15
		}
	)
	boss.slam_radius = 48.0
	boss.slam_damage = 44
	boss.slam_windup = 0.75
	boss.charge_speed = 340.0
	boss.charge_windup = 0.6
	boss.charge_time = 0.46
	boss.charge_damage = 42
	_finish(boss)


## 'You'll stay for supper?' he said. He has been smiling since.
func _host() -> void:
	var boss: BossData = _tier_3_boss(&"kind_host", "The Kind Host", 45000, 16, 34.0)
	boss.stats.attack = 10
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "hazard"]),
		PackedStringArray(["hazard", "fan", "spiral", "slam", "charge"]),
		PackedStringArray(["spiral", "hazard", "slam", "fan", "charge", "slam"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.15, 0.35]
	boss.fan_pattern = _pattern(
		"host_cups",
		{
			"count": 6,
			"spread_degrees": 60.0,
			"waves": 3,
			"wave_delay": 0.28,
			"speed": 122.0,
			"damage": 13
		}
	)
	boss.spiral_pattern = _pattern(
		"host_pouring",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 15.0,
			"speed": 74.0,
			"damage": 12
		}
	)
	boss.slam_radius = 54.0
	boss.slam_damage = 44
	boss.slam_windup = 0.85
	boss.charge_speed = 240.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.55
	boss.charge_damage = 38
	boss.hazard_count = 5
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 3.0
	boss.hazard_slow = 0.4
	boss.hazard_damage = 16
	boss.hazard_spread = 74.0
	boss.hazard_tint = TEA_TINT
	_finish(boss)


## It stopped the night he came, and has been trying to strike since.
func _clock() -> void:
	var boss: BossData = _tier_3_boss(&"quarter_to_spring", "Quarter to Spring", 42000, 15, 30.0)
	boss.stats.attack = 10
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["ring", "slam", "fan"]),
		PackedStringArray(["spiral", "hazard", "slam", "ring", "fan"]),
		PackedStringArray(["spiral", "ring", "hazard", "slam", "charge", "ring"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"clock_seconds",
		{
			"count": 2,
			"spread_degrees": 30.0,
			"waves": 7,
			"wave_delay": 0.14,
			"speed": 130.0,
			"damage": 13
		}
	)
	boss.ring_pattern = _pattern(
		"clock_chimes",
		{
			"count": 12,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 15.0,
			"speed": 74.0,
			"damage": 13
		}
	)
	boss.spiral_pattern = _pattern(
		"clock_hands",
		{
			"count": 2,
			"spread_degrees": 360.0,
			"waves": 28,
			"wave_delay": 0.08,
			"rotation_per_wave_degrees": 12.86,
			"speed": 84.0,
			"damage": 13
		}
	)
	boss.slam_radius = 52.0
	boss.slam_damage = 42
	boss.slam_windup = 0.85
	boss.charge_speed = 250.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.5
	boss.charge_damage = 36
	boss.hazard_count = 6
	boss.hazard_radius = 21.0
	boss.hazard_lasts = 1.4
	boss.hazard_damage = 17
	boss.hazard_spread = 76.0
	boss.hazard_tint = HOUR_TINT
	_finish(boss)


## He came for one night. He has the good chair, and it has him.
func _guest() -> void:
	var boss: BossData = _tier_3_boss(&"winter_guest", "Winter, the Guest", 54000, 16, 34.0)
	boss.stats.attack = 9
	boss.lockout_id = &"winter_guest"
	boss.xp = 3300
	boss.gold_min = 560
	boss.gold_max = 880
	boss.phase_thresholds = [0.7, 0.4, 0.15]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "ring"]),
		PackedStringArray(["hazard", "spiral", "slam", "fan", "ring"]),
		PackedStringArray(["summon", "hazard", "spiral", "charge", "ring", "slam"]),
		PackedStringArray(["spiral", "hazard", "ring", "charge", "slam", "fan"]),
	]
	boss.phase_cooldowns = [1.5, 1.35, 1.2, 1.05]
	boss.phase_speed_bonus = [0.0, 0.1, 0.25, 0.45]
	boss.fan_pattern = _pattern(
		"guest_snowfall",
		{
			"count": 7,
			"spread_degrees": 72.0,
			"waves": 3,
			"wave_delay": 0.28,
			"speed": 114.0,
			"damage": 9
		}
	)
	boss.ring_pattern = _pattern(
		"guest_long_night",
		{
			"count": 22,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.46,
			"rotation_per_wave_degrees": 8.0,
			"speed": 68.0,
			"damage": 9
		}
	)
	boss.spiral_pattern = _pattern(
		"guest_whiteout",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 14,
			"wave_delay": 0.13,
			"rotation_per_wave_degrees": 11.0,
			"speed": 74.0,
			"damage": 8
		}
	)
	boss.slam_radius = 58.0
	boss.slam_damage = 42
	boss.slam_windup = 0.9
	boss.charge_speed = 270.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.45
	boss.charge_damage = 35
	boss.summon_scene = "res://src/entities/enemies/mitten.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 6
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.4
	boss.hazard_damage = 15
	boss.hazard_spread = 78.0
	boss.hazard_tint = SNOW_TINT
	boss.hazard_region = FLOWERS_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"winter_trader",
		"Uncle Stig's Shelf",
		"I'm not hiding things from him. I'm just keeping them where he won't look.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 3)
