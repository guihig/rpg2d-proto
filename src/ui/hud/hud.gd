extends Control
## Placeholder HUD drawn in code: HP + XP bars, level, potions, quick bag view.
## Polls the player each frame (cheap) instead of wiring many signals for now.

const SCREEN_W: int = 480
const SLOTS_SHOWN: int = 8
const SLOT: int = 18
const HINT: String = (
	"WASD move · J attack · Space dodge · 1-3 skills · Q potion · R echo · B bag"
	+ " · T talents · M map"
)
## The skill bar (keys 1–3) right of the Echo slot.
const SKILL_BAR: Vector2 = Vector2(152, 6)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var player: Player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if player != null:
		_draw_status(player)
	_draw_bag()
	if player != null:
		_draw_clock(player.character.clock)
		_draw_quests(player.character)
	_draw_boss_bar()
	draw_rect(Rect2(0, 256, SCREEN_W, 14), Color(0.05, 0.03, 0.08, 0.5))
	var hint: String = HINT
	UiTheme.draw_text(self, Vector2(6, 266), hint, Color(1, 1, 1, 0.7))


func _draw_status(player: Player) -> void:
	var health: HealthComponent = player.health
	var character: Character = player.character
	draw_rect(Rect2(2, 2, 122, 33), Color(0.05, 0.03, 0.08, 0.6))
	UiTheme.draw_bar(
		self, Rect2(6, 6, 64, 6), float(health.current) / float(health.max_health), UiTheme.HP
	)
	UiTheme.draw_text(self, Vector2(76, 12), "%d/%d" % [health.current, health.max_health])
	var max_mana: int = maxi(1, player.max_mana())
	UiTheme.draw_bar(self, Rect2(6, 14, 64, 3), player.mana / max_mana, Color("5b6ee1"))
	UiTheme.draw_bar(
		self, Rect2(6, 19, 64, 2), float(character.xp) / float(character.xp_to_next()), UiTheme.XP
	)
	UiTheme.draw_text(
		self,
		Vector2(76, 21),
		"Lv %d %s" % [character.level, character.class_data.display_name],
		UiTheme.TEXT_DIM
	)
	var potions: int = 0
	for stack: ItemStack in character.inventory.slots:
		if stack != null and stack.item.heal_amount > 0:
			potions += stack.count
	UiTheme.draw_text(self, Vector2(6, 31), "Q potions: %d" % potions, UiTheme.TEXT_DIM)
	UiTheme.draw_text(self, Vector2(76, 31), "%d gold" % character.gold, Color("ffd23f"))
	_draw_echo(player)
	_draw_skills(player)
	if character.talents.points_free() > 0:
		UiTheme.draw_text(
			self,
			Vector2(6, 44),
			(
				"T: %d talent point%s"
				% [
					character.talents.points_free(),
					"" if character.talents.points_free() == 1 else "s"
				]
			),
			UiTheme.GOOD
		)


## Echo icon beside the status box: dark while recharging, red-ish if no mana.
func _draw_echo(player: Player) -> void:
	var echo: EchoData = player.character.equipped_echo()
	if echo == null:
		return
	var cell: Rect2 = Rect2(128, 6, 18, 18)
	draw_rect(cell.grow(1), Color(0.05, 0.03, 0.08, 0.8))
	draw_rect(cell, UiTheme.PANEL)
	var ready: bool = player.echo_cooldown_left() <= 0.0
	var affordable: bool = player.mana >= player.echo_cost(echo)
	var tint: Color = Color.WHITE if ready and affordable else Color(0.5, 0.5, 0.6)
	draw_texture(echo.icon, cell.position + Vector2(1, 1), tint)
	if not ready:
		var ratio: float = player.echo_cooldown_left() / player.echo_cooldown(echo)
		draw_rect(
			Rect2(cell.position, Vector2(cell.size.x, roundf(cell.size.y * ratio))),
			Color(0, 0, 0, 0.55)
		)
	draw_rect(cell, Color("8ff7d8") if ready and affordable else UiTheme.BORDER, false, 1.0)
	UiTheme.draw_text(self, cell.position + Vector2(5, 27), "R", UiTheme.TEXT_DIM)


## Skills 1–3: dim with the unlock level while locked, a dark sweep while
## recharging, bluish without the mana.
func _draw_skills(player: Player) -> void:
	for slot: int in ClassSkills.SLOTS:
		var skill: SkillData = player.skills.skill(slot)
		if skill == null:
			continue
		var cell: Rect2 = Rect2(SKILL_BAR + Vector2(slot * 22, 0), Vector2(18, 18))
		draw_rect(cell.grow(1), Color(0.05, 0.03, 0.08, 0.8))
		draw_rect(cell, UiTheme.PANEL)
		var unlocked: bool = player.skills.is_unlocked(slot)
		var ready: bool = unlocked and player.skills.cooldown_left(slot) <= 0.0
		var affordable: bool = player.mana >= skill.mana_cost
		var tint: Color = Color.WHITE
		if not unlocked:
			tint = Color(0.3, 0.3, 0.35)
		elif not affordable:
			tint = Color(0.45, 0.5, 0.85)
		elif not ready:
			tint = Color(0.6, 0.6, 0.7)
		draw_texture(skill.icon, cell.position + Vector2(1, 1), tint)
		var ratio: float = player.skills.cooldown_ratio(slot)
		if unlocked and ratio > 0.0:
			draw_rect(
				Rect2(cell.position, Vector2(cell.size.x, roundf(cell.size.y * ratio))),
				Color(0, 0, 0, 0.55)
			)
		if player.skills.is_buffed(skill.id) and skill.duration > 0.0:
			var left: float = player.skills.buff_left(skill.id) / skill.duration
			draw_rect(
				Rect2(cell.position + Vector2(0, cell.size.y + 1), Vector2(18 * left, 2)),
				skill.color
			)
		var lit: bool = ready and affordable
		draw_rect(cell, skill.color if lit else UiTheme.BORDER, false, 1.0)
		var label: String = str(slot + 1) if unlocked else "Lv%d" % skill.unlock_level
		UiTheme.draw_text(
			self,
			cell.position + Vector2(0, 27),
			label,
			UiTheme.TEXT_DIM,
			UiTheme.FONT_SIZE,
			HORIZONTAL_ALIGNMENT_CENTER,
			cell.size.x
		)


func _draw_bag() -> void:
	var inventory: Inventory = GameState.inventory
	var origin: Vector2 = Vector2(SCREEN_W - 6 - SLOTS_SHOWN * SLOT, 4)
	draw_rect(
		Rect2(origin - Vector2(3, 2), Vector2(SLOTS_SHOWN * SLOT + 5, 33)),
		Color(0.05, 0.03, 0.08, 0.6)
	)
	for i: int in mini(SLOTS_SHOWN, inventory.size()):
		var cell: Rect2 = Rect2(origin + Vector2(i * SLOT, 0), Vector2(16, 16))
		draw_rect(cell, Color(0.08, 0.05, 0.1, 0.7))
		var stack: ItemStack = inventory.slots[i]
		if stack == null:
			draw_rect(cell, Color(1, 1, 1, 0.15), false, 1.0)
			continue
		draw_rect(cell, stack.item.get_rarity_color(), false, 1.0)
		if stack.item.icon != null:
			draw_texture(stack.item.icon, cell.position)
		if stack.count > 1:
			UiTheme.draw_text(self, cell.position + Vector2(9, 22), str(stack.count))
	var used: int = inventory.used_slots()
	UiTheme.draw_text(
		self,
		origin + Vector2(SLOTS_SHOWN * SLOT - 2, 28),
		"bag %d/%d" % [used, inventory.size()],
		UiTheme.TEXT_DIM,
		UiTheme.FONT_SIZE,
		HORIZONTAL_ALIGNMENT_RIGHT,
		60.0
	)


## The time of day left of the bag: a sun by day, a moon at night.
func _draw_clock(clock: WorldClock) -> void:
	var at: Vector2 = Vector2(SCREEN_W - 6 - SLOTS_SHOWN * SLOT - 42, 10)
	draw_rect(Rect2(at - Vector2(6, 7), Vector2(41, 14)), Color(0.05, 0.03, 0.08, 0.6))
	if clock.is_night():
		draw_circle(at, 3.5, Color("dfe6ff"))
		draw_circle(at + Vector2(1.5, -1.0), 3.0, Color(0.08, 0.05, 0.12))
	else:
		draw_circle(at, 3.0, Color("ffd23f").lerp(Color("e07b3c"), 1.0 - clock.daylight()))
	UiTheme.draw_text(self, at + Vector2(6, 4), clock.hour_text(), UiTheme.TEXT_DIM)


## Active quests and their objectives, under the bag.
func _draw_quests(character: Character) -> void:
	var rows: Array[Array] = []
	for quest_id: StringName in character.quests.active:
		var quest: QuestData = QuestDB.get_quest(quest_id)
		if quest == null:
			continue
		var ready: bool = character.quests.is_complete(quest, character.inventory)
		rows.append([quest.title + ("  (return)" if ready else ""), UiTheme.ACCENT])
		for i: int in quest.objectives.size():
			var objective: QuestObjective = quest.objectives[i]
			var done: int = character.quests.progress(quest, i, character.inventory)
			var color: Color = UiTheme.GOOD if done >= objective.count else UiTheme.TEXT
			var text: String = "  %s %d/%d" % [objective.label, done, objective.count]
			if objective.kind == QuestObjective.Kind.EXPLORE:
				text = "  %s" % objective.label
			rows.append([text, color])
	if rows.is_empty():
		return
	var width: float = 150.0
	var origin: Vector2 = Vector2(SCREEN_W - 6 - width, 40)
	draw_rect(
		Rect2(origin - Vector2(3, 0), Vector2(width + 5, rows.size() * 10 + 4)),
		Color(0.05, 0.03, 0.08, 0.6)
	)
	for i: int in rows.size():
		UiTheme.draw_text(self, origin + Vector2(0, 10 + i * 10), rows[i][0], rows[i][1])


## Boss name + HP bar along the bottom while a boss is awake, with ticks at
## the phase thresholds.
func _draw_boss_bar() -> void:
	var boss: Boss = get_tree().get_first_node_in_group(Boss.BOSS_GROUP) as Boss
	if boss == null or not boss.awake or boss.health.is_dead():
		return
	var rect: Rect2 = Rect2(90, 244, 300, 6)
	draw_rect(
		Rect2(rect.position - Vector2(4, 13), Vector2(rect.size.x + 8, 23)),
		Color(0.05, 0.03, 0.08, 0.7)
	)
	UiTheme.draw_text(
		self,
		Vector2(rect.position.x, rect.position.y - 3),
		boss.boss_data().title,
		Color("ffcd75"),
		UiTheme.FONT_SIZE,
		HORIZONTAL_ALIGNMENT_CENTER,
		rect.size.x
	)
	var color: Color = UiTheme.HP.lerp(Color("c15fff"), float(boss.phase) / 2.0)
	UiTheme.draw_bar(self, rect, boss.health_ratio(), color)
	for threshold: float in boss.boss_data().phase_thresholds:
		var x: float = rect.position.x + roundf(rect.size.x * threshold)
		draw_rect(Rect2(x, rect.position.y - 1, 1, rect.size.y + 2), Color(1, 1, 1, 0.7))
