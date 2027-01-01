class_name Soundscape
extends Node
## Chooses the music and the background sound: it looks at where the player is a
## few times a second (scene, region, hour, a boss that is awake) and fades to
## what belongs there. Pieces are named after the place: a zone's id, a
## dungeon's id, "title", "night", "boss" and "last_boss".

const MUSIC_PATH: String = "res://assets/audio/music/%s.ogg"
const AMBIENCE_PATH: String = "res://assets/audio/ambience/%s.ogg"
const MUSIC_DB: float = -9.0
const AMBIENCE_DB: float = -4.0
const LOOK_EVERY: float = 0.25
const FADE: float = 2.5
const BOSS_FADE: float = 0.4
## Out in the world the music plays this long, then leaves you alone with the
## wind for a while.
const PLAY_FOR: float = 170.0
const REST_FOR: float = 45.0
const TITLE: StringName = &"title"
const NIGHT: StringName = &"night"
const BOSS: StringName = &"boss"
const LAST_BOSS: StringName = &"last_boss"
## Place -> [ambience by day, ambience at night, what the ground sounds like].
const PLACES: Dictionary[StringName, Array] = {
	&"haven": [&"meadow", &"night", &"stone"],
	&"hearthmeadow": [&"meadow", &"night", &"grass"],
	&"whisperwood": [&"wood", &"night", &"grass"],
	&"mirefen": [&"marsh", &"marsh", &"mud"],
	&"ashen_ridge": [&"ridge", &"ridge", &"stone"],
	&"port_amber": [&"shore", &"shore", &"stone"],
	&"saltwind_coast": [&"shore", &"shore", &"sand"],
	&"palmshade": [&"wood", &"night", &"grass"],
	&"gildsand": [&"dunes", &"dunes", &"sand"],
	&"redstep_mesa": [&"dunes", &"dunes", &"stone"],
	&"midwater": [&"shore", &"shore", &"stone"],
	&"midwater_isle": [&"shore", &"shore", &"grass"],
	&"driftholm_town": [&"shore", &"shore", &"stone"],
	&"driftholm": [&"meadow", &"shore", &"grass"],
	&"kelpmoor": [&"marsh", &"marsh", &"mud"],
	&"bellcliff": [&"shore", &"shore", &"grass"],
	&"stormshoal": [&"ridge", &"ridge", &"stone"],
	&"vinewharf": [&"wood", &"night", &"stone"],
	&"fernreach": [&"wood", &"night", &"grass"],
	&"blossomdeep": [&"meadow", &"night", &"grass"],
	&"drumhollow": [&"wood", &"marsh", &"mud"],
	&"thunderroot": [&"ridge", &"ridge", &"grass"],
	&"windfall": [&"meadow", &"shore", &"stone"],
	&"applemere": [&"meadow", &"night", &"grass"],
	&"bannerfield": [&"ridge", &"night", &"grass"],
	&"crowgate": [&"wood", &"night", &"mud"],
	&"broken_crown": [&"wood", &"ridge", &"grass"],
	&"thawmouth": [&"shore", &"shore", &"stone"],
	&"pinefall": [&"wood", &"night", &"snow"],
	&"glasswater": [&"blizzard", &"blizzard", &"stone"],
	&"white_stair": [&"blizzard", &"blizzard", &"snow"],
	&"stormcrown": [&"blizzard", &"blizzard", &"snow"],
	&"hangwater": [&"undersea", &"undersea", &"stone"],
	&"coral_steps": [&"undersea", &"undersea", &"sand"],
	&"pearlfields": [&"undersea", &"undersea", &"sand"],
	&"wreckwall": [&"undersea", &"undersea", &"sand"],
	&"long_trench": [&"undersea", &"undersea", &"sand"],
	&"lampwick": [&"night", &"night", &"stone"],
	&"lanternless_shore": [&"shore", &"shore", &"sand"],
	&"mothwood": [&"night", &"night", &"grass"],
	&"shatterfields": [&"ridge", &"ridge", &"stone"],
	&"the_quiet": [&"deep", &"deep", &"grass"],
	&"tinwhistle": [&"shore", &"night", &"stone"],
	&"cogwater": [&"marsh", &"night", &"stone"],
	&"smokeflats": [&"ridge", &"ridge", &"sand"],
	&"idle_works": [&"ridge", &"night", &"stone"],
	&"boilerheart": [&"ridge", &"ridge", &"stone"],
	&"knucklebay": [&"shore", &"night", &"stone"],
	&"ribgate": [&"meadow", &"night", &"grass"],
	&"marrowmoor": [&"marsh", &"night", &"grass"],
	&"skullcap": [&"ridge", &"ridge", &"stone"],
	&"heartpit": [&"deep", &"deep", &"grass"],
	&"kitewharf": [&"ridge", &"night", &"stone"],
	&"kite_isles": [&"ridge", &"night", &"grass"],
	&"cloud_gardens": [&"meadow", &"night", &"grass"],
	&"tempest_stair": [&"blizzard", &"ridge", &"stone"],
	&"zenith": [&"ridge", &"ridge", &"grass"],
	&"open_blue": [&"ridge", &"night", &"grass"],
	&"home": [&"meadow", &"night", &"wood"],
	&"burrows": [&"cave", &"cave", &"stone"],
	&"hollow": [&"cave", &"cave", &"stone"],
	&"heart": [&"deep", &"deep", &"stone"],
	&"cistern": [&"cave", &"cave", &"stone"],
	&"tombs": [&"deep", &"deep", &"sand"],
	&"belfry": [&"cave", &"cave", &"stone"],
	&"gullet": [&"deep", &"deep", &"mud"],
	&"hive": [&"cave", &"cave", &"stone"],
	&"vault": [&"deep", &"deep", &"stone"],
	&"kiln": [&"cave", &"cave", &"stone"],
	&"barrow": [&"deep", &"deep", &"stone"],
	&"hall": [&"cave", &"deep", &"stone"],
	&"breath": [&"deep", &"deep", &"stone"],
	&"winter": [&"cave", &"deep", &"stone"],
	&"liner": [&"deep", &"deep", &"stone"],
	&"drain": [&"deep", &"deep", &"stone"],
	&"chrysalis": [&"cave", &"cave", &"grass"],
	&"noonfall": [&"deep", &"deep", &"stone"],
	&"assembly": [&"deep", &"deep", &"stone"],
	&"firebox": [&"deep", &"deep", &"stone"],
	&"well": [&"deep", &"deep", &"stone"],
	&"loft": [&"ridge", &"ridge", &"wood"],
	&"nights": [&"deep", &"deep", &"stone"],
	&"gyre": [&"blizzard", &"blizzard", &"stone"],
	&"eye": [&"deep", &"deep", &"stone"],
	&"dark": [&"deep", &"deep", &"mud"],
	&"lantern": [&"deep", &"deep", &"stone"],
}
## Places that play another place's piece.
const SHARED: Dictionary[StringName, StringName] = {
	&"saltwind_coast": &"palmshade",
	&"redstep_mesa": &"gildsand",
	&"midwater_isle": &"midwater",
	&"driftholm": &"driftholm_town",
	&"stormshoal": &"kelpmoor",
	&"fernreach": &"vinewharf",
	&"thunderroot": &"drumhollow",
	&"applemere": &"windfall",
	&"broken_crown": &"bannerfield",
	&"pinefall": &"thawmouth",
	&"stormcrown": &"white_stair",
	&"coral_steps": &"hangwater",
	&"wreckwall": &"long_trench",
	&"lanternless_shore": &"lampwick",
	&"shatterfields": &"the_quiet",
	&"cogwater": &"tinwhistle",
	&"idle_works": &"smokeflats",
	&"ribgate": &"knucklebay",
	&"skullcap": &"heartpit",
	&"kite_isles": &"kitewharf",
	&"zenith": &"cloud_gardens",
	&"tempest_stair": &"open_blue",
}
## Regions that keep their own music at night (they are dark enough by day).
const OWN_NIGHTS: Array[StringName] = [
	&"mirefen",
	&"ashen_ridge",
	&"gildsand",
	&"redstep_mesa",
	&"kelpmoor",
	&"stormshoal",
	&"drumhollow",
	&"thunderroot",
	&"crowgate",
	&"glasswater",
	&"white_stair",
	&"stormcrown",
	&"wreckwall",
	&"long_trench",
	&"lampwick",
	&"lanternless_shore",
	&"mothwood",
	&"shatterfields",
	&"the_quiet",
	&"smokeflats",
	&"boilerheart",
	&"marrowmoor",
	&"heartpit"
]

var mix: SoundMix
## Zone or dungeon id ("" on the title and in test rooms).
var place: StringName = &""
var music: LoopFader
var ambience: LoopFader
var _wait: float = 0.0
## Seconds this place's music has played (> 0) or still rests (< 0).
var _played: float = 0.0
var _piece: StringName = &""


## The piece for a place at this hour, without bosses.
static func piece_for(at: StringName, night: bool, dungeon: bool) -> StringName:
	if night and not dungeon and not OWN_NIGHTS.has(at):
		return NIGHT
	return SHARED.get(at, at)


func _init(desk: SoundMix = null) -> void:
	mix = desk
	music = LoopFader.new(SoundMix.MUSIC, MUSIC_DB)
	ambience = LoopFader.new(SoundMix.AMBIENCE, AMBIENCE_DB)
	add_child(music)
	add_child(ambience)


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	look(LOOK_EVERY - _wait)
	_wait = LOOK_EVERY


## What the ground of this place sounds like underfoot.
func ground() -> StringName:
	return PLACES[place][2] if PLACES.has(place) else &"stone"


## Looks around and changes the music and the background if they should.
func look(passed: float = 0.0) -> void:
	var scene: Node = get_tree().current_scene
	mix.set_muffled(get_tree().paused and scene is Level)
	if scene == null:
		return
	var dungeon: bool = scene is OpenDungeon
	var night: bool = false
	place = &""
	if dungeon:
		place = (scene as OpenDungeon).dungeon_id
	elif scene is Overworld:
		var world: Overworld = scene
		place = world.zone.id if world.zone != null else &""
		night = world.is_night()
	elif scene is HomeInterior:
		place = &"home"
		night = GameState.ensure_character().clock.is_night()
	mix.set_cave(dungeon)
	var piece: StringName = &""
	if scene.scene_file_path == GameState.TITLE_SCENE:
		piece = TITLE
	elif PLACES.has(place):
		piece = piece_for(place, night, not scene is Overworld)
	var boss: Boss = _boss_awake()
	if boss != null:
		var last: bool = dungeon and (scene as OpenDungeon).final_boss == boss.data.id
		piece = LAST_BOSS if last else BOSS
	_play(piece, passed)
	var air: StringName = PLACES[place][int(night)] if PLACES.has(place) else &""
	ambience.fade_to("" if air == &"" else AMBIENCE_PATH % air, FADE)


func _play(piece: StringName, passed: float) -> void:
	var fight: bool = piece == BOSS or piece == LAST_BOSS
	if piece != _piece:
		# A new region soon after the last one doesn't cut a rest short.
		if _played >= 0.0 or fight or piece == TITLE:
			_played = 0.0
		_piece = piece
	_played += passed
	if fight or piece == TITLE:
		_played = maxf(_played, 0.0)
	elif _played > PLAY_FOR:
		_played = -REST_FOR
	if piece == &"" or _played < 0.0:
		music.fade_to("", FADE * 2.0)
	else:
		music.fade_to(MUSIC_PATH % piece, BOSS_FADE if fight else FADE, not fight)


func _boss_awake() -> Boss:
	for node: Node in get_tree().get_nodes_in_group(Boss.BOSS_GROUP):
		var boss: Boss = node as Boss
		if boss != null and boss.awake and not boss.health.is_dead():
			return boss
	return null
