extends SceneTree
## The price list against what hunting pays: every shop's stock, recipe, plot, room, piece of
## furniture and garden bed, as minutes of hunting at its land's level (INCOME, measured with
## the hunt bot's gold_min). Also finds money loops: a recipe whose bought inputs cost less than
## what it makes sells for.
##   godot --headless --path . -s tools/economy.gd [-- <min minutes> <max minutes>]
## Rows outside the minutes given (default 0 and 300) are printed and marked; "all" prints
## every row.

## Gold a minute from hunting at a level, everything sold (autoplay.gd gold_min, a warrior,
## history 104; real play earns less: selling trips, walking, choosing). Between two rows it
## is read on a line.
const INCOME: Array[Vector2] = [
	Vector2(2, 50),
	Vector2(10, 200),
	Vector2(20, 700),
	Vector2(30, 1500),
	Vector2(40, 1800),
	Vector2(50, 2500),
]
## The level a shop or crafting station is used at, by its id's first word.
const LEVELS: Dictionary[String, int] = {
	"haven": 4,
	"burrows": 3,
	"hollow": 5,
	"heart": 9,
	"skerry": 6,
	"belfry": 9,
	"gullet": 12,
	"maw": 10,
	"hive": 10,
	"vault": 16,
	"amber": 12,
	"cistern": 12,
	"tombs": 14,
	"kiln": 16,
	"midwater": 15,
	"marches": 19,
	"barrow": 19,
	"hall": 25,
	"rime": 20,
	"breath": 21,
	"winter": 26,
	"tide": 23,
	"liner": 26,
	"drain": 29,
	"dusk": 28,
	"chrysalis": 27,
	"noonfall": 30,
	"lantern": 33,
	"brass": 31,
	"assembly": 34,
	"firebox": 37,
	"giant": 34,
	"well": 36,
	"eye": 39,
	"dark": 40,
	"sky": 41,
	"loft": 43,
	"nights": 47,
	"gyre": 50,
	"campfire": 20,
}
## Plots by land.
const LAND_LEVELS: Dictionary[StringName, int] = {
	&"hearthlands": 4,
	&"skerrows": 6,
	&"greenmaw": 10,
	&"amberlands": 12,
	&"midwater": 15,
	&"russet_marches": 19,
	&"rimelands": 20,
	&"undertide": 23,
	&"duskmere": 28,
	&"brass_reach": 31,
	&"giantsfall": 34,
	&"skyfold": 41,
}

var _low: float = 0.0
var _high: float = 300.0
var _all: bool = false
## Item id → the lowest price a shop sells it for.
var _bought: Dictionary[StringName, int] = {}
var _marked: int = 0
var _rows: int = 0


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	_all = args.has("all")
	var numbers: Array[float] = []
	for arg: String in args:
		if arg.is_valid_float():
			numbers.append(float(arg))
	if numbers.size() == 2:
		_low = numbers[0]
		_high = numbers[1]
	_shops()
	_recipes()
	_homes()
	print(
		"ECONOMY %d rows, %d marked (under %.1f or over %d minutes)" % [_rows, _marked, _low, _high]
	)
	quit(0)


static func income(level: int) -> float:
	for i: int in range(1, INCOME.size()):
		if level <= INCOME[i].x:
			var a: Vector2 = INCOME[i - 1]
			var b: Vector2 = INCOME[i]
			return lerpf(a.y, b.y, clampf((level - a.x) / (b.x - a.x), 0.0, 1.0))
	return INCOME[-1].y


static func level_of(id: String) -> int:
	return LEVELS.get(id.get_slice("_", 0), 0)


func _shops() -> void:
	print("\n== Shops (buy price)")
	for file: String in _files("res://data/shops"):
		var shop: Resource = load(file)
		var level: int = level_of(String(shop.get(&"id")))
		for item: Resource in shop.get(&"stock"):
			var price: int = maxi(1, roundi(item.get(&"value") * shop.get(&"buy_multiplier")))
			var id: StringName = item.get(&"id")
			_bought[id] = mini(_bought.get(id, price), price)
			_row(price, level, "%s: %s" % [shop.get(&"id"), item.get(&"display_name")])


func _recipes() -> void:
	print("\n== Recipes (gold + bought inputs; inputs that only drop count at their sell value)")
	var seen: Dictionary[Resource, bool] = {}
	for file: String in _files("res://data/crafting"):
		var book: Resource = load(file)
		var level: int = level_of(file.get_file().get_basename())
		for recipe: Resource in book.get(&"recipes"):
			if seen.has(recipe):
				continue
			seen[recipe] = true
			_recipe(recipe, level, String(book.get(&"id")))


func _recipe(recipe: Resource, level: int, book: String) -> void:
	var cost: int = recipe.get(&"gold_cost")
	var all_bought: bool = true
	for part: Resource in recipe.get(&"ingredients"):
		var item: Resource = part.get(&"item")
		var id: StringName = item.get(&"id")
		all_bought = all_bought and _bought.has(id)
		var each: float = _bought.get(id, float(item.get(&"value")) / item.get(&"bundle"))
		cost += roundi(each * part.get(&"count"))
	var output: Resource = recipe.get(&"output")
	var sells: float = (
		float(output.get(&"value")) * recipe.get(&"output_count") / output.get(&"bundle")
	)
	var name: String = "%s: %s" % [book, output.get(&"display_name")]
	if all_bought and sells > cost:
		print("  LOOP %s costs %d and sells for %d" % [name, cost, roundi(sells)])
		_marked += 1
	_row(cost, level, name)


func _homes() -> void:
	var catalog: Resource = load("res://data/homes/homes.tres")
	print("\n== Houses (gold, then timber and stone at their price)")
	for plot: Resource in catalog.get(&"plots"):
		var land: StringName = plot.get(&"land")
		_row(plot.get(&"price"), LAND_LEVELS.get(land, 0), "plot in %s" % land)
	for kind: StringName in [&"rooms", &"furniture"]:
		for piece: Resource in catalog.get(kind):
			var cost: int = piece.get(&"gold") + _parts(piece.get(&"cost"))
			_row(cost, LEVELS["haven"], "%s: %s" % [kind, piece.get(&"display_name")])
	var bed: int = _parts(catalog.get(&"bed_cost"))
	var golds: Array[int] = catalog.get(&"bed_gold")
	for i: int in golds.size():
		_row(golds[i] + bed, LEVELS["haven"], "garden bed %d" % (i + 1))


func _parts(parts: Array) -> int:
	var cost: float = 0.0
	for part: Resource in parts:
		var item: Resource = part.get(&"item")
		var each: float = _bought.get(
			item.get(&"id"), float(item.get(&"value")) / item.get(&"bundle")
		)
		cost += each * part.get(&"count")
	return roundi(cost)


func _row(price: int, level: int, name: String) -> void:
	_rows += 1
	var minutes: float = price / income(maxi(level, 1))
	var mark: bool = minutes < _low or minutes > _high
	if mark:
		_marked += 1
	if mark or _all:
		print(
			"  %s%7.1f min  %6d g  lv%-2d %s" % ["!" if mark else " ", minutes, price, level, name]
		)


static func _files(folder: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".tres"):
			out.append(folder.path_join(file))
	return out
