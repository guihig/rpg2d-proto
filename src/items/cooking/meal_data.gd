class_name MealData
extends ItemData
## A dish cooked at a campfire (Cooking, tools/content/cooking_content.gd): eaten out of
## a fight, it heals over a few seconds and leaves a bonus for ten minutes. One meal at
## a time (Meal, in Character.meal).

## What a dish does while it lasts.
@export var modifiers: Array[StatModifier] = []
## Seconds of game time; 600 is half an in-game day.
@export var duration: float = 600.0
## Share of the hero's life it gives back while they eat (PlayerMeals).
@export_range(0.0, 1.0) var heal_share: float = 0.35


func is_usable() -> bool:
	return true


func get_type_label() -> String:
	return "Meal"


## "+5% Max HP, +2% Attack".
func describe() -> String:
	var parts: PackedStringArray = []
	for mod: StatModifier in modifiers:
		parts.append(mod.describe())
	return ", ".join(parts)
