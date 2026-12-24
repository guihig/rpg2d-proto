extends GutTest
## Customizable bodies (Appearance), gear-driven looks (GearLooks) and the
## shapes the armor icons are drawn from (PuppetParts). The character sprites
## themselves: test_hero_sheet.gd.

const WARRIOR: ClassData = preload("res://data/classes/warrior.tres")
const MAGE: ClassData = preload("res://data/classes/mage.tres")
const HELM: EquipmentData = preload("res://data/items/squire_helm.tres")
const HAT: EquipmentData = preload("res://data/items/pointed_hat.tres")
const BOOTS: EquipmentData = preload("res://data/items/leather_boots.tres")


func _named(parts: Array[Dictionary], part_name: String) -> bool:
	return parts.any(func(part: Dictionary) -> bool: return part.get("name", "") == part_name)


func test_appearance_cycles_and_round_trips() -> void:
	var body: Appearance = Appearance.new()
	body.cycle(&"hair_style", -1)
	assert_eq(body.hair_style, Appearance.HAIR_STYLES.size() - 1, "wraps backwards")
	body.cycle(&"skin", 2)
	var copy: Appearance = Appearance.from_dict(body.to_dict())
	assert_eq(copy.key(), body.key())
	var wild: Appearance = Appearance.from_dict({"skin": 99, "eyes": -4})
	assert_eq(wild.skin, Appearance.SKINS.size() - 1, "out-of-range values are clamped")
	assert_eq(wild.eyes, 0)


func test_any_class_wears_any_armor() -> void:
	assert_true(MAGE.can_use(HELM))
	assert_true(WARRIOR.can_use(HAT))


func test_new_character_wears_class_outfit_and_default_body() -> void:
	var character: Character = Character.create(WARRIOR)
	assert_has(character.looks(), &"squire_helm")
	assert_has(character.looks(), &"squire_mail")
	assert_eq(character.appearance.to_dict(), WARRIOR.default_appearance)
	var chosen: Appearance = Appearance.create(3, 2, 4, 1, 4)
	assert_eq(Character.create(WARRIOR, chosen).appearance.key(), chosen.key())


func test_looks_follow_equipment() -> void:
	var character: Character = Character.create(MAGE)
	character.inventory.add_stack(ItemStack.new(HELM))
	character.equip_from_inventory(character.inventory.find(HELM.id))
	assert_has(character.looks(), &"squire_helm")
	assert_does_not_have(character.looks(), &"pointed_hat", "the hat went back to the bag")
	assert_eq(character.inventory.count_of(&"pointed_hat"), 1)


func test_appearance_is_saved_and_old_saves_get_the_class_default() -> void:
	var character: Character = Character.create(WARRIOR, Appearance.create(2, 3, 5, 4, 2))
	var data: Dictionary = character.to_dict()
	var lookup: Callable = func(_id: StringName) -> ClassData: return WARRIOR
	assert_eq(Character.from_dict(data, lookup).appearance.key(), character.appearance.key())
	data.erase("appearance")
	var old: Character = Character.from_dict(data, lookup)
	assert_eq(old.appearance.to_dict(), WARRIOR.default_appearance)


func test_helms_hide_hair_and_hats_do_not() -> void:
	var body: Appearance = Appearance.create(1, 0, 0, 0, 0)
	assert_true(_named(PuppetParts.assemble(body, []), "hair"))
	assert_false(_named(PuppetParts.assemble(body, [&"squire_helm"]), "hair"))
	assert_true(_named(PuppetParts.assemble(body, [&"pointed_hat"]), "hair"))
	var bald: Appearance = Appearance.create(1, Appearance.HAIR_STYLES.find("Bald"), 0, 0, 0)
	assert_false(_named(PuppetParts.assemble(bald, []), "hair"))


func test_parts_are_drawn_back_to_front() -> void:
	var parts: Array[Dictionary] = PuppetParts.assemble(
		Appearance.new(), [&"green_cloak", &"leather_boots"]
	)
	var layers: Array = parts.map(func(part: Dictionary) -> int: return part.layer)
	var sorted: Array = layers.duplicate()
	sorted.sort()
	assert_eq(layers, sorted)
	assert_eq(parts[0].look, &"green_cloak", "the cloak hangs behind everything")
	assert_true(
		parts.any(func(p: Dictionary) -> bool: return p.get("look", &"") == &"leather_boots")
	)


func test_skin_and_hair_colors_come_from_the_body() -> void:
	var body: Appearance = Appearance.create(3, 0, 5, 0, 0)
	for part: Dictionary in PuppetParts.assemble(body, []):
		assert_ne(part.ramp, PuppetParts.SKIN)
		assert_ne(part.ramp, PuppetParts.HAIR)
		if part.get("name", "") == "head":
			assert_eq(part.ramp, Appearance.SKINS[3])
		if part.get("name", "") == "hair":
			assert_eq(part.ramp, Appearance.HAIR_COLORS[5])


func test_every_item_look_has_an_item_and_an_icon() -> void:
	var cells: Dictionary[Vector2i, bool] = {}
	var atlas: Image = (load("res://assets/tilesets/world_atlas.png") as Texture2D).get_image()
	for id: StringName in GearLooks.item_looks():
		var item: EquipmentData = load("res://data/items/%s.tres" % id)
		assert_not_null(item, "%s has an item" % id)
		assert_eq(item.look, id)
		assert_true(item.is_armor())
		var cell: Vector2i = GearLooks.icon_slot(id)
		assert_false(cells.has(cell), "%s has its own icon cell" % id)
		cells[cell] = true
		assert_false(
			atlas.get_region(Rect2i(cell * 16, Vector2i(16, 16))).is_invisible(), "%s icon" % id
		)
