extends SceneTree
## Paints the boss sheet (assets/sprites/bosses.png) from the models in
## tools/content/boss_models_*.gd. Takes about ten seconds.
##   godot --headless -s tools/build_bosses.gd
##   godot --headless --import

const ArtBosses = preload("res://tools/content/art_bosses.gd")


func _init() -> void:
	var painter: RefCounted = ArtBosses.new()
	var sheet: Image = painter.build()
	var err: Error = sheet.save_png(ProjectSettings.globalize_path(BossSheet.PATH))
	print(
		(
			"Bosses: %d, %d errors, save %s"
			% [BossSheet.BOSSES.size(), painter.errors, error_string(err)]
		)
	)
	quit(0 if err == OK and painter.errors == 0 else 1)
