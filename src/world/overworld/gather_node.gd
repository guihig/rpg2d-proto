class_name GatherNode
extends Node2D
## A herb patch or ore vein (GatherData says which). Herbs are picked with one
## press of `interact`; veins are worked by holding it (the player's Work state).
## Items go to the bag, skill XP to the character. A harvested node shows its
## spent look and grows back after `data.respawn_time` seconds of game time (not
## saved: a reload regrows it). Night-only herbs (moonpetals) stay closed by day
## and glow at night. Veins in dungeons are there `once` a run: the OpenDungeon
## listens to `harvested` and calls exhaust() for the ones already taken. Dead
## beasts are Carcass nodes.

signal harvested

const TEXTURE: Texture2D = preload("res://assets/tilesets/world_atlas.png")
const GOOD_COLOR: Color = Color("b8e07a")
const BAD_COLOR: Color = Color(0.8, 0.8, 0.8)
const GEM_COLOR: Color = Color("ff9ad5")
const GLOW_COLOR: Color = Color(0.6, 0.85, 1.0)
const BAR_COLOR: Color = Color("ffcd75")
const BAR: Rect2 = Rect2(-9, -20, 18, 3)
const ART_AT: Vector2 = Vector2(0, -6)

## What each kind of work sounds like: every blow, and the end of it.
const BLOWS: Dictionary[StringName, StringName] = {
	&"mining": &"mine_strike", &"skinning": &"skin_cut", &"": &"wood_chop"
}
const HARVESTS: Dictionary[StringName, StringName] = {
	&"gathering": &"gather_herb",
	&"mining": &"gather_ore",
	&"skinning": &"gather_hide",
	&"fishing": &"fish_land",
	&"": &"gather_wood"
}

@export var data: GatherData
## Doesn't grow back until the dungeon's next run.
@export var once: bool = false

## Seconds until it grows back (0 = ready).
var regrow_left: float = 0.0
var _sprite: Sprite2D
var _atlas: AtlasTexture
var _interactable: Interactable
var _glow: FlickerLight
var _open: bool = true
var _bar: Node2D
var _progress: float = 0.0


func _ready() -> void:
	add_to_group(&"gather_nodes")
	_atlas = AtlasTexture.new()
	_atlas.atlas = TEXTURE
	_sprite = Sprite2D.new()
	_sprite.texture = _atlas
	_sprite.offset = ART_AT
	add_child(_sprite)
	_interactable = Interactable.new()
	_interactable.prompt = data.verb if data.work_time <= 0.0 else "%s (hold)" % data.verb
	_interactable.title = data.display_name
	_interactable.prompt_offset = Vector2(0, -20)
	_interactable.interacted.connect(_on_interacted)
	_interactable.focus_changed.connect(_on_focus_changed)
	add_child(_interactable)
	if data.night_only:
		_add_glow(36, GLOW_COLOR, 0.9)
	elif data.glint.a > 0.0:
		_add_glow(22, Color(data.glint, 1.0), data.glint.a)
	_add_bar()
	_open = data.is_open(is_night())
	_show_state()


func is_ready() -> bool:
	return regrow_left <= 0.0


## Harvests for `character` (the player's). Returns how many items it gave.
func harvest(character: Character) -> int:
	if not is_ready() or not _allows(character):
		return 0
	var count: int = data.gather(character, GameState.rng, is_night())
	_say("+%d %s" % [count, data.item.display_name], GOOD_COLOR)
	if data.xp > 0:
		EventBus.skill_xp_gained.emit(data.skill, data.xp)
	EventBus.item_picked_up.emit(data.item)
	EventBus.loot_gained.emit(ItemStack.new(data.item, count))
	var extra: int = data.find_extra(character, GameState.rng)
	if extra > 0:
		EventBus.item_picked_up.emit(data.extra)
		EventBus.loot_gained.emit(ItemStack.new(data.extra, extra))
	var gem: ItemData = data.find_gem(character, GameState.rng)
	if gem != null:
		_say("%s!" % gem.display_name, GEM_COLOR)
		EventBus.item_picked_up.emit(gem)
		EventBus.loot_gained.emit(ItemStack.new(gem, 1))
		Audio.play(&"drop_rare")
	Audio.play(HARVESTS[data.skill])
	exhaust()
	harvested.emit()
	return count


## Taken: it shows its spent look until it grows back.
func exhaust() -> void:
	regrow_left = INF if once else data.respawn_time
	_show_state()


## Whether it can be picked now (grown back, and open at this hour).
func can_pick() -> bool:
	return is_ready() and _open


## Grows back at once (time passed while you rested).
func regrow_now() -> void:
	if once:
		return
	regrow_left = 0.0
	_show_state()


## How far the work on it is, 0..1 (0 = nobody works on it). The bar takes the
## place of the prompt.
func set_progress(ratio: float) -> void:
	_progress = clampf(ratio, 0.0, 1.0)
	_bar.visible = _progress > 0.0
	_interactable.enabled = is_ready() and not _bar.visible
	_bar.queue_redraw()


## One blow of the pickaxe (or cut of the knife) lands, the `blow`th, from 1.
func struck(blow: int) -> void:
	Audio.play_at(BLOWS[data.skill], global_position, 0.0, 0.94 + 0.06 * blow)
	if data.skill == &"mining":
		Fx.spark(get_parent(), global_position + ART_AT + Vector2(randf_range(-4, 4), 0))
	var tween: Tween = create_tween()
	tween.tween_property(_sprite, "position:x", 1.0, 0.03)
	tween.tween_property(_sprite, "position:x", -1.0, 0.05)
	tween.tween_property(_sprite, "position:x", 0.0, 0.04)


func _process(delta: float) -> void:
	if regrow_left > 0.0:
		regrow_left -= delta
		if regrow_left <= 0.0:
			_show_state()
	if data.night_only and data.is_open(is_night()) != _open:
		_open = not _open
		_show_state()


func _on_interacted(user: Node2D) -> void:
	var player: Player = user as Player
	if data.work_time <= 0.0 or player == null:
		harvest(GameState.ensure_character())
	elif is_ready() and _allows(player.character):
		player.state_machine.transition_to(&"Work", {"node": self})


## Whether `character` can take it; says why not.
func _allows(character: Character) -> bool:
	var why: String = why_not(character)
	_interactable.warning = why
	if why == "":
		return true
	_say(why, BAD_COLOR)
	return false


## Why `character` can't take it now ("" if it can).
func why_not(character: Character) -> String:
	match data.check(character, is_night()):
		GatherData.Result.CLOSED:
			return "It only opens at night"
		GatherData.Result.LOW_SKILL:
			return (
				"Needs %s %d (you: %d)"
				% [
					Character.SKILL_NAMES[data.skill],
					data.skill_level,
					character.skill_level(data.skill)
				]
			)
		GatherData.Result.BAG_FULL:
			return "Your bag is full"
	return ""


func _on_focus_changed(focused: bool) -> void:
	_interactable.warning = why_not(GameState.ensure_character()) if focused else ""


func _add_bar() -> void:
	_bar = Node2D.new()
	_bar.z_index = 6
	_bar.visible = false
	_bar.draw.connect(_draw_bar)
	CaveLighting.unshaded(_bar)
	add_child(_bar)


func _add_glow(radius: int, tint: Color, strength: float) -> void:
	_glow = FlickerLight.new()
	_glow.radius = radius
	_glow.tint = tint
	_glow.strength = strength
	_glow.position = ART_AT
	add_child(_glow)


func _show_state() -> void:
	var ready: bool = is_ready()
	_atlas.region = data.region if ready else data.spent_region
	if ready and not _open:
		_atlas.region = data.closed_region
	_interactable.enabled = ready
	if _glow != null:
		_glow.visible = ready and _open


func _draw_bar() -> void:
	_bar.draw_rect(BAR.grow(1), PixelText.INK)
	var width: float = roundf(BAR.size.x * _progress)
	_bar.draw_rect(Rect2(BAR.position, Vector2(width, BAR.size.y)), BAR_COLOR)


func is_night() -> bool:
	return GameState.ensure_character().clock.is_night()


func _say(text: String, color: Color) -> void:
	if color == BAD_COLOR:
		Audio.play(&"denied")
	Fx.float_text(get_parent(), global_position + Vector2(0, -24), text, color)
