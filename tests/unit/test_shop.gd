extends GutTest
## Gold, ShopData buy/sell rules and stash persistence.

const WARRIOR: ClassData = preload("res://data/classes/warrior.tres")
const SHOP: ShopData = preload("res://data/shops/haven_merchant.tres")
const POTION: ItemData = preload("res://data/items/health_potion.tres")
const IRON_SWORD: EquipmentData = preload("res://data/items/iron_sword.tres")

var character: Character


func before_each() -> void:
	character = Character.create(WARRIOR)


func test_gold_add_and_spend() -> void:
	watch_signals(character)
	character.add_gold(10)
	assert_true(character.spend_gold(4))
	assert_eq(character.gold, 6)
	assert_false(character.spend_gold(7), "can't go negative")
	assert_eq(character.gold, 6)
	assert_signal_emit_count(character, "gold_changed", 2)


func test_buy_takes_gold_and_adds_item() -> void:
	var index: int = SHOP.stock.find(POTION)
	var price: int = SHOP.buy_price(POTION)
	character.add_gold(price)
	var before: int = character.inventory.count_of(&"health_potion")
	assert_eq(SHOP.buy(character, index), ShopData.Result.OK)
	assert_eq(character.gold, 0)
	assert_eq(character.inventory.count_of(&"health_potion"), before + 1)
	assert_eq(SHOP.buy(character, index), ShopData.Result.NO_GOLD)


func test_buy_fails_when_bag_full_without_paying() -> void:
	character.add_gold(10_000)
	for i: int in Character.INVENTORY_SIZE:
		character.inventory.add_stack(ItemStack.new(IRON_SWORD))
	var index: int = SHOP.stock.find(IRON_SWORD)
	assert_eq(SHOP.buy(character, index), ShopData.Result.BAG_FULL)
	assert_eq(character.gold, 10_000)
	assert_eq(SHOP.buy(character, 99), ShopData.Result.INVALID)


func test_sell_one_and_affix_bonus() -> void:
	var plain: ItemStack = ItemStack.new(IRON_SWORD)
	var rolled: ItemStack = ItemStack.new(IRON_SWORD)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rolled.affixes = IRON_SWORD.affix_pool.roll(2, rng)
	assert_gt(ShopData.sell_price(rolled), ShopData.sell_price(plain))
	assert_lt(ShopData.sell_price(plain), SHOP.buy_price(IRON_SWORD), "no buy/sell loop")

	character.inventory.add(POTION, 3)
	var index: int = character.inventory.find(&"health_potion")
	var count: int = character.inventory.slots[index].count
	var gold: int = ShopData.sell(character, index)
	assert_eq(gold, POTION.value)
	assert_eq(character.gold, gold)
	assert_eq(character.inventory.slots[index].count, count - 1, "sells one at a time")


func test_shop_stock_is_valid() -> void:
	assert_false(SHOP.stock.is_empty())
	for item: ItemData in SHOP.stock:
		assert_not_null(item)
		assert_gt(SHOP.buy_price(item), 0)


func test_gold_and_stash_are_saved() -> void:
	character.add_gold(42)
	character.stash.add(POTION, 5)
	var copy: Character = Character.from_dict(
		JSON.parse_string(JSON.stringify(character.to_dict())),
		func(_id: StringName) -> ClassData: return WARRIOR
	)
	assert_eq(copy.gold, 42)
	assert_eq(copy.stash.count_of(&"health_potion"), 5)
	assert_eq(copy.stash.size(), Character.STASH_SIZE)
