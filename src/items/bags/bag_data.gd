class_name BagData
extends ItemData
## A bag: equip it in one of the four bag slots to add `slots` to the
## backpack (see BagSlots). Found on monsters, given by quests, sold in town.

@export_range(1, 10) var slots: int = 4


func is_material() -> bool:
	return false


func get_type_label() -> String:
	return "Bag · %d slots" % slots
