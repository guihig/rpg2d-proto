class_name RecipeBook
extends Resource
## The recipes one crafting station offers (the Haven forge, Wren's cauldron).

@export var id: StringName
@export var display_name: String = "Forge"
## The skill its recipes train (shown at the top of the CraftScreen).
@export var skill: StringName = &"smithing"
@export_multiline var greeting: String = ""
@export var recipes: Array[RecipeData] = []


## Recipes the class can use first (gear it can equip, then everything that
## isn't gear), then other classes' gear; each group by skill level.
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


## 0 your weapons, 1 armor (anyone wears it), 2 other items, 3 others' weapons.
static func _group(recipe: RecipeData, class_data: ClassData) -> int:
	var gear: EquipmentData = recipe.output as EquipmentData
	if gear == null:
		return 2
	if gear.is_armor():
		return 1
	return 0 if class_data == null or class_data.can_use(gear) else 3
