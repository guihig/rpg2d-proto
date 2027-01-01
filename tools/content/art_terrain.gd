extends RefCounted
## Blended terrain transitions for tools/build_art.gd ("dual grid" autotiling).
##
## A transition layer sits half a tile up-left of the map. Each of its tiles
## covers the corner between four map cells, and its look depends on which of
## those four cells hold the terrain: 16 cases, one tile each, in one atlas row
## (column = mask: top-left 1, top-right 2, bottom-left 4, bottom-right 8).
## The edge follows a smooth field (corners blended + wrapping noise), so
## neighbouring tiles always meet without seams and edges look organic.
##   rows 12 / 17: rock over floor (cliff face on the south side, soft shadow)
##   rows 13 / 18: cobblestones over earth (loose stones along the edge)
##   rows 14 / 19: grass over earth (tufts, a dark overhang and a soft shadow)
##   row 36: marsh moss over earth (Mirefen's grass; one variant)
##   row 38: ash over earth (Ashen Ridge's ground; grey, ember specks)
##   row 25: grassy plateau, row 40: ashen plateau (the top of the outdoor
##           cliffs: a raised edge that hangs over the face, which is drawn
##           below it from the scenery sheet; one variant each)
##   rows 86 / 91: sand (the Amberlands' ground), row 87: red earth, row 88: oasis
##           grass, rows 89 and 90: sandy and red plateaus
##   rows 132 / 137: turf (the Skerrows' ground), rows 133 and 134: heath and shingle,
##           rows 135 and 136: their plateaus
##   rows 200 / 205: jungle (the Greenmaw's ground), rows 201-203: bloom moss, leaf mould
##           and thunder moss, rows 204 and 206-208: their plateaus
##   rows 256 / 261: auburn meadow (the Russet Marches' ground), rows 257-259: stubble,
##           crow soil and crimson turf, rows 260 and 262-264: their plateaus
##   rows 304 / 309: snow (the Rimelands' ground), rows 305-307: lake ice, the Stair's
##           packed snow and storm frost, rows 308 and 310-312: their plateaus
##   rows 344 / 349: coral sand (the Undertide's ground), rows 345-347: pearl sand, wreck
##           silt and ooze, rows 348 and 350-352: their plateaus
##   rows 392 / 397: black sand (the Duskmere's ground), rows 393-395: moth moss, glass
##           dust and hush grass, rows 396 and 398-400: their plateaus
##   rows 460 / 465: verdigris (the Brass Reach's ground), rows 461-463: soot, rust dust
##           and clinker, rows 464 and 466-468: their plateaus
##   rows 100-101 / 105-106: rock and cobbles of the Sunken Cistern, 102-103 /
##           107-108: of the Hourglass Tombs, row 104: their plain tiles (THEMES);
##   rows 152-153 / 157-158: of the Drowned Belfry, 154-155 / 159-160: of the
##           Gullet, row 156: their plain tiles;
##   rows 216-217 / 221-222: of the Honeyed Door, 218-219 / 223-224: of the
##           Rootvault, row 220: their plain tiles;
##   rows 280-281 / 285-286: of the Muster Barrow, 282-283 / 287-288: of the
##           Crownless Hall, row 284: their plain tiles;
##   rows 320-321 / 325-326: of the Breathing Hole, 322-323 / 327-328: of the Long
##           Winter, row 324: their plain tiles;
##   rows 368-369 / 373-374: of the Unsinkable, 370-371 / 375-376: of the Drain,
##           row 372: their plain tiles;
##   rows 408-409 / 413-414: of the Chrysalis, 410-411 / 415-416: of Noonfall,
##           row 412: their plain tiles;
##   rows 440-441 / 445-446: of the Last Lantern, 442-443 / 447-448: of the Assembly,
##           row 444: their plain tiles;
##   rows 487-488 / 492-493: of the Firebox, row 491: its plain tiles;
##   rows 489-490 / 494-495: of the Marrow Well, row 491 from column 8: its plain tiles;
##   rows 273-274 / 278-279: of Behind the Eye, row 275: its plain tiles;
##   rows 487-488 / 492-493 from column 16: of the Stormloft, row 491 from column 16: its
##           plain tiles;
##   rows 489-490 / 494-495 from column 16: of the Hundred Nights, row 491 from column 24: its
##           plain tiles;
##   rows 216-217 / 221-222 from column 16: of the Eye of the Storm, row 220 from column 16:
##           its plain tiles;
##   rows 240 / 245: of the Kiln (cobbles 241 / 246), row 244: its plain tiles
## Each terrain has two variants (VARIANT_OFFSET rows apart) with different
## noise. The noise fades out near tile borders, so any variant meets any other
## without a seam and the painter can mix them freely.
## The map generators place these with tools/content/terrain_painter.gd.

const TILE: int = 16
const ROCK_ROW: int = 12
const COBBLE_ROW: int = 13
const GRASS_ROW: int = 14
const VARIANT_OFFSET: int = 5
const VARIANTS: int = 2
const PLATEAU_ROW: int = 25
const MOSS_ROW: int = 36
const ASH_ROW: int = 38
const ASH_PLATEAU_ROW: int = 40
## Outdoor ground keys, dark to light, from assets/_source/scenery.gpl.
const GRASS: Array[String] = ["grass0", "grass1", "grass2", "grass3", "grass4"]
const MOSS: Array[String] = ["moss0", "moss1", "moss2", "moss3", "moss4"]
const ASH: Array[String] = ["ash0", "ash1", "ash2", "ash3", "ash4"]
const SAND_ROW: int = 86
const RED_ROW: int = 87
const OASIS_ROW: int = 88
const SAND_PLATEAU_ROW: int = 89
const RED_PLATEAU_ROW: int = 90
const SAND: Array[String] = ["sand0", "sand1", "sand2", "sand3", "sand4"]
const TURF_ROW: int = 132
const HEATH_ROW: int = 133
const SHINGLE_ROW: int = 134
const TURF_PLATEAU_ROW: int = 135
const SHINGLE_PLATEAU_ROW: int = 136
const TURF: Array[String] = ["turf0", "turf1", "turf2", "turf3", "turf4"]
const HEATH: Array[String] = ["heath0", "heath1", "heath2", "heath3", "heath4"]
const SHINGLE: Array[String] = ["shingle0", "shingle1", "shingle2", "shingle3", "shingle4"]
const JUNGLE_ROW: int = 200
const BLOOM_ROW: int = 201
const MOULD_ROW: int = 202
const THUNDER_ROW: int = 203
const JUNGLE_PLATEAU_ROW: int = 204
const THUNDER_PLATEAU_ROW: int = 206
const BLOOM_PLATEAU_ROW: int = 207
const MOULD_PLATEAU_ROW: int = 208
const JUNGLE: Array[String] = ["jungle0", "jungle1", "jungle2", "jungle3", "jungle4"]
const BLOOM: Array[String] = ["bloom0", "bloom1", "bloom2", "bloom3", "bloom4"]
const MOULD: Array[String] = ["mould0", "mould1", "mould2", "mould3", "mould4"]
const THUNDER: Array[String] = ["thunder0", "thunder1", "thunder2", "thunder3", "thunder4"]
const SNOW_ROW: int = 304
const LAKEICE_ROW: int = 305
const STAIRSNOW_ROW: int = 306
const STORMFROST_ROW: int = 307
const SNOW_PLATEAU_ROW: int = 308
const LAKEICE_PLATEAU_ROW: int = 310
const STAIRSNOW_PLATEAU_ROW: int = 311
const STORMFROST_PLATEAU_ROW: int = 312
const SNOW: Array[String] = ["snow0", "snow1", "snow2", "snow3", "snow4"]
const LAKEICE: Array[String] = ["lakeice0", "lakeice1", "lakeice2", "lakeice3", "lakeice4"]
const STAIRSNOW: Array[String] = [
	"stairsnow0", "stairsnow1", "stairsnow2", "stairsnow3", "stairsnow4"
]
const STORMFROST: Array[String] = [
	"stormfrost0", "stormfrost1", "stormfrost2", "stormfrost3", "stormfrost4"
]
const CORALSAND_ROW: int = 344
const PEARLSAND_ROW: int = 345
const WRECKSILT_ROW: int = 346
const OOZE_ROW: int = 347
const CORALSAND_PLATEAU_ROW: int = 348
const PEARLSAND_PLATEAU_ROW: int = 350
const WRECKSILT_PLATEAU_ROW: int = 351
const OOZE_PLATEAU_ROW: int = 352
const CORALSAND: Array[String] = [
	"coralsand0", "coralsand1", "coralsand2", "coralsand3", "coralsand4"
]
const PEARLSAND: Array[String] = [
	"pearlsand0", "pearlsand1", "pearlsand2", "pearlsand3", "pearlsand4"
]
const WRECKSILT: Array[String] = [
	"wrecksilt0", "wrecksilt1", "wrecksilt2", "wrecksilt3", "wrecksilt4"
]
const OOZE: Array[String] = ["ooze0", "ooze1", "ooze2", "ooze3", "ooze4"]
const BLACKSAND_ROW: int = 392
const MOTHMOSS_ROW: int = 393
const GLASSDUST_ROW: int = 394
const HUSHGRASS_ROW: int = 395
const BLACKSAND_PLATEAU_ROW: int = 396
const MOTHMOSS_PLATEAU_ROW: int = 398
const GLASSDUST_PLATEAU_ROW: int = 399
const HUSHGRASS_PLATEAU_ROW: int = 400
const VERDIGRIS_ROW: int = 460
const SOOT_ROW: int = 461
const RUSTDUST_ROW: int = 462
const CLINKER_ROW: int = 463
const VERDIGRIS_PLATEAU_ROW: int = 464
const SOOT_PLATEAU_ROW: int = 466
const RUSTDUST_PLATEAU_ROW: int = 467
const CLINKER_PLATEAU_ROW: int = 468
const FELLGRASS_ROW: int = 504
const MARROW_ROW: int = 505
const BONEDUST_ROW: int = 506
const VEINRED_ROW: int = 507
const FELLGRASS_PLATEAU_ROW: int = 508
const MARROW_PLATEAU_ROW: int = 510
const BONEDUST_PLATEAU_ROW: int = 511
const VEINRED_PLATEAU_ROW: int = 184
const CLOUDMOSS_ROW: int = 389
const CLOUDMOSS_PLATEAU_ROW: int = 390
const STORMSLATE_ROW: int = 391
const STORMSLATE_PLATEAU_ROW: int = 303
const GILDGRASS_ROW: int = 407
const FELLGRASS: Array[String] = [
	"fellgrass0", "fellgrass1", "fellgrass2", "fellgrass3", "fellgrass4"
]
const MARROW: Array[String] = ["marrow0", "marrow1", "marrow2", "marrow3", "marrow4"]
const BONEDUST: Array[String] = ["bonedust0", "bonedust1", "bonedust2", "bonedust3", "bonedust4"]
const VEINRED: Array[String] = ["veinred0", "veinred1", "veinred2", "veinred3", "veinred4"]
const CLOUDMOSS: Array[String] = [
	"cloudmoss0", "cloudmoss1", "cloudmoss2", "cloudmoss3", "cloudmoss4"
]
const STORMSLATE: Array[String] = [
	"stormslate0", "stormslate1", "stormslate2", "stormslate3", "stormslate4"
]
const GILDGRASS: Array[String] = [
	"gildgrass0", "gildgrass1", "gildgrass2", "gildgrass3", "gildgrass4"
]
const VERDIGRIS: Array[String] = [
	"verdigris0", "verdigris1", "verdigris2", "verdigris3", "verdigris4"
]
const SOOT: Array[String] = ["soot0", "soot1", "soot2", "soot3", "soot4"]
const RUSTDUST: Array[String] = ["rustdust0", "rustdust1", "rustdust2", "rustdust3", "rustdust4"]
const CLINKER: Array[String] = ["clinker0", "clinker1", "clinker2", "clinker3", "clinker4"]
const BLACKSAND: Array[String] = [
	"blacksand0", "blacksand1", "blacksand2", "blacksand3", "blacksand4"
]
const MOTHMOSS: Array[String] = ["mothmoss0", "mothmoss1", "mothmoss2", "mothmoss3", "mothmoss4"]
const GLASSDUST: Array[String] = [
	"glassdust0", "glassdust1", "glassdust2", "glassdust3", "glassdust4"
]
const HUSHGRASS: Array[String] = [
	"hushgrass0", "hushgrass1", "hushgrass2", "hushgrass3", "hushgrass4"
]
const AUBURN_ROW: int = 256
const STUBBLE_ROW: int = 257
const CROWSOIL_ROW: int = 258
const CRIMSON_ROW: int = 259
const AUBURN_PLATEAU_ROW: int = 260
const STUBBLE_PLATEAU_ROW: int = 262
const CROWSOIL_PLATEAU_ROW: int = 263
const CRIMSON_PLATEAU_ROW: int = 264
const AUBURN: Array[String] = ["auburn0", "auburn1", "auburn2", "auburn3", "auburn4"]
const STUBBLE: Array[String] = ["stubble0", "stubble1", "stubble2", "stubble3", "stubble4"]
const CROWSOIL: Array[String] = ["crowsoil0", "crowsoil1", "crowsoil2", "crowsoil3", "crowsoil4"]
const CRIMSON: Array[String] = [
	"crimsonturf0", "crimsonturf1", "crimsonturf2", "crimsonturf3", "crimsonturf4"
]
const RED: Array[String] = ["redearth0", "redearth1", "redearth2", "redearth3", "redearth4"]
const OASIS: Array[String] = ["oasis0", "oasis1", "oasis2", "oasis3", "oasis4"]
## Grounds without blades: the wind draws ripples in them.
const BARE: Array[Array] = [
	SAND,
	RED,
	SHINGLE,
	SNOW,
	LAKEICE,
	STAIRSNOW,
	STORMFROST,
	CORALSAND,
	PEARLSAND,
	WRECKSILT,
	OOZE,
	BLACKSAND,
	GLASSDUST,
	SOOT,
	RUSTDUST,
	CLINKER,
	BONEDUST,
	STORMSLATE
]
const CLIFF: int = 8
## Dungeons with stone of their own: the cave's rock, cobbles and floor in the ramp
## <name>0..9 of scenery.gpl. Name -> [rock row (cobbles below it), cell of the first
## of its plain tiles, and the column its rock starts at if not 0], those being THEME_TILES
## in that order.
const THEMES: Dictionary[String, Array] = {
	"cistern": [100, Vector2i(0, 104)],
	"tomb": [102, Vector2i(8, 104)],
	"belfry": [152, Vector2i(0, 156)],
	"gullet": [154, Vector2i(8, 156)],
	"hive": [216, Vector2i(0, 220)],
	"vault": [218, Vector2i(8, 220)],
	"kiln": [240, Vector2i(0, 244)],
	"barrow": [280, Vector2i(0, 284)],
	"hall": [282, Vector2i(8, 284)],
	"breath": [320, Vector2i(0, 324)],
	"winter": [322, Vector2i(8, 324)],
	"liner": [368, Vector2i(0, 372)],
	"drain": [370, Vector2i(8, 372)],
	"chrysalis": [408, Vector2i(0, 412)],
	"noonfall": [410, Vector2i(8, 412)],
	"lantern": [440, Vector2i(0, 444)],
	"assembly": [442, Vector2i(8, 444)],
	"firebox": [487, Vector2i(0, 491)],
	"well": [489, Vector2i(8, 491)],
	"eye": [273, Vector2i(0, 275)],
	"loft": [487, Vector2i(16, 491), 16],
	"nights": [489, Vector2i(24, 491), 16],
	"gyre": [216, Vector2i(16, 220), 16],
}
## The built places: their carpets' ramp (they have carpets for cobbles).
const RUGS: Dictionary[String, String] = {"hall": "carpet", "winter": "runner", "liner": "stairrug"}
const THEME_TILES: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 4), Vector2i(1, 4)
]
## The keys the cave's tiles use, in the order of a theme's ramp.
const THEME_KEYS: String = "K123457890"

var _b: Object
var _salt: int = 0


func _init(builder: Object) -> void:
	_b = builder


func paint() -> void:
	for variant: int in VARIANTS:
		_salt = variant * 100
		var shift: int = variant * VARIANT_OFFSET
		for mask: int in 16:
			_rock(Vector2i(mask, ROCK_ROW + shift), mask)
			_cobble(mask, shift)
			_grass(mask, GRASS_ROW + shift, GRASS)
			_grass(mask, SAND_ROW + shift, SAND)
			_grass(mask, TURF_ROW + shift, TURF)
			_grass(mask, JUNGLE_ROW + shift, JUNGLE)
			_grass(mask, AUBURN_ROW + shift, AUBURN)
			_grass(mask, SNOW_ROW + shift, SNOW)
			_grass(mask, CORALSAND_ROW + shift, CORALSAND)
			_grass(mask, BLACKSAND_ROW + shift, BLACKSAND)
			_grass(mask, VERDIGRIS_ROW + shift, VERDIGRIS)
			_grass(mask, FELLGRASS_ROW + shift, FELLGRASS)
	_salt = 0
	for mask: int in 16:
		_plateau(Vector2i(mask, PLATEAU_ROW), mask, GRASS)
		_plateau(Vector2i(mask, ASH_PLATEAU_ROW), mask, ASH)
		_grass(mask, MOSS_ROW, MOSS)
		_grass(mask, ASH_ROW, ASH)
		_plateau(Vector2i(mask, SAND_PLATEAU_ROW), mask, SAND)
		_plateau(Vector2i(mask, RED_PLATEAU_ROW), mask, RED)
		_grass(mask, RED_ROW, RED)
		_grass(mask, OASIS_ROW, OASIS)
		_grass(mask, HEATH_ROW, HEATH)
		_grass(mask, SHINGLE_ROW, SHINGLE)
		_plateau(Vector2i(mask, TURF_PLATEAU_ROW), mask, TURF)
		_plateau(Vector2i(mask, SHINGLE_PLATEAU_ROW), mask, SHINGLE)
		_grass(mask, BLOOM_ROW, BLOOM)
		_grass(mask, MOULD_ROW, MOULD)
		_grass(mask, THUNDER_ROW, THUNDER)
		_plateau(Vector2i(mask, JUNGLE_PLATEAU_ROW), mask, JUNGLE)
		_plateau(Vector2i(mask, THUNDER_PLATEAU_ROW), mask, THUNDER)
		_plateau(Vector2i(mask, BLOOM_PLATEAU_ROW), mask, BLOOM)
		_plateau(Vector2i(mask, MOULD_PLATEAU_ROW), mask, MOULD)
		_grass(mask, LAKEICE_ROW, LAKEICE)
		_grass(mask, STAIRSNOW_ROW, STAIRSNOW)
		_grass(mask, STORMFROST_ROW, STORMFROST)
		_plateau(Vector2i(mask, SNOW_PLATEAU_ROW), mask, SNOW)
		_plateau(Vector2i(mask, LAKEICE_PLATEAU_ROW), mask, LAKEICE)
		_plateau(Vector2i(mask, STAIRSNOW_PLATEAU_ROW), mask, STAIRSNOW)
		_plateau(Vector2i(mask, STORMFROST_PLATEAU_ROW), mask, STORMFROST)
		_grass(mask, PEARLSAND_ROW, PEARLSAND)
		_grass(mask, WRECKSILT_ROW, WRECKSILT)
		_grass(mask, OOZE_ROW, OOZE)
		_plateau(Vector2i(mask, CORALSAND_PLATEAU_ROW), mask, CORALSAND)
		_plateau(Vector2i(mask, PEARLSAND_PLATEAU_ROW), mask, PEARLSAND)
		_plateau(Vector2i(mask, WRECKSILT_PLATEAU_ROW), mask, WRECKSILT)
		_plateau(Vector2i(mask, OOZE_PLATEAU_ROW), mask, OOZE)
		_grass(mask, STUBBLE_ROW, STUBBLE)
		_grass(mask, CROWSOIL_ROW, CROWSOIL)
		_grass(mask, CRIMSON_ROW, CRIMSON)
		_plateau(Vector2i(mask, AUBURN_PLATEAU_ROW), mask, AUBURN)
		_plateau(Vector2i(mask, STUBBLE_PLATEAU_ROW), mask, STUBBLE)
		_plateau(Vector2i(mask, CROWSOIL_PLATEAU_ROW), mask, CROWSOIL)
		_plateau(Vector2i(mask, CRIMSON_PLATEAU_ROW), mask, CRIMSON)
		_grass(mask, MOTHMOSS_ROW, MOTHMOSS)
		_grass(mask, GLASSDUST_ROW, GLASSDUST)
		_grass(mask, HUSHGRASS_ROW, HUSHGRASS)
		_plateau(Vector2i(mask, BLACKSAND_PLATEAU_ROW), mask, BLACKSAND)
		_plateau(Vector2i(mask, MOTHMOSS_PLATEAU_ROW), mask, MOTHMOSS)
		_plateau(Vector2i(mask, GLASSDUST_PLATEAU_ROW), mask, GLASSDUST)
		_plateau(Vector2i(mask, HUSHGRASS_PLATEAU_ROW), mask, HUSHGRASS)
		_grass(mask, SOOT_ROW, SOOT)
		_grass(mask, RUSTDUST_ROW, RUSTDUST)
		_grass(mask, CLINKER_ROW, CLINKER)
		_plateau(Vector2i(mask, VERDIGRIS_PLATEAU_ROW), mask, VERDIGRIS)
		_plateau(Vector2i(mask, SOOT_PLATEAU_ROW), mask, SOOT)
		_plateau(Vector2i(mask, RUSTDUST_PLATEAU_ROW), mask, RUSTDUST)
		_plateau(Vector2i(mask, CLINKER_PLATEAU_ROW), mask, CLINKER)
		_grass(mask, MARROW_ROW, MARROW)
		_grass(mask, BONEDUST_ROW, BONEDUST)
		_grass(mask, VEINRED_ROW, VEINRED)
		_plateau(Vector2i(mask, FELLGRASS_PLATEAU_ROW), mask, FELLGRASS)
		_plateau(Vector2i(mask, MARROW_PLATEAU_ROW), mask, MARROW)
		_plateau(Vector2i(mask, BONEDUST_PLATEAU_ROW), mask, BONEDUST)
		_plateau(Vector2i(mask, VEINRED_PLATEAU_ROW), mask, VEINRED)
		_grass(mask, CLOUDMOSS_ROW, CLOUDMOSS)
		_grass(mask, STORMSLATE_ROW, STORMSLATE)
		_grass(mask, GILDGRASS_ROW, GILDGRASS)
		_plateau(Vector2i(mask, CLOUDMOSS_PLATEAU_ROW), mask, CLOUDMOSS)
		_plateau(Vector2i(mask, STORMSLATE_PLATEAU_ROW), mask, STORMSLATE)
	for theme: String in THEMES:
		_paint_theme(theme)


## The cave's tiles once more, in the colors of `theme`.
func _paint_theme(theme: String) -> void:
	var swap: Dictionary[int, Color] = {}
	for i: int in THEME_KEYS.length():
		var from: Color = _b.call(&"color", THEME_KEYS[i])
		swap[from.to_rgba32()] = _b.call(&"color", "%s%d" % [theme, i])
	var rows: int = THEMES[theme][0]
	var column: int = THEMES[theme][2] if THEMES[theme].size() > 2 else 0
	for variant: int in VARIANTS:
		var shift: int = variant * VARIANT_OFFSET
		for mask: int in 16:
			var rock: Vector2i = Vector2i(column + mask, rows + shift)
			_copy(Vector2i(mask, ROCK_ROW + shift), rock, swap)
			_copy(Vector2i(mask, COBBLE_ROW + shift), rock + Vector2i(0, 1), swap)
	for i: int in THEME_TILES.size():
		_copy(THEME_TILES[i], THEMES[theme][1] + Vector2i(i, 0), swap)
	if RUGS.has(theme):
		_paint_carpets(theme, rows + 1)
	_paint_floor(theme)


## Somebody lives here: a carpet for a road.
func _paint_carpets(theme: String, carpet_row: int) -> void:
	for variant: int in VARIANTS:
		for mask: int in 16:
			_carpet(Vector2i(mask, carpet_row + variant * VARIANT_OFFSET), mask, RUGS[theme])


## Built floors: squares of marble (the Crownless Hall), boards white with frost (the Long
## Winter), a dance floor (the Unsinkable) or bathroom tiles (the Drain). `worn`: the
## second of the two tiles.
func _paint_floor(theme: String) -> void:
	var tones: Dictionary[String, Callable] = {
		"hall": _marble,
		"winter": _board,
		"liner": _parquet,
		"drain": _tiled,
		"lantern": _flags,
		"assembly": _plates,
		"firebox": _firebrick,
		"well": _spongebone,
		"eye": _sutures,
		"loft": _loftboards,
		"nights": _starstone,
		"gyre": _windworn
	}
	if not tones.has(theme):
		return
	for worn: int in 2:
		var slot: Vector2i = (THEMES[theme][1] as Vector2i) + Vector2i(3 + worn, 0)
		for y: int in TILE:
			for x: int in TILE:
				var tone: int = tones[theme].call(x, y, worn)
				_b.call(&"put", slot, x, y, "%s%d" % [theme, tone])


func _marble(x: int, y: int, worn: int) -> int:
	if worn == 1 and absi(x - y / 2 - 4) < 1 and y > 2 and y < 12:
		return 6
	if x % 8 == 7 or y % 8 == 7:
		return 6
	var tone: int = 8 if (x / 8 + y / 8) % 2 == 0 else 7
	return tone + 1 if (x + y) % 16 == 3 and x % 8 < 4 else tone


## Boards four pixels wide, laid in a stagger, with rime in the grain.
func _board(x: int, y: int, worn: int) -> int:
	var row: int = y / 4
	if y % 4 == 3 or x == [3, 11, 7, 14][row]:
		return 6
	if (x * 5 + row * 7 + worn * 3) % 13 == 0:
		return 9
	return 8 if (x + row * 5) % 16 < 9 else 7


## Four short boards one way, four the other, polished by a great many shoes.
func _parquet(x: int, y: int, worn: int) -> int:
	var across: bool = (x / 8 + y / 8) % 2 == 0
	var along: int = (x if across else y) % 8
	var row: int = (y if across else x) % 8
	if along == 7 or row % 4 == 3:
		return 6
	if (x * 3 + y * 5 + worn * 4) % 17 == 0:
		return 9
	return 8 if (row / 4 + int(across)) % 2 == 0 else 7


## Small square tiles, a few of them cracked, one missing here and there.
func _tiled(x: int, y: int, worn: int) -> int:
	if x % 4 == 3 or y % 4 == 3:
		return 6
	var tile: int = x / 4 + y / 4 * 4
	if worn == 1 and tile in [6, 9]:
		return 6 if tile == 6 or (x + y) % 3 == 0 else 7
	if x % 4 == 0 and y % 4 == 0:
		return 9
	return 7 if (tile * 7 + worn * 3) % 5 == 0 else 8


## With a line of the ramp's fifth color a step in from its edge.
func _carpet(slot: Vector2i, mask: int, ramp: String) -> void:
	for y: int in TILE:
		for x: int in TILE:
			var f: float = _field(mask, x, y, 3, 0.0)
			var key: String = "."
			if f > 0.5:
				key = "0" if f < 0.58 else ("4" if f < 0.7 else "2")
				if f >= 0.7:
					var weave: int = absi(x % 8 - 4) + absi(y % 8 - 4)
					key = "1" if weave == 4 else ("3" if weave < 2 else key)
			_b.call(&"put", slot, x, y, key if key == "." else ramp + key)


func _copy(from: Vector2i, to: Vector2i, swap: Dictionary[int, Color]) -> void:
	for y: int in TILE:
		for x: int in TILE:
			var pixel: Color = _b.call(&"pixel", from, x, y)
			_b.call(&"put_color", to, x, y, swap.get(pixel.to_rgba32(), pixel))


## Terrain amount (0..1, edge at 0.5) at pixel (x, y) of the tile for `mask`.
func _field(mask: int, x: int, y: int, salt: int, amp: float) -> float:
	var u: float = (x + 0.5) / TILE
	var v: float = (y + 0.5) / TILE
	var top: float = lerpf(mask & 1, (mask >> 1) & 1, u)
	var bottom: float = lerpf((mask >> 2) & 1, (mask >> 3) & 1, u)
	# Noise is 0 on the border pixels and fades in over 3 px, so neighbouring
	# tiles (and variants) always line up.
	var window: float = clampf(mini(x, TILE - 1 - x) / 3.0, 0.0, 1.0)
	window *= clampf(mini(y, TILE - 1 - y) / 3.0, 0.0, 1.0)
	return lerpf(top, bottom, v) + amp * window * _b.call(&"wave", x, y, salt + _salt)


func _inside(mask: int, x: int, y: int, salt: int, amp: float) -> bool:
	if x < 0 or y < 0 or x >= TILE or y >= TILE:
		return false
	return _field(mask, x, y, salt, amp) > 0.5


func _shadow(amount: float) -> Color:
	return Color(0.08, 0.04, 0.12, amount)


# --- Rock ------------------------------------------------------------------------


func _rock(slot: Vector2i, mask: int) -> void:
	for y: int in TILE:
		for x: int in TILE:
			if _inside(mask, x, y, 1, 0.16):
				_b.call(&"put", slot, x, y, _rock_key(mask, x, y))
				continue
			# Floor: soft shadow below the rock, a faint one along its sides.
			var above: int = _distance(mask, x, y, Vector2i.UP, 6)
			var side: int = mini(
				_distance(mask, x, y, Vector2i.LEFT, 2), _distance(mask, x, y, Vector2i.RIGHT, 2)
			)
			var amount: float = 0.0
			if above > 0:
				amount = 0.5 * (1.0 - (above - 1) / 6.0)
			if side > 0:
				amount = maxf(amount, 0.22 / side)
			_b.call(&"put_color", slot, x, y, _shadow(amount))


func _rock_key(mask: int, x: int, y: int) -> String:
	var below: int = _distance(mask, x, y, Vector2i.DOWN, CLIFF)
	if below > 0:
		# Cliff face: darker toward its foot, strata every few pixels, lit top.
		if (
			not _inside(mask, x, y - 1, 1, 0.16)
			or _distance(mask, x, y - 1, Vector2i.DOWN, CLIFF) == 0
		):
			return "5"
		var tone: float = 0.15 + 0.75 * (below / float(CLIFF))
		if (y + int(2.0 * _b.call(&"wave", x, 0, 2))) % 4 == 0:
			tone -= 0.3
		return _b.call(&"ramp_key", "1234", tone, x, y, true)
	# Top surface: dark rock with soft patches; lit rim on edges facing up/left.
	if not _inside(mask, x, y - 1, 1, 0.16) or not _inside(mask, x - 1, y, 1, 0.16):
		if _touches_floor(mask, x, y):
			return "3"
	if not _inside(mask, x + 1, y, 1, 0.16) and _touches_floor(mask, x, y):
		return "2"
	return _b.call(&"ramp_key", "KK1", 0.35 + 0.3 * _b.call(&"wave", x, y, 21), x, y, true)


## The top of an outdoor cliff: ground with a light rim and a dark edge, blades
## hanging over the face on its south side and a shadow on the stones below.
func _plateau(slot: Vector2i, mask: int, keys: Array[String]) -> void:
	for y: int in TILE:
		for x: int in TILE:
			var hang: int = [0, 1, 2, 1, 0, 1, 3, 1][x % 8]
			if _inside(mask, x, y, 1, 0.0):
				var key: String = _ground_key(keys, x, y)
				key = keys[mini(keys.find(key) + 1, 4)]  # higher ground catches more light
				var south: int = _to_edge(mask, x, y, Vector2i.DOWN, 3)
				var rim: int = 9
				for side: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
					var steps: int = _to_edge(mask, x, y, side, 2)
					rim = mini(rim, steps if steps > 0 else 9)
				if south > 0:
					key = keys[4]
				elif rim < 9:
					key = keys[0] if rim == 1 else keys[4]
				_b.call(&"put", slot, x, y, key)
				continue
			var above: int = _to_edge(mask, x, y, Vector2i.UP, 7)
			if above > 0 and above <= hang:
				_b.call(&"put", slot, x, y, keys[2])
			elif above == hang + 1:
				_b.call(&"put", slot, x, y, keys[0])
			elif above > 0:
				_b.call(&"put_color", slot, x, y, _shadow(0.5 - 0.06 * (above - hang)))
			else:
				_b.call(&"put_color", slot, x, y, _shadow(0.0))


## Steps from (x, y) in `dir` to the other side of the smooth plateau edge, up
## to `limit`; 0 if none within the tile.
func _to_edge(mask: int, x: int, y: int, dir: Vector2i, limit: int) -> int:
	var start: bool = _inside(mask, x, y, 1, 0.0)
	for step: int in range(1, limit + 1):
		var p: Vector2i = Vector2i(x, y) + dir * step
		if p.x < 0 or p.y < 0 or p.x >= TILE or p.y >= TILE:
			return 0
		if _inside(mask, p.x, p.y, 1, 0.0) != start:
			return step
	return 0


## True if the pixel is at the tile's open edge rather than the tile border.
func _touches_floor(mask: int, x: int, y: int) -> bool:
	for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var n: Vector2i = Vector2i(x, y) + d
		if (
			n.x >= 0
			and n.y >= 0
			and n.x < TILE
			and n.y < TILE
			and not _inside(mask, n.x, n.y, 1, 0.16)
		):
			return true
	return false


## Steps from (x, y) in `dir` to the nearest pixel on the other side of the edge
## (rock <-> floor), up to `limit`; 0 if none within the tile.
func _distance(mask: int, x: int, y: int, dir: Vector2i, limit: int) -> int:
	var start: bool = _inside(mask, x, y, 1, 0.16)
	for step: int in range(1, limit + 1):
		var p: Vector2i = Vector2i(x, y) + dir * step
		if p.x < 0 or p.y < 0 or p.x >= TILE or p.y >= TILE:
			return 0
		if _inside(mask, p.x, p.y, 1, 0.16) != start:
			return step
	return 0


# --- Cobblestones ------------------------------------------------------------------


func _cobble(mask: int, shift: int) -> void:
	var slot: Vector2i = Vector2i(mask, COBBLE_ROW + shift)
	for y: int in TILE:
		for x: int in TILE:
			var f: float = _field(mask, x, y, 3, 0.2)
			var key: String = _b.call(&"cobble_key", x, y)
			if f > 0.5:
				_b.call(&"put", slot, x, y, key)
			elif f > 0.36 and key != "7" and _b.call(&"hash01", x / 3, y / 3, 9) < 0.45:
				# Loose stones scattered just past the edge.
				_b.call(&"put", slot, x, y, key)
			else:
				_b.call(&"put", slot, x, y, ".")


# --- Grass -------------------------------------------------------------------------


## Quiet ground, so props and actors stand out: one tone with soft patches
## and a few short blades. The scattered plants come from scenery_planner.gd.
func _ground_key(keys: Array[String], x: int, y: int) -> String:
	if keys in BARE:
		return _ripple_key(keys, x, y)
	# Blades: 2 px strokes, a light tip over a dark root.
	for blade: Vector2i in [Vector2i(3, 4), Vector2i(11, 9)] if _salt == 0 else [Vector2i(7, 12)]:
		if x == blade.x and y == blade.y:
			return keys[3]
		if x == blade.x and y == blade.y + 1:
			return keys[1]
	# Only the second variant has patches, or they would repeat on every tile.
	if _salt > 0 and _b.call(&"wave", x, y, 6 + _salt) > 0.6:
		return keys[3]
	return keys[2]


## Wind ripples: short, bent light lines with a soft dark one below.
func _ripple_key(keys: Array[String], x: int, y: int) -> String:
	for ripple: Array in [[2, 4, 6], [9, 11, 5]] if _salt == 0 else [[6, 8, 5]]:
		var along: int = x - ripple[0]
		if along < 0 or along >= ripple[2]:
			continue
		var line: int = ripple[1] - (1 if along > 0 and along < ripple[2] - 1 else 0)
		if y == line:
			return keys[3]
		if y == line + 1 and along > 0:
			return keys[1]
	return keys[2]


func _grass(mask: int, row: int, keys: Array[String]) -> void:
	var slot: Vector2i = Vector2i(mask, row)
	for y: int in TILE:
		for x: int in TILE:
			var f: float = _field(mask, x, y, 5, 0.22)
			if f > 0.5:
				var below: float = _field(mask, x, y + 1, 5, 0.22) if y < TILE - 1 else f
				# Overhang: a dark lip on the south edge.
				_b.call(&"put", slot, x, y, keys[0] if below <= 0.5 else _ground_key(keys, x, y))
			elif (
				f > 0.42
				and not keys in BARE
				and x % 3 == 1
				and _field(mask, x, y + 1, 5, 0.22) > 0.5
			):
				# Tufts poking out of the top edge.
				_b.call(&"put", slot, x, y, keys[3])
			else:
				var above: float = _field(mask, x, y - 2, 5, 0.22) if y >= 2 else 0.0
				_b.call(&"put_color", slot, x, y, _shadow(0.28 if above > 0.5 else 0.0))


## Big worn flagstones, laid in courses that do not line up (the Last Lantern).
func _flags(x: int, y: int, worn: int) -> int:
	var course: int = y / 8
	var shift: int = 4 if course % 2 == 1 else 0
	if y % 8 == 7 or (x + shift) % 8 == 7:
		return 6
	var stone: int = (x + shift) / 8 + course * 3 + worn
	if (x * 7 + y * 3 + stone) % 19 == 0:
		return 9
	return 8 if stone % 3 != 0 else 7


## Iron floor plates, two to a tile, riveted at the corners; a seam of oil in the worn one.
func _plates(x: int, y: int, worn: int) -> int:
	var px: int = x % 8
	var py: int = y % 16
	if px == 7 or py == 15:
		return 6
	if (px == 1 or px == 5) and (py == 1 or py == 13):
		return 9
	if worn == 1 and absi(x - 9) < 1 and y > 3 and y < 12:
		return 6
	if (x * 3 + y * 7) % 23 == 0:
		return 9
	return 8 if (x / 8 + worn) % 2 == 0 else 7


## Fire brick laid in a herringbone, scorched; a crack of ember in the worn one.
func _firebrick(x: int, y: int, worn: int) -> int:
	var along: bool = ((x / 4) + (y / 4)) % 2 == 0
	var u: int = (x if along else y) % 8
	var v: int = (y if along else x) % 4
	if u == 7 or v == 3:
		return 6
	if worn == 1 and absi(x - y) < 1 and y > 3 and y < 13:
		return 5
	if (x * 5 + y * 3) % 19 == 0:
		return 9
	return 8 if (x / 8 + y / 4 + worn) % 3 != 0 else 7


## Spongy bone: a pale lattice round dark holes, row on row staggered; the worn one weeps a
## thread of marrow down through it.
func _spongebone(x: int, y: int, worn: int) -> int:
	var cx: int = (x + (y / 6) * 3) % 6
	var cy: int = y % 6
	var d: int = absi(cx - 3) + absi(cy - 3)
	if worn == 1 and absi(x - 7 - (y / 4) % 2) < 1 and y > 1 and y < 14:
		return 6
	if d <= 1:
		return 6
	if d == 2:
		return 7
	if (x * 3 + y * 5) % 13 == 0:
		return 8
	return 9


## Weathered boards four pixels wide with long grain: a seam between rows, the soft end of a
## board once in each row with a copper nail beside it, some boards darker; the worn one has a knot.
func _loftboards(x: int, y: int, worn: int) -> int:
	var row: int = y / 4
	var joint: int = [2, 10, 6, 13][row]
	var line: int = y % 4
	if line == 3:
		return 6
	if x == joint:
		return 7
	if x == joint + 1 and line == 1 and row % 2 == 0:
		return 9
	var dark: bool = (int(x > joint) + row * 2 + worn) % 3 == 0
	if worn == 1 and absi(x - 8) + absi(y - 9) * 2 <= 2:
		return 6 if absi(x - 8) + absi(y - 9) * 2 == 2 else 7
	if line == 1 and (x * 7 + row * 3) % 9 < 3:
		return 6 if dark else 7
	return 7 if dark else 8


## Big slabs of night-blue stone with a fine gold line let into the joints here and there; the
## worn one has a star inlaid, as the makers of the gate liked them.
func _starstone(x: int, y: int, worn: int) -> int:
	if x == 15 or y == 15:
		return 6
	var d: Vector2i = Vector2i(absi(x - 7), absi(y - 7))
	if worn == 1 and (mini(d.x, d.y) == 0 and maxi(d.x, d.y) < 4 or d == Vector2i.ONE):
		return 9
	if x == 0 or y == 0:
		return 7
	return 7 if (x * 7 + y * 11 + worn * 5) % 37 == 0 else 8


## Grey-green flags worn smooth by the wind, with long scratches all the same way; the worn one
## has a whorl ground into it.
func _windworn(x: int, y: int, worn: int) -> int:
	if y == 15 or x == (11 if worn == 1 else 4) and y > 7 or y == 7:
		return 6
	if worn == 1 and y > 7 or worn == 0 and y < 7 and x in [0, 15]:
		return 7 if x == 0 else 8
	if worn == 1:
		var d: Vector2 = Vector2(x - 7.0, y - 3.0)
		if absf(fposmod(d.length() * 1.15 - d.angle() / TAU * 3.0, 3.0) - 1.0) < 0.55:
			return 9 if d.length() < 3.6 else 8
		return 7
	var drift: int = posmod(x + y * 5, 23)
	return 7 if drift < 6 and y % 3 == 1 else 8


## Polished skull bone in plates, the seams between them zigzag like sutures; the worn one has a
## glint of thought caught in a seam.
func _sutures(x: int, y: int, worn: int) -> int:
	var zig: int = 7 + absi((x % 6) - 3) - 1
	if y == zig or y == zig + 1 and x % 6 == 0:
		return 6
	if x == 15 - absi((y % 6) - 3) or x == 0:
		return 6
	if worn == 1 and absi(x - 5) <= 1 and absi(y - zig) <= 1:
		return 5
	if (x * 7 + y * 3) % 17 == 0:
		return 7
	return 9 if (x + y + worn) % 9 != 0 else 8
