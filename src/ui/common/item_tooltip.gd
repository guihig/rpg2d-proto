class_name ItemTooltip
extends RefCounted
## Builds the description of an ItemStack as [text, color] lines, shared by every
## screen (drawn directly, or as BBCode for RichTextLabels), in ink for the
## book's pages.


static func lines(stack: ItemStack, class_data: ClassData = null) -> Array[Array]:
	var result: Array[Array] = []
	if stack == null:
		return result
	var item: ItemData = stack.item
	var title: String = stack.display_name()
	if stack.count > 1:
		title += " x%d" % stack.count
	result.append([title, Paper.rarity(item)])
	result.append(["%s · %s" % [item.get_rarity_name(), item.get_type_label()], Paper.DIM])
	var echo: EchoData = item as EchoData
	if echo != null:
		result.append(["Power: %s" % echo.power_name, Paper.SPIRIT])
		result.append([echo.power_description, Paper.SPIRIT])
		result.append(
			["%d MP · %.0fs cooldown · R / RB" % [echo.mana_cost, echo.cooldown], Paper.DIM]
		)
	var equipment: EquipmentData = item as EquipmentData
	if equipment != null:
		if equipment.power_text != "":
			result.append([equipment.power_text, Paper.GOLD])
		# One line each, so gear with a lot on it still fits the page.
		var stats: PackedStringArray = []
		var rolled: PackedStringArray = []
		var all: Array[StatModifier] = stack.modifiers(&"")
		if stack.patched:
			all.pop_back()
		for i: int in all.size():
			var part: PackedStringArray = stats if i < equipment.modifiers.size() else rolled
			part.append(all[i].describe())
		if equipment.slot == EquipmentData.Slot.RANGED:
			result.append([_shot_line(stack), Paper.INK])
		if not stats.is_empty():
			result.append([", ".join(stats), Paper.INK])
		if not rolled.is_empty():
			result.append([", ".join(rolled), Paper.BLUE])
		if stack.patched:
			result.append(["Patched: +%d Defense" % GearPatch.defense(equipment), Paper.GOOD])
		if equipment.is_boss_only():
			result.append(["Dropped by %s" % equipment.dropped_by, Paper.DIM])
		if class_data != null and not class_data.can_use(item):
			result.append(["%s can't use this" % class_data.display_name, Paper.BAD])
	var ammo: AmmoData = item as AmmoData
	if ammo != null:
		var hits: String = "+%d damage" % ammo.shot_damage if ammo.shot_damage > 0 else "No bonus"
		if ammo.pierce > 0:
			hits += ", goes through %d foe" % ammo.pierce
		result.append([hits, Paper.INK])
	if item is ToolData:
		result.append([(item as ToolData).describe(), Paper.INK])
	var dish: MealData = item as MealData
	if dish != null:
		result.append([dish.describe(), Paper.GOOD])
		result.append(
			[
				(
					"For %d minutes, one meal at a time. Heals %d%% while you eat, out of a fight."
					% [roundi(dish.duration / 60.0), roundi(dish.heal_share * 100.0)]
				),
				Paper.INK
			]
		)
	if item is CampKitData:
		result.append([(item as CampKitData).describe(), Paper.INK])
	if item is SeedData:
		result.append([(item as SeedData).describe(), Paper.INK])
	if item.heal_amount > 0:
		result.append(["Heals %d HP" % item.heal_amount, Paper.GOOD])
	if item.description != "":
		result.append([item.description, Paper.DIM])
	return result


## "+3 Shot damage. Slow, 50% harder, goes through 1 foe. Needs arrows."
static func _shot_line(stack: ItemStack) -> String:
	var weapon: EquipmentData = stack.item as EquipmentData
	var parts: PackedStringArray = ["+%d Shot damage" % stack.shot_damage()]
	if weapon.shot_power != 1.0:
		parts.append("hits %d%% harder" % roundi((weapon.shot_power - 1.0) * 100.0))
	if weapon.shot_time > 1.0:
		parts.append("slow")
	if weapon.shot_pierce > 0:
		parts.append("goes through %d foe" % weapon.shot_pierce)
	return ", ".join(parts)


## What changes if `character` wears `stack` instead of what is in its slot:
## [text, color] lines, empty when there is nothing to compare.
static func compare(stack: ItemStack, character: Character) -> Array[Array]:
	var result: Array[Array] = []
	var item: EquipmentData = stack.item as EquipmentData if stack != null else null
	if item == null or not character.class_data.can_use(item):
		return result
	var worn: ItemStack = character.equipped(item.slot)
	if worn == null or worn == stack:
		return result
	result.append(["Instead of %s:" % worn.display_name(), Paper.DIM])
	for change: Array in changes(stack, worn):
		result.append([change[0], Paper.GOOD if change[1] > 0.0 else Paper.BAD])
	if (worn.item as EquipmentData).power_text != "":
		result.append(["Loses its power", Paper.BAD])
	var gained: int = (
		GearSets.active(GearSets.with_piece(character.equipment, stack)).size()
		- GearSets.active(character.equipment).size()
	)
	if gained > 0:
		result.append(["Gains a set bonus", Paper.GOOD])
	elif gained < 0:
		result.append(["Loses a set bonus", Paper.BAD])
	if result.size() == 1:
		result.append(["The same stats", Paper.DIM])
	return result


## The set `stack` is a piece of (null = none).
static func set_of(stack: ItemStack) -> GearSetData:
	var item: EquipmentData = stack.item as EquipmentData if stack != null else null
	return GearSetData.get_set(item.set_id) if item != null else null


## "Oath of the Sun (2/3)" and every bonus; the ones `character` has are green.
static func set_lines(gear_set: GearSetData, character: Character) -> Array[Array]:
	var worn: int = GearSets.count(character.equipment, gear_set.id)
	var result: Array[Array] = [
		["%s (%d/%d)" % [gear_set.display_name, worn, gear_set.size()], Paper.GOLD]
	]
	for bonus: SetBonus in gear_set.bonuses:
		var text: String = "%d pieces: %s" % [bonus.pieces, bonus.describe(character.class_data)]
		result.append([text, Paper.GOOD if worn >= bonus.pieces else Paper.DIM])
	return result


## [description, amount] for each stat that differs from `worn` to `stack`.
static func changes(stack: ItemStack, worn: ItemStack) -> Array[Array]:
	var totals: Dictionary[Array, float] = {}
	for side: Array in [[stack, 1.0], [worn, -1.0]]:
		for mod: StatModifier in (side[0] as ItemStack).modifiers(&"compare"):
			for part: Array in [[mod.flat, false], [mod.percent, true]]:
				if part[0] != 0.0:
					var key: Array = [mod.stat, part[1]]
					totals[key] = totals.get(key, 0.0) + part[0] * side[1]
	var result: Array[Array] = []
	var shot: int = stack.shot_damage() - worn.shot_damage()
	if shot != 0:
		result.append(["%+d Shot damage" % shot, float(shot)])
	for key: Array in totals:
		if absf(totals[key]) > 0.001:
			result.append([StatModifier.describe_value(key[0], totals[key], key[1]), totals[key]])
	return result


## All of it as BBCode; with a `character` it ends with its set (unless the
## screen shows that elsewhere: see set_bbcode) and the comparison, on one line.
static func bbcode(stack: ItemStack, character: Character = null, with_set: bool = true) -> String:
	var parts: PackedStringArray = colored(
		lines(stack, character.class_data if character != null else null)
	)
	if character != null:
		if with_set and set_of(stack) != null:
			parts.append(set_bbcode(stack, character))
		var changed: PackedStringArray = colored(compare(stack, character))
		if not changed.is_empty():
			parts.append(changed[0] + " " + ", ".join(changed.slice(1)))
	return "\n".join(parts)


## The set `stack` is a piece of as BBCode ("" = none).
static func set_bbcode(stack: ItemStack, character: Character) -> String:
	var gear_set: GearSetData = set_of(stack)
	return "\n".join(colored(set_lines(gear_set, character))) if gear_set != null else ""


## Tooltip lines as BBCode.
static func colored(from: Array[Array]) -> PackedStringArray:
	var parts: PackedStringArray = []
	for line: Array in from:
		parts.append("[color=#%s]%s[/color]" % [(line[1] as Color).to_html(false), line[0]])
	return parts
