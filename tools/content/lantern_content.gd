extends "res://tools/content/dungeon_content.gd"
## The Last Lantern's own content for tools/build_content.gd: wickwardens, sootshots,
## dimsayers, shadowmites and the dark wells they come up out of, its four bosses with their
## attack patterns, the Keepers' Hall's shop and Head Keeper Oriel Vane's quests. Items:
## lantern_items.gd; the map: lantern_layout.gd.
##
## Balance: the raid of tier 4, for levels 32-33 in epic gear of tier 4, a step past
## Noonfall. The Last Flame holds the Duskmere's legendaries.

const LEVELS: Dictionary[StringName, int] = {
	&"wickwarden": 32,
	&"sootshot": 32,
	&"dimsayer": 32,
	&"shadowmite": 32,
	&"dark_well": 32,
	&"the_shutter": 32,
	&"night_watch": 32,
	&"the_unlit": 32,
	&"last_flame": 33,
}
const SHOP: Array[StringName] = [&"bottled_morning", &"deepwater_elixir", &"wickwater"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"wickwarden":
	[
		"Wickwarden",
		104,
		{&"attack": 52, &"defense": 30, &"move_speed": 45.0},
		{
			"steady": true,
			"aggro_range": 118.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.45
		},
		[42, 76, 0.55],
		[12, {&"lampwort": 2, &"nadir_ore": 1}],
	],
	&"sootshot":
	[
		"Sootshot",
		92,
		{&"attack": 20, &"defense": 14, &"move_speed": 50.0},
		{
			"aggro_range": 168.0,
			"leash_range": 263.0,
			"attack_range": 155.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 108.0
		},
		[42, 76, 0.65],
		[13, {&"sunsplinter": 1, &"lampwort": 1}],
	],
	&"dimsayer":
	[
		"Dimsayer",
		96,
		{&"attack": 19, &"defense": 13, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 255.0,
			"attack_range": 147.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[44, 78, 0.6],
		[11, {&"spirit_shard": 2, &"mutecap": 1}],
	],
	&"shadowmite":
	[
		"Shadowmite",
		64,
		{&"attack": 39, &"defense": 15, &"move_speed": 86.0},
		{"aggro_range": 136.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[12, 26, 0.3],
		[18, {&"spirit_shard": 1}],
	],
	&"dark_well":
	[
		"Dark Well",
		88,
		{&"defense": 16},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"mutecap": 2, &"sunstone": 1}],
	],
}
const BEAM_TINT: Color = Color(1.0, 0.85, 0.5)
const WATCH_TINT: Color = Color(0.6, 0.8, 1.0)
const DARK_TINT: Color = Color(0.55, 0.4, 0.85)
const FLAME_TINT: Color = Color(1.0, 0.6, 0.3)
## Atlas regions of the pooled dark and the fire that land on the floor.
const DARK_ART: Rect2 = Rect2(64, 7264, 32, 32)
const FLAME_ART: Rect2 = Rect2(96, 7264, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"lantern_1_wells":
	[
		"Mind the Corners",
		[],
		[
			[KILL, &"dark_well", 4, "Dark wells lit"],
			[KILL, &"shadowmite", 10, "Shadowmites chased off"]
		],
		[
			"In the corners, where the lamps don't reach, the dark has started to pool. Like damp.",
			"Then it gets up and walks. Little bits of it, with eyes. They snuff the wicks.",
			"Light four of the wells and chase off ten of the mites. Then we'll talk about upstairs.",
		],
		[
			"The wells are in the Oil Store, the Wick Room, the Lens Gallery and the Watch Rooms.",
		],
		[
			"Ten. Good. Leave a lamp in every corner on your way back. We'll keep them going.",
		],
		1500,
		5200,
		ItemData.Rarity.RARE,
	],
	&"lantern_2_watch":
	[
		"Three Who Keep the Tower",
		[&"lantern_1_wells"],
		[
			[KILL, &"the_shutter", 1, "The Shutter (north-west)"],
			[KILL, &"night_watch", 1, "The Night Watch (north-east)"],
			[KILL, &"the_unlit", 1, "The Unlit (east)"]
		],
		[
			"The Shutter was the storm cover. It was made to close the light at dawn. Dawn never came.",
			"The Night Watch was a keeper. He walked the gallery every night. He still does.",
			"The Unlit is what was left over when the lamps went up. Two of them, and the stair opens.",
		],
		[
			"Shutter Room north-west, the Gallery north-east, the Dark Store east past the lenses.",
		],
		[
			"The stair door's open. We heard it. Nobody has been up there since I was a girl.",
		],
		2000,
		7000,
		ItemData.Rarity.EPIC,
	],
	&"lantern_3_flame":
	[
		"Let It Go Out",
		[&"lantern_2_watch"],
		[[KILL, &"last_flame", 1, "The Last Flame put out"]],
		[
			"We swore to keep it lit. It was the last of the sun, and we swore. A hundred years.",
			"It doesn't need oil now. It burns the stair, the beams, the keepers who go up to trim it.",
			"I'm not asking you to put out the sun. The sun's gone. I'm asking you to let us sleep.",
		],
		[
			"Up the Great Stair to the Lamp Room. When it gathers itself up, stop it.",
		],
		[
			"It's dark. It's properly dark, all the way up. ...Listen to that. Everybody's asleep.",
			"Here. The keepers' best. We won't need it now. We'll make our own light, like everyone.",
		],
		2700,
		9600,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Head Keeper Oriel Vane")


func build_enemies() -> void:
	_pattern(
		"sootshot_coals",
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
		"dimsayer_hush",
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
		"dimsayer_dimming",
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
	_shutter()
	_watch()
	_unlit()
	_flame()


## The storm shutter that closed the light every dawn, until a dawn did not come. It still opens.
func _shutter() -> void:
	var boss: BossData = _tier_4_boss(&"the_shutter", "The Shutter", 72000, 24, 30.0)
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
		"shutter_slats",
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
		"shutter_beam",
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
		"shutter_turn",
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
	boss.hazard_tint = BEAM_TINT
	boss.hazard_region = FLAME_ART
	_finish(boss)


## A keeper who walked the gallery every night and has not noticed he stopped. Who goes there.
func _watch() -> void:
	var boss: BossData = _tier_4_boss(&"night_watch", "The Night Watch", 68000, 20, 44.0)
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
		"watch_who_goes",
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
		"watch_bell",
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
		"watch_rounds",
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
	boss.hazard_tint = WATCH_TINT
	boss.hazard_region = DARK_ART
	_finish(boss)


## What was left when the lamps went up the tower: the dark, come in under the door, with eyes.
func _unlit() -> void:
	var boss: BossData = _tier_4_boss(&"the_unlit", "The Unlit", 64000, 18, 40.0)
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
		"unlit_reach",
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
		"unlit_blink",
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
	boss.summon_scene = "res://src/entities/enemies/shadowmite.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 4
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 2.0
	boss.hazard_slow = 0.35
	boss.hazard_damage = 20
	boss.hazard_spread = 70.0
	boss.hazard_tint = DARK_TINT
	boss.hazard_region = DARK_ART
	_finish(boss)


## The last flame of the last sunset, in the great lamp at the top. It used to need oil.
func _flame() -> void:
	var boss: BossData = _tier_4_boss(&"last_flame", "The Last Flame", 82000, 24, 26.0)
	boss.stats.attack = 13
	boss.lockout_id = &"last_flame"
	boss.xp = 4600
	boss.gold_min = 800
	boss.gold_max = 1200
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "fan", "hazard", "slam"]),
		PackedStringArray(["summon", "spiral", "hazard", "ring", "slam"]),
		PackedStringArray(["hazard", "spiral", "ring", "charge", "summon", "fan", "slam"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.15, 0.35]
	boss.fan_pattern = _pattern(
		"flame_tongues",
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
		"flame_flare",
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
		"flame_wheel",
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
	boss.summon_scene = "res://src/entities/enemies/shadowmite.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 6
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.4
	boss.hazard_damage = 20
	boss.hazard_spread = 84.0
	boss.hazard_tint = FLAME_TINT
	boss.hazard_region = FLAME_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"lantern_trader",
		"Hobb's Wicks and Oils",
		"Wicks, oil, a little light in a bottle. Pay what you can; it all goes up the stair anyway.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 4)
