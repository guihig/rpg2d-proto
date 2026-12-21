class_name RecipeIngredient
extends Resource
## One input of a RecipeData: `count` of `item`, taken from the bag.

@export var item: ItemData
@export_range(1, 99) var count: int = 1


static func create(p_item: ItemData, p_count: int) -> RecipeIngredient:
	var ingredient: RecipeIngredient = RecipeIngredient.new()
	ingredient.item = p_item
	ingredient.count = p_count
	return ingredient
