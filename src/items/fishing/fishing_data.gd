class_name FishingData
extends GatherData
## A kind of water to fish in (data/gathering/fish_*.tres): its main fish and the
## others that bite there, the Fishing level it needs, how often a bite is a fighter
## (FishFight) and what else hangs on the hook now and then.
## Pure rules; FishingWater and Ripple are the things in the world, the player's Fish
## state is the fishing.

const FIRST_BITE: float = 2.0
const LAST_BITE: float = 6.0
const MAIN_WEIGHT: float = 100.0

## Share of the bites that are big ones and fight back (1 = this fish always does).
@export_range(0.0, 1.0) var fight_chance: float = 0.12
## How strong it is (1 = a big dace). A better rod makes up for some of it.
@export var strength: float = 1.0
## Fish you get for a big one, which pays twice the XP.
@export var big_yield: int = 3
@export var others: Array[FishKind] = []
## Catches a ripple gives before it moves.
@export var catches: Vector2i = Vector2i(3, 5)
## Only a rod that stands the heat can fish here (lava).
@export var hot: bool = false
@export_group("Other finds")
## Chance that it is no fish at all. Lucky rods find more.
@export_range(0.0, 1.0) var find_chance: float = 0.05
@export var gold: Vector2i = Vector2i(5, 15)
## A bag; the gem is GatherData.gem.
@export var bag: ItemData


## What is on the hook.
class Bite:
	extends RefCounted
	var item: ItemData
	var count: int = 1
	var xp: int = 0
	## It fights (FishFight).
	var big: bool = false
	## Its kind always does.
	var always: bool = false
	var strength: float = 1.0


## What came out of the water.
class Haul:
	extends RefCounted
	var item: ItemData
	var count: int = 0
	var gold: int = 0
	var xp: int = 0
	## Not a fish.
	var find: bool = false


func check(character: Character, night: bool = false) -> Result:
	var result: Result = super.check(character, night)
	if result == Result.OK and hot and not character.belt.tool(tool).heatproof:
		return Result.WEAK_TOOL
	return result


## Seconds until the float dips.
func bite_time(character: Character, rng: RandomNumberGenerator) -> float:
	return rng.randf_range(FIRST_BITE, LAST_BITE) / character.belt.tool(tool).speed


## Which fish takes the hook, and whether it is a big one.
func bite(character: Character, rng: RandomNumberGenerator, night: bool = false) -> Bite:
	var kind: FishKind = _pick(character, rng, night)
	var on: Bite = Bite.new()
	on.item = kind.item if kind != null else item
	on.xp = kind.xp if kind != null else xp
	on.strength = kind.strength if kind != null else strength
	var fights: float = kind.fight_chance if kind != null else fight_chance
	on.always = fights >= 1.0
	on.big = rng.randf() < fights
	on.count = rng.randi_range(min_yield, max_yield)
	# Those that always fight have it in their XP.
	if on.big and not on.always:
		on.count = maxi(big_yield, 3)
		on.xp *= 2
	return on


## Null = the main fish.
func _pick(character: Character, rng: RandomNumberGenerator, night: bool) -> FishKind:
	var level: int = character.skill_level(skill)
	var luck: float = character.belt.tool(tool).luck
	var biting: Array[FishKind] = []
	var total: float = MAIN_WEIGHT
	for kind: FishKind in others:
		if level >= kind.skill_level and (night or not kind.night_only):
			biting.append(kind)
			total += kind.pull_of(luck)
	var roll: float = rng.randf() * total - MAIN_WEIGHT
	for kind: FishKind in biting:
		if roll < 0.0:
			break
		roll -= kind.pull_of(luck)
		if roll < 0.0:
			return kind
	return null


func new_fight(character: Character, rng: RandomNumberGenerator, on: Bite) -> FishFight:
	return FishFight.new(on.strength / character.belt.tool(tool).speed, rng)


func find_odds(character: Character) -> float:
	return find_chance * character.belt.tool(tool).luck


## Lands what is `on` the hook: the fish (or a find) goes in the bag, the XP to the
## skill. Null if the hero can't fish here (any more). A big one is always a fish.
func land(character: Character, rng: RandomNumberGenerator, on: Bite, night: bool = false) -> Haul:
	if check(character, night) != Result.OK:
		return null
	var haul: Haul = null
	if not on.big and rng.randf() < find_odds(character):
		haul = _find(character, rng)
	if haul == null:
		haul = Haul.new()
		haul.item = on.item
		haul.count = on.count
		if rng.randf() < character.belt.tool(tool).bonus_yield:
			haul.count += 1
		haul.count -= character.inventory.add(on.item, haul.count)
	haul.xp = on.xp
	character.add_skill_xp(skill, haul.xp)
	return haul


## Half the time gold, else a gem, seldom an old bag. Null if it doesn't fit.
func _find(character: Character, rng: RandomNumberGenerator) -> Haul:
	var haul: Haul = Haul.new()
	haul.find = true
	var roll: float = rng.randf()
	if roll < 0.5:
		haul.gold = rng.randi_range(gold.x, gold.y)
		character.add_gold(haul.gold)
		return haul
	haul.item = gem if roll < 0.88 or bag == null else bag
	haul.count = 1
	if haul.item == null or character.inventory.add(haul.item, 1) > 0:
		return null
	return haul
