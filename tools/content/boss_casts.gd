extends RefCounted
## The bosses' attacks with a cast bar, for enemy_spells.gd (moved here to keep that file
## short).

## Boss id -> its attacks with a cast bar: [attack, name, cast seconds, breakable].
const BOSS_CASTS: Dictionary[StringName, Array] = {
	&"gnawjaw": [["slam", "Ground Crush", 0.9, false]],
	&"rootknot": [["ring", "Thorn Chorus", 1.3, true], ["spiral", "Strangling Bloom", 1.5, true]],
	&"overburden": [["hazard", "Cave-In", 1.4, true], ["slam", "Timber Fall", 0.95, false]],
	&"threadmother": [["hazard", "Web Weaving", 1.3, true], ["summon", "Brood Call", 1.5, true]],
	&"lantern_eater":
	[["ring", "Swallowed Light", 1.3, true], ["spiral", "Dark Between", 1.5, true]],
	&"drowned_bellringer":
	[["ring", "Drowned Toll", 1.4, true], ["slam", "Anvil Swing", 0.9, false]],
	&"pale_regent":
	[
		["ring", "Lamps Out", 1.4, true],
		["spiral", "Pale Decree", 1.6, true],
		["slam", "Scepter Fall", 0.8, false]
	],
	&"cinder_maw": [["ring", "Molten Breath", 1.3, true], ["spiral", "Cinder Coil", 1.5, true]],
	&"ashen_vow": [["slam", "Oathbreaker", 0.7, false]],
	&"marrow_choir": [["ring", "Bone Chord", 1.3, true], ["spiral", "Marrow Canon", 1.6, true]],
	&"hollow_warden":
	[
		["spiral", "Hollow Litany", 1.5, true],
		["summon", "Wake the Ashbound", 1.6, true],
		["slam", "Warden's Weight", 0.8, false]
	],
	&"brassback": [["slam", "Shell Drop", 0.85, false]],
	&"lotus_matron":
	[
		["ring", "Lotus Hymn", 1.3, true],
		["spiral", "Pollen Whirl", 1.5, true],
		["summon", "Spawning Song", 1.5, true]
	],
	&"cupbearer":
	[
		["ring", "Overflow", 1.4, true],
		["hazard", "The Long Pour", 1.5, true],
		["slam", "Full Jar", 0.85, false]
	],
	&"sunroller": [["slam", "Sunfall", 0.8, false]],
	&"glasswright": [["ring", "Shatterlight", 1.3, true], ["spiral", "Molten Thread", 1.5, true]],
	&"wrapped_captain": [["slam", "Last Watch", 0.7, false]],
	&"king_of_hours":
	[
		["ring", "Twelve Strokes", 1.4, true],
		["spiral", "The Hands Turn", 1.6, true],
		["hazard", "Running Out", 1.5, true],
		["slam", "Midnight", 0.85, false]
	],
	&"clapperclaw": [["slam", "Tenor Drop", 0.85, false]],
	&"drowned_organist":
	[
		["ring", "Full Organ", 1.3, true],
		["spiral", "Drowned Fugue", 1.5, true],
		["hazard", "Pedal Point", 1.4, true]
	],
	&"thirteenth_bell":
	[
		["ring", "The Thirteenth Stroke", 1.4, true],
		["hazard", "Ring Them Down", 1.5, true],
		["slam", "Dead Weight", 0.85, false]
	],
	&"long_moray": [["slam", "Death Roll", 0.75, false]],
	&"maiden_prow":
	[
		["spiral", "Song of Landfall", 1.6, true],
		["hazard", "Come Closer", 1.4, true],
		["slam", "Bow Wave", 0.85, false]
	],
	&"ninth_mate": [["slam", "Anchor Away", 0.75, false], ["hazard", "Clear the Deck", 1.2, false]],
	&"old_hunger":
	[
		["spiral", "The Lantern Turns", 1.6, true],
		["hazard", "It Comes Back Up", 1.5, true],
		["slam", "Swallow", 0.85, false]
	],
	&"waxwright":
	[
		["hazard", "The Long Pour", 1.4, true],
		["ring", "All Candles Lit", 1.3, true],
		["spiral", "Guttering", 1.5, true],
		["slam", "Seal of the House", 0.85, false]
	],
	&"sugarpaw": [["slam", "Pot Lid", 0.8, false]],
	&"humming_queen":
	[
		["spiral", "The Hum", 1.6, true],
		["ring", "Court Is Called", 1.4, true],
		["hazard", "Let It Run", 1.4, true],
		["slam", "Curtsy", 0.8, false]
	],
	&"lockkeeper": [["slam", "Lockdown", 0.8, false], ["hazard", "Trip the Wards", 1.2, false]],
	&"mother_static":
	[
		["ring", "Discharge", 1.3, true],
		["spiral", "Dynamo", 1.5, true],
		["hazard", "Wet Floor", 1.4, true],
		["slam", "Belly Flop", 0.85, false]
	],
	&"twice_struck":
	[
		["spiral", "Third Strike", 1.5, true],
		["hazard", "Call It Down", 1.2, true],
		["slam", "Ground Wire", 0.75, false]
	],
	&"old_bellows": [["slam", "Stamp", 0.8, false], ["hazard", "Banked Coals", 1.2, false]],
	&"sister_vitrine":
	[
		["ring", "Rose Window", 1.4, true],
		["spiral", "Drawn Thread", 1.5, true],
		["hazard", "Wet Glaze", 1.4, true],
		["slam", "Mind the Glass", 0.8, false]
	],
	&"twelfth_attempt": [["slam", "Press Mold", 0.85, false]],
	&"caught_noon":
	[
		["spiral", "The Longest Day", 1.6, true],
		["ring", "High Noon", 1.4, true],
		["hazard", "Boil the Sand", 1.5, true],
		["slam", "Zenith", 0.9, false]
	],
	&"taproot":
	[
		["spiral", "The Eye Opens", 1.6, true],
		["ring", "A Thousand Storms", 1.4, true],
		["hazard", "Upheaval", 1.5, true],
		["slam", "Take Root", 0.9, false]
	],
	&"sergeant_tally":
	[
		["ring", "Present Arms", 1.2, true],
		["summon", "Roll Call", 1.5, true],
		["slam", "Halt", 0.75, false]
	],
	&"both_sides":
	[
		["ring", "Rally to Me", 1.4, true],
		["spiral", "Come Undone", 1.5, true],
		["hazard", "No Quarter", 1.4, true],
		["slam", "Plant the Flag", 0.8, false]
	],
	&"unburied_war":
	[
		["ring", "The Long Drum", 1.5, true],
		["spiral", "Every Name", 1.6, true],
		["hazard", "Up, and at Them", 1.5, true],
		["slam", "Last Push", 0.85, false]
	],
	&"master_sippet":
	[
		["spiral", "Refill", 1.5, true],
		["hazard", "Spillage", 1.4, true],
		["slam", "Bottoms Up", 0.85, false]
	],
	&"herald_of_nobody":
	[
		["ring", "Hear Ye", 1.3, true],
		["spiral", "The Full Title", 1.6, true],
		["summon", "Be Seated", 1.5, true]
	],
	&"family_portrait":
	[
		["ring", "Hold Still", 1.4, true],
		["hazard", "Wet Paint", 1.5, true],
		["slam", "Out of Frame", 0.9, false]
	],
	&"nobody_first":
	[
		["ring", "Coronation", 1.4, true],
		["spiral", "All Rise", 1.6, true],
		["hazard", "Kneel", 1.4, true],
		["slam", "The Weight of It", 0.85, false]
	],
	&"skipper_below":
	[
		["ring", "Hard About", 1.4, true],
		["spiral", "Carry On", 1.6, true],
		["summon", "All Hands", 1.5, true],
		["slam", "Drop Anchor", 0.85, false]
	],
	&"got_away":
	[
		["ring", "This Big", 1.3, true],
		["hazard", "Old Hooks", 1.4, true],
		["slam", "Belly Flop", 0.8, false]
	],
	&"slow_breather":
	[
		["ring", "And Out", 1.5, true],
		["spiral", "In", 1.6, true],
		["hazard", "Ice Teeth", 1.4, true],
		["slam", "Turn Over", 0.9, false]
	],
	&"white_hound": [["ring", "Howl", 1.3, true], ["slam", "Pounce", 0.75, false]],
	&"kind_host":
	[
		["spiral", "One More Cup", 1.6, true],
		["hazard", "Mind, It's Hot", 1.4, true],
		["slam", "See to the Fire", 0.85, false]
	],
	&"quarter_to_spring":
	[
		["ring", "Strike Twelve", 1.4, true],
		["spiral", "Lost Time", 1.6, true],
		["hazard", "Loose Seconds", 1.4, true],
		["slam", "The Weights Drop", 0.85, false]
	],
	&"winter_guest":
	[
		["spiral", "Whiteout", 1.6, true],
		["ring", "The Long Night", 1.4, true],
		["hazard", "Frost on the Glass", 1.4, true],
		["summon", "Ring for the Staff", 1.5, true],
		["slam", "I'll Stay", 0.9, false]
	],
	&"old_clinker":
	[
		["ring", "Blowback", 1.4, true],
		["hazard", "Rake the Fires", 1.4, true],
		["slam", "Shut the Door", 0.85, false]
	],
	&"madame_encore":
	[
		["spiral", "The Long Note", 1.6, true],
		["ring", "Everybody, Now", 1.4, true],
		["hazard", "Not a Dry Eye", 1.4, true],
		["slam", "Take a Bow", 0.8, false]
	],
	&"captain_who_stayed":
	[
		["spiral", "Hard Over", 1.6, true],
		["ring", "Women and Children", 1.4, true],
		["hazard", "A Little Water", 1.4, true],
		["summon", "All Hands", 1.5, true],
		["slam", "She Cannot Sink", 0.9, false]
	],
	&"the_stopper": [["ring", "Plop", 1.4, true], ["slam", "Plug the Hole", 0.9, false]],
	&"mother_limescale":
	[
		["spiral", "On the Boil", 1.6, true],
		["ring", "Boil Over", 1.4, true],
		["hazard", "Furring Up", 1.4, true],
		["slam", "Drop by Drop", 0.85, false]
	],
	&"the_tangle":
	[
		["ring", "Shake It Out", 1.3, true],
		["hazard", "Slow to Drain", 1.4, true],
		["summon", "Something Surfaces", 1.5, true],
		["slam", "Hold On", 0.8, false]
	],
	&"long_thirst":
	[
		["spiral", "Down the Hole", 1.7, true],
		["ring", "Undertow", 1.4, true],
		["hazard", "The Floor Drinks", 1.4, true],
		["summon", "Turn the Taps", 1.5, true],
		["slam", "Cupped Hands", 0.9, false]
	],
	&"dame_dustwing":
	[
		["ring", "Shake the Dust", 1.4, true],
		["spiral", "Round the Lamp", 1.6, true],
		["hazard", "Sleeping Dust", 1.4, true],
		["summon", "Lay", 1.5, true]
	],
	&"candle_thief":
	[
		["ring", "Turn Out the Coat", 1.3, true],
		["hazard", "Drip", 1.3, true],
		["slam", "Snuff", 0.8, false]
	],
	&"the_unhatched":
	[
		["ring", "Pulse", 1.5, true],
		["spiral", "Corona", 1.6, true],
		["hazard", "First Warmth", 1.4, true],
		["summon", "Siblings", 1.5, true],
		["slam", "Turn Over", 0.9, false]
	],
	&"the_gaffer":
	[
		["ring", "Blow a Bubble", 1.4, true],
		["spiral", "Spin the Pipe", 1.6, true],
		["hazard", "Pour", 1.4, true],
		["slam", "Marver", 0.85, false]
	],
	&"lady_facet":
	[
		["ring", "Halo", 1.4, true],
		["spiral", "Spectrum", 1.6, true],
		["hazard", "Caught Light", 1.3, true]
	],
	&"the_last_spark":
	[
		["ring", "Shake Off", 1.2, true],
		["hazard", "Live Coals", 1.3, true],
		["summon", "Kindling", 1.4, true],
		["slam", "Pounce", 0.75, false]
	],
	&"high_noon":
	[
		["ring", "Flare", 1.5, true],
		["spiral", "The Wheel Turns", 1.6, true],
		["hazard", "Sunspots", 1.4, true],
		["summon", "Embers Fall", 1.5, true],
		["slam", "Midday", 0.9, false]
	],
	&"the_shutter":
	[
		["ring", "Open the Slats", 1.4, true],
		["spiral", "Turn the Light", 1.6, true],
		["hazard", "Spill the Oil", 1.4, true],
		["slam", "Slam Shut", 0.85, false]
	],
	&"night_watch":
	[
		["ring", "The Bell", 1.4, true],
		["spiral", "Rounds", 1.6, true],
		["hazard", "Who Goes There", 1.3, true]
	],
	&"the_unlit":
	[
		["ring", "Every Eye Opens", 1.2, true],
		["hazard", "Pool", 1.3, true],
		["summon", "Shed", 1.4, true],
		["slam", "Fall In", 0.75, false]
	],
	&"last_flame":
	[
		["ring", "Flare Up", 1.5, true],
		["spiral", "The Lamp Turns", 1.6, true],
		["hazard", "Drip", 1.4, true],
		["summon", "Let In the Dark", 1.5, true],
		["slam", "Gutter", 0.9, false]
	],
	&"mother_press":
	[
		["ring", "Stamp", 1.4, true],
		["spiral", "Flywheel", 1.6, true],
		["hazard", "Oil the Bed", 1.4, true],
		["slam", "Come Down", 0.9, false]
	],
	&"the_timekeeper":
	[
		["ring", "On the Hour", 1.4, true],
		["spiral", "Overtime", 1.6, true],
		["hazard", "Late Stamp", 1.3, true]
	],
	&"the_prototype":
	[
		["ring", "Throw a Gear", 1.5, true],
		["spiral", "Let Off Steam", 1.6, true],
		["hazard", "Leak", 1.4, true],
		["summon", "Spare Parts", 1.5, true],
		["slam", "First Step", 0.9, false]
	],
	&"the_bellows":
	[
		["ring", "Exhale", 1.4, true],
		["spiral", "Draught", 1.6, true],
		["hazard", "Rake the Ash", 1.4, true],
		["slam", "Bear Down", 0.85, false]
	],
	&"sister_valve":
	[
		["ring", "Blow Off", 1.4, true],
		["spiral", "Whistle", 1.6, true],
		["hazard", "Let Off Steam", 1.3, true]
	],
	&"flue_wyrm":
	[
		["ring", "Uncoil", 1.2, true],
		["hazard", "Hot Ash", 1.3, true],
		["summon", "Clinker", 1.4, true],
		["slam", "Strike", 0.75, false]
	],
	&"the_mainspring":
	[
		["ring", "Unwind", 1.5, true],
		["spiral", "Wind", 1.6, true],
		["hazard", "Vent", 1.4, true],
		["summon", "Shake Loose", 1.5, true],
		["slam", "Let Go", 0.9, false]
	],
	&"marrow_mother":
	[
		["ring", "Swell", 1.4, true],
		["spiral", "Make Blood", 1.6, true],
		["hazard", "Well Up", 1.4, true],
		["summon", "Bud", 1.4, true],
		["slam", "Settle", 0.85, false]
	],
	&"old_nightmare":
	[
		["ring", "Wake Up Screaming", 1.4, true],
		["spiral", "Whisper", 1.6, true],
		["hazard", "Bad Dream", 1.3, true]
	],
	&"the_long_fall":
	[
		["ring", "Rushing Air", 1.5, true],
		["spiral", "Tumble", 1.6, true],
		["hazard", "Shards of Sky", 1.4, true],
		["slam", "Land", 0.9, false]
	],
	&"number_nine":
	[
		["ring", "Loose Bricks", 1.5, true],
		["spiral", "Empty the Drawers", 1.6, true],
		["hazard", "Spring Cleaning", 1.4, true],
		["slam", "Put Its Foot Down", 0.9, false]
	],
	&"the_thunderhead":
	[
		["ring", "Rolling Thunder", 1.4, true],
		["spiral", "Overflowing Gutters", 1.6, true],
		["hazard", "Strike Twice", 1.4, true],
		["slam", "Thunderclap", 0.85, false]
	],
	&"runaway_kite":
	[
		["ring", "Loop the Loop", 1.4, true],
		["spiral", "Stunts", 1.6, true],
		["hazard", "Updraft", 1.4, true],
		["slam", "Nosedive", 0.8, false]
	],
	&"the_long_wind":
	[
		["ring", "All the Way Round", 1.5, true],
		["spiral", "The Long Way Home", 1.6, true],
		["hazard", "Draughts", 1.4, true],
		["summon", "Lost Umbrellas", 1.4, true],
		["slam", "Slam the Door", 0.9, false]
	],
	&"unrisen_moon":
	[
		["ring", "Tide", 1.5, true],
		["spiral", "Waxing", 1.6, true],
		["hazard", "Cold Light", 1.4, true],
		["slam", "Moonfall", 0.9, false]
	],
	&"star_heron":
	[
		["ring", "Ripples", 1.4, true],
		["spiral", "Wheel of Wings", 1.6, true],
		["hazard", "Still Water", 1.4, true],
		["slam", "Stab", 0.75, false]
	],
	&"late_comet":
	[
		["ring", "Whistle", 1.4, true],
		["spiral", "Tail", 1.6, true],
		["hazard", "Black Ice", 1.4, true],
		["slam", "Brakes", 0.8, false]
	],
	&"hundredth_night":
	[
		["ring", "Nightfall", 1.5, true],
		["spiral", "The Stars Go Round", 1.6, true],
		["hazard", "Pitch Dark", 1.4, true],
		["summon", "Bedtime", 1.4, true],
		["slam", "Lights Out", 0.9, false]
	],
	&"jarred_gale":
	[
		["ring", "Blow Out", 1.4, true],
		["spiral", "Whirlwind", 1.6, true],
		["hazard", "Static", 1.4, true],
		["summon", "Let Out a Breath", 1.4, true],
		["slam", "Thump the Boards", 0.85, false]
	],
	&"thunder_ram":
	[
		["ring", "Thunderclap", 1.4, true],
		["spiral", "Rumble", 1.6, true],
		["hazard", "Gusts", 1.3, true]
	],
	&"the_bolt":
	[
		["ring", "Flash", 1.5, true],
		["spiral", "Arc", 1.6, true],
		["hazard", "Static", 1.4, true],
		["slam", "Strike", 0.9, false]
	],
	&"the_iris":
	[
		["ring", "Flash", 1.4, true],
		["spiral", "Swirl", 1.6, true],
		["hazard", "Glare", 1.4, true],
		["slam", "Shut", 0.85, false]
	],
	&"old_grudge":
	[
		["ring", "Outburst", 1.4, true],
		["spiral", "Mutter", 1.6, true],
		["hazard", "Spite", 1.3, true]
	],
	&"the_forgotten":
	[
		["ring", "Uncoil", 1.2, true],
		["hazard", "Fog", 1.3, true],
		["summon", "Lose Track", 1.4, true],
		["slam", "Strike", 0.75, false]
	],
	&"the_last_thought":
	[
		["ring", "Ring of Thought", 1.5, true],
		["spiral", "Spiral", 1.6, true],
		["hazard", "Well Up", 1.4, true],
		["summon", "Stray", 1.5, true],
		["slam", "Make Up Its Mind", 0.9, false]
	],
	&"the_valve":
	[
		["ring", "Open Wide", 1.4, true],
		["spiral", "Churn", 1.6, true],
		["hazard", "Backflow", 1.4, true],
		["slam", "Slam Shut", 0.85, false]
	],
	&"the_murmur":
	[
		["ring", "Skipped Beat", 1.4, true],
		["spiral", "Wrong Rhythm", 1.6, true],
		["hazard", "Whisper", 1.3, true]
	],
	&"clot_king":
	[
		["ring", "Throw Off", 1.2, true],
		["hazard", "Thicken", 1.3, true],
		["summon", "Shed Clots", 1.4, true],
		["slam", "Block", 0.75, false]
	],
	&"the_stowaway":
	[
		["ring", "Starburst", 1.5, true],
		["spiral", "Wind the Heart", 1.6, true],
		["hazard", "Spill the Sky", 1.4, true],
		["summon", "Clot Up", 1.5, true],
		["slam", "Squeeze", 0.9, false]
	],
}
