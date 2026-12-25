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
## Something to cook with, rolled apart from the table.
@export var food: ItemData
@export_range(0.0, 1.0) var food_chance: float = 0.0


func _ready() -> void:
	if health != null:
		health.died.connect(_on_died)


func _on_died() -> void:
	var actor: Node2D = owner as Node2D
	if actor == null or actor.get_parent() == null:
		return
	var rng: RandomNumberGenerator = GameState.rng
	if gold_range.y > 0 and rng.randf() < gold_chance:
		var gold: int = with_find(rng.randi_range(gold_range.x, gold_range.y), rng)
		if gold > 0:
			var coins: ItemPickup = PICKUP_SCENE.instantiate()
			coins.gold = gold
			_place(coins, actor)
	if food != null and rng.randf() < food_chance:
		var meat: ItemPickup = PICKUP_SCENE.instantiate()
		meat.stack = ItemStack.new(food, 1)
		_place(meat, actor)
	if loot_table == null:
		return
	var class_data: ClassData = GameState.ensure_character().class_data
	for stack: ItemStack in loot_table.roll_for(class_data, rng):
		if not loot_table.personal:
			if actor is Enemy:
				stack = GearTiers.raise(stack, (actor as Enemy).level, rng)
			stack = bias_to_class(stack, class_data, rng)
		stack.roll_affixes(rng)
		var pickup: ItemPickup = PICKUP_SCENE.instantiate()
		pickup.stack = stack
		_place(pickup, actor)


## More gold with the talent for it; part of a coin is a chance of one.
static func with_find(gold: int, rng: RandomNumberGenerator) -> int:
	var extra: float = gold * GameState.ensure_character().talents.value(&"gold_find")
	if extra <= 0.0:
		return gold
	return gold + floori(extra) + (1 if rng.randf() < fmod(extra, 1.0) else 0)


func _place(pickup: ItemPickup, actor: Node2D) -> void:
	var offset: Vector2 = Vector2.from_angle(randf() * TAU) * randf_range(4.0, SCATTER)
	pickup.position = actor.position + offset
	# Deferred: we may be inside a physics callback.
	actor.get_parent().add_child.call_deferred(pickup)


## Swaps equipment that doesn't suit the class for some that does, with
## probability CLASS_BIAS: a weapon for a weapon, armor for armor, of the same
## land (EquipmentData.tier) and rarity (or the closest one there is). Echoes are never swapped in.
static func bias_to_class(
	stack: ItemStack, class_data: ClassData, rng: RandomNumberGenerator
) -> ItemStack:
	var dropped: EquipmentData = stack.item as EquipmentData
	if dropped == null or _suits(dropped, class_data) or rng.randf() >= CLASS_BIAS:
		return stack
	var pool: Array[EquipmentData] = []
	var best_gap: int = 99
	for item: ItemData in ItemDB.all_items():
		var gear: EquipmentData = item as EquipmentData
		if gear == null or gear is EchoData or gear.is_armor() != dropped.is_armor():
			continue
		if gear.tier != dropped.tier:
			continue
		var gap: int = absi(gear.rarity - dropped.rarity)
		if gap > best_gap or not _suits(gear, class_data):
			continue
		if gap < best_gap:
			best_gap = gap
			pool.clear()
		pool.append(gear)
	if pool.is_empty():
		return stack
	return ItemStack.new(pool[rng.randi_range(0, pool.size() - 1)], 1)


## Usable, not a legendary themed for another class, and found anywhere.
static func _suits(item: EquipmentData, class_data: ClassData) -> bool:
	if item.is_boss_only():
		return false
	return class_data.can_use(item) and item.made_for in [&"", class_data.id]
