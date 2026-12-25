class_name HomeCatalog
extends Resource
## Everything about houses that is data: the plots for sale, rooms, furniture, garden beds
## (data/homes/homes.tres, built by tools/content/home_content.gd).

const PATH: String = "res://data/homes/homes.tres"

@export var plots: Array[HomePlotData] = []
## In the order the plans show them.
@export var rooms: Array[HomeRoomData] = []
@export var furniture: Array[FurnitureData] = []
## What the carters ask for bringing a whole house to a plot you already own.
@export var moving_gold: int = 100
## What a garden bed takes, and the gold for the first, the second… on a plot.
@export var bed_cost: Array[RecipeIngredient] = []
@export var bed_gold: Array[int] = []


static func open() -> HomeCatalog:
	return load(PATH)


func plot(land: StringName) -> HomePlotData:
	for entry: HomePlotData in plots:
		if entry.land == land:
			return entry
	return null


func room(id: StringName) -> HomeRoomData:
	for entry: HomeRoomData in rooms:
		if entry.id == id:
			return entry
	return null


func piece(id: StringName) -> FurnitureData:
	for entry: FurnitureData in furniture:
		if entry.id == id:
			return entry
	return null
