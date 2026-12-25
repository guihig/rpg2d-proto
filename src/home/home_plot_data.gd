class_name HomePlotData
extends Resource
## The piece of land for sale in one land of the world, and which craftsmen's books the
## workshop of a house there uses. Where it lies is the PLOT of the land's layout.

@export var land: StringName
@export var title: String = "A plot of land"
@export_multiline var description: String = ""
@export var price: int = 100
@export var forge: RecipeBook
@export var workbench: RecipeBook
@export var cauldron: RecipeBook
