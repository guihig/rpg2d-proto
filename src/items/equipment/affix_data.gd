class_name AffixData
extends Resource
## One possible random bonus on equipment ("Sharp …", "… of Vigor").
## Rolled value is uniform in [min_value, max_value]; flat or percent.

@export var id: StringName
## Shown as a prefix ("Sharp Iron Sword") or suffix ("Iron Sword of Vigor").
@export var label: String
@export var is_prefix: bool = true
@export var stat: StringName
@export var percent: bool = false
@export var min_value: float = 1.0
@export var max_value: float = 3.0
@export_range(1, 1000) var weight: int = 10


func roll(rng: RandomNumberGenerator) -> AffixRoll:
	var value: float = rng.randf_range(min_value, max_value)
	# Flat int-like stats roll whole numbers; percents keep two decimals.
	var fraction: bool = percent or stat in [&"crit_chance", &"crit_multiplier"]
	value = snappedf(value, 0.01) if fraction else roundf(value)
	return AffixRoll.create(label, is_prefix, stat, value, percent)
