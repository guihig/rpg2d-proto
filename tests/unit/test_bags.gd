extends GutTest
## Bags: four slots that grow the backpack; removing needs room; swaps;
## saves; old 24-slot saves spill into the stash.

const WARRIOR: ClassData = preload("res://data/classes/warrior.tres")


func _bag(id: StringName) -> ItemStack:
	return ItemStack.new(ItemDB.get_item(id), 1)


func _fill(inv: Inventory, count: int) -> void:
	var potion: ItemData = ItemDB.get_item(&"health_potion")
	for i: int in count:
		inv.slots[i] = ItemStack.new(potion, 1)


func test_new_character_has_base_backpack_and_empty_bag_slots() -> void:
	var c: Character = Character.create(WARRIOR)
	assert_eq(c.inventory.size(), BagSlots.BASE_SIZE)
	assert_eq(c.bags.capacity(), BagSlots.BASE_SIZE)
	assert_eq(c.bags.bags.count(null), BagSlots.COUNT)


func test_bag_data_exists_for_each_rarity() -> void:
	var sizes: Array = []
	for id: StringName in [
		&"linen_pouch", &"travelers_satchel", &"delvers_pack", &"hollowsilk_bag"
	]:
		var bag: BagData = ItemDB.get_item(id) as BagData
		assert_not_null(bag, id)
		sizes.append(bag.slots)
	assert_eq(sizes, [4, 6, 8, 10])


func test_equipping_bags_grows_the_backpack() -> void:
	var c: Character = Character.create(WARRIOR)
	c.inventory.slots[5] = _bag(&"travelers_satchel")
	assert_eq(c.bags.equip_from(5), "")
	assert_null(c.inventory.slots[5], "bag left the backpack")
	assert_eq(c.inventory.size(), BagSlots.BASE_SIZE + 6)
	assert_eq(c.bags.equip_from(0), "That's not a bag.")


func test_full_bag_slots_swap_out_the_smallest() -> void:
	var c: Character = Character.create(WARRIOR)
	for id: StringName in [&"linen_pouch", &"travelers_satchel", &"linen_pouch", &"delvers_pack"]:
		c.inventory.slots[15] = _bag(id)
		assert_eq(c.bags.equip_from(15), "")
	assert_eq(c.inventory.size(), 16 + 4 + 6 + 4 + 8)
	c.inventory.slots[15] = _bag(&"linen_pouch")
	assert_string_contains(c.bags.equip_from(15), "at least that big")
	c.inventory.slots[15] = _bag(&"hollowsilk_bag")
	assert_eq(c.bags.equip_from(15), "")
	assert_eq(c.inventory.size(), 16 + 10 + 6 + 4 + 8)
	assert_eq(c.inventory.slots[15].item.id, &"linen_pouch", "old bag swapped into its place")


func test_unequip_moves_items_in_and_needs_room() -> void:
	var c: Character = Character.create(WARRIOR)
	c.inventory.slots[0] = _bag(&"delvers_pack")
	c.bags.equip_from(0)
	c.inventory.clear()
	_fill(c.inventory, 24)  # every slot, bag included
	assert_string_contains(c.bags.unequip(0), "Free 9 more slots")
	assert_eq(c.inventory.size(), 24, "nothing changed")
	for i: int in range(5, 14):
		c.inventory.slots[i] = null
	assert_eq(c.bags.unequip(0), "")
	assert_eq(c.inventory.size(), 16)
	var potions: int = 0
	var bags: int = 0
	for stack: ItemStack in c.inventory.slots:
		if stack != null and stack.item is BagData:
			bags += 1
		elif stack != null:
			potions += stack.count
	assert_eq(potions, 15, "items from the bag's slots moved in")
	assert_eq(bags, 1, "the bag itself is back in the backpack")


func test_bags_save_and_load() -> void:
	var c: Character = Character.create(WARRIOR)
	c.inventory.slots[3] = _bag(&"travelers_satchel")
	c.bags.equip_from(3)
	c.inventory.slots[20] = ItemStack.new(ItemDB.get_item(&"health_potion"), 2)
	var lookup: Callable = func(_id: StringName) -> ClassData: return WARRIOR
	var loaded: Character = Character.from_dict(c.to_dict(), lookup)
	assert_eq(loaded.bags.bag(0).id, &"travelers_satchel")
	assert_eq(loaded.inventory.size(), 22)
	assert_eq(loaded.inventory.slots[20].count, 2)


func test_old_24_slot_save_spills_into_the_stash() -> void:
	var c: Character = Character.create(WARRIOR)
	var lookup: Callable = func(_id: StringName) -> ClassData: return WARRIOR
	var d: Dictionary = c.to_dict()
	var items: Array = []
	for i: int in 24:
		items.append({"id": "health_potion", "count": 1})
	d["inventory"] = items
	d.erase("bags")
	var loaded: Character = Character.from_dict(d, lookup)
	assert_eq(loaded.inventory.used_slots(), 16)
	assert_eq(loaded.stash.count_of(&"health_potion"), 8, "nothing lost")


func test_bags_come_from_quests_shop_and_loot() -> void:
	assert_has(
		load("res://data/quests/elder_1_brood.tres").reward_items,
		ItemDB.get_item(&"travelers_satchel")
	)
	assert_has(load("res://data/shops/haven_merchant.tres").stock, ItemDB.get_item(&"linen_pouch"))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4
	var spider: LootTable = load("res://data/loot_tables/cave_spider.tres")
	var found: int = 0
	for i: int in 3000:
		for stack: ItemStack in spider.roll(rng):
			if stack.item is BagData:
				found += 1
	assert_between(found, 30, 300, "rare but real (~1 in 30 spiders)")
