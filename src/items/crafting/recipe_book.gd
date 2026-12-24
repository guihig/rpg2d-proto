class_name RecipeBook
extends Resource
## The recipes one crafting station offers (the Haven forge, Wren's cauldron).

@export var id: StringName
@export var display_name: String = "Forge"
## The skill its recipes train (shown at the top of the CraftScreen).
@export var skill: StringName = &"smithing"
@export_multiline var greeting: String = ""
@export var recipes: Array[RecipeData] = []


## Recipes the class can use first (its main weapons, its bows or wands and the arrows
## for them, armor, then everything that isn't gear), then other classes' gear; each
## group by skill level.
func sorted_for(class_data: ClassData) -> Array[RecipeData]:
	var result: Array[RecipeData] = recipes.duplicate()
	result.sort_custom(
		func(a: RecipeData, b: RecipeData) -> bool:
			var ga: int = _group(a, class_data)
			var gb: int = _group(b, class_data)
			if ga != gb:
				return ga < gb
			if a.skill_level != b.skill_level:
				return a.skill_level < b.skill_level
			return a.output.display_name < b.output.display_name
	)
	return result


## 0 your weapons, 1 what you shoot with, 2 armor (anyone wears it), 3 other items,
## 4 others' weapons and arrows.
static func _group(recipe: RecipeData, class_data: ClassData) -> int:
	var gear: EquipmentData = recipe.output as EquipmentData
	if recipe.output is AmmoData:
		return 1 if class_data == null or &"bow" in class_data.allowed_weapon_types else 4
	if gear == null:
		return 3
	if gear.is_armor():
		return 2
	if class_data != null and not class_data.can_use(gear):
		return 4
	return 1 if gear.slot == EquipmentData.Slot.RANGED else 0
