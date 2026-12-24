class_name SoundCues
extends Node
## Sounds for what the EventBus tells, for every button there is, and the
## heartbeat of a hero about to fall. Everything else plays its own sound where it
## happens (Audio.play).

## The heart is heard below this share of life, this often.
const LOW_LIFE: float = 0.25
const HEART_EVERY: float = 1.0
## Opening a menu moves the focus: no tick for that.
const QUIET_START: float = 0.12

var _heart: float = 0.0
var _quiet: float = 0.0
var _was_paused: bool = false


func _ready() -> void:
	EventBus.player_damaged.connect(func(_info: DamageInfo) -> void: Audio.play(&"hero_hurt"))
	EventBus.player_died.connect(func() -> void: Audio.play(&"hero_die"))
	EventBus.player_leveled.connect(func(_level: int) -> void: Audio.play(&"level_up"))
	EventBus.skill_leveled.connect(
		func(_id: StringName, _level: int) -> void: Audio.play(&"skill_up")
	)
	EventBus.skill_unlocked.connect(func(_skill: Resource) -> void: Audio.play(&"skill_unlocked"))
	EventBus.skill_used.connect(_on_skill_used)
	EventBus.echo_used.connect(func(_echo: Resource) -> void: Audio.play(&"echo"))
	EventBus.cast_interrupted.connect(
		func(_enemy: Node, _spell: Resource) -> void: Audio.play(&"cast_broken")
	)
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.quest_updated.connect(_on_quest_updated)
	get_tree().node_added.connect(_on_node_added)


func _process(delta: float) -> void:
	var paused: bool = get_tree().paused
	if paused != _was_paused:
		_was_paused = paused
		_quiet = QUIET_START
	_quiet = maxf(0.0, _quiet - delta)
	if paused:
		return
	var player: Player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if player == null or not player.is_node_ready() or player.health.is_dead():
		return
	if player.health.current >= player.health.max_health * LOW_LIFE:
		_heart = 0.0
		return
	_heart -= delta
	if _heart <= 0.0:
		_heart = HEART_EVERY
		Audio.play(&"heartbeat")


static func skill_sound(id: StringName) -> StringName:
	return StringName("skill_%s" % id)


func _on_skill_used(skill: Resource) -> void:
	Audio.play(skill_sound((skill as SkillData).id))


func _on_enemy_killed(enemy: Node, at: Vector2) -> void:
	if enemy is Boss:
		Audio.play_at(&"boss_down", at)
		Audio.play(&"boss_won", 0.0, 1.0, 1.1)


func _on_quest_updated(quest_id: StringName) -> void:
	var done: bool = GameState.ensure_character().quests.done.has(quest_id)
	Audio.play(&"quest_done" if done else &"quest_new")


func _on_node_added(node: Node) -> void:
	var button: BaseButton = node as BaseButton
	if button == null or button.focus_entered.is_connected(_on_focus):
		return
	button.focus_entered.connect(_on_focus)
	button.pressed.connect(_on_press)


func _on_focus() -> void:
	if _quiet <= 0.0:
		Audio.play(&"ui_move")


func _on_press() -> void:
	Audio.play(&"ui_press")
