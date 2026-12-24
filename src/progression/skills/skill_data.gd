class_name SkillData
extends Resource
## A class's active skill (keys 1–3): what it does (`kind`), its cost,
## cooldown and the level it unlocks at. ClassData.skills lists three, in key
## order. ClassSkills (on the Player) casts them. Built by
## tools/content/skill_content.gd into data/skills/.

## BURST: fire `pattern` toward facing. DASH: rush `distance` px along facing
## (negative = backwards), hitting what you pass if `power` > 0. BLINK:
## teleport `distance` px (stops at walls). BUFF: `buffs` for `duration` s.
## HEAL: `amount` + attack stat × `power`. SUMMON: bind `amount` spirits.
## INTERRUPT (ClassData.interrupt, cast by ClassInterrupt): breaks a cast within
## `reach` px, locks the caster's spells for `lock_time` s and hits for the attack
## stat × `power`; `distance` > 0 leaps that far to it.
enum Kind { BURST, DASH, BLINK, BUFF, HEAL, SUMMON, INTERRUPT }
## Who does a class's interrupt: the HERO, the hero with a blow that STUNs
## (`stun_time`, also without a cast to break), a bound SPIRIT that is spent, the
## Ranger's HOUND, or the Druid's TREANT (raised for `duration` s). No living
## spirit, hound or treant, no interrupt.
enum Means { HERO, STUN, SPIRIT, HOUND, TREANT }

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var icon: Texture2D
@export var kind: Kind = Kind.BURST
@export var unlock_level: int = 1
@export var mana_cost: int = 0
@export var cooldown: float = 6.0
## Float text and glow color when cast.
@export var color: Color = Color.WHITE
@export var pattern: BulletPattern
## DASH: damage multiplier of the hit on the way (0 = no hit). HEAL: × the
## class attack stat.
@export var power: float = 0.0
@export var distance: float = 0.0
## HEAL: flat amount. SUMMON: spirits bound.
@export var amount: int = 0
## Any kind (BUFF needs it): stat -> Vector2(flat, percent), kept for `duration` seconds.
@export var buffs: Dictionary[StringName, Vector2] = {}
@export var duration: float = 0.0
## Heals this share of max HP when cast (talents).
@export var cast_heal: float = 0.0
## A second pattern: where a DASH or BLINK ends, else at once (talents).
@export var extra_pattern: BulletPattern
## BURST: one more wave at this share of the damage (talents; 0 = none).
@export var after_power: float = 0.0
## Untouchable for this long when cast.
@export var guard_time: float = 0.0
@export_group("Interrupt")
@export var reach: float = 0.0
@export var lock_time: float = 0.0
@export var means: Means = Means.HERO
@export var stun_time: float = 0.0
## The hound or treant: name, HP, seconds until a fallen one can be back, and
## the mana to raise it.
@export var pet_name: String
@export var pet_health: int = 0
@export var pet_health_per_level: int = 0
@export var pet_rest: float = 0.0
@export var call_cost: int = 0


## Why it can't be cast right now ("" = it can). Pure, for tests.
static func block_reason(skill: SkillData, level: int, mana: float, cooldown_left: float) -> String:
	if skill == null:
		return "No skill"
	if level < skill.unlock_level:
		return "Unlocks at level %d" % skill.unlock_level
	if cooldown_left > 0.0:
		return "%s: %.0fs" % [skill.display_name, ceilf(cooldown_left)]
	if mana < skill.mana_cost:
		return "Not enough mana"
	return ""


## The buff's stat changes as modifiers tagged `source`.
func buff_modifiers(source: StringName) -> Array[StatModifier]:
	var mods: Array[StatModifier] = []
	for stat: StringName in buffs:
		var change: Vector2 = buffs[stat]
		mods.append(StatModifier.create(stat, change.x, change.y, source))
	return mods


## One line for menus: "Shield Rush · 5s · 3 MP".
func summary() -> String:
	var parts: PackedStringArray = [display_name, "%ss" % _short(cooldown)]
	if mana_cost > 0:
		parts.append("%d MP" % mana_cost)
	return " · ".join(parts)


static func _short(value: float) -> String:
	return str(int(value)) if is_equal_approx(value, roundf(value)) else "%.1f" % value
