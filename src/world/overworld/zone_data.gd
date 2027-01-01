class_name ZoneData
extends Resource
## One open-world zone (docs/OPEN_WORLD.md): a named area of the world map
## with a level range. Towns are a rect with walls; outdoor regions are
## `hearts` that fade into each other (RegionField). The world builder paints
## them; the Overworld finds the player's zone and shows its banner.

@export var id: StringName
@export var display_name: String
## Towns only, in map cells (empty for outdoor regions).
@export var rect: Rect2i
## Outdoor regions only: circles in map cells (x, y, radius).
@export var hearts: PackedVector3Array = PackedVector3Array()
## Where the world map writes the name (map cell).
@export var label: Vector2i
## 0 / 0 = a safe place (no level shown).
@export var level_min: int = 0
@export var level_max: int = 0
## The light outdoors here (a CanvasModulate color; white = plain daylight).
## The Overworld mixes it by how much of the region is around you.
@export var tint: Color = Color.WHITE
## Drifting fog over the zone (0 = none, 1 = thick). Mixed like the tint.
@export var fog: float = 0.0
## Falling snow (0 = none, 1 = a storm). Mixed like the tint.
@export var snow: float = 0.0
## Light that falls through a sea overhead, and bubbles (0 = none). Mixed like the tint.
@export var sea: float = 0.0
## Shadows of clouds going by (0 = none). Mixed like the tint.
@export var clouds: float = 0.0
## How far the sun stays down whatever the hour (0 = the clock decides, 1 = always
## night, as in the Duskmere). Mixed like the tint.
@export var dusk: float = 0.0


func has_cell(cell: Vector2i) -> bool:
	return rect.has_point(cell)


## "Hearthmeadow · Lv 1–3", or just the name for a safe place.
func banner_text() -> String:
	if level_max <= 0:
		return display_name
	return "%s · Lv %d–%d" % [display_name, level_min, level_max]
