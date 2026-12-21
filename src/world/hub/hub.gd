extends Level
## Haven, the safe hub town: merchant, forge, stash, elder, and the gate to the caves.
## No enemies. NPC interactions are wired here.

@export var merchant_shop: ShopData
@export var forge_recipes: RecipeBook

@onready var _merchant: Npc = $World/Merchant
@onready var _stash_chest: Npc = $World/StashChest
@onready var _forge: Npc = $World/Forge
@onready var _shop_screen: ShopScreen = $ShopScreen
@onready var _stash_screen: StashScreen = $StashScreen
@onready var _craft_screen: CraftScreen = $CraftScreen


func _ready() -> void:
	super._ready()
	_merchant.interacted.connect(func(_npc: Npc) -> void: _shop_screen.open_shop(merchant_shop))
	_stash_chest.interacted.connect(func(_npc: Npc) -> void: _stash_screen.open())
	_forge.interacted.connect(func(_npc: Npc) -> void: _craft_screen.open_book(forge_recipes))
	# Coming back from a defeat: full health (the Player heals on _ready too).
	if player.health.current < player.health.max_health:
		player.health.heal(player.health.max_health)
