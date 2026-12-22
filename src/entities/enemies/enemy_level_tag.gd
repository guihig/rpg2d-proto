class_name EnemyLevelTag
extends Node2D
## The small level number over an enemy (open world phase 8), colored by the
## gap to the player's level (EnemyScaling.tag_color). Unshaded so it reads at
## night and in caves; hidden once the enemy dies.

const SIZE: int = 8
const OUTLINE: Color = Color(0.05, 0.03, 0.08, 0.9)

var _level: int = -1
var _player_level: int = -1


func _ready() -> void:
	z_index = 5
	CaveLighting.unshaded(self)


func _process(_delta: float) -> void:
	var enemy: Enemy = get_parent() as Enemy
	if enemy == null or enemy.health.is_dead():
		visible = false
		return
	var player_level: int = GameState.ensure_character().level
	if enemy.level != _level or player_level != _player_level:
		_level = enemy.level
		_player_level = player_level
		queue_redraw()


## The color it draws in now.
func color() -> Color:
	return EnemyScaling.tag_color(_level, _player_level)


func _draw() -> void:
	if _level < 0:
		return
	var text: String = str(_level)
	var font: Font = ThemeDB.fallback_font
	var at: Vector2 = Vector2(-20, 0)
	var center: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER
	draw_string_outline(font, at, text, center, 40.0, SIZE, 3, OUTLINE)
	draw_string(font, at, text, center, 40.0, SIZE, color())
