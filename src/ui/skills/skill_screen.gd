class_name SkillScreen
extends BookPage
## The skills page: the class's three skills (keys 1–3) as the talents tune
## them, its interrupt (F) and the Echo you wear (R).

## Top and height of each entry: skills 1 and 2 on the left page; skill 3, the
## interrupt and the Echo on the right one.
const PLACES: Array[Vector2] = [
	Vector2(24, 92), Vector2(116, 92), Vector2(24, 76), Vector2(100, 58), Vector2(158, 50)
]
const TEXT_X: float = 26.0
const LINE: float = 9.0


func page() -> Page:
	return Page.SKILLS


## Key 1 flips between this page and the talents (see _unhandled_input).
func open_action() -> StringName:
	return &"skill_page"


func _build(_parent: Control) -> void:
	_ink.draw.connect(_draw_page)


func _on_open() -> void:
	set_heading(0, "Skills")
	set_heading(1, "")
	hint("1: talents   Esc: close")
	_ink.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var pulled: bool = event is InputEventJoypadMotion
	if visible and not pulled and event.is_action_pressed(&"skill_1"):
		turn_to(Page.TALENTS)
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)


func _draw_page() -> void:
	var hero: Character = character()
	var entries: Array[Array] = []
	for slot: int in hero.class_data.skills.size():
		entries.append(skill_entry(hero, slot))
	entries.append(interrupt_entry(hero))
	var echo: EchoData = hero.equipped_echo()
	if echo != null:
		entries.append(
			[
				echo.icon,
				"R",
				echo.power_name,
				"Echo   %d mana   %d s" % [echo.mana_cost, roundi(echo.cooldown)],
				[[echo.power_description, Paper.INK]],
				true
			]
		)
	for i: int in entries.size():
		var x: float = LEFT_X if i < 2 else RIGHT_X
		_draw_entry(Vector2(x, PLACES[i].x), entries[i], PLACES[i].y)


## [icon, key, name, facts, [[text, color]…], usable] for one class skill.
static func skill_entry(hero: Character, slot: int) -> Array:
	var skill: SkillData = hero.talents.tuned_skill(hero.class_data.skills[slot])
	var unlocked: bool = hero.level >= skill.unlock_level
	var facts: String = "%s s" % str(snappedf(skill.cooldown, 0.1)).trim_suffix(".0")
	if skill.mana_cost > 0:
		facts = "%d mana   %s" % [skill.mana_cost, facts]
	if not unlocked:
		facts = "Unlocks at level %d" % skill.unlock_level
	var lines: Array = [[skill.description, Paper.INK if unlocked else Paper.DIM]]
	for talent: TalentData in hero.talents.taken_talents():
		if talent.changes_skill(skill):
			lines.append(["%s: %s" % [talent.display_name, talent.description], Paper.GOOD])
	return [
		skill.icon,
		InputNames.of(StringName("skill_%d" % (slot + 1))),
		skill.display_name,
		facts,
		lines,
		unlocked
	]


## The same for the class's interrupt.
static func interrupt_entry(hero: Character) -> Array:
	var skill: SkillData = hero.talents.tuned_skill(hero.class_data.interrupt)
	var seconds: String = str(snappedf(skill.cooldown, 0.1)).trim_suffix(".0")
	return [
		skill.icon,
		InputNames.of(&"interrupt"),
		skill.display_name,
		"Interrupt   %s s" % seconds,
		[[skill.description, Paper.INK]],
		true
	]


func _draw_entry(at: Vector2, entry: Array, height: float) -> void:
	BookArt.piece(_ink, BookSheet.SLOT, at)
	_ink.draw_texture(
		entry[0], at + Vector2(2, 2), Color.WHITE if entry[5] else Color(0.35, 0.3, 0.3)
	)
	PixelText.draw(_ink, at + Vector2(3, 25), entry[1])
	BookArt.title(_ink, at + Vector2(TEXT_X, 10), entry[2])
	BookArt.ink(_ink, at + Vector2(TEXT_X, 20), entry[3], Paper.GOLD)
	var y: float = 31.0
	for line: Array in entry[4]:
		for part: String in UiTheme.wrap(line[0], PAGE_WIDTH - TEXT_X):
			if y > height - 4.0:
				return
			BookArt.ink(_ink, at + Vector2(TEXT_X, y), part, line[1])
			y += LINE
