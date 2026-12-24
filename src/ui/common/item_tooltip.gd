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
		for mod: StatModifier in equipment.modifiers:
			stats.append(mod.describe())
		var rolled: PackedStringArray = []
		for affix: AffixRoll in stack.affixes:
			rolled.append(affix.describe())
		if not stats.is_empty():
			result.append([", ".join(stats), Paper.INK])
		if not rolled.is_empty():
			result.append([", ".join(rolled), Paper.BLUE])
		if class_data != null and not class_data.can_use(item):
			result.append(["%s can't use this" % class_data.display_name, Paper.BAD])
	if item.heal_amount > 0:
		result.append(["Heals %d HP" % item.heal_amount, Paper.GOOD])
	if item.description != "":
		result.append([item.description, Paper.DIM])
	return result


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
	if result.size() == 1:
		result.append(["The same stats", Paper.DIM])
	return result


## [description, amount] for each stat that differs from `worn` to `stack`.
static func changes(stack: ItemStack, worn: ItemStack) -> Array[Array]:
	var totals: Dictionary[Array, float] = {}
	for side: Array in [[stack, 1.0], [worn, -1.0]]:
		for mod: StatModifier in _modifiers(side[0]):
			for part: Array in [[mod.flat, false], [mod.percent, true]]:
				if part[0] != 0.0:
					var key: Array = [mod.stat, part[1]]
					totals[key] = totals.get(key, 0.0) + part[0] * side[1]
	var result: Array[Array] = []
	for key: Array in totals:
		if absf(totals[key]) > 0.001:
			result.append([StatModifier.describe_value(key[0], totals[key], key[1]), totals[key]])
	return result


static func _modifiers(stack: ItemStack) -> Array[StatModifier]:
	var result: Array[StatModifier] = []
	result.append_array((stack.item as EquipmentData).modifiers)
	for affix: AffixRoll in stack.affixes:
		result.append(affix.to_modifier(&"compare"))
	return result


## All of it as BBCode; with a `character` it ends with the comparison.
static func bbcode(stack: ItemStack, character: Character = null) -> String:
	var all: Array[Array] = lines(stack, character.class_data if character != null else null)
	if character != null:
		all.append_array(compare(stack, character))
	var parts: PackedStringArray = []
	for line: Array in all:
		parts.append("[color=#%s]%s[/color]" % [(line[1] as Color).to_html(false), line[0]])
	return "\n".join(parts)
