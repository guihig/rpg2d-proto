extends RefCounted
## The outdoor scenery sheet, assets/tilesets/scenery.png: which sprite is
## where, how big it is and how it behaves. art_scenery.gd draws the sprites,
## build_test_room.gd turns them into tiles (tileset source SOURCE) and
## scenery_planner.gd places them. Sizes and slots are in 16 px cells.

## Tree: tall, with a trunk you bump into. Solid: a low prop you bump into.
## Decor: flat on the ground. Shadow: drawn under trees and props. House: a big
## thing placed by hand (layout HOUSES) that blocks its FOOTPRINTS cells.
enum Kind { TREE, SOLID, DECOR, SHADOW, HOUSE }

const PATH: String = "res://assets/tilesets/scenery.png"
## The sheet's source id in world_tiles.tres (0 is world_atlas.png).
const SOURCE: int = 1
const TILE: int = 16
const SHEET: Vector2i = Vector2i(32, 189)

const TREE_SIZE: Vector2i = Vector2i(3, 4)
const PROP_SIZE: Vector2i = Vector2i(2, 2)
const ONE: Vector2i = Vector2i.ONE
const HOUSE_SIZE: Vector2i = Vector2i(5, 5)
const STALL_SIZE: Vector2i = Vector2i(3, 3)

## Sprite name -> [slot, size, kind]. Names end in a variant letter.
const SPRITES: Dictionary[StringName, Array] = {
	&"oak_a": [Vector2i(0, 0), TREE_SIZE, Kind.TREE],
	&"oak_b": [Vector2i(3, 0), TREE_SIZE, Kind.TREE],
	&"oak_c": [Vector2i(6, 0), TREE_SIZE, Kind.TREE],
	&"fruit_a": [Vector2i(9, 0), TREE_SIZE, Kind.TREE],
	&"fruit_b": [Vector2i(12, 0), TREE_SIZE, Kind.TREE],
	&"pine_a": [Vector2i(15, 0), TREE_SIZE, Kind.TREE],
	&"pine_b": [Vector2i(18, 0), TREE_SIZE, Kind.TREE],
	&"pine_c": [Vector2i(21, 0), TREE_SIZE, Kind.TREE],
	&"golden_a": [Vector2i(24, 0), TREE_SIZE, Kind.TREE],
	&"dark_oak_a": [Vector2i(0, 4), TREE_SIZE, Kind.TREE],
	&"dark_oak_b": [Vector2i(3, 4), TREE_SIZE, Kind.TREE],
	&"dark_oak_c": [Vector2i(6, 4), TREE_SIZE, Kind.TREE],
	&"willow_a": [Vector2i(9, 4), TREE_SIZE, Kind.TREE],
	&"willow_b": [Vector2i(12, 4), TREE_SIZE, Kind.TREE],
	&"dead_a": [Vector2i(15, 4), TREE_SIZE, Kind.TREE],
	&"dead_b": [Vector2i(18, 4), TREE_SIZE, Kind.TREE],
	&"burnt_a": [Vector2i(21, 4), TREE_SIZE, Kind.TREE],
	&"burnt_b": [Vector2i(24, 4), TREE_SIZE, Kind.TREE],
	&"bush_a": [Vector2i(0, 8), PROP_SIZE, Kind.SOLID],
	&"bush_b": [Vector2i(2, 8), PROP_SIZE, Kind.SOLID],
	&"bush_c": [Vector2i(4, 8), PROP_SIZE, Kind.SOLID],
	&"stone_a": [Vector2i(6, 8), PROP_SIZE, Kind.SOLID],
	&"stone_b": [Vector2i(8, 8), PROP_SIZE, Kind.SOLID],
	&"slag_a": [Vector2i(10, 8), PROP_SIZE, Kind.SOLID],
	&"obsidian_a": [Vector2i(12, 8), PROP_SIZE, Kind.SOLID],
	&"stump_a": [Vector2i(14, 8), PROP_SIZE, Kind.SOLID],
	&"charred_stump_a": [Vector2i(16, 8), PROP_SIZE, Kind.SOLID],
	&"log_a": [Vector2i(18, 8), PROP_SIZE, Kind.SOLID],
	&"tree_shadow": [Vector2i(20, 8), Vector2i(3, 1), Kind.SHADOW],
	&"prop_shadow": [Vector2i(20, 9), Vector2i(2, 1), Kind.SHADOW],
	&"flowers_a": [Vector2i(0, 10), ONE, Kind.DECOR],
	&"flowers_b": [Vector2i(1, 10), ONE, Kind.DECOR],
	&"flowers_c": [Vector2i(2, 10), ONE, Kind.DECOR],
	&"tall_grass_a": [Vector2i(3, 10), ONE, Kind.DECOR],
	&"tall_grass_b": [Vector2i(4, 10), ONE, Kind.DECOR],
	&"tall_grass_c": [Vector2i(5, 10), ONE, Kind.DECOR],
	&"ferns_a": [Vector2i(6, 10), ONE, Kind.DECOR],
	&"ferns_b": [Vector2i(7, 10), ONE, Kind.DECOR],
	&"mushrooms_a": [Vector2i(8, 10), ONE, Kind.DECOR],
	&"mushrooms_b": [Vector2i(9, 10), ONE, Kind.DECOR],
	&"reeds_a": [Vector2i(10, 10), ONE, Kind.DECOR],
	&"reeds_b": [Vector2i(11, 10), ONE, Kind.DECOR],
	&"cattails_a": [Vector2i(12, 10), ONE, Kind.DECOR],
	&"cattails_b": [Vector2i(13, 10), ONE, Kind.DECOR],
	&"lilies_a": [Vector2i(14, 10), ONE, Kind.DECOR],
	&"lilies_b": [Vector2i(15, 10), ONE, Kind.DECOR],
	&"embers_a": [Vector2i(16, 10), ONE, Kind.DECOR],
	&"embers_b": [Vector2i(17, 10), ONE, Kind.DECOR],
	&"ash_tuft_a": [Vector2i(18, 10), ONE, Kind.DECOR],
	&"ash_tuft_b": [Vector2i(19, 10), ONE, Kind.DECOR],
	# The Amberlands (art_scenery_amber.gd).
	&"palm_a": [Vector2i(0, 22), TREE_SIZE, Kind.TREE],
	&"palm_b": [Vector2i(3, 22), TREE_SIZE, Kind.TREE],
	&"palm_c": [Vector2i(6, 22), TREE_SIZE, Kind.TREE],
	&"acacia_a": [Vector2i(9, 22), TREE_SIZE, Kind.TREE],
	&"acacia_b": [Vector2i(12, 22), TREE_SIZE, Kind.TREE],
	&"cactus_a": [Vector2i(15, 22), TREE_SIZE, Kind.TREE],
	&"cactus_b": [Vector2i(18, 22), TREE_SIZE, Kind.TREE],
	&"bleached_a": [Vector2i(21, 22), TREE_SIZE, Kind.TREE],
	&"spire_a": [Vector2i(24, 22), TREE_SIZE, Kind.TREE],
	&"spire_b": [Vector2i(27, 22), TREE_SIZE, Kind.TREE],
	&"agave_a": [Vector2i(0, 26), PROP_SIZE, Kind.SOLID],
	&"agave_b": [Vector2i(2, 26), PROP_SIZE, Kind.SOLID],
	&"barrel_cactus_a": [Vector2i(4, 26), PROP_SIZE, Kind.SOLID],
	&"sandstone_a": [Vector2i(6, 26), PROP_SIZE, Kind.SOLID],
	&"sandstone_b": [Vector2i(8, 26), PROP_SIZE, Kind.SOLID],
	&"redstone_a": [Vector2i(10, 26), PROP_SIZE, Kind.SOLID],
	&"redstone_b": [Vector2i(12, 26), PROP_SIZE, Kind.SOLID],
	&"bones_a": [Vector2i(14, 26), PROP_SIZE, Kind.SOLID],
	&"urn_a": [Vector2i(16, 26), PROP_SIZE, Kind.SOLID],
	&"urn_b": [Vector2i(18, 26), PROP_SIZE, Kind.SOLID],
	&"driftwood_a": [Vector2i(20, 26), PROP_SIZE, Kind.SOLID],
	&"dune_grass_a": [Vector2i(0, 28), ONE, Kind.DECOR],
	&"dune_grass_b": [Vector2i(1, 28), ONE, Kind.DECOR],
	&"dune_grass_c": [Vector2i(2, 28), ONE, Kind.DECOR],
	&"shells_a": [Vector2i(3, 28), ONE, Kind.DECOR],
	&"shells_b": [Vector2i(4, 28), ONE, Kind.DECOR],
	&"dust_bloom_a": [Vector2i(5, 28), ONE, Kind.DECOR],
	&"dust_bloom_b": [Vector2i(6, 28), ONE, Kind.DECOR],
	&"pebbles_a": [Vector2i(7, 28), ONE, Kind.DECOR],
	&"pebbles_b": [Vector2i(8, 28), ONE, Kind.DECOR],
	&"red_tuft_a": [Vector2i(9, 28), ONE, Kind.DECOR],
	&"red_tuft_b": [Vector2i(10, 28), ONE, Kind.DECOR],
	&"ripples_a": [Vector2i(11, 28), ONE, Kind.DECOR],
	&"ripples_b": [Vector2i(12, 28), ONE, Kind.DECOR],
	&"house_amber": [Vector2i(0, 29), HOUSE_SIZE, Kind.HOUSE],
	&"house_dome": [Vector2i(5, 29), HOUSE_SIZE, Kind.HOUSE],
	&"house_tall": [Vector2i(10, 29), HOUSE_SIZE, Kind.HOUSE],
	&"stall_red": [Vector2i(15, 29), STALL_SIZE, Kind.HOUSE],
	&"stall_blue": [Vector2i(18, 29), STALL_SIZE, Kind.HOUSE],
	&"tent_red": [Vector2i(21, 29), STALL_SIZE, Kind.HOUSE],
	&"arch_ruin": [Vector2i(24, 29), HOUSE_SIZE, Kind.HOUSE],
	&"obelisk": [Vector2i(29, 29), Vector2i(3, 5), Kind.HOUSE],
	&"ship": [Vector2i(0, 34), Vector2i(9, 7), Kind.HOUSE],
	# Midwater (art_scenery_harbor.gd).
	&"ship_moon": [Vector2i(9, 34), Vector2i(9, 7), Kind.HOUSE],
	&"ship_wave": [Vector2i(18, 34), Vector2i(9, 7), Kind.HOUSE],
	&"lighthouse": [Vector2i(0, 41), Vector2i(5, 10), Kind.HOUSE],
	&"inn": [Vector2i(5, 41), Vector2i(7, 7), Kind.HOUSE],
	&"house_slate": [Vector2i(12, 41), HOUSE_SIZE, Kind.HOUSE],
	&"house_teal": [Vector2i(17, 41), HOUSE_SIZE, Kind.HOUSE],
	&"house_brick": [Vector2i(22, 41), HOUSE_SIZE, Kind.HOUSE],
	&"fountain": [Vector2i(27, 41), STALL_SIZE, Kind.HOUSE],
	&"street_lamp": [Vector2i(30, 41), Vector2i(1, 3), Kind.HOUSE],
	# The Skerrows (art_scenery_skerry.gd).
	&"windpine_a": [Vector2i(0, 55), TREE_SIZE, Kind.TREE],
	&"windpine_b": [Vector2i(3, 55), TREE_SIZE, Kind.TREE],
	&"thorn_a": [Vector2i(6, 55), TREE_SIZE, Kind.TREE],
	&"thorn_b": [Vector2i(9, 55), TREE_SIZE, Kind.TREE],
	&"rowan_a": [Vector2i(12, 55), TREE_SIZE, Kind.TREE],
	&"menhir_a": [Vector2i(15, 55), TREE_SIZE, Kind.TREE],
	&"menhir_b": [Vector2i(18, 55), TREE_SIZE, Kind.TREE],
	&"gorse_a": [Vector2i(0, 59), PROP_SIZE, Kind.SOLID],
	&"gorse_b": [Vector2i(2, 59), PROP_SIZE, Kind.SOLID],
	&"heather_bush_a": [Vector2i(4, 59), PROP_SIZE, Kind.SOLID],
	&"heather_bush_b": [Vector2i(6, 59), PROP_SIZE, Kind.SOLID],
	&"sealstone_a": [Vector2i(8, 59), PROP_SIZE, Kind.SOLID],
	&"sealstone_b": [Vector2i(10, 59), PROP_SIZE, Kind.SOLID],
	&"whalebone_a": [Vector2i(12, 59), PROP_SIZE, Kind.SOLID],
	&"lobster_pot_a": [Vector2i(14, 59), PROP_SIZE, Kind.SOLID],
	&"lobster_pot_b": [Vector2i(16, 59), PROP_SIZE, Kind.SOLID],
	&"kelp_a": [Vector2i(18, 59), PROP_SIZE, Kind.SOLID],
	&"thrift_a": [Vector2i(0, 61), ONE, Kind.DECOR],
	&"thrift_b": [Vector2i(1, 61), ONE, Kind.DECOR],
	&"thrift_c": [Vector2i(2, 61), ONE, Kind.DECOR],
	&"heather_a": [Vector2i(3, 61), ONE, Kind.DECOR],
	&"heather_b": [Vector2i(4, 61), ONE, Kind.DECOR],
	&"heather_c": [Vector2i(5, 61), ONE, Kind.DECOR],
	&"shingle_a": [Vector2i(6, 61), ONE, Kind.DECOR],
	&"shingle_b": [Vector2i(7, 61), ONE, Kind.DECOR],
	&"seagrass_a": [Vector2i(8, 61), ONE, Kind.DECOR],
	&"seagrass_b": [Vector2i(9, 61), ONE, Kind.DECOR],
	&"seagrass_c": [Vector2i(10, 61), ONE, Kind.DECOR],
	&"house_boat": [Vector2i(0, 62), HOUSE_SIZE, Kind.HOUSE],
	&"house_turf": [Vector2i(5, 62), HOUSE_SIZE, Kind.HOUSE],
	&"net_rack": [Vector2i(10, 62), STALL_SIZE, Kind.HOUSE],
	&"stall_fish": [Vector2i(13, 62), STALL_SIZE, Kind.HOUSE],
	&"bell_frame": [Vector2i(16, 62), Vector2i(3, 5), Kind.HOUSE],
	&"beacon": [Vector2i(19, 62), Vector2i(3, 5), Kind.HOUSE],
	&"ship_gull": [Vector2i(0, 67), Vector2i(9, 7), Kind.HOUSE],
	&"wreck": [Vector2i(9, 67), Vector2i(9, 7), Kind.HOUSE],
	# The Greenmaw (art_scenery_maw.gd).
	&"kapok_a": [Vector2i(0, 80), TREE_SIZE, Kind.TREE],
	&"kapok_b": [Vector2i(3, 80), TREE_SIZE, Kind.TREE],
	&"treefern_a": [Vector2i(6, 80), TREE_SIZE, Kind.TREE],
	&"treefern_b": [Vector2i(9, 80), TREE_SIZE, Kind.TREE],
	&"bloomtree_a": [Vector2i(12, 80), TREE_SIZE, Kind.TREE],
	&"bloomtree_b": [Vector2i(15, 80), TREE_SIZE, Kind.TREE],
	&"drumtree_a": [Vector2i(18, 80), TREE_SIZE, Kind.TREE],
	&"drumtree_b": [Vector2i(21, 80), TREE_SIZE, Kind.TREE],
	&"sparktree_a": [Vector2i(24, 80), TREE_SIZE, Kind.TREE],
	&"sparktree_b": [Vector2i(27, 80), TREE_SIZE, Kind.TREE],
	&"fernbush_a": [Vector2i(0, 84), PROP_SIZE, Kind.SOLID],
	&"fernbush_b": [Vector2i(2, 84), PROP_SIZE, Kind.SOLID],
	&"bigbloom_a": [Vector2i(4, 84), PROP_SIZE, Kind.SOLID],
	&"bigbloom_b": [Vector2i(6, 84), PROP_SIZE, Kind.SOLID],
	&"mossrock_a": [Vector2i(8, 84), PROP_SIZE, Kind.SOLID],
	&"mossrock_b": [Vector2i(10, 84), PROP_SIZE, Kind.SOLID],
	&"idol_a": [Vector2i(12, 84), PROP_SIZE, Kind.SOLID],
	&"puffcap_a": [Vector2i(14, 84), PROP_SIZE, Kind.SOLID],
	&"root_a": [Vector2i(16, 84), PROP_SIZE, Kind.SOLID],
	&"sparkstone_a": [Vector2i(18, 84), PROP_SIZE, Kind.SOLID],
	&"sparkstone_b": [Vector2i(20, 84), PROP_SIZE, Kind.SOLID],
	&"fronds_a": [Vector2i(0, 86), ONE, Kind.DECOR],
	&"fronds_b": [Vector2i(1, 86), ONE, Kind.DECOR],
	&"fronds_c": [Vector2i(2, 86), ONE, Kind.DECOR],
	&"petals_a": [Vector2i(3, 86), ONE, Kind.DECOR],
	&"petals_b": [Vector2i(4, 86), ONE, Kind.DECOR],
	&"orchid_a": [Vector2i(5, 86), ONE, Kind.DECOR],
	&"orchid_b": [Vector2i(6, 86), ONE, Kind.DECOR],
	&"spores_a": [Vector2i(7, 86), ONE, Kind.DECOR],
	&"spores_b": [Vector2i(8, 86), ONE, Kind.DECOR],
	&"leafmould_a": [Vector2i(9, 86), ONE, Kind.DECOR],
	&"leafmould_b": [Vector2i(10, 86), ONE, Kind.DECOR],
	&"bluegrass_a": [Vector2i(11, 86), ONE, Kind.DECOR],
	&"bluegrass_b": [Vector2i(12, 86), ONE, Kind.DECOR],
	&"sparks_a": [Vector2i(13, 86), ONE, Kind.DECOR],
	&"sparks_b": [Vector2i(14, 86), ONE, Kind.DECOR],
	&"padbloom_a": [Vector2i(15, 86), ONE, Kind.DECOR],
	&"mosspillar_a": [Vector2i(24, 91), TREE_SIZE, Kind.TREE],
	&"mosspillar_b": [Vector2i(27, 91), TREE_SIZE, Kind.TREE],
	&"house_stilt": [Vector2i(0, 91), HOUSE_SIZE, Kind.HOUSE],
	&"house_leaf": [Vector2i(5, 91), HOUSE_SIZE, Kind.HOUSE],
	&"stall_fruit": [Vector2i(10, 91), STALL_SIZE, Kind.HOUSE],
	&"great_drum": [Vector2i(13, 91), STALL_SIZE, Kind.HOUSE],
	&"mask_totem": [Vector2i(16, 91), Vector2i(3, 5), Kind.HOUSE],
	&"great_corolla": [Vector2i(19, 91), HOUSE_SIZE, Kind.HOUSE],
	&"ship_leaf": [Vector2i(0, 96), Vector2i(9, 7), Kind.HOUSE],
	&"stair_ruin": [Vector2i(9, 96), Vector2i(9, 7), Kind.HOUSE],
	&"struck_giant": [Vector2i(18, 96), Vector2i(9, 7), Kind.HOUSE],
	# The Russet Marches (art_scenery_marches.gd).
	&"appletree_a": [Vector2i(0, 103), TREE_SIZE, Kind.TREE],
	&"appletree_b": [Vector2i(3, 103), TREE_SIZE, Kind.TREE],
	&"russetoak_a": [Vector2i(6, 103), TREE_SIZE, Kind.TREE],
	&"russetoak_b": [Vector2i(9, 103), TREE_SIZE, Kind.TREE],
	&"maple_a": [Vector2i(12, 103), TREE_SIZE, Kind.TREE],
	&"maple_b": [Vector2i(15, 103), TREE_SIZE, Kind.TREE],
	&"crowtree_a": [Vector2i(18, 103), TREE_SIZE, Kind.TREE],
	&"crowtree_b": [Vector2i(21, 103), TREE_SIZE, Kind.TREE],
	&"birch_a": [Vector2i(24, 103), TREE_SIZE, Kind.TREE],
	&"birch_b": [Vector2i(27, 103), TREE_SIZE, Kind.TREE],
	&"haybale_a": [Vector2i(0, 107), PROP_SIZE, Kind.SOLID],
	&"haybale_b": [Vector2i(2, 107), PROP_SIZE, Kind.SOLID],
	&"pumpkin_a": [Vector2i(4, 107), PROP_SIZE, Kind.SOLID],
	&"pumpkin_b": [Vector2i(6, 107), PROP_SIZE, Kind.SOLID],
	&"applecrate_a": [Vector2i(8, 107), PROP_SIZE, Kind.SOLID],
	&"leafpile_a": [Vector2i(10, 107), PROP_SIZE, Kind.SOLID],
	&"leafpile_b": [Vector2i(12, 107), PROP_SIZE, Kind.SOLID],
	&"spears_a": [Vector2i(14, 107), PROP_SIZE, Kind.SOLID],
	&"spears_b": [Vector2i(16, 107), PROP_SIZE, Kind.SOLID],
	&"oldshields_a": [Vector2i(18, 107), PROP_SIZE, Kind.SOLID],
	&"grave_a": [Vector2i(20, 107), PROP_SIZE, Kind.SOLID],
	&"grave_b": [Vector2i(22, 107), PROP_SIZE, Kind.SOLID],
	&"marchrock_a": [Vector2i(24, 107), PROP_SIZE, Kind.SOLID],
	&"marchrock_b": [Vector2i(26, 107), PROP_SIZE, Kind.SOLID],
	&"crownshard_a": [Vector2i(28, 107), PROP_SIZE, Kind.SOLID],
	&"crownshard_b": [Vector2i(30, 107), PROP_SIZE, Kind.SOLID],
	&"fallen_a": [Vector2i(0, 109), ONE, Kind.DECOR],
	&"fallen_b": [Vector2i(1, 109), ONE, Kind.DECOR],
	&"fallen_c": [Vector2i(2, 109), ONE, Kind.DECOR],
	&"straw_a": [Vector2i(3, 109), ONE, Kind.DECOR],
	&"straw_b": [Vector2i(4, 109), ONE, Kind.DECOR],
	&"aster_a": [Vector2i(5, 109), ONE, Kind.DECOR],
	&"aster_b": [Vector2i(6, 109), ONE, Kind.DECOR],
	&"feather_a": [Vector2i(7, 109), ONE, Kind.DECOR],
	&"feather_b": [Vector2i(8, 109), ONE, Kind.DECOR],
	&"russula_a": [Vector2i(9, 109), ONE, Kind.DECOR],
	&"russula_b": [Vector2i(10, 109), ONE, Kind.DECOR],
	&"maplefall_a": [Vector2i(11, 109), ONE, Kind.DECOR],
	&"maplefall_b": [Vector2i(12, 109), ONE, Kind.DECOR],
	&"oldarrow_a": [Vector2i(13, 109), ONE, Kind.DECOR],
	&"oldarrow_b": [Vector2i(14, 109), ONE, Kind.DECOR],
	&"house_timber": [Vector2i(0, 114), HOUSE_SIZE, Kind.HOUSE],
	&"house_barn": [Vector2i(5, 114), HOUSE_SIZE, Kind.HOUSE],
	&"stall_apple": [Vector2i(10, 114), STALL_SIZE, Kind.HOUSE],
	&"scarecrow": [Vector2i(13, 114), Vector2i(3, 5), Kind.HOUSE],
	&"warbanner": [Vector2i(16, 114), Vector2i(3, 5), Kind.HOUSE],
	&"deadbanner_a": [Vector2i(19, 114), TREE_SIZE, Kind.TREE],
	&"deadbanner_b": [Vector2i(22, 114), TREE_SIZE, Kind.TREE],
	&"ship_apple": [Vector2i(0, 119), Vector2i(9, 7), Kind.HOUSE],
	&"crow_gate": [Vector2i(9, 119), Vector2i(9, 7), Kind.HOUSE],
	&"broken_crown": [Vector2i(18, 119), Vector2i(9, 7), Kind.HOUSE],
	&"windmill": [Vector2i(27, 119), Vector2i(5, 7), Kind.HOUSE],
	# The Rimelands (art_scenery_rime.gd).
	&"snowpine_a": [Vector2i(0, 126), TREE_SIZE, Kind.TREE],
	&"snowpine_b": [Vector2i(3, 126), TREE_SIZE, Kind.TREE],
	&"barepine_a": [Vector2i(6, 126), TREE_SIZE, Kind.TREE],
	&"barepine_b": [Vector2i(9, 126), TREE_SIZE, Kind.TREE],
	&"icetree_a": [Vector2i(12, 126), TREE_SIZE, Kind.TREE],
	&"icetree_b": [Vector2i(15, 126), TREE_SIZE, Kind.TREE],
	&"stairpine_a": [Vector2i(18, 126), TREE_SIZE, Kind.TREE],
	&"stairpine_b": [Vector2i(21, 126), TREE_SIZE, Kind.TREE],
	&"stormspire_a": [Vector2i(24, 126), TREE_SIZE, Kind.TREE],
	&"stormspire_b": [Vector2i(27, 126), TREE_SIZE, Kind.TREE],
	&"snowdrift_a": [Vector2i(0, 130), PROP_SIZE, Kind.SOLID],
	&"snowdrift_b": [Vector2i(2, 130), PROP_SIZE, Kind.SOLID],
	&"iceshard_a": [Vector2i(4, 130), PROP_SIZE, Kind.SOLID],
	&"iceshard_b": [Vector2i(6, 130), PROP_SIZE, Kind.SOLID],
	&"rimerock_a": [Vector2i(8, 130), PROP_SIZE, Kind.SOLID],
	&"rimerock_b": [Vector2i(10, 130), PROP_SIZE, Kind.SOLID],
	&"stormglass_a": [Vector2i(12, 130), PROP_SIZE, Kind.SOLID],
	&"stormglass_b": [Vector2i(14, 130), PROP_SIZE, Kind.SOLID],
	&"prayercairn_a": [Vector2i(16, 130), PROP_SIZE, Kind.SOLID],
	&"prayercairn_b": [Vector2i(18, 130), PROP_SIZE, Kind.SOLID],
	&"frozenpilgrim_a": [Vector2i(20, 130), PROP_SIZE, Kind.SOLID],
	&"frozenpilgrim_b": [Vector2i(22, 130), PROP_SIZE, Kind.SOLID],
	&"logpile_a": [Vector2i(24, 130), PROP_SIZE, Kind.SOLID],
	&"sled_a": [Vector2i(26, 130), PROP_SIZE, Kind.SOLID],
	&"snowman_a": [Vector2i(28, 130), PROP_SIZE, Kind.SOLID],
	&"fishrack_a": [Vector2i(30, 130), PROP_SIZE, Kind.SOLID],
	&"tussock_a": [Vector2i(0, 132), ONE, Kind.DECOR],
	&"tussock_b": [Vector2i(1, 132), ONE, Kind.DECOR],
	&"pinetwig_a": [Vector2i(2, 132), ONE, Kind.DECOR],
	&"pinetwig_b": [Vector2i(3, 132), ONE, Kind.DECOR],
	&"crack_a": [Vector2i(4, 132), ONE, Kind.DECOR],
	&"crack_b": [Vector2i(5, 132), ONE, Kind.DECOR],
	&"frostflower_a": [Vector2i(6, 132), ONE, Kind.DECOR],
	&"frostflower_b": [Vector2i(7, 132), ONE, Kind.DECOR],
	&"tracks_a": [Vector2i(8, 132), ONE, Kind.DECOR],
	&"tracks_b": [Vector2i(9, 132), ONE, Kind.DECOR],
	&"ribbon_a": [Vector2i(10, 132), ONE, Kind.DECOR],
	&"ribbon_b": [Vector2i(11, 132), ONE, Kind.DECOR],
	&"glimmer_a": [Vector2i(12, 132), ONE, Kind.DECOR],
	&"glimmer_b": [Vector2i(13, 132), ONE, Kind.DECOR],
	&"floe_a": [Vector2i(14, 132), ONE, Kind.DECOR],
	&"floe_b": [Vector2i(15, 132), ONE, Kind.DECOR],
	&"house_log": [Vector2i(0, 137), HOUSE_SIZE, Kind.HOUSE],
	&"house_sod": [Vector2i(5, 137), HOUSE_SIZE, Kind.HOUSE],
	&"stall_fur": [Vector2i(10, 137), STALL_SIZE, Kind.HOUSE],
	&"prayerpole": [Vector2i(13, 137), Vector2i(3, 5), Kind.HOUSE],
	&"lamppole": [Vector2i(16, 137), Vector2i(3, 5), Kind.HOUSE],
	&"icehut": [Vector2i(19, 137), HOUSE_SIZE, Kind.HOUSE],
	&"bathhouse": [Vector2i(24, 137), Vector2i(6, 5), Kind.HOUSE],
	&"ship_kettle": [Vector2i(0, 142), Vector2i(9, 7), Kind.HOUSE],
	&"frozen_ship": [Vector2i(9, 142), Vector2i(9, 7), Kind.HOUSE],
	&"stair_gate": [Vector2i(18, 142), Vector2i(9, 7), Kind.HOUSE],
	&"ice_light": [Vector2i(27, 142), Vector2i(5, 7), Kind.HOUSE],
	&"winter_door": [Vector2i(0, 149), Vector2i(9, 7), Kind.HOUSE],
	&"diving_hut": [Vector2i(9, 149), HOUSE_SIZE, Kind.HOUSE],
	# The Undertide (art_scenery_tide.gd).
	&"coraltree_a": [Vector2i(0, 156), TREE_SIZE, Kind.TREE],
	&"coraltree_b": [Vector2i(3, 156), TREE_SIZE, Kind.TREE],
	&"tubesponge_a": [Vector2i(6, 156), TREE_SIZE, Kind.TREE],
	&"tubesponge_b": [Vector2i(9, 156), TREE_SIZE, Kind.TREE],
	&"kelptree_a": [Vector2i(12, 156), TREE_SIZE, Kind.TREE],
	&"kelptree_b": [Vector2i(15, 156), TREE_SIZE, Kind.TREE],
	&"mastwood_a": [Vector2i(18, 156), TREE_SIZE, Kind.TREE],
	&"mastwood_b": [Vector2i(21, 156), TREE_SIZE, Kind.TREE],
	&"ventspire_a": [Vector2i(24, 156), TREE_SIZE, Kind.TREE],
	&"ventspire_b": [Vector2i(27, 156), TREE_SIZE, Kind.TREE],
	&"braincoral_a": [Vector2i(0, 160), PROP_SIZE, Kind.SOLID],
	&"braincoral_b": [Vector2i(2, 160), PROP_SIZE, Kind.SOLID],
	&"giantclam_a": [Vector2i(4, 160), PROP_SIZE, Kind.SOLID],
	&"giantclam_b": [Vector2i(6, 160), PROP_SIZE, Kind.SOLID],
	&"jetsam_a": [Vector2i(8, 160), PROP_SIZE, Kind.SOLID],
	&"jetsam_b": [Vector2i(10, 160), PROP_SIZE, Kind.SOLID],
	&"searib_a": [Vector2i(12, 160), PROP_SIZE, Kind.SOLID],
	&"searib_b": [Vector2i(14, 160), PROP_SIZE, Kind.SOLID],
	&"glowpod_a": [Vector2i(16, 160), PROP_SIZE, Kind.SOLID],
	&"glowpod_b": [Vector2i(18, 160), PROP_SIZE, Kind.SOLID],
	&"tidestone_a": [Vector2i(20, 160), PROP_SIZE, Kind.SOLID],
	&"tidestone_b": [Vector2i(22, 160), PROP_SIZE, Kind.SOLID],
	&"trenchstone_a": [Vector2i(24, 160), PROP_SIZE, Kind.SOLID],
	&"trenchstone_b": [Vector2i(26, 160), PROP_SIZE, Kind.SOLID],
	&"lostanchor_a": [Vector2i(28, 160), PROP_SIZE, Kind.SOLID],
	&"lostcannon_a": [Vector2i(30, 160), PROP_SIZE, Kind.SOLID],
	&"netrack_a": [Vector2i(30, 162), PROP_SIZE, Kind.SOLID],
	&"tidegrass_a": [Vector2i(0, 162), ONE, Kind.DECOR],
	&"tidegrass_b": [Vector2i(1, 162), ONE, Kind.DECOR],
	&"starfish_a": [Vector2i(2, 162), ONE, Kind.DECOR],
	&"starfish_b": [Vector2i(3, 162), ONE, Kind.DECOR],
	&"seashell_a": [Vector2i(4, 162), ONE, Kind.DECOR],
	&"seashell_b": [Vector2i(5, 162), ONE, Kind.DECOR],
	&"loosepearl_a": [Vector2i(6, 162), ONE, Kind.DECOR],
	&"loosepearl_b": [Vector2i(7, 162), ONE, Kind.DECOR],
	&"plank_a": [Vector2i(8, 162), ONE, Kind.DECOR],
	&"plank_b": [Vector2i(9, 162), ONE, Kind.DECOR],
	&"seaglow_a": [Vector2i(10, 162), ONE, Kind.DECOR],
	&"seaglow_b": [Vector2i(11, 162), ONE, Kind.DECOR],
	&"bubbles_a": [Vector2i(12, 162), ONE, Kind.DECOR],
	&"bubbles_b": [Vector2i(13, 162), ONE, Kind.DECOR],
	&"house_conch": [Vector2i(0, 168), HOUSE_SIZE, Kind.HOUSE],
	&"house_hull": [Vector2i(5, 168), HOUSE_SIZE, Kind.HOUSE],
	&"house_bell": [Vector2i(10, 168), HOUSE_SIZE, Kind.HOUSE],
	&"stall_net": [Vector2i(15, 168), STALL_SIZE, Kind.HOUSE],
	&"buoylamp": [Vector2i(18, 168), Vector2i(3, 5), Kind.HOUSE],
	&"great_anchor": [Vector2i(21, 168), Vector2i(5, 7), Kind.HOUSE],
	&"standing_bow": [Vector2i(26, 168), Vector2i(5, 7), Kind.HOUSE],
	&"ship_longway": [Vector2i(0, 175), Vector2i(9, 7), Kind.HOUSE],
	&"coral_organ": [Vector2i(9, 175), Vector2i(9, 7), Kind.HOUSE],
	&"old_mother": [Vector2i(18, 175), Vector2i(9, 7), Kind.HOUSE],
	&"plumb_weight": [Vector2i(27, 175), Vector2i(5, 7), Kind.HOUSE],
	&"unsinkable": [Vector2i(0, 182), Vector2i(9, 7), Kind.HOUSE],
	&"the_grate": [Vector2i(9, 182), Vector2i(9, 7), Kind.HOUSE],
}
## The cells a house blocks: [columns, rows] up from its own cell.
const FOOTPRINTS: Dictionary[StringName, Vector2i] = {
	&"house_amber": Vector2i(5, 2),
	&"house_dome": Vector2i(5, 2),
	&"house_tall": Vector2i(3, 2),
	&"stall_red": Vector2i(3, 1),
	&"stall_blue": Vector2i(3, 1),
	&"tent_red": Vector2i(3, 2),
	&"arch_ruin": Vector2i(5, 1),
	&"obelisk": Vector2i(1, 1),
	&"ship": Vector2i(9, 2),
	&"ship_moon": Vector2i(9, 2),
	&"ship_wave": Vector2i(9, 2),
	&"lighthouse": Vector2i(3, 2),
	&"inn": Vector2i(7, 2),
	&"house_slate": Vector2i(5, 2),
	&"house_teal": Vector2i(5, 2),
	&"house_brick": Vector2i(5, 2),
	&"fountain": Vector2i(3, 2),
	&"street_lamp": Vector2i(1, 1),
	&"house_boat": Vector2i(5, 2),
	&"house_turf": Vector2i(5, 2),
	&"net_rack": Vector2i(3, 1),
	&"stall_fish": Vector2i(3, 1),
	&"bell_frame": Vector2i(3, 1),
	&"beacon": Vector2i(2, 1),
	&"ship_gull": Vector2i(9, 2),
	&"wreck": Vector2i(9, 2),
	&"house_stilt": Vector2i(5, 2),
	&"house_leaf": Vector2i(5, 2),
	&"stall_fruit": Vector2i(3, 1),
	&"great_drum": Vector2i(3, 1),
	&"mask_totem": Vector2i(1, 1),
	&"great_corolla": Vector2i(3, 1),
	&"ship_leaf": Vector2i(9, 2),
	&"stair_ruin": Vector2i(9, 3),
	&"struck_giant": Vector2i(5, 2),
	&"house_timber": Vector2i(5, 2),
	&"house_barn": Vector2i(5, 2),
	&"stall_apple": Vector2i(3, 1),
	&"scarecrow": Vector2i(1, 1),
	&"warbanner": Vector2i(1, 1),
	&"ship_apple": Vector2i(9, 2),
	&"crow_gate": Vector2i(9, 2),
	&"broken_crown": Vector2i(9, 2),
	&"windmill": Vector2i(3, 2),
	&"house_log": Vector2i(5, 2),
	&"house_sod": Vector2i(5, 2),
	&"stall_fur": Vector2i(3, 1),
	&"prayerpole": Vector2i(1, 1),
	&"lamppole": Vector2i(1, 1),
	&"icehut": Vector2i(3, 2),
	&"bathhouse": Vector2i(6, 3),
	&"ship_kettle": Vector2i(9, 2),
	&"frozen_ship": Vector2i(7, 2),
	&"stair_gate": Vector2i(9, 2),
	&"ice_light": Vector2i(3, 2),
	&"winter_door": Vector2i(9, 2),
	&"diving_hut": Vector2i(5, 2),
	&"house_conch": Vector2i(5, 2),
	&"house_hull": Vector2i(5, 2),
	&"house_bell": Vector2i(5, 2),
	&"stall_net": Vector2i(3, 1),
	&"buoylamp": Vector2i(1, 1),
	&"great_anchor": Vector2i(5, 1),
	&"standing_bow": Vector2i(3, 2),
	&"ship_longway": Vector2i(9, 2),
	&"coral_organ": Vector2i(9, 2),
	&"old_mother": Vector2i(9, 2),
	&"plumb_weight": Vector2i(3, 2),
	&"unsinkable": Vector2i(9, 2),
	&"the_grate": Vector2i(9, 5),
}

## Entrances (TravelGate textures), 48×48 each. Rows 8–39 of the picture fill
## the two-tile cliff face; the last 8 are the worn ground in front.
const CAVES: Dictionary[StringName, Vector2i] = {
	&"cave_timber": Vector2i(0, 11),
	&"cave_roots": Vector2i(3, 11),
	&"cave_obsidian": Vector2i(6, 11),
	&"cave_cistern": Vector2i(9, 11),
	&"cave_tombs": Vector2i(12, 11),
	&"cave_belfry": Vector2i(15, 11),
	&"cave_gullet": Vector2i(18, 11),
	&"cave_hive": Vector2i(21, 11),
	&"cave_vault": Vector2i(24, 11),
	&"cave_kiln": Vector2i(27, 11),
	&"cave_barrow": Vector2i(22, 61),
}
const CAVE_SIZE: Vector2i = Vector2i(3, 3)

## Cliff faces: 16 corner masks wide (see art_terrain.gd) and CLIFF_PHASE ×
## CLIFF_PHASE tiles of rock pattern: row = slot.y + phase, so the stones
## repeat every 32 px instead of every tile.
const CLIFFS: Dictionary[StringName, Vector2i] = {
	&"cliff": Vector2i(0, 14),
	&"slag": Vector2i(16, 14),
	&"sandstone": Vector2i(0, 18),
	&"redrock": Vector2i(16, 18),
	&"chalk": Vector2i(0, 51),
	&"skerry": Vector2i(16, 51),
	&"mossrock": Vector2i(0, 87),
	&"ruinstone": Vector2i(16, 87),
	&"marchrock": Vector2i(0, 110),
	&"crownrock": Vector2i(16, 110),
	&"rimerock": Vector2i(0, 133),
	&"stormrock": Vector2i(16, 133),
	&"reefrock": Vector2i(0, 164),
	&"trenchrock": Vector2i(16, 164),
}
const CLIFF_PHASE: int = 2

## Trees are nudged off the grid: tile alternative i + 1 is drawn (and
## collides) at this offset, in px.
const JITTER: Array[Vector2i] = [
	Vector2i(-5, -2), Vector2i(4, 2), Vector2i(-2, 3), Vector2i(5, -3), Vector2i(-4, 1)
]


## The sprites called `group` (&"oak" -> oak_a, oak_b, oak_c).
static func variants(group: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for letter: String in ["a", "b", "c"]:
		var name: StringName = StringName("%s_%s" % [group, letter])
		if SPRITES.has(name):
			out.append(name)
	return out


static func slot(name: StringName) -> Vector2i:
	return SPRITES[name][0]


static func size(name: StringName) -> Vector2i:
	return SPRITES[name][1]


static func kind(name: StringName) -> Kind:
	return SPRITES[name][2]


## The map cells the picture of `name` covers when it stands on `cell` (the
## middle of its bottom row).
static func picture_cells(name: StringName, cell: Vector2i) -> Rect2i:
	var tall: Vector2i = size(name)
	return Rect2i(cell - Vector2i(tall.x / 2, tall.y - 1), tall)


## The map cells house `name` on `cell` blocks.
static func footprint(name: StringName, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var base: Vector2i = FOOTPRINTS[name]
	for y: int in base.y:
		for x: int in base.x:
			out.append(cell + Vector2i(x - base.x / 2, -y))
	return out


## The part of the sheet holding entrance `name`, in px.
static func cave_region(name: StringName) -> Rect2:
	return Rect2(CAVES[name] * TILE, CAVE_SIZE * TILE)


## The cells a sprite standing on (0, 0) hides behind it (its own cell not
## included).
static func cover(name: StringName) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	match kind(name):
		Kind.TREE:
			for y: int in range(-3, 0):
				for x: int in range(-1, 2):
					out.append(Vector2i(x, y))
		Kind.SOLID:
			out = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1)]
	return out
