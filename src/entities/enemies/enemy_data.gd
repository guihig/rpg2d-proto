class_name EnemyData
extends Resource
## Static definition of an enemy type. Instances live in data/enemies/*.tres.

## How it fights. Most have one role; some mix two (a caster that also shoots).
const MELEE: int = 1
const RANGED: int = 2
const CASTER: int = 4
const ROLE_NAMES: Dictionary[int, String] = {MELEE: "Melee", RANGED: "Ranged", CASTER: "Caster"}

@export var id: StringName
@export var display_name: String
## MELEE lunges, RANGED shoots `patterns`, CASTER casts `spells` that can be
## interrupted. The nameplate shows it: its color says caster or not.
@export_flags("Melee", "Ranged", "Caster") var roles: int = MELEE
## What it sounds like (EnemyVoice.MATERIALS lists the families).
@export var voice: StringName = &"beast"
@export var stats: StatBlock
@export var xp: int = 1
## Hits on it give this share of the usual skill XP. Below 1 for bosses with a
## lot of HP, so farming them doesn't outpace everything else.
@export_range(0.0, 1.0) var skill_xp_scale: float = 1.0
## The level these stats and `xp` are tuned for; camps can field the enemy at
## other levels (EnemyScaling).
@export var level: int = 1
@export var loot_table: LootTable
## Gold dropped on death, rolled in [gold_min, gold_max].
@export var gold_min: int = 0
@export var gold_max: int = 0
## Chance that any gold drops at all.
@export_range(0.0, 1.0) var gold_chance: float = 1.0
## The body it leaves, to be skinned (null = none).
@export var carcass: GatherData
## What it leaves for the pot (Cooking), and how often.
@export var food: ItemData
@export_range(0.0, 1.0) var food_chance: float = 0.0
## Starts chasing when the player is this close (px).
@export var aggro_range: float = 110.0
## Gives up when the player is farther than this (px).
@export var leash_range: float = 200.0
## Uses its attack state when the player is this close (px).
@export var attack_range: float = 24.0
@export var attack_cooldown: float = 1.2
## Ranged enemies keep this distance (0 = walk straight in).
@export var preferred_distance: float = 0.0
## Once it has started a lunge or a shot, hits don't stop it (a stun does).
@export var steady: bool = false
## Bullet patterns, used in order by ranged attacks.
@export var patterns: Array[BulletPattern] = []
## A melee fighter that also shoots does it from farther than `attack_range`, up
## to this far, and at most every `shoot_cooldown` seconds.
@export var shoot_range: float = 120.0
@export var shoot_cooldown: float = 4.0
## Spells, the most wanted first (EnemyCaster.choose).
@export var spells: Array[SpellData] = []


func has_role(role: int) -> bool:
	return roles & role != 0


## "Melee", "Caster / Ranged"…
func role_text() -> String:
	var names: PackedStringArray = []
	for role: int in [CASTER, RANGED, MELEE]:
		if has_role(role):
			names.append(ROLE_NAMES[role])
	return " / ".join(names)
