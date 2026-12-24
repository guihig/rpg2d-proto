class_name AmmoData
extends ItemData
## Arrows for bows and crossbows: each shot takes one from the bag (see Quiver).
## Bought and crafted, never dropped.

## Added to what the bow gives each shot.
@export var shot_damage: int = 0
## Extra foes each shot passes through.
@export var pierce: int = 0
## How it looks in the air (ProjectileLooks).
@export var look: StringName = &"arrow"


func is_material() -> bool:
	return false


func get_type_label() -> String:
	return "Arrow"
