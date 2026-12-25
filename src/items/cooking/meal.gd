class_name Meal
extends RefCounted
## The meal a hero has had (Character.meal): what it was and how long its bonus still
## lasts. A new one replaces it, and it is gone when they die. Saved.

## Eaten or worn off.
signal changed

const SOURCE: StringName = &"meal"

## Null = nothing.
var item: MealData
## Seconds of game time.
var left: float = 0.0


func is_active() -> bool:
	return item != null and left > 0.0


## `stretch`: how much longer than usual it lasts.
func eat(meal: MealData, stretch: float = 1.0) -> void:
	item = meal
	left = meal.duration * stretch
	changed.emit()


func tick(delta: float) -> void:
	if not is_active():
		return
	left -= delta
	if left <= 0.0:
		end()


func end() -> void:
	if item == null:
		return
	item = null
	left = 0.0
	changed.emit()


func modifiers() -> Array[StatModifier]:
	var out: Array[StatModifier] = []
	if is_active():
		for mod: StatModifier in item.modifiers:
			out.append(StatModifier.create(mod.stat, mod.flat, mod.percent, SOURCE))
	return out


func to_dict() -> Dictionary:
	return {"id": String(item.id), "left": left} if is_active() else {}


func load_dict(d: Dictionary) -> void:
	item = ItemDB.get_item(StringName(str(d.get("id", "")))) as MealData
	left = clampf(float(d.get("left", 0.0)), 0.0, item.duration * 2.0) if item != null else 0.0
	if left <= 0.0:
		item = null
