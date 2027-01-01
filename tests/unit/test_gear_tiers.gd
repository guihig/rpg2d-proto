extends GutTest
## Drops follow the enemy's level (GearTiers), and the numbers behind level 50.

const EnemyRoles = preload("res://tools/content/enemy_roles.gd")

var rng: RandomNumberGenerator


func before_each() -> void:
	rng = RandomNumberGenerator.new()
	rng.seed = 5


func _piece(tier: int, rarity: ItemData.Rarity, armor: bool) -> EquipmentData:
	for item: ItemData in ItemDB.all_items():
		var gear: EquipmentData = item as EquipmentData
		if gear == null or gear is EchoData or gear.is_boss_only():
			continue
		if gear.tier == tier and gear.rarity == rarity and gear.is_armor() == armor:
			return gear
	return null


func test_every_level_has_a_tier_and_tiers_only_grow() -> void:
	assert_eq(GearTiers.for_level(1), 1)
	assert_eq(GearTiers.for_level(9), 1)
	assert_eq(GearTiers.for_level(10), 2)
	for level: int in range(1, XpCurve.MAX_LEVEL):
		assert_between(GearTiers.for_level(level + 1) - GearTiers.for_level(level), 0, 1)
	assert_eq(GearTiers.LAST_LEVEL[-1], XpCurve.MAX_LEVEL)


func test_a_high_level_enemy_drops_gear_of_its_level() -> void:
	for armor: bool in [true, false]:
		var low: EquipmentData = _piece(1, ItemData.Rarity.RARE, armor)
		for i: int in 20:
			var got: EquipmentData = GearTiers.raise(ItemStack.new(low), 12, rng).item
			assert_eq(got.tier, 2)
			assert_eq(got.rarity, low.rarity)
			assert_eq(got.is_armor(), armor)
			assert_false(got.is_boss_only())


func test_gear_never_gets_weaker_and_other_things_stay() -> void:
	var low: EquipmentData = _piece(1, ItemData.Rarity.RARE, false)
	var high: EquipmentData = _piece(2, ItemData.Rarity.RARE, false)
	assert_eq(GearTiers.raise(ItemStack.new(low), 9, rng).item, low)
	assert_eq(GearTiers.raise(ItemStack.new(high), 3, rng).item, high)
	var ore: ItemData = ItemDB.get_item(&"iron_ore")
	assert_eq(GearTiers.raise(ItemStack.new(ore), 30, rng).item, ore)
	var top: EquipmentData = GearTiers.raise(ItemStack.new(high), 50, rng).item as EquipmentData
	assert_eq(top.tier, 6, "the Skyfold's")
	assert_eq(GearTiers.raise(ItemStack.new(top), 60, rng).item, top, "no tier 7 yet")


func test_a_heros_hit_keeps_growing_to_the_cap() -> void:
	for level: int in range(1, XpCurve.MAX_LEVEL):
		assert_gt(EnemyRoles.hero_hit(level + 1), EnemyRoles.hero_hit(level))


func test_level_fifty_is_the_end() -> void:
	var hero: Character = Character.new(GameState.get_class_data(&"mage"))
	hero.add_xp(1400000)
	assert_eq(hero.level, 50)
	assert_eq(hero.add_xp(1000), 0)
	assert_eq(Character.from_dict(hero.to_dict(), GameState.get_class_data).level, 50)
