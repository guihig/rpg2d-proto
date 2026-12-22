class_name GatherData
extends Resource
## A kind of gathering node (a herb patch, an ore vein): what it gives, the
## Gathering level it needs and the XP it pays. Rules are here (pure,
## testable); GatherNode is the thing in the world.

enum Result { OK, LOW_SKILL, BAG_FULL }

const SKILL: StringName = &"gathering"

@export var id: StringName
@export var display_name: String = "Herb"
## Verb on the prompt ("Pick", "Mine").
@export var verb: String = "Pick"
@export var item: ItemData
@export var min_yield: int = 1
@export var max_yield: int = 2
## Gathering level needed.
@export_range(1, 50) var skill_level: int = 1
## Gathering XP per harvest.
@export var xp: int = 15
## Seconds (game time) until a harvested node grows back.
@export var respawn_time: float = 120.0
## World atlas regions: the node, and what it leaves behind while it regrows.
@export var region: Rect2 = Rect2()
@export var spent_region: Rect2 = Rect2()


func check(character: Character) -> Result:
	if character.skill_level(SKILL) < skill_level:
		return Result.LOW_SKILL
	if not _fits(character.inventory):
		return Result.BAG_FULL
	return Result.OK


## Harvests once if check() is OK: puts min..max items in the bag (what doesn't
## fit is lost, at least one always fits) and gives Gathering XP. Returns how
## many items were gathered (0 if it couldn't).
func gather(character: Character, rng: RandomNumberGenerator) -> int:
	if check(character) != Result.OK:
		return 0
	var count: int = rng.randi_range(min_yield, max_yield)
	var left: int = character.inventory.add(item, count)
	character.add_skill_xp(SKILL, xp)
	return count - left


func _fits(inventory: Inventory) -> bool:
	if inventory.free_slot() >= 0:
		return true
	for stack: ItemStack in inventory.slots:
		if stack != null and stack.item == item and stack.count < item.stack_size:
			return true
	return false
