class_name OpenDungeon
extends Dungeon
## A dungeon laid out like a small zone instead of a row of rooms: a village,
## monster camps, nests and several bosses in their own areas, to be done in
## any order. Built by tools/content/open_dungeon_builder.gd.
##
## It is an instance: what you kill stays dead for the whole run
## (Character.dungeon_runs), whether you die, leave or quit. A new run starts at
## the run stone by the entrance, or by itself when you come back after the
## last boss fell. A raid (`daily`) starts over each in-game day instead. Each boss
## pays out once per run (its LootTable is personal).
## Bosses named in `lieutenants` make the last boss stronger while they live.

const DAILY_STONE_LINES: PackedStringArray = [
	"The stone is cold. The Heart beats once a day,\nand only then does it forget.",
	"What you kill today stays dead until tomorrow.",
]

@export var dungeon_id: StringName
@export var level_range: Vector2i = Vector2i(4, 6)
## Named areas: the nearest center (scaled by its reach in cells) is where you are.
@export var region_names: PackedStringArray = PackedStringArray()
@export var region_centers: PackedVector2Array = PackedVector2Array()
@export var region_reach: PackedFloat32Array = PackedFloat32Array()
## Optional bosses, and the last one. Ids are EnemyData.id.
@export var lieutenants: Array[StringName] = []
@export var final_boss: StringName = &""
## Extra HP of the last boss per lieutenant still alive when the fight starts.
@export var hp_per_lieutenant: float = 0.3
## A raid: its run lasts for the in-game day, and a new one waits the next day.
@export var daily: bool = false
@export var shop: ShopData
@export var map_picture: String = ""
@export var map_origin: Vector2i = Vector2i.ZERO

var region: String = ""
var _banner: ZoneBanner
var _stone: Npc
## Touched once: the next touch starts a new run (walking away forgets it).
var _stone_armed: bool = false


func _enter_tree() -> void:
	# Before the camps and lairs wake up: a finished run starts over when you
	# come in from outside (but not when you wake at a waystone inside).
	var from_outside: bool = not String(GameState.spawn_point).begins_with("Waystone")
	if not from_outside:
		return
	if daily:
		runs().start_day(dungeon_id, GameState.ensure_character().clock.day())
	elif runs().is_done(dungeon_id, DungeonRuns.boss_key(final_boss)):
		runs().start_new(dungeon_id)


func _ready() -> void:
	super._ready()
	player.health.heal(player.health.max_health)
	_banner = ZoneBanner.new()
	add_child(_banner)
	var minimap: Minimap = Minimap.new()
	minimap.name = "Minimap"
	minimap.map_origin = map_origin
	minimap.map_path = map_picture
	add_child(minimap)
	for lair: BossLair in lairs():
		_wire_lair(lair)
	for node: Node in $World.get_children():
		if node is Camp:
			_wire_camp(node as Camp)
		elif node is GatherNode:
			_wire_vein(node as GatherNode)
	_wire_village()
	_refresh_gates()
	_update_region()


func runs() -> DungeonRuns:
	return GameState.ensure_character().dungeon_runs


func lairs() -> Array[BossLair]:
	var result: Array[BossLair] = []
	for room: EncounterRoom in rooms():
		if room is BossLair:
			result.append(room)
	return result


## Every boss's data, in scene order (the map page lists them).
func bosses() -> Array[BossData]:
	var result: Array[BossData] = []
	for lair: BossLair in lairs():
		result.append(lair.get_meta(&"boss_data") as BossData)
	return result


func is_boss_dead(boss_id: StringName) -> bool:
	return runs().is_done(dungeon_id, DungeonRuns.boss_key(boss_id))


func living_lieutenants() -> int:
	return lieutenants.filter(func(id: StringName) -> bool: return not is_boss_dead(id)).size()


## The name of the area around `at`.
func region_at(at: Vector2) -> String:
	var best: int = -1
	var best_distance: float = INF
	for i: int in region_names.size():
		var distance: float = at.distance_to(region_centers[i]) / maxf(region_reach[i], 1.0)
		if distance < best_distance:
			best = i
			best_distance = distance
	return region_names[best] if best >= 0 else title


## You wake inside, at the nearest waystone you found.
func respawn_scene() -> String:
	return scene_file_path


func respawn_point(at: Vector2) -> StringName:
	return Waystone.nearest_marker(get_tree(), at, &"Default")


## Everything is alive again, and you are back at the entrance.
func start_new_run() -> void:
	if SceneRouter.is_busy():
		return
	runs().start_new(dungeon_id)
	GameState.spawn_point = &"Default"
	SaveManager.save_game()
	SceneRouter.change_scene(scene_file_path)


func _physics_process(_delta: float) -> void:
	_update_region()
	if _stone_armed and _stone.global_position.distance_to(player.global_position) > 48.0:
		_stone_armed = false


func _update_region() -> void:
	var now: String = region_at(player.global_position)
	if now != region:
		region = now
		_banner.show_text("%s · Lv %d–%d" % [now, level_range.x, level_range.y])


func _wire_lair(lair: BossLair) -> void:
	var data: BossData = lair.boss.boss_data()
	lair.set_meta(&"boss_data", data)
	if is_boss_dead(data.id):
		lair.set_done()
		return
	lair.engaged.connect(_on_engaged)
	lair.cleared.connect(_on_boss_dead.bind(data.id))


func _on_engaged(boss: Boss) -> void:
	var alive: int = living_lieutenants()
	if boss.data.id != final_boss or alive == 0:
		return
	boss.set_hp_scale(1.0 + hp_per_lieutenant * alive)
	Fx.float_text(
		$World,
		player.global_position + Vector2(0, -30),
		"%d of its servants still feed it" % alive,
		Boss.TELEGRAPH_COLOR
	)


func _on_boss_dead(boss_id: StringName) -> void:
	runs().mark(dungeon_id, DungeonRuns.boss_key(boss_id))
	_refresh_gates()
	SaveManager.save_game()


func _wire_camp(camp: Camp) -> void:
	var key: StringName = DungeonRuns.camp_key(camp.name)
	if runs().is_done(dungeon_id, key):
		camp.phase = Camp.Phase.CLEARED
	else:
		camp.cleared.connect(func() -> void: runs().mark(dungeon_id, key))


## A vein taken in this run stays empty until the next one.
func _wire_vein(vein: GatherNode) -> void:
	var key: StringName = DungeonRuns.vein_key(vein.name)
	if runs().is_done(dungeon_id, key):
		vein.exhaust()
	else:
		vein.harvested.connect(func() -> void: runs().mark(dungeon_id, key))


func _wire_village() -> void:
	var trader: Npc = get_node_or_null(^"World/Trader") as Npc
	if trader != null:
		trader.interacted.connect(
			func(_npc: Npc) -> void: ($ShopScreen as ShopScreen).open_shop(shop)
		)
	var chest: Npc = get_node_or_null(^"World/StashChest") as Npc
	if chest != null:
		chest.interacted.connect(func(_npc: Npc) -> void: ($StashScreen as StashScreen).open())
	_stone = get_node_or_null(^"World/RunStone") as Npc
	if _stone != null:
		_stone.interacted.connect(_on_run_stone)


func _on_run_stone(_npc: Npc) -> void:
	if daily:
		_stone_says(DAILY_STONE_LINES)
	elif not runs().is_started(dungeon_id):
		_stone_says(["%s is as it was. Nothing here has met you yet." % title])
	elif _stone_armed:
		Fx.float_text(
			$World, player.global_position + Vector2(0, -30), "%s forgets you" % title, Color.WHITE
		)
		start_new_run()
	else:
		_stone_armed = true
		_stone_says(
			[
				(
					"The stone hums. It can make this place forget you:\n"
					+ "everything you killed comes back."
				),
				"Touch it once more to start a new run, or walk away.",
			]
		)


func _stone_says(lines: PackedStringArray) -> void:
	DialogueBox.show_lines(get_tree(), "Forgetting stone", lines)


func _refresh_gates() -> void:
	for node: Node in get_tree().get_nodes_in_group(&"seal_gates"):
		(node as SealGate).refresh(runs(), dungeon_id)
