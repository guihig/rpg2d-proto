extends RefCounted
## Paints the enemy sheets for tools/build_art.gd (layout: EnemySheet):
##   assets/sprites/enemies.png  regular enemies, from assets/_source/enemies/*.txt
##                               and the rigs in enemy_rigs.gd
##   assets/sprites/companions.png  the Ranger's hound and the Druid's treant, the same way
## (Bosses have a painter of their own: art_bosses.gd.)

const EnemyRigs = preload("res://tools/content/enemy_rigs.gd")
const SOURCES: Array[String] = [
	"res://assets/_source/enemies/folk.txt",
	"res://assets/_source/enemies/beasts.txt",
	"res://assets/_source/enemies/spirits.txt",
	"res://assets/_source/enemies/desert.txt",
	"res://assets/_source/enemies/tombs.txt",
	"res://assets/_source/enemies/wilds.txt",
	"res://assets/_source/enemies/skerrows.txt",
	"res://assets/_source/enemies/greenmaw.txt",
	"res://assets/_source/enemies/undermaw.txt",
	"res://assets/_source/enemies/kiln.txt",
	"res://assets/_source/enemies/marches.txt",
	"res://assets/_source/enemies/oldwar.txt",
	"res://assets/_source/enemies/rimelands.txt",
	"res://assets/_source/enemies/longwinter.txt",
	"res://assets/_source/enemies/undertide.txt",
	"res://assets/_source/enemies/deeps.txt",
	"res://assets/_source/enemies/underneath.txt",
	"res://assets/_source/enemies/duskmere.txt",
	"res://assets/_source/enemies/chrysalis.txt",
	"res://assets/_source/enemies/noonfall.txt",
	"res://assets/_source/enemies/lantern.txt",
	"res://assets/_source/enemies/brass.txt",
	"res://assets/_source/enemies/assembly.txt",
	"res://assets/_source/enemies/firebox.txt",
	"res://assets/_source/enemies/companions.txt",
	"res://assets/_source/enemies/giant.txt",
	"res://assets/_source/enemies/well.txt",
	"res://assets/_source/enemies/eye.txt",
	"res://assets/_source/enemies/dark.txt",
	"res://assets/_source/enemies/sky.txt",
	"res://assets/_source/enemies/loft.txt",
	"res://assets/_source/enemies/nights.txt",
	"res://assets/_source/enemies/gyre.txt",
]

var errors: int = 0


func build_enemies() -> Image:
	for path: String in SOURCES:
		HeroPieces.add_file(path)
	return _build_rows(EnemySheet.ROWS)


## The heroes' companions (after build_enemies, which reads the pieces).
func build_companions() -> Image:
	return _build_rows(EnemySheet.COMPANIONS)


func _build_rows(rows: Array[StringName]) -> Image:
	var rigs: RefCounted = EnemyRigs.new()
	var cell: int = EnemySheet.CELL
	var columns: int = EnemySheet.FRAMES * EnemySheet.VIEWS
	var fill: Image = _blank(cell * columns, cell * rows.size())
	for row: int in rows.size():
		for column: int in columns:
			var frame: Image = rigs.frame(
				rows[row], column / EnemySheet.FRAMES, column % EnemySheet.FRAMES
			)
			var used: Rect2i = frame.get_used_rect()
			if not Rect2i(1, 1, cell - 2, cell - 2).encloses(used):
				errors += 1
				push_error("%s frame %d touches its edge: %s" % [rows[row], column, used])
			fill.blit_rect(frame, Rect2i(0, 0, cell, cell), Vector2i(column, row) * cell)
	return HeroSheet.outlined(fill)


static func _blank(width: int, height: int) -> Image:
	return Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
