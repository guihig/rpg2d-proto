class_name Garden
extends RefCounted
## The hero's garden beds (Homestead.garden): up to MAX_BEDS on every plot they own, with or
## without a house on it, dug one at a time. The rules of digging, planting and harvesting.
## GardenPatch is a bed in the world. Pure, saved.

signal changed

enum Result { OK, FULL, MISSING, NO_GOLD, NO_PLOT, LOW_SKILL, WRONG_LAND, TAKEN, BAG_FULL }

const SKILL: StringName = &"farming"
const COMPOST: StringName = &"compost"
const MAX_BEDS: int = 6
## The land where everything grows.
const ANY_SOIL: StringName = &"midwater"
## One harvest in so many is a prize: twice as much of it, and twice the experience.
const PRIZE_CHANCE: float = 0.06
## How often the leaves are worth keeping: a sack of compost.
const COMPOST_CHANCE: float = 0.3

## Land -> its beds, in the order they were dug.
var _beds: Dictionary[StringName, Array] = {}


## What a harvest gave.
class Harvest:
	var count: int = 0
	var xp: int = 0
	var prize: bool = false
	var compost: bool = false


func beds(land: StringName) -> Array[GardenBed]:
	var out: Array[GardenBed] = []
	out.assign(_beds.get(land, []))
	return out


func has_any() -> bool:
	return not _beds.is_empty()


## What the next bed in `land` costs in gold; the materials are the same for each.
func next_gold(land: StringName) -> int:
	return HomeCatalog.open().bed_gold[mini(beds(land).size(), MAX_BEDS - 1)]


func check_dig(character: Character, land: StringName) -> Result:
	if not character.home.owns(land):
		return Result.NO_PLOT
	if beds(land).size() >= MAX_BEDS:
		return Result.FULL
	for part: RecipeIngredient in HomeCatalog.open().bed_cost:
		if character.inventory.count_of(part.item.id) < part.count:
			return Result.MISSING
	return Result.OK if character.gold >= next_gold(land) else Result.NO_GOLD


func dig(character: Character, land: StringName) -> bool:
	if check_dig(character, land) != Result.OK:
		return false
	for part: RecipeIngredient in HomeCatalog.open().bed_cost:
		character.inventory.remove(part.item.id, part.count)
	character.spend_gold(next_gold(land))
	if not _beds.has(land):
		_beds[land] = []
	_beds[land].append(GardenBed.new())
	changed.emit()
	return true


func check_plant(character: Character, land: StringName, bed: GardenBed, seeds: SeedData) -> Result:
	if bed.seeds != null:
		return Result.TAKEN
	if character.inventory.count_of(seeds.id) == 0:
		return Result.MISSING
	if not seeds.grows_in(land):
		return Result.WRONG_LAND
	if character.skill_level(SKILL) < seeds.level:
		return Result.LOW_SKILL
	return Result.OK


## Plants a bag of `seeds`, with a sack of compost if there is one and it is wanted.
func plant(
	character: Character, land: StringName, bed: GardenBed, seeds: SeedData, compost: bool = false
) -> bool:
	if check_plant(character, land, bed, seeds) != Result.OK:
		return false
	character.inventory.remove(seeds.id, 1)
	var fed: bool = compost and character.inventory.count_of(COMPOST) > 0
	if fed:
		character.inventory.remove(COMPOST, 1)
	bed.plant(seeds, fed, character.clock.time)
	return true


## Takes what is ripe; the bed is free again. Null if nothing is, or it wouldn't fit.
func harvest(
	character: Character, land: StringName, bed: GardenBed, rng: RandomNumberGenerator
) -> Harvest:
	if bed.stage(character.clock.time) != GardenBed.Stage.RIPE:
		return null
	var seeds: SeedData = bed.seeds
	var inventory: Inventory = character.inventory
	if inventory.free_slot() < 0 and not inventory.goes_in_pouch(seeds.crop):
		return null
	var out: Harvest = Harvest.new()
	out.count = rng.randi_range(seeds.min_yield, seeds.max_yield)
	out.count += int(seeds.likes(land))
	out.count += GardenBed.COMPOST_YIELD if bed.composted else 0
	out.xp = seeds.xp
	out.prize = rng.randf() < PRIZE_CHANCE
	if out.prize:
		out.count *= 2
		out.xp *= 2
	out.compost = rng.randf() < COMPOST_CHANCE
	inventory.add(seeds.crop, out.count)
	if out.compost:
		inventory.add(ItemDB.get_item(COMPOST), 1)
	character.add_skill_xp(SKILL, out.xp)
	bed.clear()
	return out


func to_dict() -> Dictionary:
	var out: Dictionary = {}
	for land: StringName in _beds:
		out[String(land)] = beds(land).map(func(bed: GardenBed) -> Dictionary: return bed.to_dict())
	return out


func load_dict(d: Dictionary) -> void:
	_beds.clear()
	for land: String in d:
		_beds[StringName(land)] = []
		for saved: Dictionary in (d[land] as Array).slice(0, MAX_BEDS):
			var bed: GardenBed = GardenBed.new()
			bed.load_dict(saved)
			_beds[StringName(land)].append(bed)
