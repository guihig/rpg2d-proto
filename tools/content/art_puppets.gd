extends RefCounted
## Prebaked characters for tools/build_art.gd: assets/sprites/characters.png,
## one row of PuppetRenderer.FRAMES per entry of BAKED (class portraits with
## their default look and starter outfit, then the townsfolk), plus an icon
## in the world atlas for every armor look (GearLooks.icon_slot).
## The player's own sprite is drawn at runtime from their Appearance and gear;
## these rows are portraits (title screen) and the townsfolk.
## BAKED is also where tools/build_content.gd gets each class's default
## appearance (ClassData.default_appearance) and starter outfit.

## [row name, appearance (skin, hair style, hair color, eyes, face), looks]
const BAKED: Array[Array] = [
	[
		"warrior",
		[1, 0, 0, 0, 1],
		[&"squire_helm", &"iron_pauldrons", &"squire_mail", &"mail_chausses", &"leather_boots"]
	],
	[
		"ranger",
		[0, 4, 3, 2, 1],
		[&"woodland_hood", &"leather_jerkin", &"green_cloak", &"travel_trousers", &"leather_boots"]
	],
	[
		"mage",
		[2, 0, 1, 1, 0],
		[&"pointed_hat", &"apprentice_robe", &"dark_trousers", &"soft_shoes"]
	],
	[
		"rogue",
		[1, 0, 1, 4, 0],
		[&"shadow_hood", &"shadow_leathers", &"violet_scarf", &"dark_trousers", &"soft_shoes"]
	],
	[
		"summoner",
		[0, 1, 5, 5, 1],
		[&"spirit_circlet", &"spirit_robe", &"travel_trousers", &"sandals"]
	],
	[
		"druid",
		[3, 1, 4, 2, 2],
		[&"antler_crown", &"moss_mantle", &"bark_robe", &"travel_trousers", &"leather_boots"]
	],
	[
		"merchant",
		[1, 0, 0, 0, 3],
		[&"merchant_cap", &"merchant_apron", &"travel_trousers", &"leather_boots"]
	],
	["smith", [2, 5, 3, 0, 3], [&"smith_apron", &"dark_trousers", &"leather_boots"]],
	["elder", [0, 2, 4, 0, 1], [&"elder_shawl", &"elder_dress", &"soft_shoes"]],
	[
		"scout",
		[1, 3, 2, 1, 2],
		[&"leather_jerkin", &"green_cloak", &"travel_trousers", &"leather_boots"]
	],
	["bogwarden", [2, 2, 2, 0, 3], [&"leather_jerkin", &"dark_trousers", &"leather_boots"]],
	[
		"ashkeeper",
		[3, 5, 0, 1, 3],
		[&"iron_pauldrons", &"leather_jerkin", &"dark_trousers", &"leather_boots"]
	],
	["herbalist", [1, 3, 5, 3, 0], [&"moss_mantle", &"bark_robe", &"travel_trousers", &"sandals"]],
]


static func appearance_of(entry: Array) -> Appearance:
	var v: Array = entry[1]
	return Appearance.create(v[0], v[1], v[2], v[3], v[4])


static func looks_of(entry: Array) -> Array[StringName]:
	var out: Array[StringName] = []
	out.assign(entry[2])
	return out


## Row of `name` in characters.png (-1 if missing).
static func row_of(row_name: String) -> int:
	for i: int in BAKED.size():
		if BAKED[i][0] == row_name:
			return i
	return -1


func build_sheet() -> Image:
	var renderer: PuppetRenderer = PuppetRenderer.new()
	var w: int = PuppetRenderer.W
	var h: int = PuppetRenderer.H
	var sheet: Image = Image.create_empty(
		w * PuppetRenderer.FRAMES, h * BAKED.size(), false, Image.FORMAT_RGBA8
	)
	for row: int in BAKED.size():
		var parts: Array[Dictionary] = PuppetParts.assemble(
			appearance_of(BAKED[row]), looks_of(BAKED[row])
		)
		sheet.blit_rect(
			renderer.sheet(parts), Rect2i(0, 0, w * PuppetRenderer.FRAMES, h), Vector2i(0, row * h)
		)
	return sheet


## Draws an icon for every item look into `atlas` (16 px tiles).
func paint_icons(atlas: Image) -> int:
	var renderer: PuppetRenderer = PuppetRenderer.new()
	var count: int = 0
	for id: StringName in GearLooks.item_looks():
		var cell: Vector2i = GearLooks.icon_slot(id)
		atlas.fill_rect(Rect2i(cell * 16, Vector2i(16, 16)), Color(0, 0, 0, 0))
		atlas.blend_rect(renderer.icon(id), Rect2i(0, 0, 16, 16), cell * 16)
		count += 1
	return count
