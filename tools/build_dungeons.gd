extends SceneTree
## Builds the open dungeons from their layouts (tools/content/burrows_layout.gd,
## and the other <id>_layout.gd files in LAYOUTS) with
## open_dungeon_builder.gd: for each one a tile map scene (<id>_map.tscn), the
## playable scene (<id>.tscn) and its map picture (assets/sprites/<id>_map.png).
##   godot --headless -s tools/build_dungeons.gd [-- <id> ...]
## Re-running OVERWRITES src/world/dungeons/<id>*.tscn. Edit the layouts.

const OpenDungeonBuilder = preload("res://tools/content/open_dungeon_builder.gd")
const LAYOUTS: Array[GDScript] = [
	preload("res://tools/content/burrows_layout.gd"),
	preload("res://tools/content/hollow_layout.gd"),
	preload("res://tools/content/heart_layout.gd"),
	preload("res://tools/content/cistern_layout.gd"),
	preload("res://tools/content/tombs_layout.gd"),
	preload("res://tools/content/belfry_layout.gd"),
	preload("res://tools/content/gullet_layout.gd"),
	preload("res://tools/content/hive_layout.gd"),
	preload("res://tools/content/vault_layout.gd"),
	preload("res://tools/content/kiln_layout.gd"),
	preload("res://tools/content/barrow_layout.gd"),
	preload("res://tools/content/hall_layout.gd"),
	preload("res://tools/content/breath_layout.gd"),
	preload("res://tools/content/winter_layout.gd"),
	preload("res://tools/content/liner_layout.gd"),
	preload("res://tools/content/drain_layout.gd"),
	preload("res://tools/content/chrysalis_layout.gd"),
	preload("res://tools/content/noonfall_layout.gd"),
	preload("res://tools/content/lantern_layout.gd"),
	preload("res://tools/content/assembly_layout.gd"),
	preload("res://tools/content/firebox_layout.gd"),
	preload("res://tools/content/well_layout.gd"),
	preload("res://tools/content/eye_layout.gd"),
	preload("res://tools/content/loft_layout.gd"),
	preload("res://tools/content/nights_layout.gd"),
	preload("res://tools/content/gyre_layout.gd"),
	preload("res://tools/content/dark_layout.gd"),
]


func _init() -> void:
	var only: PackedStringArray = OS.get_cmdline_user_args()
	var failed: bool = false
	for layout: GDScript in LAYOUTS:
		if not only.is_empty() and not layout.ID in only:
			continue
		var err: Error = OpenDungeonBuilder.new(layout.new()).build()
		print("Dungeon %s: %s" % [layout.ID, error_string(err)])
		failed = failed or err != OK
	quit(1 if failed else 0)
