extends Control
## The HUD in the world: the hero's bar at the bottom (HeroBar), the boss
## plaque at the top (BossPlaque), quests on the right and small signs for
## things that need you. It polls the player each frame (cheap) instead of
## wiring many signals.

## Menus and dialogue hide this group while they are open.
const GROUP: StringName = &"hud"
const RIGHT: float = 472.0
const LINE: float = 10.0
## Quests start here under the minimap, or higher where there is no minimap.
const QUESTS_Y: float = 90.0
const QUESTS_Y_NO_MAP: float = 30.0
const CLOCK_AT: Vector2 = Vector2(453, 5)
## Signs beside the lanterns.
const TALENT_SIGN: Vector2 = Vector2(346, 254)
const BAG_SIGN: Vector2 = Vector2(135, 254)
## The keys, above the bar, until the first level-up.
const HINT_LEVEL: int = 1
const HINTS: Array[Array] = [
	[
		[&"", "move"],
		[&"attack", "attack"],
		[&"shoot", "shoot"],
		[&"dodge", "dodge"],
		[&"interact", "use"],
	],
	[[&"inventory", "bag"], [&"talents", "talents"], [&"quests", "quests"], [&"world_map", "map"]],
]
const HINT_AT: Vector2 = Vector2(240, 199)

var bar: HeroBar
var plaque: BossPlaque
var feed: LootFeed


func _ready() -> void:
	add_to_group(GROUP)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	bar = HeroBar.new()
	bar.name = "HeroBar"
	add_child(bar)
	plaque = BossPlaque.new()
	plaque.name = "BossPlaque"
	add_child(plaque)
	feed = LootFeed.new()
	feed.name = "LootFeed"
	add_child(feed)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var player: Player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if player == null:
		return
	var character: Character = player.character
	var has_map: bool = get_tree().get_first_node_in_group(Minimap.GROUP) != null
	if not has_map:
		HudArt.clock_sign(self, CLOCK_AT, character.clock)
	_draw_quests(character, QUESTS_Y if has_map else QUESTS_Y_NO_MAP)
	var points: int = character.talents.points_free()
	if points > 0:
		HudArt.text_sign(self, TALENT_SIGN, "T  +%d" % points, HeroBar.GOLD)
	if character.inventory.used_slots() >= character.inventory.size():
		HudArt.text_sign(self, BAG_SIGN, "Bag full", HeroBar.GOLD, PixelText.Align.RIGHT)
	if character.level <= HINT_LEVEL:
		for i: int in HINTS.size():
			PixelText.draw(
				self,
				HINT_AT + Vector2(0, i * LINE),
				hint_line(i),
				Color(PixelText.CREAM, 0.85),
				PixelText.Align.CENTER
			)


## Hint line `index` with the keys as they are bound now ("WASD move   J attack ...").
static func hint_line(index: int) -> String:
	var parts: PackedStringArray = []
	for pair: Array in HINTS[index]:
		var key: String = InputNames.moves() if pair[0] == &"" else InputNames.of(pair[0])
		parts.append("%s %s" % [key, pair[1]])
	return "   ".join(parts)


## Active quests: the title in gold, then a line for each goal, green once met.
func _draw_quests(character: Character, top: float) -> void:
	var y: float = top
	for row: Array in quest_rows(character):
		PixelText.draw(self, Vector2(RIGHT, y), row[0], row[1], PixelText.Align.RIGHT)
		y += LINE


## [text, color] per line of the quest tracker.
static func quest_rows(character: Character) -> Array[Array]:
	var rows: Array[Array] = []
	for quest_id: StringName in character.quests.active:
		var quest: QuestData = QuestDB.get_quest(quest_id)
		if quest == null:
			continue
		var ready: bool = character.quests.is_complete(quest, character.inventory)
		rows.append([quest.title + ("  (return)" if ready else ""), HeroBar.GOLD])
		for i: int in quest.objectives.size():
			var objective: QuestObjective = quest.objectives[i]
			var done: int = character.quests.progress(quest, i, character.inventory)
			var color: Color = UiTheme.GOOD if done >= objective.count else PixelText.CREAM
			var text: String = "%s  %d/%d" % [objective.label, done, objective.count]
			if objective.kind == QuestObjective.Kind.EXPLORE:
				text = objective.label
			rows.append([text, color])
	return rows
