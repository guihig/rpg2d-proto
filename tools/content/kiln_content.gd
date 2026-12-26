extends "res://tools/content/dungeon_content.gd"
## The Kiln's own content for tools/build_content.gd: kilnhands, crackpots, shard
## slingers, glazewrights and the greenware the pots climb out of, its four bosses
## with their attack patterns, Shardrest's shop and Mender Sabine's quests. Items:
## kiln_items.gd; the map: kiln_layout.gd.
##
## Balance: the raid of tier 2, for level 15 in epic gear. Its bosses live a little
## longer than the Rootvault's and hit as hard; its last one has four phases.

const LEVELS: Dictionary[StringName, int] = {
	&"kilnhand": 15,
	&"crackpot": 15,
	&"shard_slinger": 15,
	&"glazewright": 15,
	&"greenware": 15,
	&"old_bellows": 15,
	&"sister_vitrine": 15,
	&"twelfth_attempt": 15,
	&"caught_noon": 16,
}
const SHOP: Array[StringName] = [&"superior_potion", &"noonfire_elixir", &"palmheart_cordial"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"kilnhand":
	[
		"Kilnhand",
		37,
		{&"attack": 18, &"defense": 10, &"move_speed": 50.0},
		{
			"steady": true,
			"aggro_range": 125.0,
			"leash_range": 240.0,
			"attack_range": 66.0,
			"attack_cooldown": 1.35
		},
		[13, 26, 0.55],
		[13, {&"red_gold_ore": 2, &"iron_ore": 1}],
	],
	&"crackpot":
	[
		"Crackpot",
		25,
		{&"attack": 15, &"defense": 6, &"move_speed": 74.0},
		{"aggro_range": 130.0, "leash_range": 250.0, "attack_range": 70.0, "attack_cooldown": 1.3},
		[4, 9, 0.3],
		[18, {&"raw_amber": 1}],
	],
	&"shard_slinger":
	[
		"Shard Slinger",
		35,
		{&"attack": 6, &"defense": 6, &"move_speed": 48.0},
		{
			"aggro_range": 165.0,
			"leash_range": 260.0,
			"attack_range": 150.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 108.0
		},
		[12, 24, 0.5],
		[14, {&"raw_amber": 1}],
	],
	&"glazewright":
	[
		"Glazewright",
		40,
		{&"attack": 7, &"defense": 6, &"move_speed": 42.0},
		{
			"aggro_range": 155.0,
			"leash_range": 250.0,
			"attack_range": 145.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 102.0
		},
		[15, 30, 0.6],
		[12, {&"spirit_shard": 2, &"raw_amber": 1}],
	],
	&"greenware":
	[
		"Greenware",
		36,
		{&"defense": 7},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"raw_amber": 2}],
	],
}
const FIRE_TINT: Color = Color(1.0, 0.6, 0.3)
const GLASS_TINT: Color = Color(0.55, 1.0, 0.92)
## Atlas region of the glass that stands up under the Caught Noon's visitors.
const SPOUT_ART: Rect2 = Rect2(96, 4032, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"kiln_1_greenware":
	[
		"Before They Dry",
		[],
		[
			[KILL, &"greenware", 4, "Trays of greenware broken"],
			[KILL, &"glazewright", 5, "Glazewrights stopped"]
		],
		[
			"I threw pots here for nine years. Good pots. Then they asked for pots with legs.",
			"What's on the trays is still soft. You can stop it with a boot. Later you can't.",
			"Break four trays. And stop five of the glazewrights. The glaze is what wakes them.",
		],
		["Trays in the Slip Pits and the Drying Racks. The glazewrights are the shiny ones."],
		["Four trays. That's a company that won't stand up. Thank you. I'll sweep."],
		220,
		1200,
		ItemData.Rarity.EPIC,
	],
	&"kiln_2_fire":
	[
		"What Keeps It Burning",
		[&"kiln_1_greenware"],
		[
			[KILL, &"old_bellows", 1, "Old Bellows (north-west)"],
			[KILL, &"sister_vitrine", 1, "Sister Vitrine (south-east)"],
			[KILL, &"twelfth_attempt", 1, "The Twelfth Attempt (north-east)"],
		],
		[
			"Three things keep that fire in. Breath, and glass, and somebody to stand at the door.",
			"The bellows were a tool once. Vitrine was my teacher. The Twelfth is made of the others.",
			"Any two of them down and the last door opens. All three, and it never shuts again.",
		],
		["Bellows north-west, Vitrine south-east, the Twelfth north-east. Mind the draft."],
		["She'd have hated being kept like that. She always said a pot is for using."],
		320,
		1800,
		ItemData.Rarity.EPIC,
	],
	&"kiln_3_noon":
	[
		"Let It Be Evening",
		[&"kiln_2_fire"],
		[[KILL, &"caught_noon", 1, "The Caught Noon let go"]],
		[
			"They caught an hour, you know. An actual noon. They shut it in the big kiln.",
			"That's why it's always so hot on the mesa, and why nobody here can sleep.",
			"Break the mask. Don't look at it for long. Then let the poor thing set.",
		],
		["North, past the Throat. Break the mask and let it go."],
		[
			"Look! Look at the wall. The light's moving. It's gone orange. It's going down!",
			"Somebody light a lamp. A small one. I want to see what that's like.",
		],
		450,
		2600,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Mender Sabine")


func build_enemies() -> void:
	_pattern(
		"slinger_shards",
		{"count": 4, "spread_degrees": 30.0, "speed": 134.0, "damage": 10, "windup": 0.5}
	)
	_pattern(
		"wright_drip",
		{
			"count": 3,
			"spread_degrees": 22.0,
			"waves": 2,
			"wave_delay": 0.24,
			"speed": 118.0,
			"damage": 10
		}
	)
	_pattern(
		"wright_crackle",
		{
			"count": 10,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.32,
			"rotation_per_wave_degrees": 18.0,
			"speed": 74.0,
			"damage": 9
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id])


func build_bosses() -> void:
	_bellows()
	_vitrine()
	_attempt()
	_noon()


## Breathes in, breathes out. You are in the way of the second part.
func _bellows() -> void:
	var boss: BossData = _tier_2_boss(&"old_bellows", "Old Bellows", 11400, 12, 40.0)
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "charge"]),
		PackedStringArray(["fan", "charge", "hazard", "slam", "ring"]),
		PackedStringArray(["charge", "fan", "charge", "hazard", "ring", "slam"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"bellows_draft",
		{
			"count": 6,
			"spread_degrees": 48.0,
			"waves": 4,
			"wave_delay": 0.2,
			"speed": 124.0,
			"damage": 9
		}
	)
	boss.ring_pattern = _pattern(
		"bellows_cinders",
		{
			"count": 16,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 11.0,
			"speed": 70.0,
			"damage": 9
		}
	)
	boss.slam_radius = 50.0
	boss.slam_damage = 22
	boss.slam_windup = 0.8
	boss.charge_speed = 260.0
	boss.charge_windup = 0.65
	boss.charge_time = 0.55
	boss.charge_damage = 20
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.6
	boss.hazard_damage = 12
	boss.hazard_spread = 68.0
	boss.hazard_tint = FIRE_TINT
	_finish(boss)


## Every pane behind her is somebody's window. She remembers all the addresses.
func _vitrine() -> void:
	var boss: BossData = _tier_2_boss(&"sister_vitrine", "Sister Vitrine", 10200, 8, 40.0)
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "ring", "blink"]),
		PackedStringArray(["spiral", "blink", "fan", "hazard", "ring"]),
		PackedStringArray(["blink", "spiral", "fan", "hazard", "blink", "ring", "slam"]),
	]
	boss.phase_cooldowns = [1.3, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.12, 0.25]
	boss.fan_pattern = _pattern(
		"vitrine_panes",
		{
			"count": 5,
			"spread_degrees": 46.0,
			"waves": 3,
			"wave_delay": 0.24,
			"speed": 122.0,
			"damage": 8
		}
	)
	boss.ring_pattern = _pattern(
		"vitrine_rosette",
		{
			"count": 14,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.36,
			"rotation_per_wave_degrees": 13.0,
			"speed": 72.0,
			"damage": 7
		}
	)
	boss.spiral_pattern = _pattern(
		"vitrine_thread",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.11,
			"rotation_per_wave_degrees": -13.0,
			"speed": 76.0,
			"damage": 7
		}
	)
	boss.slam_radius = 44.0
	boss.slam_damage = 19
	boss.slam_windup = 0.8
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 2.2
	boss.hazard_slow = 0.35
	boss.hazard_damage = 10
	boss.hazard_spread = 72.0
	boss.hazard_tint = GLASS_TINT
	boss.blink_distance = 80.0
	_finish(boss)


## The first one that did not crack. It has been told about the other eleven.
func _attempt() -> void:
	var boss: BossData = _tier_2_boss(&"twelfth_attempt", "The Twelfth Attempt", 11600, 14, 34.0)
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["slam", "fan", "slam", "charge"]),
		PackedStringArray(["summon", "slam", "ring", "fan", "charge"]),
		PackedStringArray(["slam", "ring", "charge", "summon", "slam", "fan"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2, 0.45]
	boss.fan_pattern = _pattern(
		"attempt_clods",
		{"count": 7, "spread_degrees": 66.0, "waves": 2, "speed": 112.0, "damage": 7}
	)
	boss.ring_pattern = _pattern(
		"attempt_crumble",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 10.0,
			"speed": 66.0,
			"damage": 7
		}
	)
	boss.slam_radius = 54.0
	boss.slam_damage = 20
	boss.slam_windup = 0.85
	boss.charge_speed = 215.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.55
	boss.charge_damage = 16
	boss.summon_scene = "res://src/entities/enemies/crackpot.tscn"
	boss.summon_count = 1
	boss.max_adds = 1
	_finish(boss)


## An hour of the day, in a jar, in a mask, in a temper.
func _noon() -> void:
	var boss: BossData = _tier_2_boss(&"caught_noon", "The Caught Noon", 15400, 9, 30.0)
	boss.lockout_id = &"kiln_noon"
	boss.xp = 1450
	boss.gold_min = 240
	boss.gold_max = 400
	boss.phase_thresholds = [0.7, 0.4, 0.15]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "ring"]),
		PackedStringArray(["hazard", "spiral", "slam", "fan", "ring"]),
		PackedStringArray(["summon", "hazard", "spiral", "charge", "ring", "slam"]),
		PackedStringArray(["spiral", "hazard", "ring", "charge", "slam", "fan"]),
	]
	boss.phase_cooldowns = [1.5, 1.4, 1.2, 1.0]
	boss.phase_speed_bonus = [0.0, 0.1, 0.25, 0.5]
	boss.fan_pattern = _pattern(
		"noon_rays",
		{
			"count": 7,
			"spread_degrees": 72.0,
			"waves": 3,
			"wave_delay": 0.26,
			"speed": 112.0,
			"damage": 5
		}
	)
	boss.ring_pattern = _pattern(
		"noon_corona",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.44,
			"rotation_per_wave_degrees": 9.0,
			"speed": 66.0,
			"damage": 5
		}
	)
	boss.spiral_pattern = _pattern(
		"noon_unwinding",
		{
			"count": 5,
			"spread_degrees": 360.0,
			"waves": 12,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 72.0,
			"damage": 5
		}
	)
	boss.slam_radius = 54.0
	boss.slam_damage = 17
	boss.slam_windup = 0.9
	boss.charge_speed = 230.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.45
	boss.charge_damage = 14
	boss.summon_scene = "res://src/entities/enemies/sun_acolyte.tscn"
	boss.summon_count = 1
	boss.max_adds = 1
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.6
	boss.hazard_damage = 7
	boss.hazard_spread = 78.0
	boss.hazard_tint = FIRE_TINT
	boss.hazard_region = SPOUT_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"kiln_trader",
		"Seconds and Thirds",
		"All of it has a crack somewhere. So have we. Half of it still holds water.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id])
