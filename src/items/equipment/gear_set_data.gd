class_name GearSetData
extends Resource
## A named set of gear: wearing several of its pieces gives bonuses, on top of
## each other. Pieces name their set in EquipmentData.set_id. Defined in
## tools/content/set_content.gd, saved as data/sets/<id>.tres.

const SETS_DIR: String = "res://data/sets/"

static var _sets: Dictionary[StringName, GearSetData] = {}

@export var id: StringName
@export var display_name: String = ""
## The class it is themed for (&"" = any). Anyone who can wear a piece counts.
@export var made_for: StringName = &""
## Item ids. Two may share a slot (e.g. two weapons): either one counts.
@export var pieces: Array[StringName] = []
## From the fewest pieces to the most.
@export var bonuses: Array[SetBonus] = []


static func get_set(p_id: StringName) -> GearSetData:
	if p_id == &"":
		return null
	if not _sets.has(p_id):
		_sets[p_id] = load(SETS_DIR + "%s.tres" % p_id) as GearSetData
	return _sets[p_id]


## The most pieces that can be worn at once: one per slot.
func size() -> int:
	var slots: Dictionary[EquipmentData.Slot, bool] = {}
	for piece: StringName in pieces:
		slots[(ItemDB.get_item(piece) as EquipmentData).slot] = true
	return slots.size()
