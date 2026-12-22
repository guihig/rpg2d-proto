class_name ZoneData
extends Resource
## One open-world zone (docs/OPEN_WORLD.md): a named area of the world map
## with a level range. The world builder paints it; the Overworld finds the
## player's zone and shows its banner.

@export var id: StringName
@export var display_name: String
## In map cells. Zones listed first win where they overlap (Haven sits inside
## Hearthmeadow).
@export var rect: Rect2i
## 0 / 0 = a safe place (no level shown).
@export var level_min: int = 0
@export var level_max: int = 0
## The light outdoors here (a CanvasModulate color; white = plain daylight).
## The Overworld blends to it when you walk in.
@export var tint: Color = Color.WHITE
## Drifting fog over the zone (0 = none, 1 = thick). The Overworld blends it.
@export var fog: float = 0.0


func has_cell(cell: Vector2i) -> bool:
	return rect.has_point(cell)


## "Hearthmeadow · Lv 1–3", or just the name for a safe place.
func banner_text() -> String:
	if level_max <= 0:
		return display_name
	return "%s · Lv %d–%d" % [display_name, level_min, level_max]


## The first zone in `zones` that holds `cell`, or null.
static func find(zones: Array[ZoneData], cell: Vector2i) -> ZoneData:
	for zone: ZoneData in zones:
		if zone.has_cell(cell):
			return zone
	return null
