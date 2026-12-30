extends RefCounted
## How fast and how close the bots (autoplay.gd) attack, like a person would.

## The fastest a person mashes attack (s between presses).
const MASH: float = 0.2
## EquipmentData.Slot.RANGED.
const RANGED_SLOT: int = 9


## A swing's length (the Attack state's SLASH_TIME over the class's attack speed): a person
## mashing the key, or pressing during a swing, starts the next one as this one ends, but
## presses no faster than MASH.
static func swing_time(player: Node2D) -> float:
	var character: Object = player.get(&"character")
	var speed: float = character.get(&"class_data").get(&"attack_speed")
	speed *= 1.0 + character.get(&"talents").call(&"value", &"attack_speed")
	return maxf(MASH, 0.26 / speed + 0.02)


## The same for a shot (the Attack state's: class shot time times the ranged weapon's).
static func shot_time(player: Node2D) -> float:
	var character: Object = player.get(&"character")
	var stack: Object = character.call(&"equipped", RANGED_SLOT)
	var weapon: float = stack.get(&"item").get(&"shot_time") if stack != null else 1.0
	var length: float = character.get(&"class_data").get(&"shot_time") * weapon
	length /= 1.0 + character.get(&"talents").call(&"value", &"attack_speed")
	return maxf(MASH, length + 0.02)


## How close to an enemy's middle a swing lands: the slash reaches about 18 px past a
## small body, and as far past a big one's (a big boss's body keeps the hero 25 px out).
static func reach(enemy: Node2D) -> float:
	var half: float = enemy.call(&"body_radius") if enemy.has_method(&"body_radius") else 8.0
	return 18.0 + maxf(0.0, half - 8.0)


## Talents that cost something ("+50% defense, but you can no longer crit") are a person's
## choice: the bots take them only when named in build=.
static func is_trade_off(talent: Resource) -> bool:
	return ", but " in String(talent.get(&"description"))


## "STATS attack=.., magic=.., crit_chance=.., crit_multiplier=..": what the hero hits with.
static func stats_line(player: Node2D) -> String:
	var parts: PackedStringArray = []
	for stat: StringName in [&"attack", &"magic", &"crit_chance", &"crit_multiplier"]:
		parts.append("%s=%.2f" % [stat, player.get(&"stats").call(&"get_stat", stat)])
	return "STATS " + ", ".join(parts)
