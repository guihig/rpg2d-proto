extends GutTest
## Skinning and Leatherworking: hides and the beasts that have them, knives, the
## quiver, what the workbenches make and patches (GearPatch).

const WARRIOR: ClassData = preload("res://data/classes/warrior.tres")
const HAVEN: RecipeBook = preload("res://data/crafting/haven_workbench.tres")
const PORT: RecipeBook = preload("res://data/crafting/amber_workbench.tres")
const BEASTS: Array[StringName] = [
	&"thornback_boar",
	&"gnawer",
	&"duskfang",
	&"bog_lurker",
	&"ashscale",
	&"palmcat",
	&"dune_skitter"
]
const KNIVES: Array[StringName] = [
	&"iron_knife", &"steel_knife", &"obsidian_knife", &"red_gold_knife"
]

var hero: Character
var bag: Inventory
var rng: RandomNumberGenerator


func before_each() -> void:
	hero = Character.create(WARRIOR)
	bag = hero.inventory
	bag.clear()
	rng = RandomNumberGenerator.new()
	rng.seed = 9


func _item(id: StringName) -> ItemData:
	return ItemDB.get_item(id)


func _reload() -> Character:
	return Character.from_dict(hero.to_dict(), func(_id: StringName) -> ClassData: return WARRIOR)


func _set_skill(skill: StringName, level: int) -> void:
	hero.skill_xp[skill] = XpCurve.skill_xp_for_level(level)


func _body(id: StringName) -> GatherData:
	return (load("res://data/enemies/%s.tres" % id) as EnemyData).carcass


# --- Bodies, knives and fine hides --------------------------------------


func test_each_beast_has_its_own_hide_and_needs_more_skinning() -> void:
	var last: int = 0
	var hides: Array[StringName] = []
	for id: StringName in BEASTS:
		var body: GatherData = _body(id)
		assert_not_null(body, "%s" % id)
		assert_eq([body.skill, body.tool], [&"skinning", &"knife"])
		assert_gt(body.skill_level, last, "%s" % id)
		last = body.skill_level
		assert_false(hides.has(body.item.id))
		hides.append(body.item.id)
		assert_true(body.item.is_material())
		assert_not_null(body.gem, "%s can have a fine hide" % id)
	assert_null(_body(&"wisp"), "nothing to skin")


func test_beast_bosses_always_give_a_fine_hide() -> void:
	_set_skill(&"skinning", 10)
	for id: StringName in [&"gnawjaw", &"brassback", &"lotus_matron"]:
		var body: GatherData = _body(id)
		bag.clear()
		assert_eq(body.gather(hero, rng), 1, "%s" % id)
		assert_eq(bag.count_of(body.item.id), 1)
		assert_eq(body.item.rarity, ItemData.Rarity.RARE)


func test_better_knives_are_faster_and_find_more_fine_hides() -> void:
	var body: GatherData = _body(&"thornback_boar")
	assert_eq(hero.belt.tool(&"knife").id, &"worn_knife", "everyone has one")
	var slow: float = body.work_seconds(hero)
	var odds: float = body.gem_odds(hero)
	assert_almost_eq(odds, 0.05, 0.001)
	for id: StringName in KNIVES:
		bag.clear()
		bag.add(_item(id), 1)
		assert_true(hero.belt.equip_from(0))
		assert_lt(body.work_seconds(hero), slow, "%s" % id)
		assert_gt(body.gem_odds(hero), odds, "%s" % id)
		slow = body.work_seconds(hero)
		odds = body.gem_odds(hero)
	assert_eq(hero.belt.tool(&"pickaxe").id, &"worn_pickaxe", "the pickaxe stays")
	assert_eq(_reload().belt.tool(&"knife").id, &"red_gold_knife", "saved")


# --- The quiver ---------------------------------------------------------


func test_a_quiver_takes_the_arrows_out_of_the_bag() -> void:
	bag.add(_item(&"plain_arrow"), 60)
	assert_gt(bag.used_slots(), 0)
	assert_null(hero.belt.tool(ToolBelt.QUIVER))
	assert_eq(hero.belt.stacks().size(), 4, "pickaxe, knife, rod and the empty quiver")
	bag.add(_item(&"hide_quiver"), 1)
	assert_true(hero.belt.equip_from(bag.find(&"hide_quiver")))
	assert_eq(bag.used_slots(), 0)
	assert_eq(Quiver.count(hero), 60)
	bag.add(_item(&"barbed_arrow"), 20)
	assert_eq(bag.used_slots(), 0, "new ones go there too")
	assert_eq(Quiver.next(hero).id, &"barbed_arrow", "the strongest first")
	hero.nocked = &"plain_arrow"
	Quiver.take(hero, 5)
	assert_eq(Quiver.count(hero), 75)
	var loaded: Character = _reload()
	assert_eq(loaded.inventory.used_slots(), 0)
	assert_eq(Quiver.count(loaded), 75)
	loaded.inventory.add(_item(&"plain_arrow"), 1)
	assert_eq(loaded.inventory.used_slots(), 0)


# --- The workbench ------------------------------------------------------


func test_workbenches_teach_leatherworking_and_the_forges_no_longer_sew() -> void:
	for book: RecipeBook in [HAVEN, PORT, load("res://data/crafting/midwater_workbench.tres")]:
		assert_eq(book.skill, &"leatherworking")
		for recipe: RecipeData in book.recipes:
			assert_eq(recipe.skill, &"leatherworking", "%s" % recipe.id)
	for path: String in ["haven_forge", "amber_forge"]:
		for recipe: RecipeData in (
			(load("res://data/crafting/%s.tres" % path) as RecipeBook).recipes
		):
			assert_eq(recipe.skill, &"smithing", "%s" % recipe.id)
			assert_false(recipe.output is BagData, "%s" % recipe.id)


func test_each_beast_makes_a_full_set_of_armor() -> void:
	var slots: Dictionary[StringName, Dictionary] = {}
	for recipe: RecipeData in HAVEN.recipes + PORT.recipes:
		var gear: EquipmentData = recipe.output as EquipmentData
		if gear == null:
			continue
		var hides: int = 0
		for ingredient: RecipeIngredient in recipe.ingredients:
			slots.get_or_add(ingredient.item.id, {})[gear.slot] = true
			if ingredient.item.id in [&"fine_hide", &"sunfast_hide"]:
				hides += ingredient.count
		if gear.rarity == ItemData.Rarity.EPIC and not String(gear.id).ends_with("robe"):
			assert_gt(hides, 0, "%s is epic leather" % gear.id)
	for hide: StringName in [
		&"duskfang_pelt", &"lurker_skin", &"ashscale_hide", &"palmcat_pelt", &"skitter_shell"
	]:
		assert_eq(slots[hide].size(), EquipmentData.ARMOR_SLOTS.size(), "%s" % hide)


func test_leather_leans_to_attack_and_metal_to_defense() -> void:
	var sums: Dictionary[String, float] = {}
	for kind: Array in [
		["ashscale", ["hood", "mantle", "jerkin", "cloak", "leggings", "boots"]],
		["obsidian", ["plate", "legplates", "sabatons"]]
	]:
		for piece: String in kind[1]:
			var gear: EquipmentData = _item(StringName("%s_%s" % [kind[0], piece]))
			for mod: StatModifier in gear.modifiers:
				var key: String = "%s %s" % [kind[0], mod.stat]
				sums[key] = sums.get(key, 0.0) + mod.flat
	assert_gt(sums["ashscale attack"], sums["ashscale defense"])
	assert_gt(sums["obsidian defense"], sums["ashscale defense"])


func test_old_saves_go_on_from_what_the_forge_taught() -> void:
	var v3: Dictionary = {"version": 3, "character": {"skills": {"smithing": 600, "mining": 90}}}
	var skills: Dictionary = SaveManager.migrate(v3).character.skills
	assert_eq([skills.leatherworking, skills.smithing, skills.mining], [600, 600, 90])


# --- Patches ------------------------------------------------------------


func test_a_patch_adds_defense_once_and_is_saved() -> void:
	var helm: ItemStack = ItemStack.new(_item(&"squire_helm"), 1)
	hero.equipment[EquipmentData.Slot.HEAD] = helm
	assert_eq(GearPatch.check(hero, helm), GearPatch.Result.LOW_SKILL)
	_set_skill(&"leatherworking", 3)
	assert_eq(GearPatch.check(hero, helm), GearPatch.Result.MISSING)
	bag.add(_item(&"palmcat_pelt"), 5)
	assert_eq(GearPatch.check(hero, helm), GearPatch.Result.MISSING, "of the other land")
	bag.add(_item(&"lurker_skin"), 3)
	bag.add(_item(&"boar_hide"), 1)
	assert_eq(GearPatch.patch(hero, helm), GearPatch.Result.OK)
	assert_eq(bag.count_of(&"boar_hide"), 0, "the cheapest hide goes first")
	assert_eq(bag.count_of(&"lurker_skin"), 2)
	assert_eq(helm.modifiers(&"")[-1].describe(), "+2 Defense")
	assert_eq(GearPatch.patch(hero, helm), GearPatch.Result.PATCHED)
	assert_true(helm.is_unique())
	assert_false(GearWork.can_grow(helm), "a plain helm still can't be improved")
	assert_true(_reload().equipped(EquipmentData.Slot.HEAD).patched)


func test_only_armor_takes_a_patch_and_better_armor_a_better_one() -> void:
	assert_false(GearPatch.fits(ItemStack.new(_item(&"iron_sword"), 1)))
	assert_false(GearPatch.fits(ItemStack.new(_item(&"wisp_echo"), 1)))
	assert_false(GearPatch.fits(null))
	assert_eq(GearPatch.defense(_item(&"sunplate_helm")), 4.0)
	var lines: Array[Array] = ItemTooltip.lines(ItemStack.new(_item(&"steel_cuirass"), 1))
	var patched: ItemStack = ItemStack.new(_item(&"steel_cuirass"), 1)
	patched.patched = true
	assert_eq(ItemTooltip.lines(patched).size(), lines.size() + 1, "one line about it")
