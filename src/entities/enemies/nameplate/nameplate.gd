class_name Nameplate
extends Node2D
## The plate over an enemy's head: name, level (colored by the gap to yours), a
## health bar whose color says how it fights (violet = caster, amber = ranged,
## red = melee), a small sign per role, and a cast bar while it casts:
##   gold = your interrupt can break it now (with its key, if it is the one you'd
##   hit), rust = breakable but your interrupt isn't ready (a white tick marks when
##   it will be), grey with a shield = can't be interrupted.
## Plates that would overlap move up (NameplateStack). Unshaded, so it reads at
## night and in caves; hidden while the enemy hides, sleeps (bosses) or is dead.

const GROUP: StringName = &"nameplates"
const MELEE: Color = Color("d6453f")
const RANGED: Color = Color("e8a33a")
const CASTER: Color = Color("9a6bff")
const CAST_READY: Color = Color("ffd23f")
const CAST_WAITING: Color = Color("b3552f")
const CAST_SHIELDED: Color = Color("8f93a8")
const BROKEN: Color = Color("ff4f45")
const LOCKED: Color = Color("6fe3ff")
const HOLLOW: Color = Color("241522")
const WIDTH: float = 30.0
const BOSS_WIDTH: float = 48.0
## Names are left out for enemies farther from the player than this (px), and
## for all but the nearest of a kind (NameplateStack).
const NAME_RANGE: float = 170.0
const CAST_HEIGHT: float = 9.0
## How long "Interrupted" stays.
const BROKEN_TIME: float = 0.8
const LIFT_SPEED: float = 90.0

## How far NameplateStack wants it moved up.
var wanted_lift: float = 0.0
## Whether the name shows (NameplateStack: near, and the nearest of its kind).
var show_name: bool = false
var _enemy: Enemy
var _lift: float = 0.0
var _broken_left: float = 0.0
var _player: Player
## What was drawn last: redrawn only when it changes.
var _drawn: Array = []


func _ready() -> void:
	name = "Nameplate"
	z_index = 45
	add_to_group(GROUP)
	CaveLighting.unshaded(self)
	_enemy = get_parent() as Enemy
	_enemy.caster.interrupted.connect(func(_s: SpellData) -> void: _broken_left = BROKEN_TIME)


func _process(delta: float) -> void:
	visible = is_shown_for(_enemy)
	if not visible:
		return
	position.y = roundf(_enemy.head_y()) - 2.0
	_player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	_broken_left = maxf(0.0, _broken_left - delta)
	NameplateStack.arrange(get_tree())
	_lift = move_toward(_lift, wanted_lift, LIFT_SPEED * delta)
	var now: Array = _state()
	if now != _drawn:
		_drawn = now
		queue_redraw()


static func is_shown_for(enemy: Enemy) -> bool:
	if enemy.health.is_dead():
		return false
	if enemy is Boss:
		return (enemy as Boss).awake
	var state: State = enemy.state_machine.current
	return state == null or not (state.has_method(&"is_hidden") and state.call(&"is_hidden"))


## The health bar's color: casters stand out, whatever else they do.
static func role_color(roles: int) -> Color:
	if roles & EnemyData.CASTER:
		return CASTER
	return RANGED if roles & EnemyData.RANGED else MELEE


## The cast bar's color with an interrupt that has `cooldown` seconds left.
static func cast_color(spell: SpellData, cooldown: float) -> Color:
	if not spell.interruptible:
		return CAST_SHIELDED
	return CAST_READY if cooldown <= 0.0 else CAST_WAITING


func enemy() -> Enemy:
	return _enemy


## Room it takes, from its anchor at (0, 0) up (NameplateStack).
func size() -> Vector2:
	var box: Vector2 = Vector2(_bar_width() + 26.0, 6.0)
	if show_name:
		box.x = maxf(box.x, PixelText.width(_enemy.data.display_name))
		box.y += 7.0
	if _has_cast_row():
		box.x = maxf(box.x, _cast_width(_cast_text()))
		box.y += CAST_HEIGHT
	return box


func _bar_width() -> float:
	return BOSS_WIDTH if _enemy is Boss else WIDTH


func _has_cast_row() -> bool:
	return _enemy.caster.is_casting() or _broken_left > 0.0


func _cast_text() -> String:
	var spell: SpellData = _enemy.caster.spell
	return spell.display_name if spell != null else "Interrupted"


func _cast_width(text: String) -> float:
	return maxf(_bar_width() + 2.0, ceilf(PixelText.width(text)) + 8.0)


func _interrupt_left() -> float:
	return _player.interrupt.wait_left() if _player != null else 0.0


func _is_your_target() -> bool:
	return _player != null and _player.interrupt.target() == _enemy


func _state() -> Array:
	var caster: EnemyCaster = _enemy.caster
	var width: float = _cast_width(_cast_text()) if _has_cast_row() else 0.0
	return [
		roundi(_lift),
		_enemy.health.current,
		_enemy.health.max_health,
		_enemy.level,
		GameState.ensure_character().level,
		show_name,
		caster.spell,
		roundi(caster.progress() * width),
		_broken_left > 0.0,
		ceili(caster.lock_left * 5.0),
		roundi(_interrupt_left() * 10.0) if caster.is_casting() else 0,
		caster.is_casting() and _is_your_target(),
	]


func _draw() -> void:
	if _enemy == null:
		return
	var y: float = -roundf(_lift)
	if _has_cast_row():
		_draw_cast(y)
		y -= CAST_HEIGHT
	_draw_health(y)
	if show_name:
		PixelText.draw(
			self,
			Vector2(0, y - 7.0),
			_enemy.data.display_name,
			PixelText.CREAM,
			PixelText.Align.CENTER
		)


## Level, bar and role signs, with the bar's bottom at `y`.
func _draw_health(y: float) -> void:
	var width: float = _bar_width()
	var bar: Rect2 = Rect2(-width / 2.0, y - 4.0, width, 3.0)
	draw_rect(bar.grow(1), PixelText.INK)
	draw_rect(bar, HOLLOW)
	var share: float = float(_enemy.health.current) / float(maxi(1, _enemy.health.max_health))
	var color: Color = role_color(_enemy.data.roles)
	var filled: float = maxf(1.0, roundf(width * share))
	draw_rect(Rect2(bar.position, Vector2(filled, 3)), color)
	draw_rect(Rect2(bar.position, Vector2(filled, 1)), color.lightened(0.35))
	var lock: float = _enemy.caster.lock_left
	if lock > 0.0:
		var left: float = roundf(width * minf(lock / 6.0, 1.0))
		draw_rect(Rect2(bar.position + Vector2(0, 2), Vector2(left, 1)), LOCKED)
	PixelText.draw(
		self,
		Vector2(bar.position.x - 2.0, y),
		str(_enemy.level),
		EnemyScaling.tag_color(_enemy.level, GameState.ensure_character().level),
		PixelText.Align.RIGHT
	)
	var x: float = bar.end.x + 3.0
	for role: int in [EnemyData.CASTER, EnemyData.RANGED, EnemyData.MELEE]:
		if _enemy.data.has_role(role):
			NameplateSigns.draw(self, NameplateSigns.ROLES[role], Vector2(x, y - 5.0))
			x += 7.0


## The cast bar with its bottom at `y`: the spell's name inside, a tick where the
## interrupt comes back, the shield or the interrupt's key beside it.
func _draw_cast(y: float) -> void:
	var text: String = _cast_text()
	var width: float = _cast_width(text)
	var bar: Rect2 = Rect2(-roundf(width / 2.0), y - 7.0, width, 7.0)
	draw_rect(bar.grow(1), PixelText.INK)
	var spell: SpellData = _enemy.caster.spell
	if spell == null:
		draw_rect(bar, BROKEN.darkened(0.45))
		_draw_cast_text(bar, text)
		return
	var cooldown: float = _interrupt_left()
	var color: Color = cast_color(spell, cooldown)
	draw_rect(bar, HOLLOW)
	draw_rect(
		Rect2(bar.position, Vector2(roundf(width * _enemy.caster.progress()), 7)),
		color.darkened(0.25)
	)
	if spell.interruptible and cooldown > 0.0 and cooldown < _enemy.caster.time_left():
		var at: float = (_enemy.caster.elapsed + cooldown) / spell.cast_time
		draw_rect(Rect2(bar.position.x + roundf(width * at), bar.position.y, 1, 7), Color.WHITE)
	_draw_cast_text(bar, text)
	if not spell.interruptible:
		NameplateSigns.draw(self, NameplateSigns.SHIELD, bar.position + Vector2(-9, 0))
	elif cooldown <= 0.0 and _is_your_target():
		draw_rect(bar.grow(1), Color.WHITE, false, 1.0)
		var label: String = InputNames.short(&"interrupt")
		var wide: float = maxf(8.0, ceilf(PixelText.width(label)) + 3.0)
		var key: Rect2 = Rect2(bar.position + Vector2(-3.0 - wide, 0), Vector2(wide, 7))
		draw_rect(key.grow(1), PixelText.INK)
		draw_rect(key, PixelText.CREAM)
		PixelText.draw(
			self,
			Vector2(key.get_center().x + 0.5, key.end.y - 1.0),
			label,
			PixelText.INK,
			PixelText.Align.CENTER,
			false
		)


func _draw_cast_text(bar: Rect2, text: String) -> void:
	PixelText.draw(
		self,
		Vector2(bar.get_center().x, bar.end.y - 1.0),
		text,
		PixelText.CREAM,
		PixelText.Align.CENTER
	)
