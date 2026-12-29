class_name HeroBar
extends Control
## The wooden bar under the hero: skills 1–3, the interrupt (F), the ranged weapon
## and its arrows (C), the Echo (R) and the healing potion (Q) on a plank, between two
## brass lanterns. The hearth flame on the left is life and the spirit flame on the
## right is mana: a flame's height is how much is left.

const PLANK_AT: Vector2 = Vector2(154, 239)
const LIFE_AT: Vector2 = Vector2(132, 214)
const MANA_AT: Vector2 = Vector2(321, 214)
## Icon corners of the seven slots (skills 1–3, interrupt, ranged, Echo, potion).
const SLOT_Y: float = 245.0
const SLOT_X: Array[float] = [164.0, 185.0, 206.0, 227.0, 253.0, 274.0, 295.0]
const INTERRUPT_SLOT: int = 3
const RANGED_SLOT: int = 4
const ECHO_SLOT: int = 5
const POTION_SLOT: int = 6
## Fewer arrows than this turn red.
const FEW_ARROWS: int = 15
const XP_RECT: Rect2 = Rect2(175, 236, 130, 2)
const LEVEL_AT: Vector2 = Vector2(230, 230)
## Screen area of the whole bar (it fades while the hero is behind it).
const AREA: Rect2 = Rect2(132, 214, 216, 56)
## The meal whose bonus lasts, left of the life lantern.
const MEAL_AT: Vector2 = Vector2(111, 247)
## Well rested, on the other side.
const RESTED_AT: Vector2 = Vector2(353, 247)
const RESTED_ICON: Rect2 = Rect2(48, 2752, 16, 16)
const FLAME_ROWS: int = 28
const FLAME_HALF_WIDTH: float = 7.5
## Dark to bright, from the rim of the flame to its heart.
const LIFE_FLAME: Array[Color] = [Color("c93a3a"), Color("ff8a3c"), Color("ffe08a")]
const MANA_FLAME: Array[Color] = [Color("2f62b0"), Color("5fb0ec"), Color("d6f6ff")]
## Below this share of life the lantern's frame pulses red.
const LOW_LIFE: float = 0.3
## Share of the flame it gains or loses per second while catching up.
const FLAME_SPEED: float = 2.5
const BRASS: Color = Color("d9952b")
const DARK_BRASS: Color = Color("8c5518")
const GOLD: Color = Color("ffd860")
const SHIELD: Color = Color("b8f0c0")
const HOLLOW: Color = Color("241522")
const ECHO_GLOW: Color = Color("9ff5e6")

var _player: Player
var _life: float = -1.0
var _mana: float = -1.0
var _time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	_player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	_time += delta
	if _player != null:
		var life: float = life_ratio(_player)
		var mana: float = mana_ratio(_player)
		_life = life if _life < 0.0 else move_toward(_life, life, delta * FLAME_SPEED)
		_mana = mana if _mana < 0.0 else move_toward(_mana, mana, delta * FLAME_SPEED)
	HudArt.fade_over_hero(self, AREA, _player, delta)
	queue_redraw()


static func life_ratio(player: Player) -> float:
	return float(player.health.current) / float(maxi(1, player.health.max_health))


static func mana_ratio(player: Player) -> float:
	return player.mana / float(maxi(1, player.max_mana()))


## Rows of flame for `ratio`: only a full lantern is full, and it only goes
## out at zero.
static func flame_rows(ratio: float) -> int:
	if ratio <= 0.0:
		return 0
	if ratio >= 1.0:
		return FLAME_ROWS
	return clampi(roundi(ratio * FLAME_ROWS), 1, FLAME_ROWS - 1)


## What the R slot's cooldown shade and the skills' use: 1 just used … 0 ready.
static func echo_ratio(player: Player, echo: EchoData) -> float:
	var full: float = player.echo_cooldown(echo)
	return clampf(player.echo_cooldown_left() / full, 0.0, 1.0) if full > 0.0 else 0.0


static func potion_count(inventory: Inventory) -> int:
	var count: int = 0
	for stack: ItemStack in inventory.slots:
		if stack != null and stack.item.heal_amount > 0:
			count += stack.count
	return count


func _draw() -> void:
	if _player == null:
		return
	HudArt.piece(self, HudSheet.PLANK, PLANK_AT)
	for slot: int in ClassSkills.SLOTS:
		_draw_skill(slot)
	_draw_interrupt()
	_draw_ranged()
	_draw_echo()
	_draw_potion()
	_draw_meal(_player.character.meal)
	_draw_rested(_player.character.camp)
	_draw_level(_player.character)
	var pulse: float = 0.0
	if _life > 0.0 and _life <= LOW_LIFE:
		pulse = 0.5 + 0.5 * sin(_time * 8.0)
	_draw_lantern(LIFE_AT, _life, LIFE_FLAME, _player.health.current, pulse)
	_draw_shield(_player.health)
	_draw_lantern(MANA_AT, _mana, MANA_FLAME, floori(_player.mana), 0.0)


# --- Lanterns -----------------------------------------------------------


func _draw_lantern(
	at: Vector2, ratio: float, flame: Array[Color], amount: int, pulse: float
) -> void:
	HudArt.piece(self, HudSheet.LANTERN, at)
	var glass: Rect2 = Rect2(
		at + Vector2(HudSheet.LANTERN_GLASS.position), HudSheet.LANTERN_GLASS.size
	)
	if pulse > 0.0:
		draw_rect(glass, Color(LIFE_FLAME[0], 0.4 * pulse))
	_draw_flame(glass, flame_rows(ratio), flame)
	for quarter: int in [1, 2, 3]:
		var y: float = glass.end.y - 1.0 - 7.0 * quarter
		draw_rect(Rect2(glass.position.x, y, 2, 1), DARK_BRASS)
		draw_rect(Rect2(glass.end.x - 2.0, y, 2, 1), DARK_BRASS)
	if pulse > 0.0:
		var rim: Rect2 = glass.grow(2)
		rim.position += Vector2(0.5, 0.5)
		rim.size -= Vector2.ONE
		draw_rect(rim, Color(LIFE_FLAME[0].lightened(0.2), pulse), false, 1.0)
	PixelText.draw(
		self, at + Vector2(14, 51), str(amount), PixelText.INK, PixelText.Align.CENTER, false
	)


## Healing past full HP: a pale ward that climbs both sides of the life lantern.
func _draw_shield(health: HealthComponent) -> void:
	if health.shield <= 0:
		return
	var glass: Rect2 = Rect2(
		LIFE_AT + Vector2(HudSheet.LANTERN_GLASS.position), HudSheet.LANTERN_GLASS.size
	)
	var tall: float = ceilf(glass.size.y * health.shield / maxi(1, health.shield_max()))
	for x: float in [glass.position.x, glass.end.x - 2.0]:
		draw_rect(Rect2(x, glass.end.y - tall, 2.0, tall), SHIELD)
	PixelText.draw(
		self, LIFE_AT + Vector2(14, -6), "+%d" % health.shield, SHIELD, PixelText.Align.CENTER
	)


## A tongue of flame `rows` px tall on the lantern's floor, three tones deep.
func _draw_flame(glass: Rect2, rows: int, colors: Array[Color]) -> void:
	var middle: float = floorf(glass.get_center().x)
	for row: int in rows:
		var half: float = FLAME_HALF_WIDTH * sqrt(maxf(0.0, 1.0 - pow(float(row) / rows, 1.5)))
		var sway: float = roundf(1.2 * sin(row * 0.7 - _time * 7.0)) if row > 4 else 0.0
		var y: float = glass.end.y - 1.0 - row
		_flame_row(middle + sway, y, half, colors[0], glass)
		if row < rows * 0.72:
			_flame_row(middle + sway, y, half * 0.65, colors[1], glass)
		if row < rows * 0.45:
			_flame_row(middle, y, half * 0.32, colors[2], glass)


func _flame_row(middle: float, y: float, half: float, color: Color, glass: Rect2) -> void:
	var reach: float = roundf(half)
	var row: Rect2 = Rect2(middle - reach, y, 2.0 * reach + 1.0, 1.0)
	draw_rect(row.intersection(glass), color)


# --- Slots --------------------------------------------------------------


## One slot: the frame, the icon, a shade that drains with the cooldown, the
## seconds left on it and the key below.
func _draw_slot(
	index: int,
	icon: Texture2D,
	key: String,
	rim: Color,
	tint: Color,
	cooldown: float,
	label: String
) -> void:
	var at: Vector2 = Vector2(SLOT_X[index], SLOT_Y)
	HudArt.piece(self, HudSheet.SLOT, at - Vector2(2, 2))
	if rim != BRASS:
		for side: Rect2 in [Rect2(-1, -1, 18, 1), Rect2(-1, 16, 18, 1)]:
			draw_rect(Rect2(at + side.position, side.size), rim)
		for side: Rect2 in [Rect2(-1, 0, 1, 16), Rect2(16, 0, 1, 16)]:
			draw_rect(Rect2(at + side.position, side.size), rim)
	if icon != null:
		draw_texture(icon, at, tint)
	if cooldown > 0.0:
		draw_rect(Rect2(at, Vector2(16, ceilf(16.0 * cooldown))), Color(PixelText.INK, 0.75))
	if label != "":
		PixelText.draw(self, at + Vector2(8, 11), label, PixelText.CREAM, PixelText.Align.CENTER)
	PixelText.draw(self, at + Vector2(2, 20), key)


## Skills: dark with the unlock level while locked, blue without the mana.
## A running buff burns down along the bottom of its slot.
func _draw_skill(slot: int) -> void:
	var skills: ClassSkills = _player.skills
	var skill: SkillData = skills.skill(slot)
	var key: String = InputNames.short(StringName("skill_%d" % (slot + 1)))
	if skill == null:
		_draw_slot(slot, null, key, DARK_BRASS, Color.WHITE, 0.0, "")
		return
	if not skills.is_unlocked(slot):
		_draw_slot(
			slot,
			skill.icon,
			key,
			DARK_BRASS,
			Color(0.3, 0.3, 0.35),
			0.0,
			"--" if skills.is_sealed(slot) else "Lv%d" % skill.unlock_level
		)
		return
	var left: float = skills.cooldown_left(slot)
	var tint: Color = Color.WHITE
	if _player.mana < skill.mana_cost:
		tint = Color(0.45, 0.5, 0.85)
	_draw_slot(slot, skill.icon, key, BRASS, tint, skills.cooldown_ratio(slot), seconds_label(left))
	if skills.is_buffed(skill.id) and skill.duration > 0.0:
		var share: float = clampf(skills.buff_left(skill.id) / skill.duration, 0.0, 1.0)
		draw_rect(Rect2(SLOT_X[slot] - 1.0, SLOT_Y + 16.0, 18.0 * share, 1), skill.color)
		draw_rect(Rect2(SLOT_X[slot] - 1.0, SLOT_Y - 1.0, 18.0 * share, 1), skill.color)


## Its rim lights up while there is a cast in reach it would break. Dark without
## the pet that does it, counting down to when it can be back.
func _draw_interrupt() -> void:
	var interrupt: ClassInterrupt = _player.interrupt
	var ready: bool = interrupt.has_agent() or interrupt.can_raise()
	var left: float = interrupt.cooldown_left()
	if not interrupt.has_agent():
		left = interrupt.rest_left()
	var usable: bool = left <= 0.0 and interrupt.target() != null
	_draw_slot(
		INTERRUPT_SLOT,
		interrupt.data().icon,
		InputNames.short(&"interrupt"),
		Nameplate.CAST_READY if usable else BRASS,
		Color.WHITE if ready else Color(0.4, 0.4, 0.45),
		interrupt.cooldown_ratio(),
		seconds_label(left)
	)


## Whole seconds left on a cooldown ("" once ready).
static func seconds_label(left: float) -> String:
	return str(ceili(left)) if left > 0.0 else ""


## The bow, crossbow or wand, and how many arrows are left for it.
func _draw_ranged() -> void:
	var hero: Character = _player.character
	var weapon: EquipmentData = Quiver.weapon(hero)
	if weapon == null:
		_draw_slot(RANGED_SLOT, null, InputNames.short(&"shoot"), DARK_BRASS, Color.WHITE, 0.0, "")
		return
	var ready: bool = Quiver.problem(hero) == ""
	_draw_slot(
		RANGED_SLOT,
		weapon.icon,
		InputNames.short(&"shoot"),
		BRASS if ready else DARK_BRASS,
		Color.WHITE if ready else Color(0.4, 0.4, 0.45),
		0.0,
		""
	)
	if weapon.uses_arrows():
		var left: int = Quiver.count(hero)
		PixelText.draw(
			self,
			Vector2(SLOT_X[RANGED_SLOT] + 17, SLOT_Y + 5),
			str(left),
			LIFE_FLAME[1] if left < FEW_ARROWS else PixelText.CREAM,
			PixelText.Align.RIGHT
		)


func _draw_echo() -> void:
	var echo: EchoData = _player.character.equipped_echo()
	if echo == null:
		_draw_slot(ECHO_SLOT, null, InputNames.short(&"echo"), DARK_BRASS, Color.WHITE, 0.0, "")
		return
	var left: float = _player.echo_cooldown_left()
	var affordable: bool = _player.mana >= _player.echo_cost(echo)
	_draw_slot(
		ECHO_SLOT,
		echo.icon,
		InputNames.short(&"echo"),
		ECHO_GLOW if affordable and left <= 0.0 else BRASS,
		Color.WHITE if affordable else Color(0.45, 0.5, 0.85),
		echo_ratio(_player, echo),
		seconds_label(left)
	)


## The potion Q would drink now, and how many healing potions are left.
func _draw_potion() -> void:
	var inventory: Inventory = _player.character.inventory
	var missing: int = _player.health.max_health - _player.health.current
	var best: int = inventory.best_heal_slot(missing)
	if best < 0:
		_draw_slot(
			POTION_SLOT, null, InputNames.short(&"quick_potion"), DARK_BRASS, Color.WHITE, 0.0, ""
		)
		return
	var wait: PotionCooldown = _player.potions
	_draw_slot(
		POTION_SLOT,
		inventory.slots[best].item.icon,
		InputNames.short(&"quick_potion"),
		BRASS,
		Color.WHITE,
		wait.ratio(),
		seconds_label(wait.left())
	)
	PixelText.draw(
		self,
		Vector2(SLOT_X[POTION_SLOT] + 17, SLOT_Y + 5),
		str(potion_count(inventory)),
		PixelText.CREAM,
		PixelText.Align.RIGHT
	)


## Its picture, the minutes left (seconds in the last one) and a bar that burns down.
func _draw_meal(meal: Meal) -> void:
	if not meal.is_active():
		return
	draw_texture(meal.item.icon, MEAL_AT)
	_draw_time(MEAL_AT, meal.left, meal.item.duration)


func _draw_rested(camp: HomeCamp) -> void:
	if camp.rested_left <= 0.0:
		return
	draw_texture_rect_region(CampSite.SHEET, Rect2(RESTED_AT, Vector2(16, 16)), RESTED_ICON)
	_draw_time(RESTED_AT, camp.rested_left, HomeCamp.RESTED_TIME)


## How long something still lasts, over and under its icon.
func _draw_time(at: Vector2, left: float, full: float) -> void:
	var share: float = clampf(left / full, 0.0, 1.0)
	draw_rect(Rect2(at + Vector2(0, 16), Vector2(16, 2)), PixelText.INK)
	draw_rect(Rect2(at + Vector2(0, 16), Vector2(ceilf(16.0 * share), 2)), GOLD)
	PixelText.draw(
		self, at + Vector2(8, -3), time_label(left), PixelText.CREAM, PixelText.Align.CENTER
	)


static func time_label(left: float) -> String:
	return "%dm" % ceili(left / 60.0) if left > 60.0 else "%ds" % ceili(left)


func _draw_level(character: Character) -> void:
	draw_rect(XP_RECT.grow(1), PixelText.INK)
	draw_rect(XP_RECT, HOLLOW)
	var share: float = clampf(float(character.xp) / float(character.xp_to_next()), 0.0, 1.0)
	draw_rect(Rect2(XP_RECT.position, Vector2(roundf(XP_RECT.size.x * share), 2)), GOLD)
	HudArt.piece(self, HudSheet.LEVEL_TAG, LEVEL_AT)
	PixelText.draw(
		self,
		LEVEL_AT + Vector2(10.5, 8),
		str(character.level),
		PixelText.INK,
		PixelText.Align.CENTER,
		false
	)
