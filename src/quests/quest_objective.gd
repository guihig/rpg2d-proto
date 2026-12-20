class_name QuestObjective
extends Resource
## One goal of a quest. KILL counts kills of `target` (EnemyData.id) after the
## quest is accepted; COLLECT checks the bag for `target` (ItemData.id) and
## takes the items on turn-in.

enum Kind { KILL, COLLECT }

@export var kind: Kind = Kind.KILL
@export var target: StringName
@export var count: int = 1
## Shown in the tracker, e.g. "Cave spiders slain".
@export var label: String = ""
