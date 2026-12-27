extends GutTest
## The pixel fonts are only crisp at their own size, so all text goes through
## PixelText, and they must have every sign that names and descriptions use.


func _files(dir: String, ending: String) -> PackedStringArray:
	var found: PackedStringArray = []
	for file: String in DirAccess.get_files_at(dir):
		if file.ends_with(ending):
			found.append(dir.path_join(file))
	for sub: String in DirAccess.get_directories_at(dir):
		found.append_array(_files(dir.path_join(sub), ending))
	return found


func test_only_pixel_text_draws_strings() -> void:
	for path: String in _files("res://src", ".gd"):
		if path.ends_with("/pixel_text.gd"):
			continue
		var code: String = FileAccess.get_file_as_string(path)
		assert_false("draw_string(" in code, "%s should use PixelText" % path)
		assert_false("ThemeDB.fallback_font" in code, "%s should use PixelText" % path)


func test_small_font_has_every_sign_in_the_content() -> void:
	var missing: Dictionary[String, String] = {}
	for path: String in _files("res://data", ".tres"):
		for sign: String in FileAccess.get_file_as_string(path):
			var code: int = sign.unicode_at(0)
			if code > 126 and not PixelText.SMALL.has_char(code):
				missing[sign] = path
	assert_eq(missing.size(), 0, "missing: %s" % missing)


func test_both_fonts_can_write_names() -> void:
	var signs: String = "áàâãäçéêíóôõöúüñÁÀÂÃÇÉÊÍÓÔÕÚÜÑ–·×…’"
	for code: int in range(33, 127):
		signs += String.chr(code)
	for font: Font in [PixelText.SMALL, PixelText.TITLE]:
		for sign: String in signs:
			assert_true(font.has_char(sign.unicode_at(0)), "%s in %s" % [sign, font.resource_path])


func test_key_lines_fit_under_the_page() -> void:
	var finder: RegEx = RegEx.create_from_string('hint\\("([^"%]*)"\\)')
	var checked: int = 0
	for path: String in _files("res://src", ".gd"):
		for found: RegExMatch in finder.search_all(FileAccess.get_file_as_string(path)):
			var line: String = MenuScreen.fit_hint(found.get_string(1))
			assert_lte(PixelText.width(line), MenuScreen.PAGE_WIDTH, "%s: %s" % [path, line])
			checked += 1
	assert_gt(checked, 5, "found the key lines")


func test_digits_are_equally_wide() -> void:
	for digit: String in "0123456789":
		assert_eq(PixelText.width(digit), PixelText.width("0"), "numbers don't wobble")


func test_text_is_a_whole_number_of_pixels_wide() -> void:
	for text: String in ["Hearthmeadow", "The Hollow Warden", "06:07"]:
		assert_eq(PixelText.width(text), roundf(PixelText.width(text)))
		assert_eq(PixelText.title_width(text), roundf(PixelText.title_width(text)))


func test_floating_text_moves_in_whole_pixels() -> void:
	var world: Node2D = Node2D.new()
	add_child_autofree(world)
	Fx.float_text(world, Vector2(10.4, 50.7), "17", Color.WHITE)
	var shown: FloatingText = world.get_child(0) as FloatingText
	var start: float = shown.position.y
	assert_eq(shown.position, shown.position.round())
	await wait_seconds(0.2)
	assert_lt(shown.position.y, start, "it rises")
	assert_eq(shown.position, shown.position.round())
	await wait_seconds(0.8)
	assert_eq(world.get_child_count(), 0, "it goes away")
