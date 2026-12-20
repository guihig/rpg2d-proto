class_name ItemPickup
extends Area2D
## An item lying on the ground. Hops out on spawn, glows in its rarity color,
## drifts toward a nearby player, and goes into GameState.inventory on touch.

const PICKUP_DELAY: float = 0.35
const MAGNET_RANGE: float = 28.0
const MAGNET_SPEED: float = 140.0

@export var item: ItemData
@export var count: int = 1

var _time: float = 0.0

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	monitoring = false
	body_entered.connect(_on_body_entered)
	if item != null:
		sprite.texture = item.icon
	# Hop out of the corpse.
	sprite.position.y = 0.0
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "position:y", -8.0, 0.15).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "position:y", 0.0, 0.2).set_ease(Tween.EASE_IN).set_trans(
		Tween.TRANS_BOUNCE
	)


func _physics_process(delta: float) -> void:
	_time += delta
	if _time >= PICKUP_DELAY and not monitoring:
		monitoring = true
	if _time > 0.4:
		sprite.position.y = roundf(sin(_time * 4.0) * 1.0) - 1.0
	queue_redraw()
	if _time < PICKUP_DELAY:
		return
	var player: Player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if player != null and not player.health.is_dead():
		var distance: float = global_position.distance_to(player.global_position)
		if distance < MAGNET_RANGE:
			global_position = global_position.move_toward(
				player.global_position, MAGNET_SPEED * delta
			)


func _on_body_entered(body: Node2D) -> void:
	if not body is Player or item == null:
		return
	var left: int = GameState.inventory.add(item, count)
	var taken: int = count - left
	if taken <= 0:
		return  # Inventory full: stay on the ground.
	EventBus.item_picked_up.emit(item)
	var label: String = item.display_name if taken == 1 else "%s x%d" % [item.display_name, taken]
	Fx.float_text(get_parent(), global_position, label, item.get_rarity_color())
	count = left
	if count == 0:
		queue_free()


func _draw() -> void:
	if item == null:
		return
	var glow: Color = item.get_rarity_color()
	var pulse: float = 0.25 + 0.15 * sin(_time * 5.0)
	draw_circle(Vector2(0, 6), 6.0, Color(glow, pulse))
	draw_circle(Vector2(0, 6), 3.0, Color(glow, pulse + 0.2))
