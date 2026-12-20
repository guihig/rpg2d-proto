class_name AffixPool
extends Resource
## Weighted set of affixes an item can roll. Each affix appears at most once per item.

@export var affixes: Array[AffixData] = []


## Rolls `count` distinct affixes (fewer if the pool is smaller).
func roll(count: int, rng: RandomNumberGenerator) -> Array[AffixRoll]:
	var result: Array[AffixRoll] = []
	var available: Array[AffixData] = affixes.duplicate()
	var has_prefix: bool = false
	var has_suffix: bool = false
	while result.size() < count and not available.is_empty():
		var affix: AffixData = _pick(available, rng)
		available.erase(affix)
		# At most one prefix and one suffix give a readable name; extra
		# affixes still apply, they just don't change the name.
		var roll_result: AffixRoll = affix.roll(rng)
		if affix.is_prefix:
			roll_result.named = not has_prefix
			has_prefix = true
		else:
			roll_result.named = not has_suffix
			has_suffix = true
		result.append(roll_result)
	return result


func _pick(from: Array[AffixData], rng: RandomNumberGenerator) -> AffixData:
	var total: int = 0
	for affix: AffixData in from:
		total += affix.weight
	var r: int = rng.randi_range(0, total - 1)
	for affix: AffixData in from:
		if r < affix.weight:
			return affix
		r -= affix.weight
	return from.back()
