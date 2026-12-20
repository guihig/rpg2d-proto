class_name LootDropComponent
extends Node
## Rolls `loot_table` when `health` dies and scatters ItemPickups around the
## owner, in the owner's parent (so they outlive the dying actor).
## Equipment gets its affixes rolled here, and most gear the current class can't
## use is swapped for gear it can (GDD: ~70% of drops suit your class).

const PICKUP_SCENE: PackedScene = preload("res://src/items/pickup/item_pickup.tscn")
const SCATTER: float = 10.0
const CLASS_BIAS: float = 0.7

@export var health: HealthComponent
@export var loot_table: LootTable
## Gold dropped, rolled in [x, y] (0, 0 = none).
@export var gold_range: Vector2i = Vector2i.ZERO
@export_range(0.0, 1.0) var gold_chance: float = 1.0


func _ready() -> void:
	if health != null:
		health.died.connect(_on_died)


func _on_died() -> void:
	var actor: Node2D = owner as Node2D
	if actor == null or actor.get_parent() == null:
		return
	var rng: RandomNumberGenerator = GameState.rng
	if gold_range.y > 0 and rng.randf() < gold_chance:
		var gold: int = rng.randi_range(gold_range.x, gold_range.y)
		if gold > 0:
			var coins: ItemPickup = PICKUP_SCENE.instantiate()
			coins.gold = gold
			_place(coins, actor)
	if loot_table == null:
		return
	for stack: ItemStack in loot_table.roll(rng):
		stack = _bias_to_class(stack, rng)
		stack.roll_affixes(rng)
		var pickup: ItemPickup = PICKUP_SCENE.instantiate()
		pickup.stack = stack
		_place(pickup, actor)


func _place(pickup: ItemPickup, actor: Node2D) -> void:
	var offset: Vector2 = Vector2.from_angle(randf() * TAU) * randf_range(4.0, SCATTER)
	pickup.position = actor.position + offset
	# Deferred: we may be inside a physics callback.
	actor.get_parent().add_child.call_deferred(pickup)


## Swaps unusable equipment for usable equipment of the same rarity (or any
## usable equipment if none matches), with probability CLASS_BIAS.
func _bias_to_class(stack: ItemStack, rng: RandomNumberGenerator) -> ItemStack:
	var class_data: ClassData = GameState.ensure_character().class_data
	if not stack.item is EquipmentData or class_data.can_use(stack.item):
		return stack
	if rng.randf() >= CLASS_BIAS:
		return stack
	var same_rarity: Array[ItemData] = []
	var any: Array[ItemData] = []
	for item: ItemData in ItemDB.all_items():
		if class_data.can_use(item):
			any.append(item)
			if item.rarity == stack.item.rarity:
				same_rarity.append(item)
	var pool: Array[ItemData] = same_rarity if not same_rarity.is_empty() else any
	if pool.is_empty():
		return stack
	return ItemStack.new(pool[rng.randi_range(0, pool.size() - 1)], 1)
