extends RefCounted
## Builds the gear sets (data/sets/<id>.tres) and marks their pieces. The items
## themselves come from the weapon and armor content; list them here by id.
##
## A set: id -> [name, class it is themed for (&"" = any), [item ids], bonuses]
## A bonus: [pieces worn, [[stat, flat, percent?], ...], {special: value}, text]
## (the last two are optional). Stat &"power" is the wearer's attack stat.
## Specials are the ones talents and legendaries use; `text` explains them only,
## stats describe themselves.

const LegendarySets = preload("res://tools/content/legendary_sets.gd")
const DungeonGear = preload("res://tools/content/dungeon_gear.gd")

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Runs after every item is saved and before anything refers to them.
func build_sets(items: Dictionary[StringName, ItemData]) -> void:
	var all: Array[Dictionary] = [LegendarySets.DEFS]
	for defs: Dictionary in all + DungeonGear.sets():
		for id: StringName in defs:
			_build(id, defs[id], items)


func _build(id: StringName, def: Array, items: Dictionary[StringName, ItemData]) -> void:
	var gear_set: GearSetData = GearSetData.new()
	gear_set.id = id
	gear_set.display_name = def[0]
	gear_set.made_for = def[1]
	gear_set.pieces.assign(def[2])
	for values: Array in def[3]:
		var bonus: SetBonus = SetBonus.new()
		bonus.pieces = values[0]
		for m: Array in values[1]:
			bonus.modifiers.append(StatModifier.create(m[0], m[1], m[2] if m.size() > 2 else 0.0))
		if values.size() > 2:
			bonus.specials.assign(values[2])
			bonus.text = values[3]
		gear_set.bonuses.append(bonus)
	_builder.call(&"_save", gear_set, "res://data/sets/%s.tres" % id)
	for piece: StringName in gear_set.pieces:
		var item: EquipmentData = items.get(piece) as EquipmentData
		if item == null:
			push_error("Set %s: there is no gear called %s" % [id, piece])
			continue
		item.set_id = id
		items[piece] = _builder.call(&"_save", item, "res://data/items/%s.tres" % piece)
