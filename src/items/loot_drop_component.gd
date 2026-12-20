class_name LootDropComponent
extends Node
## Rolls `loot_table` when `health` dies and scatters ItemPickups around the
## owner, in the owner's parent (so they outlive the dying actor).

const PICKUP_SCENE: PackedScene = preload("res://src/items/pickup/item_pickup.tscn")
const SCATTER: float = 10.0

@export var health: HealthComponent
@export var loot_table: LootTable


func _ready() -> void:
	if health != null:
		health.died.connect(_on_died)


func _on_died() -> void:
	if loot_table == null:
		return
	var actor: Node2D = owner as Node2D
	if actor == null or actor.get_parent() == null:
		return
	var rng: RandomNumberGenerator = GameState.rng
	for stack: ItemStack in loot_table.roll(rng):
		var pickup: ItemPickup = PICKUP_SCENE.instantiate()
		pickup.item = stack.item
		pickup.count = stack.count
		var offset: Vector2 = Vector2.from_angle(randf() * TAU) * randf_range(4.0, SCATTER)
		pickup.position = actor.position + offset
		# Deferred: we may be inside a physics callback.
		actor.get_parent().add_child.call_deferred(pickup)
