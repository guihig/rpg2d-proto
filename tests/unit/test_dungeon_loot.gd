extends GutTest
## What the dungeons' bosses drop (fixed lists, one item per kill) and the log
## of what is done in a run.

const BOSSES: Array[StringName] = [
	&"gnawjaw",
	&"rootknot",
	&"overburden",
	&"threadmother",
	&"lantern_eater",
	&"drowned_bellringer",
	&"pale_regent",
	&"cinder_maw",
	&"ashen_vow",
	&"marrow_choir",
	&"hollow_warden",
	&"brassback",
	&"lotus_matron",
	&"cupbearer",
	&"sunroller",
	&"glasswright",
	&"wrapped_captain",
	&"king_of_hours",
	&"clapperclaw",
	&"drowned_organist",
	&"thirteenth_bell",
	&"long_moray",
	&"maiden_prow",
	&"ninth_mate",
	&"old_hunger",
	&"waxwright",
	&"sugarpaw",
	&"humming_queen",
	&"lockkeeper",
	&"mother_static",
	&"twice_struck",
	&"taproot",
	&"old_bellows",
	&"sister_vitrine",
	&"twelfth_attempt",
	&"caught_noon",
	&"sergeant_tally",
	&"both_sides",
	&"unburied_war",
	&"master_sippet",
	&"herald_of_nobody",
	&"family_portrait",
	&"nobody_first",
	&"skipper_below",
	&"got_away",
	&"slow_breather",
	&"white_hound",
	&"kind_host",
	&"quarter_to_spring",
	&"winter_guest",
	&"old_clinker",
	&"madame_encore",
	&"captain_who_stayed",
	&"the_stopper",
	&"mother_limescale",
	&"the_tangle",
	&"long_thirst",
	&"dame_dustwing",
	&"candle_thief",
	&"the_unhatched",
	&"the_gaffer",
	&"lady_facet",
	&"the_last_spark",
	&"high_noon",
	&"the_shutter",
	&"night_watch",
	&"the_unlit",
	&"last_flame",
	&"mother_press",
	&"the_timekeeper",
	&"the_prototype",
	&"the_bellows",
	&"sister_valve",
	&"flue_wyrm",
	&"the_mainspring",
	&"marrow_mother",
	&"old_nightmare",
	&"the_long_fall",
	&"the_iris",
	&"old_grudge",
	&"the_forgotten",
	&"the_last_thought",
	&"the_valve",
	&"the_murmur",
	&"clot_king",
	&"the_stowaway",
	&"jarred_gale",
	&"thunder_ram",
	&"the_bolt",
	&"unrisen_moon",
	&"star_heron",
	&"late_comet",
	&"hundredth_night",
	&"number_nine",
	&"the_thunderhead",
	&"runaway_kite",
	&"the_long_wind"
]
const CLASSES: Array[StringName] = [&"warrior", &"ranger", &"mage", &"rogue", &"summoner", &"druid"]
## Set -> [pieces, bosses they come from].
const SETS: Dictionary[StringName, Array] = {
	&"delver": [4, 3],
	&"rootwoven": [4, 3],
	&"bellwarden": [5, 4],
	&"threadstalker": [5, 4],
	&"lampwright": [5, 4],
	&"vowkeeper": [5, 4],
	&"slagscale": [5, 4],
	&"marrowsong": [5, 4],
	&"sluicewarden": [4, 3],
	&"lotusborne": [4, 3],
	&"tombguard": [5, 4],
	&"scarabhide": [5, 4],
	&"hourkeeper": [5, 4],
	&"deepdiver": [4, 3],
	&"evensong": [4, 3],
	&"jawbound": [4, 3],
	&"blackwake": [4, 4],
	&"brinewoven": [4, 3],
	&"combplate": [4, 3],
	&"vigil": [4, 3],
	&"copperbound": [4, 3],
	&"livewire": [4, 4],
	&"deepsap": [4, 3],
	&"kilnforged": [5, 4],
	&"cinderglass": [5, 4],
	&"noonglaze": [5, 4],
	&"muster": [4, 3],
	&"mourning": [4, 3],
	&"standing": [4, 3],
	&"livery": [4, 4],
	&"masque": [4, 4],
	&"fathom": [4, 3],
	&"heldbreath": [4, 3],
	&"overwinter": [5, 4],
	&"frostfern": [5, 4],
	&"hearthlight": [5, 4],
	&"boilerplate": [4, 3],
	&"encore": [4, 3],
	&"stopcock": [4, 3],
	&"pipecrawler": [4, 4],
	&"clearwater": [4, 4],
	&"lampwarden": [4, 3],
	&"dustweave": [4, 3],
	&"furnaceguard": [4, 4],
	&"prismweave": [4, 4],
	&"beaconguard": [5, 4],
	&"lampblack": [5, 4],
	&"wickweave": [5, 4],
	&"pressguard": [4, 3],
	&"blueprint": [4, 3],
	&"firedoor": [4, 4],
	&"smokeweave": [4, 4],
	&"marrowguard": [4, 3],
	&"lullcloth": [4, 3],
	&"suturebound": [4, 4],
	&"mindweave": [4, 4],
	&"valveplate": [5, 4],
	&"pulsehide": [5, 4],
	&"heartstring": [5, 4],
	&"evenguard": [4, 4],
	&"nightloom": [4, 4],
	&"anchorhold": [5, 4],
	&"galerunner": [5, 4],
	&"weatherwise": [5, 4],
}

var _rng: RandomNumberGenerator
## Path -> resource: thousands of rolls would read the files again each time.
var _kept: Dictionary[String, Resource] = {}


func before_each() -> void:
	_rng = RandomNumberGenerator.new()
	_rng.seed = 11


func _table(boss: StringName) -> LootTable:
	return (_keep("res://data/enemies/%s.tres" % boss) as BossData).loot_table


func _class(id: StringName) -> ClassData:
	return _keep("res://data/classes/%s.tres" % id) as ClassData


func _keep(path: String) -> Resource:
	if not _kept.has(path):
		_kept[path] = load(path)
	return _kept[path]


func test_a_boss_drops_one_usable_item_of_its_own_list() -> void:
	for boss: StringName in BOSSES:
		var table: LootTable = _table(boss)
		var listed: Array = table.entries.map(func(e: LootEntry) -> ItemData: return e.item)
		for id: StringName in CLASSES:
			for i: int in 60:
				var drops: Array[ItemStack] = table.roll_for(_class(id), _rng)
				if drops.size() != 1 or drops[0].count != 1:
					fail_test("%s gave %d stacks to a %s" % [boss, drops.size(), id])
					return
				assert_has(listed, drops[0].item)
				assert_true(LootTable.is_for(drops[0].item, _class(id)), "%s for a %s" % [boss, id])


func test_everything_usable_on_a_list_can_drop() -> void:
	for boss: StringName in BOSSES:
		var seen: Dictionary[StringName, bool] = {}
		for i: int in 900:
			seen[_table(boss).roll_for(_class(&"warrior"), _rng)[0].item.id] = true
		assert_eq(seen.size(), _table(boss).entries_for(_class(&"warrior")).size(), String(boss))


func test_boss_items_name_their_boss_and_drop_nowhere_else() -> void:
	var listed: Dictionary[StringName, StringName] = {}
	for boss: StringName in BOSSES:
		for entry: LootEntry in _table(boss).entries:
			assert_false(listed.has(entry.item.id), "%s is on one list" % entry.item.id)
			# (the Warden also has things that drop elsewhere)
			var gear: EquipmentData = entry.item as EquipmentData
			if gear != null and gear.is_boss_only():
				listed[entry.item.id] = boss
	assert_eq(
		listed.size(),
		(
			16
			+ 24
			+ 26
			+ 20
			+ 30
			+ 19
			+ 27
			+ 19
			+ 26
			+ 45
			+ 19
			+ 26
			+ 19
			+ 51
			+ 19
			+ 26
			+ 19
			+ 19
			+ 51
			+ 19
			+ 19
			+ 19
			+ 19
			+ 51
			+ 19
			+ 19
			+ 51
		)
	)
	for item: ItemData in ItemDB.all_items():
		var gear: EquipmentData = item as EquipmentData
		if gear != null:
			assert_eq(gear.is_boss_only(), listed.has(gear.id), String(gear.id))
	for file: String in DirAccess.get_files_at("res://data/loot_tables"):
		var table: LootTable = load("res://data/loot_tables/" + file) as LootTable
		if table.personal:
			continue
		for entry: LootEntry in table.entries + table.guaranteed:
			if entry.item != null:
				assert_false(listed.has(entry.item.id), "%s in %s" % [entry.item.id, file])


func test_class_bias_never_swaps_in_a_boss_item() -> void:
	var class_data: ClassData = _class(&"mage")
	for item: ItemData in ItemDB.all_items():
		var gear: EquipmentData = item as EquipmentData
		if gear == null or gear is EchoData or gear.is_boss_only():
			continue
		for i: int in 4:
			var got: ItemStack = LootDropComponent.bias_to_class(
				ItemStack.new(gear, 1), class_data, _rng
			)
			assert_false((got.item as EquipmentData).is_boss_only(), String(got.item.id))


func test_every_dungeon_arms_every_class_from_afar() -> void:
	for bosses: Array in (
		[BOSSES.slice(0, 3), BOSSES.slice(3, 7), BOSSES.slice(7, 11)]
		+ [BOSSES.slice(11, 14), BOSSES.slice(14, 18), BOSSES.slice(18, 21), BOSSES.slice(21, 25)]
		+ [BOSSES.slice(25, 28), BOSSES.slice(28, 32), BOSSES.slice(32, 36)]
		+ [BOSSES.slice(36, 39), BOSSES.slice(39, 43)]
		+ [BOSSES.slice(43, 46), BOSSES.slice(46, 50), BOSSES.slice(50, 53), BOSSES.slice(53, 57)]
		+ [BOSSES.slice(57, 61), BOSSES.slice(61, 64), BOSSES.slice(64, 68)]
		+ [BOSSES.slice(68, 71), BOSSES.slice(71, 75), BOSSES.slice(75, -8)]
		+ [BOSSES.slice(-8, -4), BOSSES.slice(-4)]
	):
		for id: StringName in CLASSES:
			var found: int = 0
			for boss: StringName in bosses:
				for entry: LootEntry in _table(boss).entries_for(_class(id)):
					var gear: EquipmentData = entry.item as EquipmentData
					if gear != null and gear.is_boss_only():
						found += int(gear.slot == EquipmentData.Slot.RANGED)
			assert_gt(found, 0, "%s: a ranged weapon for a %s" % [bosses[0], id])


func test_each_set_needs_several_bosses() -> void:
	for id: StringName in SETS:
		var gear_set: GearSetData = load("res://data/sets/%s.tres" % id) as GearSetData
		assert_eq(gear_set.pieces.size(), SETS[id][0])
		assert_eq(gear_set.bonuses.size(), 2)
		var from: Dictionary[String, int] = {}
		for piece: StringName in gear_set.pieces:
			var boss: String = String((ItemDB.get_item(piece) as EquipmentData).dropped_by)
			from[boss] = from.get(boss, 0) + 1
		assert_eq(from.size(), SETS[id][1], "%s comes from every boss" % id)


func test_the_warden_offers_only_your_own_legendaries() -> void:
	for id: StringName in CLASSES:
		var legendaries: int = 0
		for entry: LootEntry in _table(&"hollow_warden").entries_for(_class(id)):
			if entry.item.rarity == ItemData.Rarity.LEGENDARY and entry.item is EquipmentData:
				if not entry.item is EchoData:
					legendaries += 1
					assert_eq((entry.item as EquipmentData).made_for, id)
		assert_between(legendaries, 2, 5, "%s has legendaries to hope for" % id)


func test_a_raid_run_lasts_a_day() -> void:
	var runs: DungeonRuns = DungeonRuns.new()
	runs.start_day(&"heart", 3)
	runs.mark(&"heart", &"boss:cinder_maw")
	var loaded: DungeonRuns = DungeonRuns.new()
	loaded.load_dict(JSON.parse_string(JSON.stringify(runs.to_dict())))
	loaded.start_day(&"heart", 3)
	assert_true(loaded.is_done(&"heart", &"boss:cinder_maw"), "same day")
	loaded.start_day(&"heart", 4)
	assert_false(loaded.is_done(&"heart", &"boss:cinder_maw"))
	assert_eq(loaded.number(&"heart"), 2)


func test_run_log_remembers_and_starts_over() -> void:
	var runs: DungeonRuns = DungeonRuns.new()
	var key: StringName = DungeonRuns.boss_key(&"threadmother")
	assert_false(runs.is_started(&"hollow"))
	assert_eq(runs.number(&"hollow"), 1)
	runs.mark(&"hollow", key)
	assert_true(runs.is_done(&"hollow", key))
	assert_false(runs.is_done(&"other", key))
	var text: String = JSON.stringify(runs.to_dict())
	var loaded: DungeonRuns = DungeonRuns.new()
	loaded.load_dict(JSON.parse_string(text))
	assert_true(loaded.is_done(&"hollow", key))
	loaded.start_new(&"hollow")
	assert_false(loaded.is_done(&"hollow", key))
	assert_eq(loaded.number(&"hollow"), 2)


func test_runs_are_saved_with_the_character() -> void:
	var hero: Character = GameState.new_character(&"rogue")
	hero.dungeon_runs.mark(&"hollow", &"camp:Camp1")
	var text: String = JSON.stringify(hero.to_dict())
	var loaded: Character = Character.from_dict(JSON.parse_string(text), GameState.get_class_data)
	assert_true(loaded.dungeon_runs.is_done(&"hollow", &"camp:Camp1"))
