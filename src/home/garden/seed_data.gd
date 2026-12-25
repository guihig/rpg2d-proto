class_name SeedData
extends ItemData
## A bag of seeds for one garden bed (tools/content/farm_content.gd): what grows from it,
## how long that takes and what it pays. GardenBed grows it.

## What grows in the bed ("Wheat", which gives flour).
@export var plant_name: String = ""
## What you harvest, and how much of it.
@export var crop: ItemData
@export var min_yield: int = 2
@export var max_yield: int = 4
## Farming needed to plant it, and the experience of a harvest.
@export_range(1, 50) var level: int = 1
@export var xp: int = 25
## In-game hours until it is ripe (GardenBed: half that in wet soil).
@export var hours: float = 12.0
## Vegetables grow anywhere, and better in these lands. Herbs grow nowhere else.
@export var lands: Array[StringName] = []
@export var only_there: bool = false
## World atlas regions: half grown, and ripe.
@export var young: Rect2 = Rect2()
@export var ripe: Rect2 = Rect2()


func get_type_label() -> String:
	return "Seeds"


## Whether it grows in `land` at all. Midwater's soil came with the ships, from everywhere.
func grows_in(land: StringName) -> bool:
	return not only_there or land in lands or land == Garden.ANY_SOIL


## Whether it gives one more there.
func likes(land: StringName) -> bool:
	return not only_there and (land in lands or land == Garden.ANY_SOIL)


## "Farming 3. Ripe in 14 hours, 7 if watered. Likes the Skerrows."
func describe() -> String:
	var text: String = "Farming %d. Ripe in %d hours, half that in wet soil." % [level, hours]
	if not lands.is_empty():
		var names: PackedStringArray = []
		for land: StringName in lands:
			names.append(Lands.title(land))
		text += " %s %s." % ["Grows only in" if only_there else "Likes", " and ".join(names)]
	return text
