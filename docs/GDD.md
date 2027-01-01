# Game Design Document (draft)

## Elevator pitch
A fast, readable top-down action RPG. You pick a class, leave a small hub town and dive
into short dungeon runs full of projectile patterns. You come back with loot, train skills
by using them and grow a character that feels distinctly yours.

## Pillars
1. **Snappy combat.** Real-time, readable telegraphs, dodge-or-tank decisions. Every hit feels good (hitstop, flash, knockback, numbers).
2. **Loot you want to pick up.** Small, meaningful item pool with clear tiers. Little filler. Your class can use most drops (this fixes RotMG's complaint about loot for other classes).
3. **Progress by doing.** Skills level from use, RuneScape-style, on top of a character level.
4. **Short sessions.** One dungeon run takes 5–15 minutes, which suits a GBA-style handheld feel.

## What we take from each inspiration
| Source | Mechanic we adapt | Our twist |
|---|---|---|
| Shining Soul II | Hub town ↔ dungeons, class choice, **charged attacks**, equippable "souls" every class can use, weapon-type skills | "Echoes": rare equippable spirits with an active ultimate and a passive bonus |
| Realm of the Mad God | Bullet-pattern enemies, fast move-shoot-loot loop, tiered loot bags, permadeath | Permadeath is an **optional Hardcore mode** only |
| World of Warcraft | Distinct class identity, quest givers, elites and bosses with mechanics and telegraphs, talents | A talent wheel shared by the classes |
| RuneScape | Skills levelled by use, gathering and crafting | Non-combat skills (Mining, Skinning, Fishing, Cooking, Herbalism, Blacksmithing, Leatherworking, Alchemy) that feed gear and consumables |

## Core loop
Hub (shop, craft, quests, stash) → choose a dungeon → fight, loot and level skills → boss → return (or die: lose the run's unbanked loot, or the character in Hardcore) → craft and upgrade → repeat.

## Classes (6)
- **Warrior**: melee, a charged spin, high defense. Uses swords, axes, hammers, daggers and shields; shoots a bow or crossbow on the side.
- **Ranger**: ranged, a charged piercing volley, mobility. Lives by the bow or crossbow; a spear or dagger for when the arrows run out.
- **Mage**: projectile spells, a charged nova, the most magic. Uses a staff and a wand.
- **Rogue**: very fast melee stabs, high crit. Charged **Shadowstep**: dash through enemies, untouchable, hitting all of them. Uses daggers, and a bow or crossbow.
- **Summoner**: weak bolts. Charged **Bind Spirit** (mana): spirits orbit you and shoot nearby enemies for 15 s (2 at a time). Uses a rod and a wand.
- **Druid**: sturdy caster with short thorn spreads. Charged **Bloom** (mana): heal yourself and burst a ring of thorns. Uses a totem or staff and a wand.

**Ranged weapons** have their own slot. C (middle mouse, right stick click) shoots for everyone;
the ranger and the casters also shoot with the normal attack. Bows are quick, crossbows slow and
heavy (x1.5, pierce 1). Both use **arrows**, bought or made at the forge; wands need none.
| Arrow | Damage | From |
|---|---|---|
| Plain | +0 | shops, 25 for 3 gold; forge, 30 from an iron ore |
| Barbed | +1 | shops, 25 for 12 gold; forge (Blacksmithing 2) |
| Ember | +2, pierces 1 | forge only (Blacksmithing 4), 40 at a time |

A shot costs an arrow, the volley two, skills none. The best arrows go first unless you pick a
stack in the bag. With none left the ranger fights with the spear in hand; the others lose only C.

**Things and magic:** arrows, stones and knives fly straight and fast, shove, meet all of the
target's defense and stick where they land. Magic glows, bends toward its target (the heroes'
basic bolts and spirits), meets half of the defense and bursts. Enemy bullets of both kinds have a red rim.

Each class has a basic attack, a charged attack, 3 active skills, 1 Echo slot and a start on the talent wheel.

Active skills (keys 1–3; unlock at levels 1 / 3 / 5; cooldown, some cost mana):
| Class | 1 | 2 | 3 |
|---|---|---|---|
| Warrior | Shield Rush (dash strike, 5 s) | Quake (shard ring, 8 s) | Battle Cry (+40% attack, +3 defense, 8 s; 22 s) |
| Ranger | Piercing Shot (pierces 5, 3 s, 2 MP) | Vault (leap back, untouchable, 6 s) | Arrow Storm (3 fans of 7, 12 s, 6 MP) |
| Mage | Ember Bolt (heavy piercing bolt, 2.5 s, 4 MP) | Blink (teleport 72 px, 6 s, 4 MP) | Arcane Storm (4 turning rings, 14 s, 10 MP) |
| Rogue | Knife Fan (ring of 8 knives, 4 s) | Smoke Veil (1 s untouchable, +30% speed; 14 s) | Killer Instinct (+40% crit, +0.5 crit damage, 6 s; 20 s) |
| Summoner | Spirit Lash (3 bolts, 2.5 s, 3 MP) | Call the Pack (2 spirits, 18 s, 12 MP) | Soul Ward (+4 defense, +25% magic, 10 s; 20 s, 8 MP) |
| Druid | Bramble Ring (slow thorn ring, 6 s, 4 MP) | Rejuvenate (heal 8 + 2× magic, 14 s, 6 MP) | Barkskin (+5 defense, +20% magic, 10 s; 24 s, 6 MP) |
Interrupts (F, from level 1): break the spell an enemy is casting and lock its spells. Each class
has its own way, and those who send someone need them alive:
| Class | Interrupt | How | Reach | Cooldown | Lock |
|---|---|---|---|---|---|
| Warrior | Shield Bash | stuns for 2.5 s, also a foe that isn't casting | 44 px | 10 s | 4 s |
| Rogue | Throat Jab | steps in and strikes | 56 px | 8 s | 3 s |
| Mage | Spellbreak | from afar, longest lock | 170 px | 16 s | 6 s |
| Ranger | Hound's Leap | the hound, always at heel, leaps; if it falls it is back after 15 s | 170 px | 12 s | 4 s |
| Summoner | Spirit Snare | spends one bound spirit | 160 px | 8 s | 5 s |
| Druid | Rootbind | F raises a treant (8 mana, 45 s); then its roots do it | 130 px from the treant | 10 s | 4 s |

The hound and the treant fight a little and have a life bar: enemies don't hunt them, but
swings, bolts and fire that reach them hurt.

Warrior and Rogue skills cost no mana (their pools are tiny); cooldowns gate them.

## Combat
- 8-directional movement. Dodge roll with i-frames and a stamina cost.
- Hitbox/Hurtbox areas. Damage = f(attack, weapon, skill level, defense, resistances, crit).
- Enemy types: **melee** (telegraphed lunge), **ranged** (quick shots, any hit stops them) and
  **caster** (1–2 s casts that ignore hits; only an interrupt stops them), or a mix of two.
  Spells are wide patterns, fire or mire underfoot, and heals for hurt allies. Nests hatch by
  casting. Heavy fighters are **steady**: hits don't stop a lunge they have started, a stun does. A cast that gets through hits 2.2x as hard as a shot with a third more bullets, and
  heals mend every hurt ally around. Later: elite modifiers.
- Enemy life is set in hits: an enemy of your level takes 4 (bats, spiders, dewlings) to 11
  (sentinels) basic attacks, most of them 6–7. In the Amberlands it is 8–12, and 18 for a colossus.
- Heavy boss blows show a shielded cast bar: dodge them, they can't be interrupted. A boss
  whose cast is broken stands open for 1.2 s.
- Bosses: 2–3 phases with telegraphed patterns, fought like a bullet hell: dense patterns that
  always leave a way through (a wall has a door, mines hang before they turn, a leap marks where
  it lands), three signature attacks each (one more per phase), attacks chained in later phases,
  circling you while they shoot, and a quicker last stand below 15%. Their hits meet half your
  armor. Heavy signature shots wear a dark ring: a swing can't cut them.
- Melee against bullets: a slash cuts enemy bullets inside its arc (24 px, during most of
  the swing), a charged spin cuts all around. Kiting enemies back off at 60% speed, so a
  melee hero can catch them.

## Loot
- Rarity tiers: Common, Uncommon, Rare, Epic, Legendary. An epic or legendary drops from under 1% of
  kills (elites included); bosses drop from their own lists. Legendary gear has a power of its own
  (one or two weapons and two armor pieces per class) and only drops; Echoes are legendary too.
- Sets: a class's legendaries are one set (2 pieces keep you alive, 3 feed how it fights).
- Weighted loot tables per enemy/boss with sub-tables. Drops bias toward your class (~70%).
- Item = base type + random affixes (1–3 by rarity; armor 1–2).

## Progression
- Character level 1–50 (MVP: 1–10). Several zones for every level, in different lands.
- Skill levels 1–50 by use (weapon skills, magic schools, gathering).
  Non-combat skills so far: Mining (veins outdoors and rich ones in dungeons), Blacksmithing
  (bars, metal gear, improving gear), Skinning (bodies of beasts), Leatherworking (light armor, robes,
  bags, patches, the quiver), Herbalism (each zone's herb needs a level) and Alchemy
  (potions at Wren's cauldron). Fishing (ripples, a float to watch,
  big fish that fight back) and Cooking (a pot at every campfire; one meal at a time, a bonus for ten
  minutes).
- Your own camp: a campfire, a tent or a full camp almost anywhere outdoors, one at a time. It is a safe
  place to rest, cook and wake up after dying; the better kits add bonus experience, a chest and longer meals.
- Your own house: a plot for sale in each land, one house that carters move between them. It grows room by room
  (kitchen, storeroom, workshop, trophy hall) and is a gold and materials sink that saves walking, not a source of
  power. You wake there when it is nearest.
- Farming: garden beds on each plot. Plant, water if you pass by, harvest a half or whole day later; nothing
  withers, so it never punishes staying away. Vegetables feed the kitchen, herbs the cauldron, and each land's
  soil suits other plants, which is a reason to own land in several.
- Day and night (20-minute days on the world clock): night outdoors is darker (a lantern
  lights the way), camps fight a level higher for more XP, wisps and shades come out, and
  moonpetals open. Risk for reward; nothing forces you out at night. Campfires (Haven and
  the outposts, or your own) let you rest until dawn or nightfall, after six hours awake.
- Nameplates over every enemy: name, level (colored by how it compares to yours), life and
  casts. The life bar is violet for casters, amber for ranged, red for melee, with a small sign
  per role. The cast bar is gold when your interrupt is ready (it shows F on the one it would
  hit), rust while it isn't, with a tick where it will be, and grey with a shield if the cast
  can't be interrupted.
- Talents: one big circular wheel shared by all classes. Each class starts at its own point,
  has ten talents only it can take, and can grow into any other wedge. Two points per character
  level after the first, plus one per 5 levels of the class's attack skill and of Defense.
  Refunds are free. Every capstone has a cost.

## Scope
## Dungeons
All seven are instances laid out like a small zone, not a row of rooms, and share these rules:
- **Areas in loops.** A safe village in the middle; every other area can be reached two ways.
- **Lieutenants in any order.** Bosses in their own corners. One of two (Burrows, Cistern, Belfry) or
  two of three (Hollow, Heart, Tombs, Gullet) open the last gate; the rest are optional, but the last boss has 30% more
  HP for each one left alive.
- **A run is saved.** Kills last until a new run, through death, leaving and quitting. A new run
  starts at the forgetting stone, or when you return after the last boss's death. The
  raid is the exception: one run per in-game day.
- **Loot.** Each boss has a fixed, visible list and drops exactly one item of it per run, always
  one your class can use. Those items drop nowhere else.
- **Sets.** Pieces of a set are spread over all of a dungeon's bosses, so every boss matters to
  everyone. Five-piece sets give bonuses at 2 and 4, so one slot stays free.

| Dungeon | Levels | Village | Lieutenants | Last boss | Sets |
|---|---|---|---|---|---|
| The Burrows | 2–4 | Propside, miners who stayed | Gnawjaw, the Rootknot | the Overburden | Delver, Rootwoven (4 pieces, bonuses at 2 and 3) |
| The Hollow | 4–6 | the Lampless | the Threadmother, the Lantern Eater, the Drowned Bellringer | the Pale Regent | Bellwarden, Threadstalker, Lampwright |
| The Warden's Heart (raid) | 8–9 | the Last Fire, a war camp | the Cinder Maw, the Ashen Vow, the Marrow Choir | the Hollow Warden | Vowkeeper, Slagscale, Marrowsong (epic) |

The Warden's own list also holds each class's legendaries. The Hollow's sets:
  Bellwarden (tough), Threadstalker (crits and dodges), Lampwright (skills and mana).

**MVP / vertical slice:** 1 hub, 2 dungeons + 1 boss, 3 classes, ~30 items, 6 enemy types, save/load.
**Out of scope for now:** multiplayer, procedural world, story beyond flavor text, controller remapping UI.

## Open questions
- Procedural or hand-made dungeon rooms? (Decided: fixed, hand-laid maps; see Dungeons.)
- ~~Art: original or a CC0 placeholder pack?~~ Original pixel art, generated from text sources (see `ART_PIPELINE.md`).
- Working title and setting/lore.
