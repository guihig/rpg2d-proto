class_name ShopData
extends Resource
## A merchant's stock and prices. Buy/sell rules live here (pure, testable).
## Prices: buy = item.value × buy_multiplier; sell = item.value (+25% per affix).

enum Result { OK, NO_GOLD, BAG_FULL, INVALID }

const AFFIX_VALUE_BONUS: float = 0.25

@export var id: StringName
@export var display_name: String = "Merchant"
@export_multiline var greeting: String = ""
## Infinite stock: each entry can be bought any number of times.
@export var stock: Array[ItemData] = []
@export var buy_multiplier: float = 3.0


func buy_price(item: ItemData) -> int:
	return maxi(1, roundi(item.value * buy_multiplier))


## Gold received for selling ONE item of the stack.
static func sell_price(stack: ItemStack) -> int:
	var price: float = stack.item.value * (1.0 + AFFIX_VALUE_BONUS * stack.affixes.size())
	return maxi(1, roundi(price))


func buy(character: Character, stock_index: int) -> Result:
	if stock_index < 0 or stock_index >= stock.size():
		return Result.INVALID
	var item: ItemData = stock[stock_index]
	var price: int = buy_price(item)
	if character.gold < price:
		return Result.NO_GOLD
	var stack: ItemStack = ItemStack.new(item, 1)
	# Check space before paying (add_stack would partially fail otherwise).
	if not _fits(character.inventory, stack):
		return Result.BAG_FULL
	character.spend_gold(price)
	character.inventory.add_stack(stack)
	return Result.OK


## Sells one item from bag slot `index`. Returns the gold earned (0 if nothing).
static func sell(character: Character, index: int) -> int:
	var stack: ItemStack = character.inventory.slots[index]
	if stack == null:
		return 0
	var price: int = sell_price(stack)
	character.inventory.take(index, 1)
	character.add_gold(price)
	return price


static func _fits(inventory: Inventory, stack: ItemStack) -> bool:
	if inventory.free_slot() >= 0:
		return true
	if stack.is_unique():
		return false
	for existing: ItemStack in inventory.slots:
		if existing.can_stack_with(stack) and existing.count < stack.item.stack_size:
			return true
	return false
