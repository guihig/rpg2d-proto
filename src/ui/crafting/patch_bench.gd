class_name PatchBench
extends GearBench
## The workbench's "Patch" page: the armor you wear and carry on the left, what a
## hide patch adds and needs on the right. Rules: GearPatch.

## Where the hides for each tier come from.
const LANDS: Array[String] = [
	"Hearthlands", "Amberlands", "Marches or Rimelands", "Undertide or Duskmere"
]


func _nothing() -> String:
	return "You carry no armor to patch."


func _works_on(stack: ItemStack) -> bool:
	return GearPatch.fits(stack)


func _is_ready(hero: Character, stack: ItemStack) -> bool:
	return GearPatch.check(hero, stack) == GearPatch.Result.OK


func _offer(stack: ItemStack) -> String:
	if stack.patched:
		return "[color=#%s]One patch is all it can take.[/color]" % Paper.ACCENT.to_html(false)
	var hero: Character = _screen.character()
	var armor: EquipmentData = stack.item as EquipmentData
	var have: int = GearPatch.hides(hero, armor)
	var land: String = LANDS[clampi(armor.tier, 1, LANDS.size()) - 1]
	var parts: PackedStringArray = [
		_need("%d/%d hides of the %s" % [have, GearPatch.COUNT, land], have >= GearPatch.COUNT)
	]
	if hero.skill_level(GearPatch.SKILL) < GearPatch.level(armor):
		parts.append(_need(_skill_text(armor), false))
	return (
		"[color=#%s]Patch it for +%d Defense:[/color] %s"
		% [Paper.DIM.to_html(false), GearPatch.defense(armor), ", ".join(parts)]
	)


func _swaps(_stack: ItemStack) -> PackedStringArray:
	return []


func _improve(index: int) -> void:
	var stack: ItemStack = _gear[index]
	var armor: EquipmentData = stack.item as EquipmentData
	match GearPatch.patch(_screen.character(), stack):
		GearPatch.Result.OK:
			Audio.play(&"craft_leather")
			told.emit("Patched %s." % stack.display_name(), Paper.GOOD)
		GearPatch.Result.PATCHED:
			told.emit("One patch is all it can take.", Paper.BAD)
		GearPatch.Result.LOW_SKILL:
			told.emit("You need %s for that." % _skill_text(armor), Paper.BAD)
		_:
			told.emit("You need %d hides." % GearPatch.COUNT, Paper.BAD)
	_after()


func _skill_text(armor: EquipmentData) -> String:
	return "%s %d" % [Character.SKILL_NAMES[GearPatch.SKILL], GearPatch.level(armor)]
