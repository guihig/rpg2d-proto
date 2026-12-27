extends SceneTree
## Paints the boss sheets (assets/sprites/bosses/<id>.png) from the models in
## tools/content/boss_models_*.gd. Takes about ten seconds for all of them.
##   godot --headless -s tools/build_bosses.gd [-- <boss id>..]
##   godot --headless --import

const ArtBosses = preload("res://tools/content/art_bosses.gd")


func _init() -> void:
	var only: Array[StringName] = []
	for id: String in OS.get_cmdline_user_args():
		if StringName(id) not in BossSheet.BOSSES:
			printerr("No boss %s in BossSheet.BOSSES" % id)
			quit(1)
			return
		only.append(StringName(id))
	var painter: RefCounted = ArtBosses.new()
	var sheets: Dictionary[StringName, Image] = painter.build(only)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BossSheet.FOLDER))
	var unsaved: int = 0
	for id: StringName in sheets:
		if sheets[id].save_png(ProjectSettings.globalize_path(BossSheet.path(id))) != OK:
			unsaved += 1
	print("Bosses: %d, %d errors, %d not saved" % [sheets.size(), painter.errors, unsaved])
	quit(0 if unsaved == 0 and painter.errors == 0 else 1)
