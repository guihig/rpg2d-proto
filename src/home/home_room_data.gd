class_name HomeRoomData
extends Resource
## A room of the hero's house: what it costs, what it is good for and where it lies in the
## house (cells of HomeInterior; the walls follow from the floor).

@export var id: StringName
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var cost: Array[RecipeIngredient] = []
@export var gold: int = 0
## The room it is built onto (&"" = none, this one comes first).
@export var needs: StringName = &""
@export_group("Floor plan")
@export var floor_area: Rect2i = Rect2i(0, 0, 8, 6)
## The way through the wall into the room it is built onto.
@export var doorway: Rect2i = Rect2i()
## Stone slabs and stone walls instead of planks and plaster.
@export var stone: bool = false
