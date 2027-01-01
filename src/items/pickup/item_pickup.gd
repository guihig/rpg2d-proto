class_name ItemPickup
extends Area2D
## An ItemStack lying on the ground. Hops out on spawn, glows in its rarity
## color, drifts toward a nearby player, and goes into the bag on touch.
## Dropped-by-player pickups use a longer delay and no magnet.
## With `gold` > 0 it is coins instead (`art/coins.txt`: one turning coin, or a pile that grows
## with the amount), which go to the purse.

const MAGNET_RANGE: float = 28.0
const MAGNET_SPEED: float = 140.0
const GOLD_COLOR: Color = Color("ffd23f")
const ATLAS: Texture2D = preload("res://assets/tilesets/world_atlas.png")
## Atlas row of the coins: the turning coin's frames, then three piles.
const COIN_ROW: int = 439
const SPIN_FRAMES: int = 6
const SPIN_FPS: float = 9.0
## Gold at which each pile (1-3) starts; less is one turning coin.
const PILES: Array[int] = [8, 40, 200]
## Gear worth running for is heard as it falls.
const DROP_SOUNDS: Dictionary[ItemData.Rarity, StringName] = {
	ItemData.Rarity.RARE: &"drop_rare",
	ItemData.Rarity.EPIC: &"drop_epic",
	ItemData.Rarity.LEGENDARY: &"drop_legendary",
}

var stack: ItemStack
var gold: int = 0
var pickup_delay: float = 0.35
var magnet: bool = true

var _time: float = 0.0
var _coins: AtlasTexture

@onready var sprite: Sprite2D = $Sprite


## Where in ATLAS the coins for this much gold are: the biggest pile it reaches, or the
## turning coin's frame at `time` (seconds). The loot feed draws its gold rows with it too.
static func coin_cell(amount: int, time: float) -> Rect2:
	var column: int = int(time * SPIN_FPS) % SPIN_FRAMES
	for i: int in PILES.size():
		if amount >= PILES[i]:
			column = SPIN_FRAMES + i
	return Rect2(column * 16, COIN_ROW * 16, 16, 16)


## Convenience for spawning plain items from code/tests.
static func make(item: ItemData, count: int = 1) -> ItemStack:
	return ItemStack.new(item, count)


func _ready() -> void:
	monitoring = false
	CaveLighting.unshaded(self)
	body_entered.connect(_on_body_entered)
	if gold > 0:
		_coins = AtlasTexture.new()
		_coins.atlas = ATLAS
		sprite.texture = _coins
		sprite.offset = Vector2(0, -1)
		_show_coins()
	elif stack != null:
		sprite.texture = stack.item.icon
		if magnet and stack.item is EquipmentData and DROP_SOUNDS.has(stack.item.rarity):
			Audio.play(DROP_SOUNDS[stack.item.rarity])
	# Hop out of the corpse.
	sprite.position.y = 0.0
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "position:y", -8.0, 0.15).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "position:y", 0.0, 0.2).set_ease(Tween.EASE_IN).set_trans(
		Tween.TRANS_BOUNCE
	)


func _physics_process(delta: float) -> void:
	_time += delta
	if _time >= pickup_delay and not monitoring:
		monitoring = true
	if _time > 0.4:
		sprite.position.y = roundf(sin(_time * 4.0) * 1.0) - 1.0
	if _coins != null:
		_show_coins()
	queue_redraw()
	if _time < pickup_delay or not magnet:
		return
	var player: Player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if player != null and not player.health.is_dead():
		var distance: float = global_position.distance_to(player.global_position)
		if distance < MAGNET_RANGE:
			global_position = global_position.move_toward(
				player.global_position, MAGNET_SPEED * delta
			)


func _on_body_entered(body: Node2D) -> void:
	if not body is Player:
		return
	if gold > 0:
		GameState.ensure_character().add_gold(gold)
		EventBus.gold_gained.emit(gold)
		Fx.float_text(get_parent(), global_position, "+%d gold" % gold, GOLD_COLOR)
		gold = 0
		Audio.play(&"coins")
		queue_free()
		return
	if stack == null:
		return
	var before: int = stack.count
	var left: int = GameState.inventory.add_stack(stack)
	var taken: int = before - left
	if taken <= 0:
		Audio.play(&"denied")
		Fx.float_text(get_parent(), global_position, "Bag full", Color(0.8, 0.8, 0.8))
		return
	EventBus.item_picked_up.emit(stack.item)
	EventBus.loot_gained.emit(stack.copy(taken))
	Audio.play(&"pickup")
	var label: String = stack.display_name()
	if taken > 1:
		label += " x%d" % taken
	Fx.float_text(get_parent(), global_position, label, stack.item.get_rarity_color())
	if left == 0:
		queue_free()
	else:
		stack.count = left


func _draw() -> void:
	if gold > 0:
		_draw_coins()
		return
	if stack == null:
		return
	var glow: Color = stack.item.get_rarity_color()
	var pulse: float = 0.25 + 0.15 * sin(_time * 5.0)
	if stack.item.rarity >= ItemData.Rarity.EPIC and stack.item is EquipmentData:
		_draw_beam(glow, pulse)
	draw_circle(Vector2(0, 6), 6.0, Color(glow, pulse))
	draw_circle(Vector2(0, 6), 3.0, Color(glow, pulse + 0.2))


## Epic and legendary gear stands in a column of light, seen from afar.
func _draw_beam(glow: Color, pulse: float) -> void:
	var tall: float = 44.0 if stack.item.rarity == ItemData.Rarity.LEGENDARY else 26.0
	for half: float in [4.0, 2.0]:
		var clear: Color = Color(glow, 0.0)
		var bright: Color = Color(glow, pulse)
		draw_polygon(
			PackedVector2Array(
				[
					Vector2(-half, 6),
					Vector2(half, 6),
					Vector2(half, 6 - tall),
					Vector2(-half, 6 - tall)
				]
			),
			PackedColorArray([bright, bright, clear, clear])
		)


## Shows the coins for this much gold now.
func _show_coins() -> void:
	_coins.region = coin_cell(gold, _time)


## A soft shadow under the coins, smaller while they hop up.
func _draw_coins() -> void:
	var lift: float = -sprite.position.y
	var width: float = 5.0 if gold < PILES[0] else 7.0
	draw_set_transform(Vector2(0, 6), 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, maxf(2.0, width - lift * 0.4), Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO)
