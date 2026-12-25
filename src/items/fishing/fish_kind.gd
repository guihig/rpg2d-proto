class_name FishKind
extends Resource
## Another fish that bites in a water beside its main one (FishingData.others).

@export var item: ItemData
## Fishing level it takes, from which it starts to bite.
@export_range(1, 50) var skill_level: int = 1
@export var xp: int = 10
## How often, next to the main fish's 100.
@export var weight: float = 20.0
@export var night_only: bool = false
## 1 = it always fights, and comes alone; the others bring three when they do.
@export_range(0.0, 1.0) var fight_chance: float = 0.12
@export var strength: float = 1.0


## Rare ones come more often to a lucky rod.
func pull_of(luck: float) -> float:
	if item.rarity < ItemData.Rarity.RARE:
		return weight
	return weight * (1.0 + 0.5 * (luck - 1.0))
