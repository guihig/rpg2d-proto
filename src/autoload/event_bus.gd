extends Node
## Global signals for events that cross systems (quests, XP, UI, audio…).
## Local wiring (a hurtbox telling its own health) must NOT go through here.

@warning_ignore_start("unused_signal")

# Combat
signal enemy_killed(enemy: Node, position: Vector2)
## Any enemy took damage (info.source tells who dealt it; used for skill XP).
signal enemy_damaged(info: DamageInfo)
## The player broke an enemy's cast (spell: SpellData).
signal cast_interrupted(enemy: Node, spell: Resource)
signal player_damaged(info: DamageInfo)
signal player_died

# Progression
signal player_leveled(level: int)
signal skill_xp_gained(skill_id: StringName, amount: int)
signal skill_leveled(skill_id: StringName, level: int)
signal xp_gained(amount: int)

# Items & quests
signal item_picked_up(item: Resource)
## Something went into the hero's bags: an ItemStack of what and how many (the loot feed).
signal loot_gained(stack: RefCounted)
## Gold the hero found or was paid (not sales: the loot feed).
signal gold_gained(amount: int)
## A crafting station made something (audio, future "craft X" quests).
signal item_crafted(item_id: StringName)
signal quest_updated(quest_id: StringName)
## The player walked into another open-world zone (ZoneData.id).
signal zone_entered(zone_id: StringName)
## The player reached a place: a zone (on entering) or a Landmark. Quests
## with EXPLORE objectives listen to this.
signal place_reached(place_id: StringName)

signal echo_used(echo: Resource)
## A class skill (keys 1–3) was cast / became available on level up.
signal skill_used(skill: Resource)
signal skill_unlocked(skill: Resource)

@warning_ignore_restore("unused_signal")
