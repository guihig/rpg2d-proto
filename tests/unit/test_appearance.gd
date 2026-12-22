extends GutTest
## Customizable bodies (Appearance) and gear-driven looks (GearLooks,
## PuppetParts, PuppetRenderer).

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


func test_renderer_draws_a_cached_sheet_of_frames() -> void:
	var body: Appearance = Appearance.new()
	var looks: Array[StringName] = [&"squire_helm"]
	var sheet: ImageTexture = PuppetRenderer.texture_for(body, looks)
	assert_eq(sheet.get_size(), Vector2(PuppetRenderer.W * PuppetRenderer.FRAMES, PuppetRenderer.H))
	assert_same(PuppetRenderer.texture_for(body, looks), sheet)
	var image: Image = sheet.get_image()
	var idle: Image = image.get_region(Rect2i(0, 0, PuppetRenderer.W, PuppetRenderer.H))
	var strike: Image = image.get_region(
		Rect2i(7 * PuppetRenderer.W, 0, PuppetRenderer.W, PuppetRenderer.H)
	)
	assert_false(idle.is_invisible())
	assert_ne(strike.get_data(), idle.get_data(), "the attack pose moves")
	var bare: ImageTexture = PuppetRenderer.texture_for(body, [])
	assert_ne(bare.get_image().get_data(), image.get_data(), "the helm changes the look")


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


func test_heroes_have_chibi_legs_with_feet_on_the_ground() -> void:
	var parts: Array[Dictionary] = PuppetParts.assemble(Appearance.new(), [])
	var short: Array[Dictionary] = PuppetRenderer.chibi(parts)
	for i: int in parts.size():
		if String(parts[i].get("tag", "")).begins_with("leg"):
			var before: float = (parts[i].b as Vector2).y - (parts[i].a as Vector2).y
			var after: float = (short[i].b as Vector2).y - (short[i].a as Vector2).y
			assert_lt(after, before * 0.6, "legs are stubs")
			assert_eq(short[i].b, parts[i].b, "feet stay put")
		elif parts[i].get("name", "") == "head":
			assert_gt((short[i].c as Vector2).y, (parts[i].c as Vector2).y, "head sits lower")


func test_strike_frame_reaches_forward() -> void:
	var sheet: Image = PuppetRenderer.new().sheet(PuppetParts.assemble(Appearance.new(), []))
	var idle: Rect2i = (
		sheet.get_region(Rect2i(0, 0, PuppetRenderer.W, PuppetRenderer.H)).get_used_rect()
	)
	var strike: Rect2i = (
		sheet
		. get_region(Rect2i(PuppetRenderer.W * 7, 0, PuppetRenderer.W, PuppetRenderer.H))
		. get_used_rect()
	)
	assert_gt(strike.end.x, idle.end.x + 1, "the hand reaches out in front (sheets face right)")
	assert_true(strike.position.x >= idle.position.x - 1, "nothing swings out behind")


func test_body_turns_the_way_the_face_looks() -> void:
	var parts: Array[Dictionary] = PuppetParts.assemble(Appearance.new(), [])
	var eyes: Array[Dictionary] = parts.filter(func(p: Dictionary) -> bool: return p.shape == "eye")
	var head_x: float = PuppetParts.HEAD_C.x
	for eye: Dictionary in eyes:
		assert_gte((eye.c as Vector2).x, head_x, "eyes sit on the facing (right) half")
	var near: Dictionary = (
		eyes[0] if (eyes[0].c as Vector2).x < (eyes[1].c as Vector2).x else eyes[1]
	)
	var far: Dictionary = eyes[1] if near == eyes[0] else eyes[0]
	assert_gt((near.r as Vector2).x, (far.r as Vector2).x, "the near (left) eye is the wider one")
	assert_lt(PuppetParts.L_ARM_F, PuppetParts.L_BODY, "the facing-side arm is the far one")
	assert_gt(PuppetParts.L_ARM_B, PuppetParts.L_BODY, "the other arm is the near one")
