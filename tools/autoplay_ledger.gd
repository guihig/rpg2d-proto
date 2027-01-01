extends RefCounted
## What a bot run earned (autoplay.gd): coins picked up and paid, and what the loot would sell
## for at a shop (ShopData.sell_price's rule), split into gear, materials and the rest.

## ShopData.AFFIX_VALUE_BONUS (a tool script can't name ShopData).
const AFFIX_VALUE: float = 0.25

var coins: int = 0
var gear: float = 0.0
var materials: float = 0.0
var other: float = 0.0


func listen(bus: Node) -> void:
	bus.connect(&"gold_gained", func(amount: int) -> void: coins += amount)
	bus.connect(&"loot_gained", _on_loot)


## "gold_min=… coins=… gear=… materials=… other=…": gold a minute if everything were sold.
func line(seconds: float) -> String:
	var total: float = coins + gear + materials + other
	return (
		" gold_min=%d coins=%d gear=%d materials=%d other=%d"
		% [roundi(total * 60.0 / maxf(seconds, 1.0)), coins, gear, materials, other]
	)


func _on_loot(stack: Object) -> void:
	var item: Resource = stack.get(&"item")
	var affixes: Array = stack.get(&"affixes")
	var worth: float = float(item.get(&"value")) * stack.get(&"count") / item.get(&"bundle")
	worth *= 1.0 + AFFIX_VALUE * affixes.size()
	if item.get(&"slot") != null:
		gear += worth
	elif item.call(&"is_material"):
		materials += worth
	else:
		other += worth
