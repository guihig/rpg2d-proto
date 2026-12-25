class_name GatherData
extends Resource
## A kind of gathering node (a herb patch, an ore vein, a dead beast): what it gives, the
## skill and level it needs and the XP it pays. Herbs are picked at once
## (Herbalism); veins and bodies take `work_time` with a tool in hand (Mining,
## Skinning). Rules are here (pure, testable); GatherNode is the thing in the world.

enum Result { OK, LOW_SKILL, BAG_FULL, CLOSED, WEAK_TOOL }

@export var id: StringName
@export var display_name: String = "Herb"
## Verb on the prompt ("Pick", "Mine").
@export var verb: String = "Pick"
@export var item: ItemData
@export var min_yield: int = 1
@export var max_yield: int = 2
## The skill it needs and trains: &"gathering" (Herbalism), &"mining" or &"skinning".
@export var skill: StringName = &"gathering"
## Level of `skill` needed.
@export_range(1, 50) var skill_level: int = 1
## XP in `skill` per harvest.
@export var xp: int = 15
## Seconds (game time) until a harvested node grows back.
@export var respawn_time: float = 120.0
@export_group("Work")
## Seconds of holding the key with the plainest tool (0 = picked at once).
@export var work_time: float = 0.0
## The ToolBelt kind that does the work (&"" = bare hands).
@export var tool: StringName = &""
## Sometimes there is a gem inside (for a beast: a fine hide). Lucky tools find more.
@export var gem: ItemData
@export_range(0.0, 1.0) var gem_chance: float = 0.0
## What comes with it for free: 1 to `extra_max` (stone around an ore).
@export var extra: ItemData
@export var extra_max: int = 0
## What the hero swings where no tool of their own is needed (an axe for a trunk).
@export var hand: Texture2D
@export_group("Looks")
## World atlas regions: the node, and what it leaves behind while it regrows.
@export var region: Rect2 = Rect2()
@export var spent_region: Rect2 = Rect2()
## A soft light of this color, for veins in the dark (transparent = none).
@export var glint: Color = Color(0, 0, 0, 0)
## Opens only at night (moonpetals); by day it shows `closed_region`.
@export var night_only: bool = false
@export var closed_region: Rect2 = Rect2()


## Whether it can be picked at this time of day.
func is_open(night: bool) -> bool:
	return night or not night_only


func check(character: Character, night: bool = false) -> Result:
	if not is_open(night):
		return Result.CLOSED
	if character.skill_level(skill) < skill_level:
		return Result.LOW_SKILL
	if not _fits(character.inventory):
		return Result.BAG_FULL
	return Result.OK


## Seconds of work with the tool `character` has.
func work_seconds(character: Character) -> float:
	var used: ToolData = character.belt.tool(tool)
	return work_time / used.speed if used != null else work_time


## Harvests once if check() is OK: puts min..max items in the bag (what doesn't
## fit is lost, at least one always fits), one more if the tool is lucky, and
## gives skill XP. Returns how many items were gathered (0 if it couldn't).
func gather(character: Character, rng: RandomNumberGenerator, night: bool = false) -> int:
	if check(character, night) != Result.OK:
		return 0
	var count: int = rng.randi_range(min_yield, max_yield)
	var used: ToolData = character.belt.tool(tool)
	if used != null and used.bonus_yield > 0.0 and rng.randf() < used.bonus_yield:
		count += 1
	var left: int = character.inventory.add(item, count)
	character.add_skill_xp(skill, xp)
	return count - left


## Chance of the gem with the tool `character` has.
func gem_odds(character: Character) -> float:
	var used: ToolData = character.belt.tool(tool)
	return gem_chance * (used.luck if used != null else 1.0)


## Rolls for the gem of one harvest and puts it in the bag. Null = none found.
func find_gem(character: Character, rng: RandomNumberGenerator) -> ItemData:
	if gem == null or rng.randf() >= gem_odds(character):
		return null
	return gem if character.inventory.add(gem, 1) == 0 else null


## Puts the `extra` of one harvest in the bag. Returns how many there were.
func find_extra(character: Character, rng: RandomNumberGenerator) -> int:
	if extra == null or extra_max <= 0:
		return 0
	var count: int = rng.randi_range(1, extra_max)
	return count - character.inventory.add(extra, count)


func _fits(inventory: Inventory) -> bool:
	if inventory.free_slot() >= 0 or inventory.goes_in_pouch(item):
		return true
	for stack: ItemStack in inventory.slots:
		if stack != null and stack.item == item and stack.count < item.stack_size:
			return true
	return false
