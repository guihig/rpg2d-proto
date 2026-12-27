class_name Npc
extends Node2D
## A townsperson: sprite + Interactable. What happens on interact is wired by
## the level (open a shop…) through the `interacted` signal. Otherwise it gives
## quests (QuestData.giver == display_name) or, with none to offer, says `lines`.
## Shows "!" (quest available) or "?" (quest ready to turn in) overhead.

signal interacted(npc: Npc)

@export var display_name: String = "Villager"
@export var texture: Texture2D
@export var prompt: String = "Talk"
@export var flip: bool = false
## Dialogue shown when nothing else handles the interaction.
@export var lines: PackedStringArray = []
## Idle bob (off for objects like chests).
@export var bob: bool = true
## Row in the hero sheet (assets/sprites/characters.png): HeroSheet frames. -1 = a plain `texture`.
@export var sheet_row: int = -1

var _time: float = 0.0
var _animator: FrameAnimator
var _marker: String = ""
var _marker_timer: float = 0.0

@onready var sprite: Sprite2D = $Sprite
@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	sprite.texture = texture
	sprite.flip_h = flip
	if sheet_row >= 0:
		_use_hero_sheet()
	interactable.prompt = prompt
	interactable.title = display_name
	interactable.interacted.connect(_on_interacted)
	_time = randf() * TAU


func _use_hero_sheet() -> void:
	FrameAnimator.use_hero_sheet(sprite, sheet_row)
	# Feet on the node's origin.
	sprite.position.y = -(FrameAnimator.HERO_FOOT - FrameAnimator.HERO_SIZE.y / 2.0)
	bob = false  # the idle frames breathe on their own
	sprite.flip_h = false  # they face the camera until someone talks to them
	_animator = FrameAnimator.new()
	_animator.sprite = sprite
	_animator.row_offset = sheet_row * FrameAnimator.HERO_FRAMES
	add_child(_animator)
	_animator.play_idle()


func _process(delta: float) -> void:
	# Idle breathing: 1 px bob.
	if not bob:
		return
	_time += delta
	sprite.position.y = -8.0 + roundf(sin(_time * 2.0) * 0.6)


func _on_interacted(player: Node2D) -> void:
	if player != null and _animator != null:
		_animator.face(player.global_position - global_position)
	elif player != null:
		sprite.flip_h = player.global_position.x < global_position.x
	if interacted.get_connections().is_empty():
		var quest: QuestData = current_quest()
		if quest != null:
			_handle_quest(quest)
		elif not lines.is_empty():
			DialogueBox.show_lines(get_tree(), display_name, lines)
	interacted.emit(self)


## The quest this NPC cares about now: ready > active > available.
func current_quest() -> QuestData:
	var character: Character = GameState.ensure_character()
	var best: QuestData = null
	var best_rank: int = 0
	var ranks: Dictionary = {
		QuestLog.Status.READY: 3, QuestLog.Status.ACTIVE: 2, QuestLog.Status.AVAILABLE: 1
	}
	for quest: QuestData in QuestDB.quests_for(display_name):
		var rank: int = ranks.get(character.quest_state(quest), 0)
		if rank > best_rank:
			best = quest
			best_rank = rank
	return best


func _handle_quest(quest: QuestData) -> void:
	var character: Character = GameState.ensure_character()
	match character.quest_state(quest):
		QuestLog.Status.AVAILABLE:
			var box: DialogueBox = DialogueBox.show_lines(
				get_tree(), display_name, quest.offer_lines
			)
			if box != null:
				box.finished.connect(_accept.bind(quest))
			else:
				_accept(quest)
		QuestLog.Status.ACTIVE:
			var reminder: PackedStringArray = quest.reminder_lines
			if reminder.is_empty():
				reminder = ['Still working on "%s"?' % quest.title]
			DialogueBox.show_lines(get_tree(), display_name, reminder)
		QuestLog.Status.READY:
			var box: DialogueBox = DialogueBox.show_lines(
				get_tree(), display_name, quest.complete_lines
			)
			if box != null:
				box.finished.connect(_turn_in.bind(quest))
			else:
				_turn_in(quest)


func _accept(quest: QuestData) -> void:
	if GameState.ensure_character().quests.accept(quest):
		Fx.float_text(
			get_parent(), global_position + Vector2(0, -20), "New quest!", Color("ffcd75")
		)
		EventBus.quest_updated.emit(quest.id)
		_update_marker()


func _turn_in(quest: QuestData) -> void:
	var character: Character = GameState.ensure_character()
	var rewards: Array[ItemStack] = character.turn_in(quest, GameState.rng)
	if not character.quests.done.has(quest.id):
		return
	var text: String = "Quest complete! +%dg" % quest.reward_gold
	Fx.float_text(get_parent(), global_position + Vector2(0, -20), text, Color("ffd23f"))
	EventBus.gold_gained.emit(quest.reward_gold)
	for stack: ItemStack in rewards:
		EventBus.loot_gained.emit(stack)
		Fx.float_text(
			get_parent(),
			global_position + Vector2(0, -8),
			stack.display_name(),
			stack.item.get_rarity_color()
		)
	EventBus.quest_updated.emit(quest.id)
	SaveManager.save_game()
	_update_marker()


func _update_marker() -> void:
	var marker: String = ""
	var quest: QuestData = current_quest() if interacted.get_connections().is_empty() else null
	if quest != null:
		match GameState.ensure_character().quest_state(quest):
			QuestLog.Status.AVAILABLE:
				marker = "!"
			QuestLog.Status.READY:
				marker = "?"
	if marker != _marker:
		_marker = marker
		queue_redraw()


func _draw() -> void:
	if _marker == "":
		return
	# Beside the head, so it doesn't fight with the interaction prompt.
	var at: Vector2 = Vector2(10, -14)
	draw_rect(Rect2(at.x - 4, at.y - 8, 8, 10), Color(0.05, 0.03, 0.08, 0.85))
	draw_rect(Rect2(at.x - 4, at.y - 8, 8, 10), Color("ffd23f"), false, 1.0)
	PixelText.draw(self, at, _marker, Color("ffd23f"), PixelText.Align.CENTER, false)
