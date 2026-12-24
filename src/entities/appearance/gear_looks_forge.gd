class_name GearLooksForge
extends RefCounted
## Armor looks for GearLooks (same format) that fill the gaps in the smith's
## metal sets: a cape for iron, a cape and pauldrons for steel, boots for obsidian.
## The rest of those sets is in GearLooks and GearLooksLoot. On the body:
## assets/_source/heroes/gear_forge.txt; items: tools/content/mining_content.gd.
## Icons fill the rows from ICON_ROW on: append new looks at the end.

const ICON_ROW: int = 122


static func all() -> Array[Array]:
	return [
		[&"ironlink_cape", GearLooksLoot.cloak("234", "5w")],
		[&"steel_pauldrons", {"parts": GearLooksLoot.pauldrons("45w")}],
		[&"steelguard_cape", GearLooksLoot.cloak("bB5", "5w")],
		[&"obsidian_sabatons", {"parts": [], "boots": "KRq"}],
	]
