class_name Character
extends RefCounted
## The player's persistent character: class, level, skills, inventory, gear.
## Pure data + rules (no nodes), so it is fully testable and serializable.
## The Player scene reads it and applies stat_block() + modifiers().

signal stats_changed
signal leveled_up(level: int)
signal skill_leveled(skill_id: StringName, level: int)
signal gold_changed(gold: int)

const SKILLS: Array[StringName] = [
	&"melee",
	&"ranged",
	&"magic",
	&"defense",
	&"mining",
	&"skinning",
	&"gathering",
	&"fishing",
	&"farming",
	&"smithing",
	&"leatherworking",
	&"alchemy",
	&"cooking",
]
## `gathering` and `smithing` keep their first ids, which saves and data use.
const SKILL_NAMES: Dictionary[StringName, String] = {
	&"melee": "Melee",
	&"ranged": "Ranged",
	&"magic": "Magic",
	&"defense": "Defense",
	&"mining": "Mining",
	&"skinning": "Skinning",
	&"gathering": "Herbalism",
	&"fishing": "Fishing",
	&"farming": "Farming",
	&"smithing": "Blacksmithing",
	&"leatherworking": "Leatherworking",
	&"alchemy": "Alchemy",
	&"cooking": "Cooking",
}
## Stat bonus per skill level above 1: [stat, flat per level]. Skills not listed (the
## gathering and crafting ones) give no stats; they unlock things (see RecipeData).
const SKILL_BONUS: Dictionary[StringName, Array] = {
	&"melee": [&"attack", 0.3],
	&"ranged": [&"attack", 0.3],
	&"magic": [&"magic", 0.3],
	&"defense": [&"defense", 0.5],
}
## Backpack size with no bags (see BagSlots).
const INVENTORY_SIZE: int = BagSlots.BASE_SIZE
const STASH_SIZE: int = 48
const SOURCE_EQUIPMENT: StringName = &"equipment"
const SOURCE_SKILLS: StringName = &"skills"
const SOURCE_TALENTS: StringName = &"talents"

var class_data: ClassData
var level: int = 1:
	set(value):
		level = value
		if talents != null:
			talents.level = value
## XP into the current level.
var xp: int = 0
var skill_xp: Dictionary[StringName, int] = {}
var inventory: Inventory = Inventory.new(INVENTORY_SIZE)
var stash: Inventory = Inventory.new(STASH_SIZE)
## The arrows picked in the bag to shoot first (&"" = the strongest). Saved.
var nocked: StringName = &""
## Four bag slots that grow `inventory`.
var bags: BagSlots = BagSlots.new(inventory)
## Pickaxe, knife and quiver, worn apart from the bag.
var belt: ToolBelt = ToolBelt.new(inventory)
## The meal whose bonus still lasts. Saved.
var meal: Meal = Meal.new()
## Their own camp, and how well rested they are. Saved.
var camp: HomeCamp = HomeCamp.new()
## Their land and house, and the bosses they have beaten. Saved.
var home: Homestead = Homestead.new()
var gold: int = 0
var quests: QuestLog = QuestLog.new()
var talents: TalentBook
## Story/progress switches (e.g. &"reached_hollow"). Saved.
var flags: Dictionary[StringName, bool] = {}
var equipment: Dictionary[EquipmentData.Slot, ItemStack] = {}
## The body chosen at creation (skin, hair, eyes, face). Saved.
var appearance: Appearance = Appearance.new()
## The land the hero is in (Lands) and where they last stood in it (Continue
## puts them back).
var land: StringName = Lands.HOME
var world_position: Vector2 = Vector2.ZERO
var has_world_position: bool = false
## World time and raid lockouts. Saved.
var clock: WorldClock = WorldClock.new()
## What is done in the current run of each open dungeon. Saved.
var dungeon_runs: DungeonRuns = DungeonRuns.new()


func _init(p_class: ClassData = null) -> void:
	class_data = p_class
	inventory.add_pouch()
	talents = TalentBook.new(p_class)
	talents.level = level
	talents.changed.connect(stats_changed.emit)
	meal.changed.connect(stats_changed.emit)
	for skill: StringName in SKILLS:
		skill_xp[skill] = 0
	_sync_talent_points()


## New character with the class's starting items equipped (or in the bag),
## looking like `body` (default: the class's default appearance).
static func create(p_class: ClassData, body: Appearance = null) -> Character:
	var character: Character = Character.new(p_class)
	if body != null:
		character.appearance = body.duplicate_look()
	elif p_class != null:
		character.appearance = Appearance.from_dict(p_class.default_appearance)
	for item: ItemData in p_class.starting_items:
		var stack: ItemStack = ItemStack.new(item, item.bundle)
		var equipment_item: EquipmentData = item as EquipmentData
		if (
			equipment_item != null
			and p_class.can_use(item)
			and not character.equipment.has(equipment_item.slot)
		):
			character.equipment[equipment_item.slot] = stack
		else:
			character.inventory.add_stack(stack)
	character._sync_gear_powers()
	return character


# --- Levels -------------------------------------------------------------


func xp_to_next() -> int:
	return XpCurve.xp_to_next(level)


## Adds XP and returns how many levels were gained.
func add_xp(amount: int) -> int:
	if amount <= 0 or level >= XpCurve.MAX_LEVEL:
		return 0
	xp += amount
	var gained: int = 0
	while level < XpCurve.MAX_LEVEL and xp >= xp_to_next():
		xp -= xp_to_next()
		level += 1
		gained += 1
		leveled_up.emit(level)
	if level >= XpCurve.MAX_LEVEL:
		xp = 0
	if gained > 0:
		stats_changed.emit()
	return gained


# --- Gold ---------------------------------------------------------------


func add_gold(amount: int) -> void:
	if amount <= 0:
		return
	gold += amount
	gold_changed.emit(gold)


## Spends gold if there is enough. Returns false (and spends nothing) otherwise.
func spend_gold(amount: int) -> bool:
	if amount < 0 or amount > gold:
		return false
	gold -= amount
	gold_changed.emit(gold)
	return true


# --- Echo ---------------------------------------------------------------


func equipped_echo() -> EchoData:
	var stack: ItemStack = equipped(EquipmentData.Slot.ECHO)
	return stack.item as EchoData if stack != null else null


# --- Quests & flags -----------------------------------------------------


func has_flag(flag: StringName) -> bool:
	return flags.get(flag, false)


func set_flag(flag: StringName) -> void:
	flags[flag] = true


func quest_state(quest: QuestData) -> QuestLog.Status:
	return quests.state_of(quest, inventory)


## Completes a READY quest and pays its rewards. `rng` rolls reward gear.
## Returns the reward stacks given (for UI), or [] if it couldn't complete.
func turn_in(quest: QuestData, rng: RandomNumberGenerator) -> Array[ItemStack]:
	var given: Array[ItemStack] = []
	if not quests.complete(quest, inventory):
		return given
	add_gold(quest.reward_gold)
	add_xp(quest.xp_reward())
	for item: ItemData in quest.reward_items:
		given.append(ItemStack.new(item, 1))
	if quest.reward_gear_rarity >= 0:
		var gear: ItemStack = _reward_gear(quest.reward_gear_rarity, quest.reward_gear_tier, rng)
		if gear != null:
			given.append(gear)
	for stack: ItemStack in given:
		if inventory.add_stack(stack) > 0:
			stash.add_stack(stack)  # bag full: it goes to the stash
	return given


## Random usable gear of `tier` and `rarity`, or of the closest rarity the class has.
func _reward_gear(rarity: int, tier: int, rng: RandomNumberGenerator) -> ItemStack:
	var options: Array[ItemData] = []
	var best_gap: int = 99
	for item: ItemData in ItemDB.all_items():
		if not (item is EquipmentData and class_data.can_use(item)) or item is EchoData:
			continue
		if (item as EquipmentData).is_boss_only() or (item as EquipmentData).tier != tier:
			continue
		var gap: int = absi(item.rarity - rarity)
		if gap < best_gap:
			best_gap = gap
			options.clear()
		if gap == best_gap:
			options.append(item)
	if options.is_empty():
		return null
	var stack: ItemStack = ItemStack.new(options[rng.randi_range(0, options.size() - 1)], 1)
	stack.roll_affixes(rng)
	return stack


# --- Skills -------------------------------------------------------------


func skill_level(skill: StringName) -> int:
	return XpCurve.skill_level_for_xp(skill_xp.get(skill, 0))


## Adds skill XP; returns the new level if it went up, else 0.
func add_skill_xp(skill: StringName, amount: int) -> int:
	if not skill_xp.has(skill) or amount <= 0:
		return 0
	var before: int = skill_level(skill)
	skill_xp[skill] += amount
	var after: int = skill_level(skill)
	if after > before:
		_sync_talent_points()
		skill_leveled.emit(skill, after)
		stats_changed.emit()
		return after
	return 0


## Talent points earned by using combat skills (TalentBook).
func _sync_talent_points() -> void:
	var points: int = 0
	if class_data != null:
		for skill: StringName in [class_data.main_skill, &"defense"]:
			points += floori(float(skill_level(skill)) / TalentBook.SKILL_LEVELS_PER_POINT)
	talents.skill_points = points


# --- Stats --------------------------------------------------------------


func stat_block() -> StatBlock:
	return class_data.stats_at_level(level)


## Equipment, set, talent and skill bonuses, as StatModifiers tagged by source.
func modifiers() -> Array[StatModifier]:
	var result: Array[StatModifier] = []
	for stack: ItemStack in equipment.values():
		result.append_array(stack.modifiers(SOURCE_EQUIPMENT))
	for bonus: SetBonus in GearSets.active(equipment):
		result.append_array(bonus.modifiers_for(class_data, SOURCE_EQUIPMENT))
	result.append_array(talents.modifiers(SOURCE_TALENTS))
	result.append_array(meal.modifiers())
	for skill: StringName in SKILLS:
		var bonus_levels: int = skill_level(skill) - 1
		if bonus_levels > 0 and SKILL_BONUS.has(skill):
			var bonus: Array = SKILL_BONUS[skill]
			result.append(
				StatModifier.create(bonus[0], bonus[1] * bonus_levels, 0.0, SOURCE_SKILLS)
			)
	return result


# --- Equipment ----------------------------------------------------------


func equipped(slot: EquipmentData.Slot) -> ItemStack:
	return equipment.get(slot)


## GearLooks ids of the armor worn, in slot order (what the character looks like).
func looks() -> Array[StringName]:
	var out: Array[StringName] = []
	for slot: EquipmentData.Slot in EquipmentData.ARMOR_SLOTS:
		var stack: ItemStack = equipment.get(slot)
		if stack != null and (stack.item as EquipmentData).look != &"":
			out.append((stack.item as EquipmentData).look)
	return out


func can_equip(stack: ItemStack) -> bool:
	return stack != null and class_data.can_use(stack.item)


## Equips the item in inventory slot `index`, swapping out what was there.
func equip_from_inventory(index: int) -> bool:
	var stack: ItemStack = inventory.slots[index]
	if not can_equip(stack):
		return false
	var slot: EquipmentData.Slot = (stack.item as EquipmentData).slot
	inventory.slots[index] = equipment.get(slot)  # swap (may be null)
	equipment[slot] = stack
	_sync_gear_powers()
	inventory.changed.emit()
	stats_changed.emit()
	return true


## Moves the equipped item back to the bag. Fails if the bag is full.
func unequip(slot: EquipmentData.Slot) -> bool:
	var stack: ItemStack = equipment.get(slot)
	if stack == null or inventory.free_slot() < 0:
		return false
	inventory.add_stack(stack)
	equipment.erase(slot)
	_sync_gear_powers()
	stats_changed.emit()
	return true


## Legendary powers and set bonuses work like talents: TalentBook.value adds them up.
func _sync_gear_powers() -> void:
	talents.set_gear_specials(GearSets.specials(equipment))


## A save from before bows and arrows: the class's first ones, and its first main
## weapon if that hand is empty now.
func _hand_out_ranged_gear() -> void:
	for item: ItemData in class_data.starting_items:
		var gear: EquipmentData = item as EquipmentData
		if gear != null and not gear.is_armor() and not equipment.has(gear.slot):
			equipment[gear.slot] = ItemStack.new(gear, 1)
		elif item is AmmoData and inventory.add(item, item.bundle) > 0:
			stash.add(item, item.bundle)


# --- Save data ----------------------------------------------------------


func to_dict() -> Dictionary:
	var gear: Dictionary = {}
	for slot: EquipmentData.Slot in equipment:
		gear[EquipmentData.Slot.find_key(slot)] = equipment[slot].to_dict()
	var skills: Dictionary = {}
	for skill: StringName in skill_xp:
		skills[String(skill)] = skill_xp[skill]
	return {
		"class_id": String(class_data.id),
		"level": level,
		"xp": xp,
		"skills": skills,
		"equipment": gear,
		"appearance": appearance.to_dict(),
		"land": String(land),
		"world_position": [world_position.x, world_position.y] if has_world_position else [],
		"inventory": inventory.to_array(),
		"pouch": inventory.pouch.to_array(),
		"tools": belt.to_dict(),
		"nocked": String(nocked),
		"meal": meal.to_dict(),
		"camp": camp.to_dict(),
		"home": home.to_dict(),
		"bags": bags.to_array(),
		"stash": stash.to_array(),
		"gold": gold,
		"quests": quests.to_dict(),
		"talents": talents.to_array(),
		"flags": flags.keys().map(func(f: StringName) -> String: return String(f)),
		"clock": clock.to_dict(),
		"dungeon_runs": dungeon_runs.to_dict(),
	}


## `class_lookup` maps a class id to its ClassData (GameState provides it).
static func from_dict(d: Dictionary, class_lookup: Callable) -> Character:
	var p_class: ClassData = class_lookup.call(StringName(d.get("class_id", "")))
	if p_class == null:
		push_error("Character: unknown class '%s'" % d.get("class_id", ""))
		return null
	var character: Character = Character.new(p_class)
	character.level = clampi(int(d.get("level", 1)), 1, XpCurve.MAX_LEVEL)
	character.xp = maxi(0, int(d.get("xp", 0)))
	var skills: Dictionary = d.get("skills", {})
	for skill: StringName in SKILLS:
		character.skill_xp[skill] = maxi(0, int(skills.get(String(skill), 0)))
	character.land = Lands.known(StringName(str(d.get("land", Lands.HOME))))
	var at: Array = d.get("world_position", [])
	if at.size() == 2:
		character.world_position = Vector2(float(at[0]), float(at[1]))
		character.has_world_position = true
	if d.has("appearance"):
		character.appearance = Appearance.from_dict(d.appearance)
	else:
		character.appearance = Appearance.from_dict(p_class.default_appearance)
	var gear: Dictionary = d.get("equipment", {})
	for slot_name: String in gear:
		if not EquipmentData.Slot.has(slot_name):
			continue
		var stack: ItemStack = ItemStack.from_dict(gear[slot_name])
		if stack != null:
			# By the item, not the name: wands used to be main weapons.
			character.equipment[(stack.item as EquipmentData).slot] = stack
	character.bags.load_array(d.get("bags", []))
	if d.has("home"):
		character.home.load_dict(d.home)
	character.stash.resize(STASH_SIZE + character.home.extra_stash())
	var overflow: Array[ItemStack] = character.inventory.load_array(d.get("inventory", []))
	var stash_overflow: Array[ItemStack] = character.stash.load_array(d.get("stash", []))
	character.inventory.pouch.load_array(d.get("pouch", []))
	character.belt.load_dict(d.get("tools", {}))
	# Saves from before the pouch kept materials in the bag.
	overflow = character.inventory.stow_materials(overflow)
	# Old saves had a 24-slot bag: whatever no longer fits waits in the stash.
	for stack: ItemStack in overflow + stash_overflow:
		character.stash.add_stack(stack)
	character.nocked = StringName(str(d.get("nocked", "")))
	if not d.has("nocked"):
		character._hand_out_ranged_gear()
	character.meal.load_dict(d.get("meal", {}))
	character.camp.load_dict(d.get("camp", {}))
	character.gold = maxi(0, int(d.get("gold", 0)))
	character.quests.load_dict(d.get("quests", {}))
	character._sync_talent_points()
	character._sync_gear_powers()
	character.talents.load_array(d.get("talents", []))
	for flag: Variant in d.get("flags", []):
		character.flags[StringName(str(flag))] = true
	character.clock.load_dict(d.get("clock", {}))
	character.dungeon_runs.load_dict(d.get("dungeon_runs", {}))
	if not d.has("home"):  # from before there were trophies
		for boss: StringName in character.dungeon_runs.bosses_done():
			character.home.trophies.beat(boss)
	return character
