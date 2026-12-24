extends SceneTree
## Builds the game's two pixel fonts from the letters drawn in
## assets/_source/fonts/: Lantern (small text) and Lantern Sign (names, headings).
##   godot --headless -s tools/build_fonts.gd, then godot --headless --import
## Re-running OVERWRITES assets/fonts/lantern*. Edit the letters instead.

const FontSource = preload("res://tools/content/font_source.gd")
const SOURCE: String = "res://assets/_source/fonts/%s.txt"
const OUT: String = "res://assets/fonts/%s"


func _init() -> void:
	var small: RefCounted = FontSource.new()
	small.read(SOURCE % "lantern")
	var big: RefCounted = FontSource.new()
	big.read(SOURCE % "lantern_sign")
	big.borrow_doubled(small)
	small.add_accents()
	big.add_accents()
	var errors: int = small.errors + big.errors
	var err: Error = small.save(OUT % "lantern", "Lantern")
	if err == OK:
		err = big.save(OUT % "lantern_sign", "Lantern Sign")
	print(
		(
			"Fonts: %d and %d signs, %d errors, save %s"
			% [small.glyphs.size(), big.glyphs.size(), errors, error_string(err)]
		)
	)
	quit(0 if err == OK and errors == 0 else 1)
