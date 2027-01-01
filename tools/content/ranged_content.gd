extends RefCounted
## Bows, crossbows, wands and arrows for tools/build_content.gd, and how every bullet
## of the game looks. Icons: assets/_source/art/ranged.txt (row ICON_ROW, in this order:
## DEFS, then AMMO).
##
## A ranged weapon gives &"shot": damage added to its shots only. Common 1, uncommon 2,
## rare 3, epic 4, legendary 5 plus a power. The other wands (weapon_content.gd, the
## dungeons' items) follow the same scale.

const ICON_ROW: int = 85
## The pseudo stat that becomes EquipmentData.shot_damage.
const SHOT: StringName = &"shot"
## Weapon type -> what it does to the class's shot (EquipmentData fields). A bow is
## quick; a crossbow is slow, hits half again as hard and goes through one more foe.
const TYPES: Dictionary[StringName, Dictionary] = {
	&"bow": {},
	&"crossbow": {"shot_power": 1.5, "shot_speed": 1.2, "shot_pierce": 1, "shot_time": 1.55},
	&"wand": {},
}
## Wands with a bolt of their own (the others shoot the class's).
const WAND_LOOKS: Dictionary[StringName, StringName] = {
	&"moonpetal_wand": &"moon",
	&"falling_embers": &"ember",
	&"first_light_quill": &"star",
	&"lodelight_wand": &"star",
	&"wickflame_wand": &"ember",
	&"marrow_wand": &"gloom",
	&"soulthread_wand": &"spirit",
	&"springwake": &"leaf",
	&"coral_wand": &"frost",
	&"seaglass_wand": &"frost",
	&"foglight_wand": &"star",
	&"sandglass_wand": &"moon",
	&"amberlight_wand": &"star",
	&"vox_humana": &"spirit",
	&"glowgut_wand": &"venom",
	&"humming_wand": &"star",
	&"skyroot_wand": &"spark",
	&"meniscus": &"star",
	&"thirteenth_ray": &"star",
	&"roll_call": &"spirit",
	&"first_shade": &"leaf",
	&"widows_light": &"ember",
	&"raised_glass": &"wine",
	&"last_bubble": &"bubble",
	&"champagne_flute": &"bubble",
	&"toothbrush": &"bubble",
	&"blue_candle": &"frost",
	&"crystal_clear": &"icicle",
	&"guest_list": &"spirit",
	&"ember_wand": &"ember",
	&"noon_wand": &"star",
	&"watch_wand": &"star",
	&"lamp_black": &"spirit",
	&"night_shift": &"spirit",
	&"first_light": &"leaf",
	&"april": &"leaf",
	&"static_wand": &"spark",
	&"polestar": &"star",
}
## id -> as in weapon_content.gd.
const DEFS: Dictionary[StringName, Array] = {
	&"short_bow": ["Short Bow", &"bow", "COMMON", [[SHOT, 1]], "Bends easily. So did its maker."],
	&"ash_longbow":
	[
		"Ash Longbow",
		&"bow",
		"UNCOMMON",
		[[SHOT, 2], [&"crit_chance", 0.02]],
		"Taller than most who draw it."
	],
	&"nightheron_bow":
	[
		"Nightheron Bow",
		&"bow",
		"RARE",
		[[SHOT, 3], [&"crit_chance", 0.03]],
		"Quiet as a bird over black water."
	],
	&"emberstring":
	[
		"Emberstring",
		&"bow",
		"EPIC",
		[[SHOT, 4], [&"crit_chance", 0.05]],
		"The string glows when it is drawn too long."
	],
	&"windwhistle":
	[
		"Windwhistle",
		&"bow",
		"LEGENDARY",
		[[SHOT, 5], [&"crit_chance", 0.05], [&"move_speed", 0, 0.03]],
		"You hear it after it has hit you.",
		&"ranger",
		{&"attack_speed": 0.12},
		"Attacks are 12% faster."
	],
	&"light_crossbow":
	["Light Crossbow", &"crossbow", "COMMON", [[SHOT, 1]], "Point the end with the string away."],
	&"militia_crossbow":
	[
		"Militia Crossbow",
		&"crossbow",
		"UNCOMMON",
		[[SHOT, 2], [&"max_hp", 2]],
		"Kept by the gate, and well oiled."
	],
	&"tunnel_arbalest":
	[
		"Tunnel Arbalest",
		&"crossbow",
		"RARE",
		[[SHOT, 3], [&"defense", 1]],
		"Made for corridors, where nobody can step aside."
	],
	&"obsidian_arbalest":
	[
		"Obsidian Arbalest",
		&"crossbow",
		"EPIC",
		[[SHOT, 4], [&"crit_multiplier", 0.15]],
		"Its arms remember being a mountain."
	],
	&"final_word":
	[
		"The Final Word",
		&"crossbow",
		"LEGENDARY",
		[[SHOT, 5], [&"max_hp", 6]],
		"There is no answer to it.",
		&"warrior",
		{&"unhurt_foes": 0.25},
		"You deal 25% more damage to foes at full health."
	],
	&"whisperlatch":
	[
		"Whisperlatch",
		&"crossbow",
		"LEGENDARY",
		[[SHOT, 5], [&"crit_chance", 0.05]],
		"It clicks once, softly, like a door you left open.",
		&"rogue",
		{&"far_foes": 0.2},
		"You deal 20% more damage to foes 5 tiles away or more."
	],
	&"soulthread_wand":
	[
		"Soulthread Wand",
		&"wand",
		"LEGENDARY",
		[[SHOT, 5], [&"max_mp", 10]],
		"Every spirit it touches is tied to the next.",
		&"summoner",
		{&"minion_haste": 0.15},
		"Your spirits shoot 15% faster."
	],
	&"springwake":
	[
		"Springwake",
		&"wand",
		"LEGENDARY",
		[[SHOT, 5], [&"max_hp", 8]],
		"Put it down for a night and it takes root.",
		&"druid",
		{&"extra_shots": 1.0},
		"Basic attacks fire one more bolt."
	],
}
## id -> [name, rarity, value of a sheaf, shot damage, pierce, look, description].
const AMMO: Dictionary[StringName, Array] = {
	&"plain_arrow":
	["Plain Arrow", "COMMON", 1, 0, 0, &"arrow", "Straight enough. Bows and crossbows shoot it."],
	&"barbed_arrow":
	["Barbed Arrow", "UNCOMMON", 4, 1, 0, &"barbed_arrow", "Goes in easier than it comes out."],
	&"ember_arrow":
	["Ember Arrow", "RARE", 10, 2, 1, &"ember_arrow", "Still burning when it leaves the far side."],
}
const SHEAF: int = 25
const AMMO_STACK: int = 250
## Every shop has these; the better ones the traders below ground too.
const SHOP_ARROWS: Array[StringName] = [&"plain_arrow", &"barbed_arrow"]
## Sold by Brannoc, after his arrows.
const SHOP: Array[StringName] = [
	&"short_bow", &"light_crossbow", &"oak_wand", &"ash_longbow", &"militia_crossbow"
]
## Tovin's forge: [output, smithing level, gold, xp, {material: count}, how many].
const RECIPES: Array[Array] = [
	[&"plain_arrow", 1, 0, 8, {&"iron_ore": 1}, 30],
	[&"barbed_arrow", 2, 3, 14, {&"iron_ore": 2, &"spider_silk": 1}, 30],
	[&"ember_arrow", 4, 8, 24, {&"iron_ore": 2, &"emberroot": 1, &"shade_essence": 1}, 40],
	[&"ash_longbow", 1, 10, 40, {&"iron_bar": 1, &"spider_silk": 4}],
	[&"militia_crossbow", 1, 10, 40, {&"iron_bar": 2, &"spider_silk": 2}],
	[&"nightheron_bow", 3, 40, 90, {&"steel_bar": 1, &"spider_silk": 6, &"shade_essence": 3}],
	[&"tunnel_arbalest", 3, 40, 90, {&"steel_bar": 3, &"spider_silk": 2, &"shade_essence": 2}],
	[&"emberstring", 6, 200, 220, {&"spider_silk": 10, &"emberroot": 6, &"spirit_shard": 3}],
	[
		&"obsidian_arbalest",
		6,
		200,
		220,
		{&"obsidian_bar": 3, &"shade_essence": 8, &"spirit_shard": 3}
	],
]
## Pattern file (data/patterns/) -> its look, which also says whether armor stops it.
## Every pattern must be here; the ones inside skills set theirs in skill_content.gd.
const LOOKS: Dictionary[StringName, Array] = {
	&"arrow":
	[
		"mound_volley",
		"tally_volley",
		"ranger_shot",
		"ranger_volley",
		"warrior_shot",
		"rogue_shot",
		"archer_volley",
		"volley_flight"
	],
	&"arcane": ["mage_bolt", "mage_nova"],
	&"spirit":
	[
		"mourner_sob",
		"mourner_wail",
		"war_roll_call",
		"summoner_bolt",
		"spirit_bolt",
		"wisp_echo_burst",
		"wisp_ring",
		"wisp_spread",
		"chorister_verse",
		"organist_arpeggio",
		"organist_fugue",
		"bell_changes",
		"maiden_verse",
		"maiden_song",
		"queen_hum",
		"ghast_salt",
		"choir_silence",
		"choir_breath",
		"bloom_pollen",
		"bloom_sigh"
	],
	&"leaf": ["druid_thorns", "druid_bloom", "hedge_leaves"],
	&"apple": ["pipkin_toss"],
	&"bubble":
	[
		"keeper_hiccup",
		"keeper_exhale",
		"pike_splash",
		"skipper_wake",
		"breather_tide",
		"breather_whirl"
	],
	&"hook": ["angler_cast"],
	&"teacup": ["host_cups", "host_pouring"],
	&"snowball": ["snowkin_toss", "guest_snowfall"],
	&"icicle":
	[
		"hoar_hymn",
		"hoar_pinch",
		"owl_quills",
		"painter_strokes",
		"hound_icicles",
		"guest_long_night"
	],
	&"lamplight": ["widow_ring", "widow_spark", "blower_rings", "blower_bead"],
	&"bellwave":
	[
		"timekeeper_ticks",
		"timekeeper_chime",
		"monk_peal",
		"monk_chime",
		"clock_chimes",
		"unbell_toll"
	],
	&"puffspine": ["puffer_burst"],
	&"loose_pearl": ["seahorse_spit"],
	&"cannonball": ["gunner_shot"],
	&"songbubble": ["singer_hymn", "singer_note"],
	&"nacrelight": ["keeper_string", "keeper_glint"],
	&"inkdrop": ["log_reckoning", "log_ditto", "oil_slick_ring", "oil_squirt"],
	&"jellyspark": ["jelly_flash"],
	&"sounding": ["speaker_sounding", "speaker_ping"],
	&"aurora": ["timekeeper_hands", "weaver_curtain", "weaver_bolt", "clock_hands"],
	&"hailstone": ["monger_hail"],
	&"shingle": ["nine_shingles", "nine_bricks", "nine_drawers"],
	&"ribbon": ["kite_tails", "kite_loop", "kite_stunts"],
	&"gust": ["wind_gusts", "wind_round", "wind_spiral"],
	&"feather": ["crow_feathers", "heron_quills"],
	&"crow": ["caller_caw", "caller_murder", "crow_caw"],
	&"regalia":
	[
		"sides_argument",
		"sides_rally",
		"nobody_decree",
		"nobody_coronation",
		"nobody_court",
		"portrait_frame",
		"banner_bark",
		"banner_ring",
		"magister_shard",
		"magister_regalia"
	],
	&"thorn": ["bristle", "rootknot_ring", "skitter_spines"],
	&"seed": ["barkling_seeds", "rootknot_seeds", "frondling_seeds"],
	&"knife": ["cutter_knife", "vow_sweep", "captain_crescent", "jack_hook"],
	&"net": ["netter_net"],
	&"dart": ["dartling_darts", "honeyguard_sting", "quill_fan", "queen_heralds"],
	&"spark":
	[
		"thunder_forks",
		"thunder_rolls",
		"rivet_volley",
		"inspector_flash",
		"proto_sparks",
		"spark_toss",
		"spring_snap",
		"toad_arc",
		"toad_static",
		"coil_arcs",
		"wick_flicker",
		"wick_surge",
		"mother_discharge",
		"mother_dynamo",
		"ashlar_fork",
		"ashlar_storm",
		"taproot_bolts",
		"taproot_thunder",
		"redline_needle",
		"stormcrow_crack",
		"rod_static",
		"rod_spark"
	],
	&"stone":
	[
		"war_drumbeat",
		"gnawjaw_dirt",
		"overburden_fan",
		"overburden_ring",
		"vow_ring",
		"powder_scatter",
		"mate_grapeshot",
		"clapperclaw_peal",
		"bell_shards",
		"lock_rivets",
		"lock_tumblers",
		"attempt_clods",
		"attempt_crumble"
	],
	&"bone":
	[
		"tally_salute",
		"war_spears",
		"piper_scale",
		"choir_chord",
		"hunger_teeth",
		"pike_teeth",
		"setter_splints",
		"setter_chip",
		"splinter_toss",
		"slinger_spark",
		"nightmare_teeth",
		"ram_horns",
		"fall_shards",
		"bolt_forks",
		"grudge_spite",
		"grudge_outburst"
	],
	&"frost":
	[
		"comet_ice",
		"comet_whistle",
		"comet_tail",
		"breather_sigh",
		"draught_nip",
		"draught_whistle",
		"hound_howl",
		"guest_whiteout",
		"dewling_ring",
		"dewling_spit",
		"bellringer_fan",
		"bellringer_toll",
		"squall_sleet",
		"witch_bolt",
		"wright_gusts",
		"wright_chip",
		"caller_gale",
		"caller_gust"
	],
	&"ember":
	[
		"spark_snap",
		"unlit_reach",
		"spark_shake",
		"unlit_blink",
		"gaffer_gather",
		"shutter_slats",
		"gaffer_bubble",
		"shutter_beam",
		"gaffer_spin",
		"shutter_turn",
		"thief_wicks",
		"thief_handful",
		"thief_coat",
		"sides_unravel",
		"cinder_burst",
		"cinder_spiral",
		"maw_ring",
		"maw_spiral",
		"maw_spit",
		"wife_flames",
		"wife_halo",
		"wright_tapers",
		"wright_candelabra",
		"wright_gutter",
		"bellows_draft",
		"bellows_cinders",
		"smog_cough",
		"heaver_spark"
	],
	&"venom": ["hedge_pinch", "marsh_spiral", "rootknot_spiral", "hunger_belch", "moray_coil"],
	&"moon":
	[
		"clerk_tally",
		"clerk_tide",
		"moon_beams",
		"moon_tide",
		"moon_phases",
		"portrait_glare",
		"regent_fan",
		"regent_ring",
		"regent_spiral",
		"threadmother_fan",
		"threadmother_ring",
		"widow_spinning",
		"widow_thread",
		"wisp_drift",
		"sleeper_murmur",
		"sleeper_sigh",
		"dream_murmur",
		"storm_hum",
		"dream_bloom",
		"singer_squall",
		"nightmare_whisper",
		"ram_rumble",
		"nightmare_wake",
		"ram_thunder",
		"monk_murmur",
		"monk_recall",
		"grudge_mutter",
		"forgotten_coil",
		"forgotten_fog",
		"murmur_whisper",
		"murmur_skip",
		"murmur_rounds"
	],
	&"star":
	[
		"pitcher_star",
		"night_stars",
		"night_turning",
		"heron_wheel",
		"noon_glare",
		"flame_tongues",
		"noon_flare",
		"flame_flare",
		"noon_wheel",
		"flame_wheel",
		"watcher_rays",
		"dimsayer_hush",
		"watcher_glare",
		"dimsayer_dimming",
		"unhatched_glare",
		"unhatched_pulse",
		"unhatched_corona",
		"clock_seconds",
		"herald_fanfare",
		"herald_hear_ye",
		"herald_titles",
		"acolyte_glare",
		"acolyte_ring",
		"king_minutes",
		"sunroller_flare",
		"sunroller_ring",
		"lantern_eater_fan",
		"lantern_eater_ring",
		"lantern_eater_spiral",
		"glimmer_lure",
		"glimmer_spit",
		"bell_toll",
		"hunger_lantern",
		"drum_ring",
		"drum_roll",
		"taproot_gaze",
		"queen_court",
		"mother_tongue",
		"noon_rays",
		"noon_corona",
		"noon_unwinding",
		"prism_split",
		"keeper_notion",
		"keeper_whisper",
		"fall_rush",
		"bolt_flash",
		"fall_tumble",
		"bolt_arc",
		"thought_sparks",
		"thought_ring",
		"thought_spiral",
		"iris_swirl",
		"iris_flash",
		"iris_glare",
		"stowaway_tongues",
		"stowaway_flare",
		"stowaway_wheel",
		"gildhawk_glare"
	],
	&"harpoon":
	[
		"wrecker_harpoon",
		"harpooner_cast",
		"skipper_orders",
		"skipper_wheel",
		"captain_orders",
		"captain_hard_over"
	],
	&"glass":
	[
		"slinger_glints",
		"sootshot_coals",
		"facet_split",
		"watch_who_goes",
		"facet_halo",
		"watch_bell",
		"facet_spectrum",
		"watch_rounds",
		"glass_shards",
		"glass_burst",
		"glass_spiral",
		"slinger_shards",
		"wright_drip",
		"wright_crackle",
		"vitrine_panes",
		"vitrine_rosette",
		"vitrine_thread"
	],
	&"water":
	[
		"forecaster_downpour",
		"forecaster_drizzle",
		"thunder_gutters",
		"heron_ripple",
		"spout_jet",
		"stopper_splash",
		"stopper_plop",
		"thirst_mouthful",
		"thirst_undertow",
		"thirst_down_the_hole",
		"brassback_ring",
		"brassback_spray",
		"cup_overflow",
		"cup_splash",
		"cup_whirl",
		"keeper_bolt",
		"keeper_ring",
		"spoutling_jet",
		"kelpwife_brack",
		"squall_howl",
		"clapperclaw_spray",
		"organist_chord",
		"maiden_wake",
		"witch_ring",
		"moray_spit",
		"sluice_spray",
		"tear_toss"
	],
	&"petal": ["matron_bloom", "matron_petals", "matron_spiral", "moth_storm", "moth_flutter"],
	&"sand":
	[
		"wraith_gust",
		"wraith_storm",
		"captain_ring",
		"king_dial",
		"king_hands",
		"moth_dust",
		"reader_scales",
		"reader_dustfall",
		"dustwing_scales",
		"dustwing_storm",
		"dustwing_flutter"
	],
	&"gloom":
	[
		"night_falls",
		"courtier_gossip",
		"chanter_hymn",
		"chanter_ring",
		"priest_minutes",
		"priest_ring",
		"choir_canon",
		"choir_verse",
		"piper_round",
		"shade_burst",
		"shade_spiral",
		"warden_fan",
		"warden_ring",
		"warden_spiral",
		"toll_ring",
		"toll_echo",
		"dimmer_gutter",
		"dimmer_snuff"
	],
	&"plate": ["press_offcuts", "footman_plates", "steward_plates"],
	&"hotcoal":
	[
		"bellows_gust",
		"bellows_exhale",
		"bellows_draught",
		"wyrm_coil",
		"wyrm_soot",
		"clinker_shovelful",
		"clinker_blowback",
		"heaver_shovel"
	],
	&"musicnote":
	["bandsman_toot", "bandsman_waltz", "encore_verse", "encore_chorus", "encore_trill"],
	&"lifebuoy": ["captain_buoys"],
	&"steam":
	[
		"proto_steam",
		"tender_hiss",
		"tender_blowoff",
		"sister_scald",
		"sister_blowoff",
		"sister_whistle",
		"valve_hiss",
		"valve_scald",
		"limescale_boil",
		"whistle_shriek",
		"whistle_peep",
		"cloudling_puff",
		"zephyr_gust"
	],
	&"limeflake": ["limescale_flakes", "limescale_kettle"],
	&"oddment": ["tangle_lost_things", "tangle_shake"],
	&"wine":
	[
		"courtier_toast",
		"sippet_spit",
		"sippet_refill",
		"mote_spurt",
		"pulse_beat",
		"pulse_throb",
		"mother_spatter",
		"gale_gust",
		"mother_swell",
		"gale_burst",
		"mother_flow",
		"gale_spin",
		"slinger_clots",
		"singer_hum",
		"singer_lull",
		"valve_flaps",
		"valve_jet",
		"valve_churn",
		"clot_reach",
		"clot_burst"
	],
	&"honey": ["sot_spit", "bear_shake", "bear_roar"],
	&"cog":
	[
		"inspector_stamp",
		"press_stamp",
		"press_flywheel",
		"proto_cogs",
		"spring_unwind",
		"spring_wind",
		"riveter_burst",
		"foreman_quota",
		"foreman_memo"
	],
}
## The hero's wand bolts and the spirits' bend toward foes (degrees per second); what
## is thrown or shot never does.
const HOMING: Dictionary[String, float] = {
	"mage_bolt": 110.0,
	"summoner_bolt": 110.0,
	"druid_thorns": 110.0,
	"spirit_bolt": 110.0,
}
## Arrows shove; spells hardly do.
const KNOCKBACK: Dictionary[StringName, float] = {&"arrow": 95.0}
const HERO_SPELL_KNOCKBACK: float = 35.0

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Makes `gear` a ranged weapon if its type is one. `mods` loses the SHOT entry.
static func fit(gear: EquipmentData, mods: Array) -> Array:
	if not TYPES.has(gear.weapon_type):
		return mods
	gear.slot = EquipmentData.Slot.RANGED
	gear.shot_look = WAND_LOOKS.get(gear.id, &"")
	var profile: Dictionary = TYPES[gear.weapon_type]
	for field: String in profile:
		gear.set(field, profile[field])
	var rest: Array = []
	for mod: Array in mods:
		if mod[0] == SHOT:
			gear.shot_damage = mod[1]
		else:
			rest.append(mod)
	return rest


func build_items(affixes: AffixPool, items: Dictionary[StringName, ItemData]) -> void:
	var column: int = 0
	for id: StringName in DEFS:
		var def: Array = DEFS[id]
		var values: Dictionary = {
			"id": id,
			"name": def[0],
			"icon": Vector2i(column, ICON_ROW),
			"rarity": ItemData.Rarity[def[2]],
			"slot": EquipmentData.Slot.RANGED,
			"type": def[1],
			"mods": def[3],
			"affixes": affixes,
			"text": def[4],
		}
		if def.size() > 5:
			values["power"] = def.slice(5)
		_save_item(_builder.call(&"_item", values), items)
		column += 1
	for id: StringName in AMMO:
		var def: Array = AMMO[id]
		var ammo: AmmoData = AmmoData.new()
		ammo.id = id
		ammo.display_name = def[0]
		ammo.icon = _builder.call(&"_icon", column, ICON_ROW)
		ammo.rarity = ItemData.Rarity[def[1]]
		ammo.value = def[2]
		ammo.bundle = SHEAF
		ammo.stack_size = AMMO_STACK
		ammo.shot_damage = def[3]
		ammo.pierce = def[4]
		ammo.look = def[5]
		ammo.description = def[6]
		_save_item(ammo, items)
		column += 1


## The look (and what goes with it) of pattern file `id`. A boss's signature
## (sig_*, boss_tuning.gd) already has its boss's look.
func pattern_values(id: String) -> Dictionary:
	if id.begins_with("sig_"):
		return {}
	for look: StringName in LOOKS:
		if id in LOOKS[look]:
			var values: Dictionary = {"look": look, "homing": HOMING.get(id, 0.0)}
			if KNOCKBACK.has(look):
				values["knockback"] = KNOCKBACK[look]
			elif HOMING.has(id):
				values["knockback"] = HERO_SPELL_KNOCKBACK
			return values
	push_error("ranged_content.gd: pattern '%s' has no look" % id)
	return {}


func _save_item(item: ItemData, items: Dictionary[StringName, ItemData]) -> void:
	items[item.id] = _builder.call(&"_save", item, "res://data/items/%s.tres" % item.id)
