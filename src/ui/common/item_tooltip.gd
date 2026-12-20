class_name ItemTooltip
extends RefCounted
## Builds the description of an ItemStack as [text, color] lines, shared by every
## screen (drawn directly, or as BBCode for RichTextLabels).


static func lines(stack: ItemStack, class_data: ClassData = null) -> Array[Array]:
	var result: Array[Array] = []
	if stack == null:
		return result
	var item: ItemData = stack.item
	var title: String = stack.display_name()
	if stack.count > 1:
		title += " x%d" % stack.count
	result.append([title, item.get_rarity_color()])
	result.append(["%s · %s" % [item.get_rarity_name(), item.get_type_label()], UiTheme.TEXT_DIM])
	var echo: EchoData = item as EchoData
	if echo != null:
		result.append(["Power: %s" % echo.power_name, Color("8ff7d8")])
		result.append([echo.power_description, Color("8ff7d8")])
		result.append(
			["%d MP · %.0fs cooldown · R / RB" % [echo.mana_cost, echo.cooldown], UiTheme.TEXT_DIM]
		)
	var equipment: EquipmentData = item as EquipmentData
	if equipment != null:
		for mod: StatModifier in equipment.modifiers:
			result.append([mod.describe(), UiTheme.TEXT])
		for affix: AffixRoll in stack.affixes:
			result.append([affix.describe(), UiTheme.XP])
		if class_data != null and not class_data.can_use(item):
			result.append(["%s can't use this" % class_data.display_name, UiTheme.BAD])
	if item.heal_amount > 0:
		result.append(["Heals %d HP" % item.heal_amount, UiTheme.GOOD])
	if item.description != "":
		result.append([item.description, UiTheme.TEXT_DIM])
	return result


static func bbcode(stack: ItemStack, class_data: ClassData = null) -> String:
	var parts: PackedStringArray = []
	for line: Array in lines(stack, class_data):
		parts.append("[color=#%s]%s[/color]" % [(line[1] as Color).to_html(false), line[0]])
	return "\n".join(parts)
