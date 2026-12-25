class_name HomeCamp
extends RefCounted
## The hero's own camp (Character.camp): which kit stands where, what is in its chest, and
## how long they are still well rested. One camp at a time; it stays until it is packed up.
## Pure data, saved. CampSite is the thing in the world.

## Put up or packed up.
signal changed

const FIREWOOD: StringName = &"firewood"
const CHEST_SIZE: int = 12
## A night in a tent: this much more experience from kills, for this long (game time).
const RESTED_XP: float = 0.1
const RESTED_TIME: float = 600.0

## Null = no camp.
var kit: CampKitData
var land: StringName = &""
var at: Vector2 = Vector2.ZERO
## Only the full camp has one, but what is in it is never lost.
var chest: Inventory = Inventory.new(CHEST_SIZE)
var rested_left: float = 0.0


func is_up() -> bool:
	return kit != null


## Whether the camp has a tent to sleep in (and to wake in after a defeat).
func has_tent() -> bool:
	return is_up() and kit.size >= CampKitData.Size.TENT


func is_full() -> bool:
	return is_up() and kit.size == CampKitData.Size.FULL


## Puts `new_kit` up out of `character`'s bag, with one firewood for the fire. A camp that
## still stands somewhere is packed up first. False (and nothing changes) without them.
func pitch(character: Character, new_kit: CampKitData, new_land: StringName, spot: Vector2) -> bool:
	if not can_pitch(character, new_kit):
		return false
	var bag: Inventory = character.inventory
	bag.remove(FIREWOOD, 1)
	if new_kit.size != CampKitData.Size.FIRE:
		bag.remove(new_kit.id, 1)
	pack_up(character)
	kit = new_kit
	land = new_land
	at = spot
	changed.emit()
	return true


func can_pitch(character: Character, new_kit: CampKitData) -> bool:
	var bag: Inventory = character.inventory
	return bag.count_of(FIREWOOD) > 0 and bag.count_of(new_kit.id) > 0


## Takes the camp down. The kit goes back to the bag, and what is in the chest to the
## stash in town (what doesn't fit there waits for the next camp).
func pack_up(character: Character) -> void:
	if not is_up():
		return
	if kit.size != CampKitData.Size.FIRE and character.inventory.add(kit, 1) > 0:
		character.stash.add(kit, 1)
	for i: int in chest.slots.size():
		var stack: ItemStack = chest.slots[i]
		if stack == null:
			continue
		var left: int = character.stash.add_stack(stack)
		if left > 0:
			stack.count = left
		else:
			chest.slots[i] = null
	kit = null
	changed.emit()


# --- Well rested ----------------------------------------------------------


func sleep_well() -> void:
	rested_left = RESTED_TIME


func tick(delta: float) -> void:
	rested_left = maxf(0.0, rested_left - delta)


## Experience for a kill worth `amount`.
func xp(amount: int) -> int:
	return roundi(amount * (1.0 + RESTED_XP)) if rested_left > 0.0 else amount


func to_dict() -> Dictionary:
	var d: Dictionary = {"chest": chest.to_array(), "rested": rested_left}
	if is_up():
		d["kit"] = String(kit.id)
		d["land"] = String(land)
		d["at"] = [at.x, at.y]
	return d


func load_dict(d: Dictionary) -> void:
	kit = ItemDB.get_item(StringName(str(d.get("kit", "")))) as CampKitData
	land = StringName(str(d.get("land", "")))
	var spot: Array = d.get("at", [])
	if spot.size() == 2:
		at = Vector2(spot[0], spot[1])
	else:
		kit = null
	chest.load_array(d.get("chest", []))
	rested_left = clampf(float(d.get("rested", 0.0)), 0.0, RESTED_TIME)
