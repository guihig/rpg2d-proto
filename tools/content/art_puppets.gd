extends RefCounted
## Prebaked characters for tools/build_art.gd: assets/sprites/characters.png,
## one HeroSheet row per entry of BAKED (class portraits with
## their default look and starter outfit, then the townsfolk), plus an icon
## in the world atlas for every armor look (GearLooks.icon_slot).
## The player's own sprite is drawn at runtime from their Appearance and gear;
## these rows are portraits (title screen) and the townsfolk.
## BAKED is also where tools/build_content.gd gets each class's default
## appearance (ClassData.default_appearance) and starter outfit.

## [row name, appearance (skin, hair style, hair color, eyes, face), looks]
const BAKED: Array[Array] = [
	[
		"warrior",
		[1, 0, 0, 0, 1],
		[&"squire_helm", &"iron_pauldrons", &"squire_mail", &"mail_chausses", &"leather_boots"]
	],
	[
		"ranger",
		[0, 4, 3, 2, 1],
		[&"woodland_hood", &"leather_jerkin", &"green_cloak", &"travel_trousers", &"leather_boots"]
	],
	[
		"mage",
		[2, 0, 1, 1, 0],
		[&"pointed_hat", &"apprentice_robe", &"dark_trousers", &"soft_shoes"]
	],
	[
		"rogue",
		[1, 0, 1, 4, 0],
		[&"shadow_hood", &"shadow_leathers", &"violet_scarf", &"dark_trousers", &"soft_shoes"]
	],
	[
		"summoner",
		[0, 1, 5, 5, 1],
		[&"spirit_circlet", &"spirit_robe", &"travel_trousers", &"sandals"]
	],
	[
		"druid",
		[3, 0, 4, 2, 2],
		[&"antler_crown", &"moss_mantle", &"bark_robe", &"travel_trousers", &"leather_boots"]
	],
	[
		"merchant",
		[1, 0, 0, 0, 3],
		[&"merchant_cap", &"merchant_apron", &"travel_trousers", &"leather_boots"]
	],
	["smith", [1, 0, 1, 0, 3], [&"smith_apron", &"dark_trousers", &"leather_boots"]],
	["elder", [0, 2, 4, 0, 1], [&"elder_shawl", &"elder_dress", &"soft_shoes"]],
	[
		"scout",
		[1, 3, 2, 1, 2],
		[&"leather_jerkin", &"green_cloak", &"travel_trousers", &"leather_boots"]
	],
	["bogwarden", [2, 2, 2, 0, 3], [&"leather_jerkin", &"dark_trousers", &"leather_boots"]],
	[
		"ashkeeper",
		[3, 5, 0, 1, 3],
		[&"iron_pauldrons", &"leather_jerkin", &"dark_trousers", &"leather_boots"]
	],
	["herbalist", [1, 3, 5, 3, 0], [&"moss_mantle", &"bark_robe", &"travel_trousers", &"sandals"]],
	# Lanternrest, in the Hollow
	[
		"lampkeeper",
		[0, 1, 5, 3, 1],
		[&"lampwright_hat", &"adept_robe", &"dark_trousers", &"soft_shoes"]
	],
	[
		"peddler",
		[2, 5, 2, 0, 3],
		[&"feathered_cap", &"fur_collar", &"leather_jerkin", &"travel_trousers", &"trail_boots"]
	],
	[
		"digger",
		[1, 0, 3, 1, 3],
		[&"kettle_helm", &"hunters_vest", &"patched_breeches", &"leather_boots"]
	],
	["mourner", [3, 2, 4, 0, 1], [&"elder_shawl", &"spirit_robe", &"soft_shoes"]],
	# Propside, in the Burrows
	[
		"foreman",
		[2, 3, 1, 0, 1],
		[&"delver_helm", &"studded_spaulders", &"hunters_vest", &"dark_trousers", &"leather_boots"]
	],
	["cook", [1, 5, 3, 2, 3], [&"merchant_apron", &"patched_breeches", &"trail_boots"]],
	[
		"miner",
		[3, 0, 2, 0, 2],
		[&"kettle_helm", &"leather_jerkin", &"dark_trousers", &"trail_boots"]
	],
	# The Last Fire, in the Warden's Heart
	[
		"captain",
		[2, 4, 0, 1, 1],
		[&"iron_pauldrons", &"steel_cuirass", &"rust_cloak", &"steel_greaves", &"steel_sabatons"]
	],
	[
		"quartermaster",
		[0, 5, 5, 0, 3],
		[&"fur_collar", &"smith_apron", &"dark_trousers", &"leather_boots"]
	],
	["chaplain", [1, 1, 4, 4, 0], [&"moonsilk_hat", &"elder_shawl", &"adept_robe", &"soft_shoes"]],
	# The Amberlands
	["spicer", [2, 1, 1, 0, 1], [&"violet_scarf", &"merchant_apron", &"dark_trousers", &"sandals"]],
	[
		"harbormaster",
		[3, 4, 4, 1, 1],
		[&"feathered_cap", &"rust_cloak", &"leather_jerkin", &"dark_trousers", &"trail_boots"]
	],
	["brasshand", [3, 5, 0, 0, 3], [&"smith_apron", &"patched_breeches", &"leather_boots"]],
	["quill", [2, 3, 5, 3, 0], [&"elder_shawl", &"bark_robe", &"travel_trousers", &"sandals"]],
	[
		"wellkeeper",
		[3, 1, 0, 2, 1],
		[&"woodland_hood", &"moss_mantle", &"elder_dress", &"travel_trousers", &"sandals"]
	],
	[
		"digmaster",
		[3, 0, 5, 0, 3],
		[&"kettle_helm", &"merchant_apron", &"travel_trousers", &"trail_boots"]
	],
	[
		"watcher",
		[2, 2, 0, 1, 3],
		[&"studded_spaulders", &"hunters_vest", &"rust_cloak", &"dark_trousers", &"trail_boots"]
	],
	# The Sunken Cistern and the Hourglass Tombs
	[
		"wellwarden",
		[2, 3, 5, 2, 1],
		[&"sluicewarden_pauldrons", &"elder_dress", &"travel_trousers", &"sluicewarden_boots"]
	],
	["bucketeer", [3, 1, 3, 1, 0], [&"woodland_hood", &"smith_apron", &"patched_breeches"]],
	["frogger", [1, 5, 1, 3, 2], [&"hunters_vest", &"patched_breeches", &"sandals"]],
	[
		"surveyor",
		[2, 4, 0, 1, 2],
		[
			&"dunewalker_wrap",
			&"studded_spaulders",
			&"leather_jerkin",
			&"travel_trousers",
			&"trail_boots"
		]
	],
	[
		"relic_seller",
		[0, 0, 5, 0, 3],
		[&"feathered_cap", &"violet_scarf", &"merchant_apron", &"dark_trousers", &"soft_shoes"]
	],
	[
		"porter",
		[3, 5, 0, 1, 3],
		[&"kettle_helm", &"hunters_vest", &"patched_breeches", &"trail_boots"]
	],
	["scribe", [1, 2, 3, 4, 0], [&"adept_robe", &"dark_trousers", &"sandals"]],
	# Midwater
	[
		"dockmaster",
		[2, 1, 4, 1, 3],
		[&"feathered_cap", &"grey_cloak", &"hunters_vest", &"dark_trousers", &"trail_boots"]
	],
	[
		"chandler",
		[3, 4, 1, 2, 0],
		[&"violet_scarf", &"merchant_apron", &"travel_trousers", &"leather_boots"]
	],
	["shipwright", [1, 5, 5, 0, 3], [&"kettle_helm", &"smith_apron", &"dark_trousers"]],
	["saltwife", [0, 3, 2, 3, 1], [&"elder_shawl", &"adept_robe", &"soft_shoes"]],
	[
		"lightkeeper",
		[1, 2, 4, 1, 3],
		[&"fur_collar", &"green_cloak", &"travel_trousers", &"trail_boots"]
	],
	["innkeeper", [2, 3, 3, 0, 3], [&"merchant_apron", &"patched_breeches", &"soft_shoes"]],
	["sailor", [3, 0, 0, 0, 2], [&"shadow_hood", &"patched_breeches", &"sandals"]],
	# The leatherworkers of Haven, Port Amber and Midwater.
	[
		"tanner",
		[2, 5, 0, 0, 3],
		[&"smith_apron", &"bear_mantle", &"dark_trousers", &"leather_boots"]
	],
	[
		"furrier",
		[3, 3, 1, 3, 1],
		[&"leather_jerkin", &"palmcat_mantle", &"dunewalker_trousers", &"palmcat_boots"]
	],
	["sailmaker", [0, 4, 2, 1, 1], [&"tidecloth_cloak", &"hunters_vest", &"patched_breeches"]],
	# The Skerrows
	["netmender", [0, 4, 3, 1, 2], [&"saltwool_shawl", &"merchant_apron", &"saltwool_leggings"]],
	[
		"reeve",
		[1, 5, 4, 3, 3],
		[&"oilskin_hat", &"oilskin_coat", &"dark_trousers", &"oilskin_boots"]
	],
	["ironwake", [2, 3, 2, 1, 1], [&"smith_apron", &"dark_trousers", &"oilskin_boots"]],
	["sunniva", [1, 2, 4, 2, 1], [&"tidesinger_mantle", &"elder_dress", &"saltwool_socks"]],
	[
		"shepherd",
		[0, 1, 3, 2, 2],
		[&"saltwool_hood", &"saltwool_robe", &"travel_trousers", &"leather_boots"]
	],
	[
		"peatwarden",
		[3, 4, 1, 0, 0],
		[&"fur_collar", &"leather_jerkin", &"oilskin_trousers", &"oilskin_boots"]
	],
	[
		"bellkeeper",
		[2, 1, 4, 1, 1],
		[&"bellwright_pauldrons", &"tidesinger_robe", &"dark_trousers", &"soft_shoes"]
	],
	[
		"beaconkeeper",
		[1, 5, 1, 4, 3],
		[&"fogbank_cloak", &"oilskin_coat", &"mail_chausses", &"leather_boots"]
	],
	# Haven's angler.
	[
		"angler",
		[1, 4, 5, 1, 0],
		[&"feathered_cap", &"green_cloak", &"patched_breeches", &"sandals"]
	],
	# The Drowned Belfry and the Gullet
	[
		"ropemaster",
		[2, 3, 5, 1, 1],
		[&"deepdiver_pauldrons", &"oilskin_coat", &"travel_trousers", &"leather_boots"]
	],
	["bell_polisher", [0, 5, 3, 2, 0], [&"padded_cap", &"smith_apron", &"dark_trousers"]],
	["choir_child", [3, 1, 2, 3, 2], [&"evensong_mantle", &"adept_robe", &"soft_shoes"]],
	[
		"bosun",
		[1, 4, 0, 5, 3],
		[&"blackwake_tricorn", &"blackwake_coat", &"mail_chausses", &"leather_boots"]
	],
	["ship_cook", [2, 0, 1, 1, 2], [&"kettle_helm", &"merchant_apron", &"patched_breeches"]],
	[
		"lookout",
		[0, 2, 4, 4, 1],
		[&"violet_scarf", &"hunters_vest", &"oilskin_trousers", &"sandals"]
	],
	# The Greenmaw
	[
		"fruitseller",
		[3, 3, 1, 0, 2],
		[&"palmweave_hat", &"merchant_apron", &"fernweave_leggings", &"sandals"]
	],
	["harbormother", [3, 2, 4, 3, 1], [&"fernweave_mantle", &"elder_dress", &"fernweave_sandals"]],
	["dewhammer", [2, 5, 3, 1, 3], [&"smith_apron", &"barkmail_greaves", &"barkmail_boots"]],
	[
		"softhide",
		[1, 4, 5, 0, 0],
		[&"drumhide_spaulders", &"leather_jerkin", &"drumhide_kilt", &"drumhide_boots"]
	],
	["sapwell", [0, 1, 3, 2, 1], [&"petalfall_cloak", &"fernweave_robe", &"soft_shoes"]],
	[
		"fernkeeper",
		[2, 0, 1, 2, 2],
		[&"fernweave_hood", &"fernweave_robe", &"fernweave_leggings", &"sandals"]
	],
	[
		"beekeeper",
		[3, 5, 0, 3, 3],
		[&"oilskin_hat", &"violet_scarf", &"oilskin_coat", &"travel_trousers", &"trail_boots"]
	],
	["listener", [1, 3, 4, 4, 0], [&"shadow_hood", &"moss_mantle", &"adept_robe", &"soft_shoes"]],
	[
		"rodkeeper",
		[2, 1, 5, 1, 1],
		[&"kettle_helm", &"thunderhide_cape", &"hunters_vest", &"barkmail_greaves", &"trail_boots"]
	],
	# Waxwick, in the Honeyed Door
	["chandler", [1, 1, 3, 0, 1], [&"vigil_mantle", &"smith_apron", &"elder_dress", &"soft_shoes"]],
	[
		"comfit_seller",
		[2, 0, 5, 3, 3],
		[&"feathered_cap", &"merchant_apron", &"patched_breeches", &"soft_shoes"]
	],
	["wick_child", [0, 3, 2, 2, 0], [&"hunters_vest", &"patched_breeches", &"sandals"]],
	# Earthing, in the Rootvault
	[
		"grounder",
		[3, 4, 4, 1, 1],
		[&"copperbound_pauldrons", &"oilskin_coat", &"travel_trousers", &"trail_boots"]
	],
	[
		"coppermonger",
		[1, 5, 1, 0, 3],
		[&"kettle_helm", &"merchant_apron", &"dark_trousers", &"trail_boots"]
	],
	[
		"apprentice",
		[2, 2, 3, 4, 0],
		[&"livewire_spaulders", &"leather_jerkin", &"oilskin_trousers", &"trail_boots"]
	],
	# Shardrest, in the Kiln
	["mender", [2, 4, 4, 2, 1], [&"scholars_cap", &"smith_apron", &"travel_trousers", &"sandals"]],
	[
		"mask_seller",
		[3, 1, 0, 4, 2],
		[&"noonglaze_mantle", &"merchant_apron", &"patched_breeches", &"sandals"]
	],
	[
		"runaway",
		[1, 3, 5, 0, 0],
		[&"ashfall_cloak", &"hunters_vest", &"dark_trousers", &"soft_shoes"]
	],
	# Windfall and the villages of the Russet Marches
	[
		"applewife",
		[2, 3, 2, 0, 1],
		[&"orchardhand_hat", &"merchant_apron", &"travel_trousers", &"trail_boots"]
	],
	[
		"harbor_reeve",
		[1, 1, 4, 2, 2],
		[&"leaffall_cloak", &"levy_gambeson", &"dark_trousers", &"leather_boots"]
	],
	["nailwright", [3, 2, 0, 3, 0], [&"smith_apron", &"levy_hose", &"levy_boots"]],
	[
		"old_tanner",
		[1, 0, 4, 1, 3],
		[&"orchardhand_spaulders", &"hunters_vest", &"patched_breeches", &"trail_boots"]
	],
	["orchard_sister", [4, 2, 1, 2, 1], [&"woodland_hood", &"apprentice_robe", &"sandals"]],
	[
		"pressmaster",
		[2, 5, 3, 3, 2],
		[&"orchardhand_jerkin", &"orchardhand_trousers", &"orchardhand_boots"]
	],
	[
		"old_sergeant",
		[1, 4, 4, 0, 1],
		[&"levy_kettle", &"levy_pauldrons", &"levy_gambeson", &"levy_hose", &"levy_boots"]
	],
	[
		"crow_reader",
		[0, 1, 0, 4, 3],
		[&"crowfeather_mantle", &"apprentice_robe", &"dark_trousers", &"soft_shoes"]
	],
	[
		"steward",
		[3, 0, 4, 2, 0],
		[&"magister_mantle", &"magister_robe", &"magister_hose", &"magister_slippers"]
	],
	# Evenstead, in the Muster Barrow
	[
		"head_sexton",
		[2, 0, 4, 1, 1],
		[&"muster_helm", &"oilskin_coat", &"dark_trousers", &"trail_boots"]
	],
	[
		"button_seller",
		[1, 5, 0, 3, 2],
		[&"mourning_mantle", &"merchant_apron", &"patched_breeches", &"soft_shoes"]
	],
	["bone_sorter", [3, 3, 2, 0, 0], [&"levy_gambeson", &"patched_breeches", &"sandals"]],
	# Belowstairs, in the Crownless Hall
	[
		"housekeeper",
		[1, 1, 4, 2, 1],
		[&"standing_pauldrons", &"smith_apron", &"elder_dress", &"soft_shoes"]
	],
	[
		"pantryman",
		[3, 5, 0, 0, 2],
		[&"livery_wig", &"merchant_apron", &"dark_trousers", &"soft_shoes"]
	],
	["page_boy", [2, 2, 3, 4, 0], [&"livery_coat", &"levy_hose", &"livery_pumps"]],
	# Thawmouth and the shelters of the Rimelands
	[
		"kettle_wife",
		[2, 3, 2, 1, 2],
		[&"stovewood_mantle", &"merchant_apron", &"travel_trousers", &"trail_boots"]
	],
	[
		"ice_pilot",
		[1, 1, 4, 3, 1],
		[&"sealskin_cape", &"icebreaker_coat", &"dark_trousers", &"icebreaker_boots"]
	],
	["cold_smith", [2, 4, 0, 2, 0], [&"smith_apron", &"icebreaker_greaves", &"icebreaker_boots"]],
	[
		"furrier",
		[1, 0, 4, 0, 3],
		[&"snowdrift_cloak", &"stovewood_coat", &"patched_breeches", &"stovewood_boots"]
	],
	["bath_nurse", [3, 2, 3, 2, 1], [&"pilgrim_mantle", &"apprentice_robe", &"sandals"]],
	[
		"wood_boss",
		[2, 5, 1, 1, 2],
		[&"stovewood_cap", &"stovewood_coat", &"stovewood_trousers", &"stovewood_boots"]
	],
	[
		"lake_fisher",
		[1, 2, 2, 3, 0],
		[&"sealskin_cape", &"hushfeather_vest", &"stovewood_trousers", &"stovewood_boots"]
	],
	[
		"step_counter",
		[2, 0, 4, 2, 1],
		[&"pilgrim_hat", &"pilgrim_mantle", &"pilgrim_robe", &"pilgrim_sandals"]
	],
	[
		"stove_keeper",
		[3, 3, 4, 4, 2],
		[&"whitemaw_spaulders", &"stovewood_coat", &"whitemaw_leggings", &"whitemaw_boots"]
	],
	# Airpocket, in the Breathing Hole
	["diver_gerda", [2, 3, 4, 1, 1], [&"fathom_pauldrons", &"fathom_plate", &"fathom_boots"]],
	[
		"cork",
		[1, 5, 0, 3, 2],
		[&"sealskin_cape", &"merchant_apron", &"patched_breeches", &"soft_shoes"]
	],
	["lill", [0, 2, 3, 4, 0], [&"heldbreath_mantle", &"patched_breeches", &"sandals"]],
	# The Warm Kitchen, in the Long Winter
	[
		"daughter_agnes",
		[2, 1, 1, 2, 1],
		[&"stovewood_mantle", &"smith_apron", &"elder_dress", &"soft_shoes"]
	],
	[
		"uncle_stig",
		[1, 4, 4, 0, 2],
		[&"stovewood_cap", &"merchant_apron", &"stovewood_trousers", &"stovewood_boots"]
	],
	[
		"gran_solveig",
		[3, 3, 4, 1, 0],
		[&"hearthlight_mantle", &"elder_dress", &"hearthlight_slippers"]
	],
	# Hangwater and the villages of the Undertide
	[
		"dry_merchant",
		[1, 2, 4, 1, 1],
		[&"purser_mantle", &"merchant_apron", &"travel_trousers", &"trail_boots"]
	],
	[
		"ceiling_pilot",
		[2, 1, 4, 3, 2],
		[
			&"purser_hat",
			&"signal_cape",
			&"shipwright_vest",
			&"shipwright_trousers",
			&"shipwright_boots"
		]
	],
	[
		"slow_smith",
		[3, 0, 1, 2, 1],
		[&"hullplate_pauldrons", &"smith_apron", &"hullplate_greaves", &"hullplate_boots"]
	],
	[
		"sailmaker",
		[1, 4, 0, 0, 3],
		[
			&"shipwright_bandana",
			&"shipwright_mantle",
			&"shipwright_vest",
			&"patched_breeches",
			&"soft_shoes"
		]
	],
	["ear_doctor", [0, 3, 2, 1, 1], [&"nacre_mantle", &"apprentice_robe", &"nacre_slippers"]],
	[
		"coral_gardener",
		[2, 5, 3, 2, 0],
		[&"moss_mantle", &"leather_jerkin", &"pufferskin_leggings", &"sandals"]
	],
	[
		"dry_diver",
		[3, 2, 0, 1, 0],
		[&"bellwrought_pauldrons", &"pufferskin_vest", &"dark_trousers", &"bellwrought_sabatons"]
	],
	[
		"lost_captain",
		[1, 1, 4, 0, 3],
		[&"purser_hat", &"purser_mantle", &"broadside_plate", &"purser_hose", &"purser_shoes"]
	],
	["line_sounder", [0, 5, 4, 4, 0], [&"nightwater_cape", &"glimmerveil_robe", &"soft_shoes"]],
	# Steerage, in the Unsinkable
	["bridey_moss", [2, 4, 3, 1, 1], [&"stovewood_mantle", &"elder_dress", &"soft_shoes"]],
	[
		"dermot_bar",
		[1, 3, 3, 2, 1],
		[&"stovewood_cap", &"merchant_apron", &"travel_trousers", &"trail_boots"]
	],
	["gran_moss", [3, 4, 4, 0, 0], [&"encore_mantle", &"elder_dress", &"encore_slippers"]],
	# Overflow, in the Drain
	[
		"hob_ferrule",
		[1, 5, 4, 1, 3],
		[&"stopcock_pauldrons", &"smith_apron", &"travel_trousers", &"stopcock_boots"]
	],
	[
		"nan_washer",
		[2, 1, 4, 2, 0],
		[&"clearwater_mantle", &"merchant_apron", &"patched_breeches", &"soft_shoes"]
	],
	[
		"dot_apprentice",
		[0, 3, 1, 3, 0],
		[&"pipecrawler_hood", &"pipecrawler_jerkin", &"patched_breeches", &"pipecrawler_boots"]
	],
	# Lampwick and the villages of the Duskmere
	["wax_merchant", [2, 3, 1, 4, 1], [&"purser_mantle", &"merchant_apron", &"travel_trousers"]],
	["lamp_harbormaster", [1, 1, 0, 1, 2], [&"purser_hat", &"signal_cape", &"shipwright_vest"]],
	["soot_smith", [3, 0, 2, 2, 1], [&"hullplate_pauldrons", &"smith_apron", &"hullplate_boots"]],
	["silk_tanner", [0, 4, 3, 0, 3], [&"shipwright_bandana", &"leather_jerkin", &"soft_shoes"]],
	["dim_apothecary", [1, 2, 4, 1, 0], [&"nacre_mantle", &"apprentice_robe", &"nacre_slippers"]],
	["lamplighter", [2, 5, 0, 3, 1], [&"stovewood_cap", &"nightwater_cape", &"trail_boots"]],
	["light_keeper", [3, 1, 4, 0, 2], [&"purser_hat", &"purser_mantle", &"purser_shoes"]],
	["silk_spinner", [1, 3, 2, 2, 0], [&"moss_mantle", &"elder_dress", &"soft_shoes"]],
	["glazier", [2, 0, 1, 4, 3], [&"stopcock_pauldrons", &"smith_apron", &"stopcock_boots"]],
	["whisperer", [0, 4, 4, 1, 1], [&"nightwater_cape", &"glimmerveil_robe", &"encore_slippers"]],
	# Lampblack, in the Chrysalis
	[
		"orla_snuff",
		[3, 4, 0, 1, 2],
		[&"dustweave_mantle", &"dustweave_robe", &"dustweave_slippers"]
	],
	["tallow", [1, 2, 3, 2, 1], [&"lampwarden_pauldrons", &"merchant_apron", &"travel_trousers"]],
	["pip_wick", [0, 1, 1, 3, 0], [&"dustweave_hood", &"leather_jerkin", &"soft_shoes"]],
	# Shardrest, in Noonfall
	[
		"ada_glaze",
		[2, 0, 2, 1, 3],
		[&"furnaceguard_pauldrons", &"smith_apron", &"travel_trousers", &"furnaceguard_boots"]
	],
	["fritt", [1, 4, 4, 2, 1], [&"prismweave_mantle", &"merchant_apron", &"patched_breeches"]],
	["bead", [0, 2, 0, 0, 2], [&"prismweave_circlet", &"leather_jerkin", &"soft_shoes"]],
	# The Keepers' Hall, in the Last Lantern
	[
		"oriel_vane",
		[3, 1, 4, 2, 0],
		[&"lampblack_spaulders", &"lampblack_jerkin", &"travel_trousers", &"lampblack_boots"]
	],
	["wicker_hobb", [1, 3, 2, 1, 2], [&"wickweave_mantle", &"merchant_apron", &"patched_breeches"]],
	["little_flint", [0, 0, 1, 3, 1], [&"wickweave_cowl", &"leather_jerkin", &"soft_shoes"]],
	# Tinwhistle and the villages of the Brass Reach
	["spring_merchant", [1, 3, 2, 1, 3], [&"purser_hat", &"merchant_apron", &"travel_trousers"]],
	["brass_harbormaster", [2, 1, 4, 2, 0], [&"signal_cape", &"shipwright_vest", &"purser_shoes"]],
	["flange_smith", [3, 2, 1, 4, 2], [&"hullplate_pauldrons", &"smith_apron", &"hullplate_boots"]],
	["hobnail_tanner", [0, 0, 3, 1, 1], [&"shipwright_bandana", &"leather_jerkin", &"trail_boots"]],
	["vell_apothecary", [1, 4, 0, 3, 2], [&"nacre_mantle", &"apprentice_robe", &"soft_shoes"]],
	["lockkeeper", [2, 2, 2, 0, 1], [&"stovewood_cap", &"shipwright_vest", &"hullplate_boots"]],
	["miller", [3, 5, 1, 2, 0], [&"purser_mantle", &"merchant_apron", &"patched_breeches"]],
	[
		"chimney_sweep",
		[0, 1, 4, 4, 3],
		[&"pipecrawler_hood", &"pipecrawler_jerkin", &"pipecrawler_boots"]
	],
	["shiftworker", [1, 0, 0, 1, 2], [&"stopcock_pauldrons", &"smith_apron", &"stopcock_boots"]],
	["gaugewatcher", [2, 4, 3, 2, 1], [&"purser_hat", &"signal_cape", &"encore_slippers"]],
	# The Canteen, in the Assembly
	[
		"dorrit_hale",
		[1, 3, 1, 2, 2],
		[&"pressguard_pauldrons", &"smith_apron", &"travel_trousers", &"pressguard_boots"]
	],
	[
		"penny_spanner",
		[2, 1, 3, 1, 0],
		[&"blueprint_mantle", &"merchant_apron", &"patched_breeches"]
	],
	["tick", [0, 0, 1, 3, 1], [&"blueprint_hood", &"leather_jerkin", &"soft_shoes"]],
	# The Ashpan, in the Firebox
	[
		"inga_flue",
		[2, 2, 0, 1, 3],
		[&"firedoor_pauldrons", &"smith_apron", &"travel_trousers", &"firedoor_boots"]
	],
	[
		"bram_cinder",
		[1, 4, 4, 2, 1],
		[&"smokeweave_mantle", &"merchant_apron", &"patched_breeches"]
	],
	["kettle", [0, 1, 2, 4, 2], [&"smokeweave_circlet", &"leather_jerkin", &"soft_shoes"]],
	# Knucklebay and the villages of Giantsfall
	["hilde_knap", [2, 3, 1, 1, 3], [&"moorweaver_mantle", &"merchant_apron", &"travel_trousers"]],
	["brannoc", [3, 1, 4, 2, 0], [&"bonebell_cape", &"shipwright_vest", &"fleecewalker_boots"]],
	["gerda_thew", [1, 2, 2, 4, 2], [&"ribplate_pauldrons", &"smith_apron", &"ribplate_sabatons"]],
	["tanner_rook", [0, 0, 3, 1, 1], [&"fleecewalker_hood", &"leather_jerkin", &"trail_boots"]],
	["herbwife_nell", [2, 5, 0, 3, 2], [&"moorweaver_hat", &"apprentice_robe", &"soft_shoes"]],
	["ribwarden", [1, 1, 2, 0, 1], [&"ribplate_helm", &"fleecewalker_jerkin", &"trail_boots"]],
	[
		"carver_esk",
		[3, 4, 1, 2, 0],
		[&"fleecewalker_mantle", &"merchant_apron", &"patched_breeches"]
	],
	[
		"dreamwatcher",
		[0, 3, 4, 4, 3],
		[&"moorweaver_mantle", &"moorweaver_robe", &"moorweaver_shoes"]
	],
	["elder_yarrow", [1, 5, 0, 1, 2], [&"fleecewalker_hood", &"apprentice_robe", &"soft_shoes"]],
	["pulsewatcher", [2, 4, 3, 2, 1], [&"bonebell_cape", &"leather_jerkin", &"encore_slippers"]],
	# The Lull, in the Marrow Well
	["agna_hollis", [1, 3, 2, 3, 1], [&"lullcloth_cowl", &"lullcloth_robe", &"marrowguard_boots"]],
	["mother_murl", [3, 5, 1, 1, 2], [&"lullcloth_mantle", &"merchant_apron", &"patched_breeches"]],
	["pim_hollis", [1, 0, 2, 3, 1], [&"lullcloth_slippers", &"leather_jerkin", &"soft_shoes"]],
	["tamsin_gale", [2, 4, 1, 2, 3], [&"mindweave_circlet", &"mindweave_robe", &"soft_shoes"]],
	["corvin_ash", [4, 1, 3, 0, 2], [&"mindweave_mantle", &"merchant_apron", &"patched_breeches"]],
	["nib_gale", [2, 2, 0, 1, 3], [&"mindweave_slippers", &"leather_jerkin", &"soft_shoes"]],
	# The Pulsehold, in the Beating Dark
	[
		"odile_thrum",
		[3, 2, 4, 1, 0],
		[&"heartstring_mantle", &"heartstring_robe", &"heartstring_slippers"]
	],
	[
		"hollin_thrum",
		[1, 2, 2, 1, 2],
		[&"pulsehide_spaulders", &"merchant_apron", &"patched_breeches"]
	],
	["tock_thrum", [0, 2, 1, 3, 1], [&"pulsehide_hood", &"leather_jerkin", &"soft_shoes"]],
	# Kitewharf and the villages of the Skyfold
	[
		"marta_lofting",
		[1, 4, 2, 1, 3],
		[&"skyscribe_mantle", &"merchant_apron", &"travel_trousers"]
	],
	["quill", [2, 1, 4, 2, 0], [&"windsock_cloak", &"shipwright_vest", &"kiterunner_boots"]],
	["hal_teague", [3, 2, 1, 4, 2], [&"gustplate_pauldrons", &"smith_apron", &"gustplate_boots"]],
	["tanner_wynn", [0, 0, 3, 1, 1], [&"kiterunner_cap", &"leather_jerkin", &"trail_boots"]],
	["linnet", [1, 5, 0, 3, 2], [&"skyscribe_hat", &"apprentice_robe", &"soft_shoes"]],
	["kitemaster", [2, 1, 2, 0, 1], [&"kiterunner_cap", &"kiterunner_apron", &"kiterunner_boots"]],
	["gardener", [0, 3, 1, 2, 3], [&"skyscribe_hat", &"merchant_apron", &"patched_breeches"]],
	["rodwarden", [1, 2, 4, 1, 0], [&"stormplate_helm", &"leather_jerkin", &"trail_boots"]],
	["sunkeeper", [3, 4, 0, 4, 2], [&"halcyon_pauldrons", &"apprentice_robe", &"soft_shoes"]],
	["edgewatcher", [2, 0, 3, 2, 1], [&"skyveil_cape", &"leather_jerkin", &"encore_slippers"]],
	# The Coilhouse, in the Stormloft
	["ivo_brand", [2, 2, 3, 2, 1], [&"rodguard_helm", &"stormweave_robe", &"rodguard_boots"]],
	[
		"wenna_strake",
		[3, 4, 1, 1, 2],
		[&"stormweave_mantle", &"merchant_apron", &"patched_breeches"]
	],
	["kip_brand", [1, 1, 3, 2, 1], [&"stormweave_slippers", &"leather_jerkin", &"soft_shoes"]],
	# The Eyepiece, in the Hundred Nights
	["ione_farrow", [0, 4, 4, 1, 1], [&"nightloom_mantle", &"nightloom_robe", &"soft_shoes"]],
	["osric_nod", [3, 2, 2, 3, 3], [&"evenguard_pauldrons", &"merchant_apron", &"trail_boots"]],
	["pin_farrow", [0, 1, 4, 2, 0], [&"nightloom_hood", &"leather_jerkin", &"soft_shoes"]],
	# The Lull, in the Eye of the Storm
	["ottla_stay", [1, 4, 5, 1, 1], [&"weatherwise_mantle", &"merchant_apron", &"soft_shoes"]],
	["abel_stay", [2, 2, 4, 3, 3], [&"unclaimed_cloak", &"merchant_apron", &"trail_boots"]],
	["dot_stay", [0, 3, 2, 2, 0], [&"galerunner_hood", &"leather_jerkin", &"soft_shoes"]],
]

## Icons of plain trousers and boots (on the body they are just recolored legs):
## tones 1 (dark) to 3 of the look's ramp.
const TROUSERS: PackedStringArray = [
	"...1222222221...",
	"...2333322221...",
	"...2333222221...",
	"...2332122221...",
	"...2332112221...",
	"...2332..2221...",
	"...2322..2221...",
	"...2322..2211...",
	"...2322..2211...",
	"...1211..1111...",
]
const BOOTS: PackedStringArray = [
	"..2332..2332....",
	"..1111..1111....",
	"..2321..2321....",
	"..2321..2321....",
	"..2321..2321....",
	"..23221.23221...",
	"..222332222332..",
	"..111111111111..",
]


static func appearance_of(entry: Array) -> Appearance:
	var v: Array = entry[1]
	return Appearance.create(v[0], v[1], v[2], v[3], v[4])


static func looks_of(entry: Array) -> Array[StringName]:
	var out: Array[StringName] = []
	out.assign(entry[2])
	return out


## Row of `name` in characters.png (-1 if missing).
static func row_of(row_name: String) -> int:
	for i: int in BAKED.size():
		if BAKED[i][0] == row_name:
			return i
	return -1


func build_sheet() -> Image:
	var row_size: Vector2i = Vector2i(HeroSheet.W * HeroSheet.FRAMES, HeroSheet.H)
	var sheet: Image = Image.create_empty(
		row_size.x, row_size.y * BAKED.size(), false, Image.FORMAT_RGBA8
	)
	for row: int in BAKED.size():
		var hero: HeroSheet = HeroSheet.create(appearance_of(BAKED[row]), looks_of(BAKED[row]))
		sheet.blit_rect(
			hero.sheet(), Rect2i(Vector2i.ZERO, row_size), Vector2i(0, row * row_size.y)
		)
	return sheet


## Draws an icon for every item look into `atlas` (16 px tiles).
func paint_icons(atlas: Image) -> int:
	var renderer: PuppetRenderer = PuppetRenderer.new()
	var count: int = 0
	for id: StringName in GearLooks.item_looks():
		var cell: Vector2i = GearLooks.icon_slot(id)
		atlas.fill_rect(Rect2i(cell * 16, Vector2i(16, 16)), Color(0, 0, 0, 0))
		var look: Dictionary = GearLooks.find(id)
		var icon: Image
		if look.has("legs"):
			icon = _stencil(TROUSERS, look.legs)
		elif look.has("boots"):
			icon = _stencil(BOOTS, look.boots)
		else:
			icon = renderer.icon(id)
		atlas.blend_rect(icon, Rect2i(0, 0, 16, 16), cell * 16)
		count += 1
	return count


func _stencil(rows: PackedStringArray, ramp: String) -> Image:
	var icon: Image = Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	for y: int in rows.size():
		for x: int in 16:
			if rows[y][x] != ".":
				var tone: float = (int(rows[y][x]) - 1) / 2.0
				var key: String = ramp[roundi(tone * (ramp.length() - 1))]
				icon.set_pixel(x, y + (16 - rows.size()) / 2, PuppetRenderer.palette_color(key))
	PuppetRenderer.outline(icon, Rect2i(0, 0, 16, 16))
	return icon
