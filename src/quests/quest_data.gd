class_name QuestData
extends Resource
## Static definition of a quest (data/quests/*.tres). Progress lives in QuestLog.

@export var id: StringName
@export var title: String
## Which NPC offers and accepts it (matches Npc.display_name).
@export var giver: String
@export var objectives: Array[QuestObjective] = []
## Quest ids that must be finished before this one is offered.
@export var requires: Array[StringName] = []
@export var offer_lines: PackedStringArray = []
@export var reminder_lines: PackedStringArray = []
@export var complete_lines: PackedStringArray = []
@export_group("Rewards")
@export var reward_gold: int = 0
@export var reward_xp: int = 0
@export var reward_items: Array[ItemData] = []
## -1 = none; else one random piece of gear of this rarity the class can use.
@export var reward_gear_rarity: int = -1
## The land that piece is from (EquipmentData.tier).
@export var reward_gear_tier: int = 1
