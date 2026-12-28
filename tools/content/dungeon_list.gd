extends RefCounted
## The content builder of every open dungeon, in build order (tools/build_content.gd).

const CONTENT: Array[GDScript] = [
	preload("res://tools/content/burrows_content.gd"),
	preload("res://tools/content/hollow_content.gd"),
	preload("res://tools/content/heart_content.gd"),
	preload("res://tools/content/cistern_content.gd"),
	preload("res://tools/content/tombs_content.gd"),
	preload("res://tools/content/belfry_content.gd"),
	preload("res://tools/content/gullet_content.gd"),
	preload("res://tools/content/hive_content.gd"),
	preload("res://tools/content/vault_content.gd"),
	preload("res://tools/content/kiln_content.gd"),
	preload("res://tools/content/barrow_content.gd"),
	preload("res://tools/content/hall_content.gd"),
	preload("res://tools/content/breath_content.gd"),
	preload("res://tools/content/winter_content.gd"),
	preload("res://tools/content/liner_content.gd"),
	preload("res://tools/content/drain_content.gd"),
	preload("res://tools/content/chrysalis_content.gd"),
	preload("res://tools/content/noonfall_content.gd"),
	preload("res://tools/content/assembly_content.gd"),
	preload("res://tools/content/firebox_content.gd"),
	preload("res://tools/content/well_content.gd"),
	preload("res://tools/content/eye_content.gd"),
	preload("res://tools/content/dark_content.gd"),
	preload("res://tools/content/lantern_content.gd"),
]
