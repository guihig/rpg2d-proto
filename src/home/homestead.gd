class_name Homestead
extends RefCounted
## The hero's own land and house (Character.home): which plots they own, where the house
## stands, its rooms and furniture, and the bosses whose trophies they may hang. One house;
## it can move to another plot with everything in it. Pure data and rules, saved.
## HomePlot is the plot in the world, HomeInterior the house inside.

## Something was bought, built or moved: whoever shows the home draws it again.
signal changed

enum Result { OK, OWNED, NEEDS_ROOM, MISSING, NO_GOLD, NO_PLOT }

const CABIN: StringName = &"cabin"
const KITCHEN: StringName = &"kitchen"
const WORKSHOP: StringName = &"workshop"
const STOREROOM: StringName = &"storeroom"
const HALL: StringName = &"hall"
## Slots the storeroom adds to the stash, here and in every town.
const STORE_SIZE: int = 24
## A meal eaten in a house with a kitchen lasts this much longer.
const TABLE_STRETCH: float = 1.5

## Lands with a plot of yours.
var plots: Array[StringName] = []
## Where the house stands (&"" = nowhere yet).
var land: StringName = &""
var rooms: Array[StringName] = []
## Furniture id -> pieces in storage.
var stored: Dictionary[StringName, int] = {}
## Furniture in the house: [id, feet (px)].
var placed: Array[Array] = []
## The bosses they have beaten, for the trophy hall.
var trophies: TrophyWall = TrophyWall.new()
## The beds on their plots.
var garden: Garden = Garden.new()


func owns(p_land: StringName) -> bool:
	return p_land in plots


func has_house() -> bool:
	return CABIN in rooms


func has_room(id: StringName) -> bool:
	return id in rooms


## The house's picture (HomeSheet): it grows with its rooms.
func look() -> StringName:
	if rooms.size() >= 4:
		return &"manor"
	return &"house" if rooms.size() >= 2 else &"cabin"


## The places it counts as for quests (EXPLORE): own_plot, own_<room>, own_room for any
## room after the cabin, and own_bed in the garden.
func places() -> Array[StringName]:
	var out: Array[StringName] = []
	if not plots.is_empty():
		out.append(&"own_plot")
	for room: StringName in rooms:
		out.append(StringName("own_%s" % room))
	if rooms.size() > 1:
		out.append(&"own_room")
	if garden.has_any():
		out.append(&"own_bed")
	return out


## Stash slots on top of the hero's own.
func extra_stash() -> int:
	return STORE_SIZE if has_room(STOREROOM) else 0


# --- Land -------------------------------------------------------------------


func check_plot(character: Character, plot: HomePlotData) -> Result:
	if owns(plot.land):
		return Result.OWNED
	return Result.OK if character.gold >= plot.price else Result.NO_GOLD


func buy_plot(character: Character, plot: HomePlotData) -> bool:
	if check_plot(character, plot) != Result.OK:
		return false
	character.spend_gold(plot.price)
	plots.append(plot.land)
	changed.emit()
	return true


func check_move(character: Character, to: StringName, gold: int) -> Result:
	if not has_house() or land == to:
		return Result.OWNED
	if not owns(to):
		return Result.NO_PLOT
	return Result.OK if character.gold >= gold else Result.NO_GOLD


## Brings the house, everything in it included, to another plot of yours.
func move(character: Character, to: StringName, gold: int) -> bool:
	if check_move(character, to, gold) != Result.OK:
		return false
	character.spend_gold(gold)
	land = to
	changed.emit()
	return true


# --- Rooms --------------------------------------------------------------------


func check_room(character: Character, room: HomeRoomData, on: StringName) -> Result:
	if has_room(room.id):
		return Result.OWNED
	if not owns(on):
		return Result.NO_PLOT
	if room.needs != &"" and not has_room(room.needs):
		return Result.NEEDS_ROOM
	return _can_pay(character, room.cost, room.gold)


## Builds `room` on the plot in `on` (the first one decides where the house stands).
func build(character: Character, room: HomeRoomData, on: StringName) -> bool:
	if check_room(character, room, on) != Result.OK:
		return false
	_pay(character, room.cost, room.gold)
	rooms.append(room.id)
	if room.id == CABIN:
		land = on
	character.stash.resize(Character.STASH_SIZE + extra_stash())
	changed.emit()
	return true


# --- Furniture ------------------------------------------------------------------


func check_piece(character: Character, piece: FurnitureData) -> Result:
	return _can_pay(character, piece.cost, piece.gold)


func buy_piece(character: Character, piece: FurnitureData) -> bool:
	if check_piece(character, piece) != Result.OK:
		return false
	_pay(character, piece.cost, piece.gold)
	store(piece.id)
	return true


func store(id: StringName) -> void:
	stored[id] = stored.get(id, 0) + 1


## Takes one out of storage and puts it at `at`. False without one.
func put_down(id: StringName, at: Vector2) -> bool:
	if stored.get(id, 0) <= 0:
		return false
	stored[id] -= 1
	placed.append([id, at])
	changed.emit()
	return true


## Back into storage.
func pick_up(index: int) -> void:
	store(placed[index][0])
	placed.remove_at(index)
	changed.emit()


func placed_count(id: StringName) -> int:
	return placed.filter(func(entry: Array) -> bool: return entry[0] == id).size()


# --- Saving -------------------------------------------------------------------------


func to_dict() -> Dictionary:
	var stock: Dictionary = {}
	for id: StringName in stored:
		if stored[id] > 0:
			stock[String(id)] = stored[id]
	return {
		"plots": _strings(plots),
		"land": String(land),
		"rooms": _strings(rooms),
		"stored": stock,
		"placed": placed.map(func(e: Array) -> Array: return [String(e[0]), e[1].x, e[1].y]),
		"trophies": trophies.to_dict(),
		"garden": garden.to_dict(),
	}


## Unknown rooms and furniture (from another version) are dropped.
func load_dict(d: Dictionary) -> void:
	var catalog: HomeCatalog = HomeCatalog.open()
	plots = _names(d.get("plots", []))
	land = StringName(str(d.get("land", "")))
	rooms = _names(d.get("rooms", [])).filter(
		func(id: StringName) -> bool: return catalog.room(id) != null
	)
	stored.clear()
	var stock: Dictionary = d.get("stored", {})
	for id: String in stock:
		if catalog.piece(StringName(id)) != null:
			stored[StringName(id)] = maxi(0, int(stock[id]))
	placed.clear()
	for entry: Array in d.get("placed", []):
		if entry.size() == 3 and catalog.piece(StringName(str(entry[0]))) != null:
			placed.append([StringName(str(entry[0])), Vector2(entry[1], entry[2])])
	trophies.load_dict(d.get("trophies", {}))
	garden.load_dict(d.get("garden", {}))
	if catalog.plot(land) == null:
		land = &""
		rooms.clear()


static func _can_pay(character: Character, cost: Array[RecipeIngredient], gold: int) -> Result:
	for part: RecipeIngredient in cost:
		if character.inventory.count_of(part.item.id) < part.count:
			return Result.MISSING
	return Result.OK if character.gold >= gold else Result.NO_GOLD


static func _pay(character: Character, cost: Array[RecipeIngredient], gold: int) -> void:
	for part: RecipeIngredient in cost:
		character.inventory.remove(part.item.id, part.count)
	character.spend_gold(gold)


static func _strings(names: Array[StringName]) -> Array:
	return names.map(func(n: StringName) -> String: return String(n))


static func _names(list: Array) -> Array[StringName]:
	var out: Array[StringName] = []
	for entry: Variant in list:
		out.append(StringName(str(entry)))
	return out
