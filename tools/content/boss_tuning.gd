extends RefCounted
## Makes every dungeon and raid boss a harder, bullet-hell fight, after their own
## content files built them (EnemyRoles.apply runs it last, after the casts):
##
## - hits that hurt at its level (ATTACK_PER_LEVEL) and meet only half your armor
##   (ARMOR_SHARE), shorter pauses, attacks chained in later phases (BossData.combo),
##   circling the player while shooting (BossData.strafe) and a last stand below 15%
##   of its life;
## - three signature attacks per boss (SIGNATURES): the first from the start, the
##   second from phase 2, the third in the last phase. Each is drawn from the boss's
##   own shots (look, damage, speed) and shows its name on the cast bar.
##
## Signature patterns are saved as data/patterns/sig_<boss>_<kind>.tres.
##
## The signatures borrow how bullet-hell bosses are built: every pattern dense but
## with a way through (a wall has a door, mines warn before they turn), speeds
## layered so the same pattern comes as lines, streams that sweep or follow, and
## shots that change on the way.
##   wall   rings with a door that moves each wave
##   volley short aimed bursts, each aimed at you again
##   sweep  a stream that crosses an arc through where you stand
##   bloom  slow shots that burst into rings
##   mines  a ring that slows, hangs still, then turns on you
##   lines  a fan fired at four speeds at once: ranks of bullets
##   leap   jumps onto where you stood; a slam and a ring where it lands

const QUICKER: float = 0.72
const MIN_PAUSE: float = 0.45
const COMBO: PackedInt32Array = [1, 2, 3]
const RAID_COMBO: PackedInt32Array = [2, 3, 3]
const STRAFE: PackedFloat32Array = [0.0, 0.45, 0.6]
const LAST_STAND: float = 0.15
const LAST_STAND_HASTE: float = 0.6
const CAST_TIME: float = 0.7
## A boss's attack stat per level (it adds to every bullet, slam and charge). Bosses
## were built with 2 at every level: armor took their bullets to nothing. Steeper
## growth past level 12 was tried: a mage then lost a hit's 17% of life in the Drain.
const ATTACK_PER_LEVEL: float = 0.6
## Boss hits from HIT_SCALE_LOW at level 0 up to 1 at HIT_SCALE_FULL (BossData.hit_scale).
## Life grows ~10 a level, a boss's hits far slower, so before this a level-4 boss took
## 9-17% of a hero's life a hit and a level-43 one 2-3%. Unseen while heroes out-levelled
## dungeons on their camps; since kills pay 30% (history 70) nobody does.
const HIT_SCALE_LOW: float = 0.55
const HIT_SCALE_FULL: int = 30
## Share of the hero's armor a boss's hits meet: plate helps, never saves you. At 0.2
## a mage lost 17-25% of its life a hit from tier 3 on; at 1.0 a warrior 1% in tier 4.
const ARMOR_SHARE: float = 0.5
## Signatures a melee swing can't cut.
const STURDY: Array[StringName] = [&"wall", &"lines", &"mines", &"bloom", &"leap"]
## Raids from this level chain longer (RAID_COMBO); the first raid doesn't.
const RAID_FROM: int = 15
const RAIDS: Array[StringName] = [
	&"cinder_maw",
	&"ashen_vow",
	&"marrow_choir",
	&"hollow_warden",
	&"old_bellows",
	&"sister_vitrine",
	&"twelfth_attempt",
	&"caught_noon",
	&"white_hound",
	&"kind_host",
	&"quarter_to_spring",
	&"winter_guest",
]
## Boss -> [[signature, name on the cast bar] x 3], in the order they join.
const SIGNATURES: Dictionary[StringName, Array] = {
	# The Burrows
	&"rootknot": [["bloom", "Seedburst"], ["sweep", "Root Lash"], ["mines", "Hanging Spores"]],
	&"gnawjaw": [["leap", "Pounce"], ["volley", "Snapping Spit"], ["lines", "Gnawing Ranks"]],
	&"overburden": [["leap", "Rockfall"], ["wall", "Cave Ring"], ["bloom", "Boulder Burst"]],
	# The Hollow
	&"threadmother": [["mines", "Hung Threads"], ["sweep", "Silk Sweep"], ["bloom", "Egg Burst"]],
	&"drowned_bellringer":
	[["wall", "Drowned Peal"], ["lines", "Tolling Ranks"], ["leap", "Bell Drop"]],
	&"lantern_eater":
	[["mines", "Swallowed Sparks"], ["bloom", "Spat Embers"], ["wall", "Last Light"]],
	&"pale_regent":
	[["wall", "Court Circle"], ["volley", "Royal Decree"], ["mines", "Hanging Verdicts"]],
	# The Warden's Heart (raid)
	&"cinder_maw": [["sweep", "Flame Hose"], ["bloom", "Cinder Burst"], ["leap", "Maw Dive"]],
	&"ashen_vow": [["volley", "Oath Volley"], ["lines", "Ash Ranks"], ["wall", "Sworn Circle"]],
	&"marrow_choir": [["wall", "Choral Ring"], ["lines", "Verse Ranks"], ["mines", "Held Note"]],
	&"hollow_warden": [["leap", "Warden's Fall"], ["sweep", "Ember Sweep"], ["wall", "Heart Wall"]],
	# The Sunken Cistern
	&"brassback": [["leap", "Brass Pounce"], ["lines", "Rivet Ranks"], ["volley", "Valve Volley"]],
	&"lotus_matron":
	[["bloom", "Lotus Burst"], ["mines", "Floating Seeds"], ["sweep", "Petal Sweep"]],
	&"cupbearer": [["sweep", "Spilled Cup"], ["bloom", "Wine Burst"], ["wall", "Toast Ring"]],
	# The Hourglass Tombs
	&"sunroller": [["leap", "Dung Leap"], ["lines", "Scarab Ranks"], ["sweep", "Sun Sweep"]],
	&"wrapped_captain":
	[["volley", "Wrapped Volley"], ["leap", "Tomb Leap"], ["lines", "Linen Ranks"]],
	&"glasswright": [["mines", "Hung Glass"], ["wall", "Glass Ring"], ["bloom", "Shatter Burst"]],
	&"king_of_hours":
	[["wall", "Hour Ring"], ["mines", "Stopped Seconds"], ["sweep", "Hand Sweep"]],
	# The Kiln (raid)
	&"old_bellows": [["sweep", "Breath Out"], ["leap", "Bellows Drop"], ["bloom", "Spark Burst"]],
	&"sister_vitrine": [["mines", "Hung Panes"], ["wall", "Window Ring"], ["lines", "Pane Ranks"]],
	&"twelfth_attempt": [["lines", "Failed Ranks"], ["volley", "Again"], ["leap", "Thrown Down"]],
	&"caught_noon": [["sweep", "Noon Sweep"], ["bloom", "Sunburst"], ["wall", "Zenith Ring"]],
	# The Drowned Belfry
	&"clapperclaw": [["leap", "Clapper Leap"], ["volley", "Ringing Volley"], ["wall", "Peal Ring"]],
	&"drowned_organist":
	[["lines", "Organ Pipes"], ["sweep", "Fugue Sweep"], ["mines", "Held Chord"]],
	&"thirteenth_bell":
	[["wall", "Thirteenth Ring"], ["bloom", "Bell Burst"], ["leap", "Bell Fall"]],
	# The Gullet
	&"long_moray": [["volley", "Snap Volley"], ["sweep", "Eel Sweep"], ["leap", "Lunge"]],
	&"maiden_prow": [["sweep", "Bow Wave"], ["wall", "Figurehead Ring"], ["lines", "Oar Ranks"]],
	&"ninth_mate":
	[["leap", "Boarding Leap"], ["volley", "Pistol Volley"], ["lines", "Crew Ranks"]],
	&"old_hunger":
	[["mines", "Swallowed Shots"], ["bloom", "Bile Burst"], ["sweep", "Gullet Sweep"]],
	# The Honeyed Door
	&"waxwright": [["mines", "Hung Wax"], ["wall", "Comb Ring"], ["bloom", "Wax Burst"]],
	&"sugarpaw": [["leap", "Honey Pounce"], ["volley", "Sticky Volley"], ["lines", "Paw Ranks"]],
	&"humming_queen":
	[["sweep", "Swarm Sweep"], ["mines", "Hovering Drones"], ["bloom", "Pollen Burst"]],
	# The Rootvault
	&"lockkeeper": [["lines", "Bolt Ranks"], ["wall", "Lock Ring"], ["leap", "Key Drop"]],
	&"twice_struck":
	[["volley", "Second Strike"], ["sweep", "Lightning Sweep"], ["lines", "Struck Ranks"]],
	&"mother_static": [["wall", "Static Ring"], ["mines", "Charged Motes"], ["sweep", "Arc Sweep"]],
	&"taproot": [["bloom", "Sap Burst"], ["sweep", "Root Sweep"], ["mines", "Hanging Sap"]],
	# The Muster Barrow
	&"sergeant_tally":
	[["lines", "Count Off"], ["volley", "Tally Volley"], ["leap", "Over the Top"]],
	&"both_sides": [["wall", "Both Lines"], ["lines", "Crossfire"], ["sweep", "Flanking Sweep"]],
	&"unburied_war": [["leap", "War Drop"], ["mines", "Buried Shot"], ["wall", "Siege Ring"]],
	# The Crownless Hall
	&"master_sippet":
	[["bloom", "Poured Burst"], ["volley", "Sip Volley"], ["mines", "Hung Drops"]],
	&"herald_of_nobody":
	[["lines", "Proclamation"], ["wall", "Empty Court"], ["volley", "Announcement"]],
	&"family_portrait":
	[["wall", "Gilded Frame"], ["mines", "Watching Eyes"], ["lines", "Family Ranks"]],
	&"nobody_first":
	[["sweep", "Throne Sweep"], ["bloom", "Crown Burst"], ["wall", "Nobody's Ring"]],
	# The Breathing Hole
	&"skipper_below": [["leap", "Breach"], ["sweep", "Undertow"], ["volley", "Harpoon Volley"]],
	&"got_away": [["volley", "Slip Volley"], ["leap", "Leap Out"], ["lines", "Wake Ranks"]],
	&"slow_breather": [["mines", "Held Breath"], ["wall", "Ice Ring"], ["bloom", "Exhale"]],
	# The Long Winter (raid)
	&"white_hound": [["leap", "Hound's Leap"], ["volley", "Baying"], ["lines", "Pack Ranks"]],
	&"kind_host": [["bloom", "Served Hot"], ["wall", "Table Ring"], ["sweep", "Carving Sweep"]],
	&"quarter_to_spring":
	[["mines", "Thaw Drops"], ["lines", "Melt Ranks"], ["wall", "Last Frost"]],
	&"winter_guest":
	[["wall", "Snowbound Ring"], ["mines", "Hanging Ice"], ["sweep", "Blizzard Sweep"]],
	# The Unsinkable
	&"old_clinker": [["leap", "Boiler Drop"], ["lines", "Rivet Ranks"], ["volley", "Steam Volley"]],
	&"madame_encore": [["wall", "Curtain Call"], ["sweep", "Spotlight"], ["bloom", "Bouquet"]],
	&"captain_who_stayed":
	[["lines", "All Hands"], ["mines", "Sinking Shots"], ["leap", "Abandon Ship"]],
	# The Drain
	&"the_stopper": [["leap", "Plug Drop"], ["wall", "Seal Ring"], ["lines", "Pressure Ranks"]],
	&"mother_limescale":
	[["mines", "Scale Drops"], ["bloom", "Limescale Burst"], ["wall", "Crust Ring"]],
	&"the_tangle": [["sweep", "Hair Sweep"], ["volley", "Snag Volley"], ["mines", "Knotted Shots"]],
	&"long_thirst": [["sweep", "Drawing Breath"], ["wall", "Whirlpool"], ["bloom", "Spat Sea"]],
	&"dame_dustwing": [["mines", "Dust Hangs"], ["sweep", "Wingbeat"], ["bloom", "Molting"]],
	&"candle_thief":
	[["volley", "Pickpocket"], ["lines", "Lit Wicks"], ["leap", "Over the Counter"]],
	&"the_unhatched": [["wall", "Sunrise"], ["bloom", "Hatching"], ["sweep", "First Light"]],
	&"the_gaffer": [["wall", "Pane of Glass"], ["bloom", "Bubble Bursts"], ["mines", "Cullet"]],
	&"lady_facet": [["lines", "Refraction"], ["volley", "Splinters"], ["sweep", "Turn the Light"]],
	&"the_last_spark": [["leap", "Fetch"], ["sweep", "Tail of Fire"], ["mines", "Spit Embers"]],
	&"high_noon": [["wall", "Noon Line"], ["sweep", "Sundial"], ["bloom", "Corona"]],
	&"the_shutter":
	[["lines", "Louvres"], ["sweep", "The Beam Comes Round"], ["wall", "Storm Cover"]],
	&"night_watch": [["volley", "Lamp Raised"], ["leap", "Rounds End"], ["mines", "Footsteps"]],
	&"the_unlit": [["bloom", "Open Eyes"], ["mines", "Puddles"], ["leap", "Swallow"]],
	&"last_flame": [["sweep", "Lighthouse"], ["bloom", "Burst Glass"], ["wall", "Firebreak"]],
	&"mother_press": [["mines", "Rivets"], ["wall", "Die Cut"], ["sweep", "Shear"]],
	&"the_timekeeper": [["lines", "Clocking In"], ["sweep", "Second Hand"], ["volley", "Overtime"]],
	&"the_prototype": [["bloom", "Spare Parts"], ["leap", "First Steps"], ["wall", "Blueprint"]],
	&"the_bellows": [["wall", "Gust Front"], ["mines", "Live Coals"], ["sweep", "Fan the Fire"]],
	&"sister_valve": [["lines", "Pressure Lines"], ["volley", "Scald"], ["bloom", "Burst Seal"]],
	&"flue_wyrm": [["leap", "Down the Flue"], ["sweep", "Tail of Smoke"], ["mines", "Soot Fall"]],
	&"the_mainspring": [["wall", "Escapement"], ["sweep", "Balance Wheel"], ["bloom", "Let Go"]],
	&"marrow_mother": [["mines", "Clots"], ["wall", "Tide of Blood"], ["bloom", "Burst Bud"]],
	&"old_nightmare":
	[["lines", "Teeth in the Dark"], ["leap", "From Under the Bed"], ["volley", "Scream"]],
	&"the_long_fall":
	[["leap", "Hit the Ground"], ["sweep", "Turning Over"], ["bloom", "Pieces of Sky"]],
	&"jarred_gale": [["mines", "Little Squalls"], ["wall", "Gale Force"], ["bloom", "Burst Jar"]],
	&"thunder_ram": [["leap", "Butt"], ["lines", "Forked Horns"], ["volley", "Hailstones"]],
	&"the_bolt":
	[["leap", "Ground Strike"], ["sweep", "Chain Lightning"], ["bloom", "Ball Lightning"]],
	&"unrisen_moon": [["wall", "Spring Tide"], ["bloom", "Craters"], ["leap", "Moonrise"]],
	&"star_heron": [["leap", "Strike"], ["lines", "Join the Stars"], ["mines", "Minnows"]],
	&"late_comet": [["sweep", "Streaming Tail"], ["volley", "Running Late"], ["leap", "Impact"]],
	&"hundredth_night":
	[["bloom", "A Hundred Stars"], ["wall", "The Gate Shuts"], ["sweep", "Shooting Stars"]],
	&"number_nine": [["leap", "Move House"], ["volley", "Shed the Roof"], ["wall", "Garden Fence"]],
	&"the_thunderhead":
	[["lines", "Forked Lightning"], ["bloom", "Cloudburst"], ["mines", "Static"]],
	&"runaway_kite": [["sweep", "Trailing Tail"], ["leap", "Swoop"], ["volley", "Streamers"]],
	&"the_long_wind":
	[["sweep", "Turn of the Weather"], ["bloom", "Everything It Took"], ["wall", "Squall Line"]],
	&"the_iris": [["lines", "Stare"], ["volley", "Blink"], ["bloom", "Dilate"]],
	&"old_grudge":
	[["leap", "Hold It Against You"], ["wall", "Bad Blood"], ["mines", "Old Wounds"]],
	&"the_forgotten":
	[["sweep", "Wipe Clean"], ["mines", "Blank Spots"], ["leap", "Slip the Mind"]],
	&"the_last_thought":
	[["wall", "Train of Thought"], ["bloom", "Brainstorm"], ["lines", "Flash of Insight"]],
	&"the_valve": [["lines", "Leaflets"], ["sweep", "Swing Open"], ["wall", "Backflow"]],
	&"the_murmur": [["volley", "Hearsay"], ["leap", "Skip"], ["mines", "Missed Beats"]],
	&"clot_king": [["bloom", "Coagulate"], ["mines", "Clotting"], ["leap", "Embolism"]],
	&"the_stowaway":
	[["sweep", "Heartstring Pull"], ["bloom", "Falling Stars"], ["wall", "Systole"]],
}

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Tunes every boss in SIGNATURES and saves it.
func apply() -> void:
	for id: StringName in SIGNATURES:
		var path: String = "res://data/enemies/%s.tres" % id
		var boss: BossData = load(path)
		tune(boss, SIGNATURES[id], id in RAIDS)
		_builder.call(&"_save", boss, path)


## Applies the rhythm and the three `signatures` to `boss` (not saved).
func tune(boss: BossData, signatures: Array, raid: bool) -> void:
	var pauses: PackedFloat32Array = []
	for pause: float in boss.phase_cooldowns:
		pauses.append(maxf(MIN_PAUSE, pause * QUICKER))
	boss.phase_cooldowns = pauses
	boss.stats.attack = maxi(boss.stats.attack, attack_at(boss.level))
	boss.hit_scale = hit_scale_at(boss.level)
	boss.armor_share = ARMOR_SHARE
	boss.combo = RAID_COMBO if raid and boss.level >= RAID_FROM else COMBO
	boss.strafe = STRAFE
	boss.last_stand_below = LAST_STAND
	boss.last_stand_haste = LAST_STAND_HASTE
	var lists: Array[PackedStringArray] = []
	for phase: int in boss.phase_count():
		var attacks: PackedStringArray = boss.attacks_for(phase).duplicate()
		# The last phase has them all, however few phases it has.
		var known: int = phase + 1 if phase < boss.phase_count() - 1 else signatures.size()
		for i: int in mini(known, signatures.size()):
			# Spread through the list, so no two signatures come back to back.
			var at: int = mini(attacks.size(), 1 + i * 2)
			attacks.insert(at, signatures[i][0])
		lists.append(attacks)
	boss.phase_attacks = lists
	for row: Array in signatures:
		var kind: StringName = StringName(row[0])
		var shots: BulletPattern = _signature(boss, kind)
		shots.resource_path = ""
		boss.extra_patterns[kind] = _builder.call(
			&"_save", shots, "res://data/patterns/sig_%s_%s.tres" % [boss.id, kind]
		)
		boss.casts[kind] = _cast(boss.id, kind, row[1])


## A boss's `hit_scale` at `level`.
static func hit_scale_at(level: int) -> float:
	var share: float = clampf(float(level) / HIT_SCALE_FULL, 0.0, 1.0)
	return lerpf(HIT_SCALE_LOW, 1.0, share)


## A boss's attack stat at `level`.
static func attack_at(level: int) -> int:
	return roundi(level * ATTACK_PER_LEVEL)


## How hard a signature hits and how thick it is, from the boss's own shots and level.
func _signature(boss: BossData, kind: StringName) -> BulletPattern:
	var own: BulletPattern = boss.fan_pattern
	var shots: BulletPattern = BulletPattern.new()
	shots.look = own.look
	shots.damage = own.damage
	shots.knockback = own.knockback
	shots.windup = 0.0
	shots.lifetime = 3.2
	# The heavy ones can't be cut by a swing: melee heroes dodge them too.
	shots.sturdy = kind in STURDY
	var speed: float = own.speed
	var thick: float = clampf(0.55 + boss.level / 40.0, 0.6, 1.3)
	var side: float = 1.0 if hash(boss.id) % 2 == 0 else -1.0
	match kind:
		&"wall":
			shots.count = roundi(26 * thick)
			shots.spread_degrees = 360.0
			shots.gap_degrees = 52.0
			shots.gap_drift_degrees = 28.0 * side
			shots.waves = 4
			shots.wave_delay = 0.55
			shots.speed = speed * 0.62
		&"volley":
			shots.count = 3
			shots.spread_degrees = 14.0
			shots.waves = roundi(7 * thick)
			shots.wave_delay = 0.17
			shots.aim_each_wave = true
			shots.speed = speed * 1.25
			shots.damage = ceili(own.damage * 0.8)
		&"sweep":
			shots.count = 2
			shots.spread_degrees = 10.0
			shots.waves = roundi(24 * thick)
			shots.wave_delay = 0.06
			shots.aim_offset_degrees = -60.0 * side
			shots.rotation_per_wave_degrees = 120.0 * side / shots.waves
			shots.speed = speed * 1.1
			shots.damage = ceili(own.damage * 0.7)
		&"bloom":
			shots.count = roundi(3 + 2 * thick)
			shots.spread_degrees = 70.0
			shots.waves = 2
			shots.wave_delay = 0.5
			shots.speed = speed * 0.55
			shots.lifetime = 0.95
			shots.burst_count = roundi(8 * thick)
			shots.burst_speed = speed * 0.6
		&"mines":
			shots.count = roundi(12 * thick)
			shots.spread_degrees = 360.0
			shots.waves = 2
			shots.wave_delay = 0.3
			shots.rotation_per_wave_degrees = 15.0
			shots.speed = speed * 0.9
			shots.accel = -speed * 1.5
			shots.retarget_after = 1.3
			shots.retarget_speed = speed * 1.1
			shots.lifetime = 4.2
			shots.damage = ceili(own.damage * 0.8)
		&"lines":
			shots.count = roundi(5 * thick)
			shots.spread_degrees = 60.0
			shots.layers = 4
			shots.layer_speed = 0.78
			shots.waves = 2
			shots.wave_delay = 0.45
			shots.speed = speed * 1.2
			shots.damage = ceili(own.damage * 0.8)
		&"leap":  # what flies out where it lands
			shots.count = roundi(14 * thick)
			shots.spread_degrees = 360.0
			shots.layers = 2
			shots.layer_speed = 0.7
			shots.speed = speed * 0.7
	return shots


func _cast(boss: StringName, kind: StringName, title: String) -> SpellData:
	var spell: SpellData = SpellData.new()
	spell.id = StringName("%s_%s" % [boss, kind])
	spell.display_name = title
	spell.kind = SpellData.Kind.SPECIAL
	spell.cast_time = CAST_TIME
	spell.interruptible = false
	return spell
