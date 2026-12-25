class_name FurnitureData
extends Resource
## A piece of furniture for the hero's house: bought once at the plans desk, then put
## down, moved and stored for free.

@export var id: StringName
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var cost: Array[RecipeIngredient] = []
@export var gold: int = 0
@export var picture: Texture2D
## The floor it takes, around its feet (px).
@export var ground: Rect2 = Rect2(-8, -8, 16, 10)
## Lies on the floor: you walk over it, and other things may stand on it.
@export var flat: bool = false
## A lamp: how far it shines (px, 0 = no light).
@export var light: int = 0
