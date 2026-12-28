extends SceneTree
## Builds the lands of the open world, each from its layout (LAYOUTS). For the
## Hearthlands (tools/content/world_layout.gd):
##   src/world/overworld/world_map.tscn   tiles: ground, blended terrain (rock,
##       cobbles, grass, water), cliffs, shadows, decor, props (trees…), invisible
##       blockers
##   src/world/overworld/overworld.tscn   the playable scene: Haven's folk,
##       camps, waystones, instance entrances, spawns, UI (written as text)
##   data/zones/<id>.tres                 one ZoneData per zone
##   assets/sprites/world_map.png         the world map picture (1 px per cell)
## The other lands write the same files under their own names (src/world/overworld/lands.gd).
## Painting is seeded, so the same layout always gives the same map.
##   godot --headless -s tools/build_world.gd [-- <land>]   (all of them without a name)
## Re-running OVERWRITES all of them. Edit the layout instead.

const LandBuilder = preload("res://tools/content/land_builder.gd")
const LAYOUTS: Dictionary[StringName, GDScript] = {
	&"hearthlands": preload("res://tools/content/world_layout.gd"),
	&"amberlands": preload("res://tools/content/amber_layout.gd"),
	&"skerrows": preload("res://tools/content/skerry_layout.gd"),
	&"greenmaw": preload("res://tools/content/maw_layout.gd"),
	&"russet_marches": preload("res://tools/content/marches_layout.gd"),
	&"rimelands": preload("res://tools/content/rime_layout.gd"),
	&"undertide": preload("res://tools/content/tide_layout.gd"),
	&"duskmere": preload("res://tools/content/dusk_layout.gd"),
	&"brass_reach": preload("res://tools/content/brass_layout.gd"),
	&"giantsfall": preload("res://tools/content/giant_layout.gd"),
	&"skyfold": preload("res://tools/content/sky_layout.gd"),
	&"midwater": preload("res://tools/content/midwater_layout.gd"),
}


func _init() -> void:
	var err: Error = OK
	var asked: PackedStringArray = OS.get_cmdline_user_args()
	for land: StringName in LAYOUTS:
		if not asked.is_empty() and not String(land) in asked:
			continue
		var builder: LandBuilder = LandBuilder.new(land, LAYOUTS[land].new())
		var result: Error = builder.build()
		print("%s built: %s (%d trees)" % [land, error_string(result), builder.trees.size()])
		err = result if err == OK else err
	quit(0 if err == OK else 1)
