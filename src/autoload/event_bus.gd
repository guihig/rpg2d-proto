extends Node
## Global signals for events that cross systems (quests, XP, UI, audio…).
## Local wiring (a hurtbox telling its own health) must NOT go through here.

@warning_ignore_start("unused_signal")

# Combat
signal enemy_killed(enemy: Node, position: Vector2)
signal player_damaged(info: DamageInfo)
signal player_died

# Progression
signal player_leveled(level: int)
signal skill_xp_gained(skill_id: StringName, amount: int)

# Items & quests
signal item_picked_up(item: Resource)
signal quest_updated(quest_id: StringName)

@warning_ignore_restore("unused_signal")
