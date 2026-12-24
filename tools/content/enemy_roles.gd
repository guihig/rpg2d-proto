extends RefCounted
## How every enemy fights, for tools/build_content.gd: its roles (EnemyData.roles:
## melee, ranged, caster, or two of them), the quick shots it fires and the spells
## it casts (data/spells/). Runs last, over the enemies the other builders saved.
##
## The rule: whoever is a caster has at least one spell the player can interrupt,
## and nobody else does, because the nameplate's color promises exactly that. A
## boss's heavy blows show a shielded bar instead.
##
## Balance: a quick shot winds up in 0.4-0.5 s and any hit stops it; a cast takes
## 1-2 s, ignores hits, and is worth stopping (a wide pattern, a heal, fire
## underfoot). Pure casters do nothing while their spells are locked. Interrupts
## are ready every 8-16 s (skill_content.gd), so not every cast can be broken.

const MELEE: int = EnemyData.MELEE
const RANGED: int = EnemyData.RANGED
const CASTER: int = EnemyData.CASTER
const BOLTS: SpellData.Kind = SpellData.Kind.BOLTS
const GROUND: SpellData.Kind = SpellData.Kind.GROUND
const MEND: SpellData.Kind = SpellData.Kind.MEND
const SPECIAL: SpellData.Kind = SpellData.Kind.SPECIAL

## Damage of a cast that gets through, against the same shots as a quick attack.
const SPELL_POWER: float = 1.5
const BOSS_POWER: float = 1.4

## Enemy id -> its roles.
const ROLES: Dictionary[StringName, int] = {
	&"cave_spider": MELEE,
	&"cave_bat": MELEE,
	&"thornback_boar": MELEE,
	&"gnawer": MELEE,
	&"bog_lurker": MELEE,
	&"stone_sentinel": MELEE,
	&"lampless_cutter": MELEE | RANGED,
	&"ashbound": MELEE | CASTER,
	&"barkling": RANGED,
	&"dewling": CASTER | RANGED,
	&"wisp": CASTER | RANGED,
	&"cinder_imp": CASTER | RANGED,
	&"lampless_chanter": CASTER,
	&"hollow_shade": CASTER,
	&"marsh_shade": CASTER,
	&"marrow_piper": CASTER,
	&"gnawer_mound": CASTER,
	&"silk_clutch": CASTER,
	&"ember_clutch": CASTER,
	&"gnawjaw": MELEE,
	&"rootknot": CASTER,
	&"overburden": MELEE | CASTER,
	&"threadmother": MELEE | CASTER,
	&"lantern_eater": CASTER,
	&"drowned_bellringer": MELEE | CASTER,
	&"pale_regent": MELEE | CASTER,
	&"cinder_maw": CASTER | RANGED,
	&"ashen_vow": MELEE,
	&"marrow_choir": CASTER,
	&"hollow_warden": MELEE | CASTER,
}
## Enemy id -> the patterns (data/patterns/) of its quick shots.
const SHOTS: Dictionary[StringName, Array] = {
	&"lampless_cutter": ["cutter_knife"],
	&"barkling": ["barkling_seeds"],
	&"dewling": ["dewling_spit"],
	&"wisp": ["wisp_spread"],
	&"cinder_imp": ["cinder_burst"],
}
## Enemy id -> its spells, the most wanted first:
## [id, name, kind, cast seconds, own cooldown, {field: value}].
const SPELLS: Dictionary[StringName, Array] = {
	&"dewling": [["dew_burst", "Dew Burst", BOLTS, 1.6, 5.0, {"pattern": "dewling_ring"}]],
	&"wisp":
	[
		["kindle", "Kindle", MEND, 1.8, 9.0, {"heal_share": 0.35, "reach": 110.0}],
		["pale_ring", "Pale Ring", BOLTS, 1.4, 5.0, {"pattern": "wisp_ring"}],
	],
	&"cinder_imp": [["fire_coil", "Fire Coil", BOLTS, 1.2, 4.5, {"pattern": "cinder_spiral"}]],
	&"lampless_chanter":
	[
		["mending_verse", "Mending Verse", MEND, 2.0, 9.0, {"heal_share": 0.4, "reach": 140.0}],
		["dirge", "Dirge", BOLTS, 1.6, 6.0, {"pattern": "chanter_ring"}],
		["low_hymn", "Low Hymn", BOLTS, 1.0, 0.0, {"pattern": "chanter_hymn"}],
	],
	&"hollow_shade":
	[
		["hollow_spiral", "Hollow Spiral", BOLTS, 1.6, 6.0, {"pattern": "shade_spiral"}],
		["umbral_burst", "Umbral Burst", BOLTS, 1.0, 0.0, {"pattern": "shade_burst"}],
	],
	&"marsh_shade":
	[
		[
			"grasping_mire",
			"Grasping Mire",
			GROUND,
			1.5,
			9.0,
			{"lasts": 3.0, "slow": 0.35, "damage": 3, "tint": Color(0.45, 0.9, 0.55)}
		],
		["fen_spiral", "Fen Spiral", BOLTS, 1.4, 0.0, {"pattern": "marsh_spiral"}],
	],
	&"marrow_piper":
	[
		["marrow_round", "Marrow Round", BOLTS, 1.7, 6.0, {"pattern": "piper_round"}],
		["bone_scale", "Bone Scale", BOLTS, 1.0, 0.0, {"pattern": "piper_scale"}],
	],
	&"ashbound":
	[
		[
			"ash_eruption",
			"Ash Eruption",
			GROUND,
			1.4,
			9.0,
			{"count": 4, "damage": 7, "spread": 44.0, "reach": 140.0}
		]
	],
	&"gnawer_mound": [["dig_out", "Digging Out", SPECIAL, 1.8, 0.0, {}]],
	&"silk_clutch": [["silk_hatching", "Hatching", SPECIAL, 1.8, 0.0, {}]],
	&"ember_clutch": [["ember_hatching", "Hatching", SPECIAL, 1.8, 0.0, {}]],
}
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
}

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


func apply() -> void:
	_build_shots()
	for id: StringName in ROLES:
		var path: String = "res://data/enemies/%s.tres" % id
		var data: EnemyData = load(path)
		data.roles = ROLES[id]
		data.patterns.clear()
		for shot: String in SHOTS.get(id, []):
			data.patterns.append(_pattern(shot))
		data.spells.clear()
		for row: Array in SPELLS.get(id, []):
			data.spells.append(_spell(row[0], row[1], row[2], row[3], row[4], row[5]))
		if data is BossData:
			(data as BossData).casts = _boss_casts(id)
		_builder.call(&"_save", data, path)


## Quick shots nobody had before.
func _build_shots() -> void:
	var shots: Dictionary[String, Dictionary] = {
		"dewling_spit": {"speed": 70.0, "damage": 2, "windup": 0.5},
		"cutter_knife": {"speed": 135.0, "damage": 4, "windup": 0.4, "lifetime": 1.2},
	}
	for id: String in shots:
		var pattern: Resource = _builder.call(&"_pattern", shots[id])
		_builder.call(&"_save", pattern, "res://data/patterns/%s.tres" % id)


func _boss_casts(boss: StringName) -> Dictionary[StringName, SpellData]:
	var casts: Dictionary[StringName, SpellData] = {}
	for row: Array in BOSS_CASTS[boss]:
		casts[StringName(row[0])] = _spell(
			"%s_%s" % [boss, row[0]], row[1], SPECIAL, row[2], 0.0, {"interruptible": row[3]}
		)
	return casts


func _spell(
	id: String, title: String, kind: SpellData.Kind, seconds: float, wait: float, more: Dictionary
) -> SpellData:
	var spell: SpellData = SpellData.new()
	spell.id = StringName(id)
	spell.display_name = title
	spell.kind = kind
	spell.cast_time = seconds
	spell.cooldown = wait
	if kind == BOLTS:
		spell.power = SPELL_POWER
	elif kind == SPECIAL and more.get("interruptible", false):
		spell.power = BOSS_POWER
	for field: String in more:
		spell.set(field, _pattern(more[field]) if field == "pattern" else more[field])
	return _builder.call(&"_save", spell, "res://data/spells/%s.tres" % id)


func _pattern(id: String) -> BulletPattern:
	return load("res://data/patterns/%s.tres" % id)
