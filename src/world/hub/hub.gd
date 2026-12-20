extends Level
## Haven, the safe hub town: merchant, stash, elder, and the gate to the caves.
## No enemies. NPC interactions are wired here.

@export var merchant_shop: ShopData

@onready var _merchant: Npc = $World/Merchant
@onready var _stash_chest: Npc = $World/StashChest
@onready var _shop_screen: ShopScreen = $ShopScreen
@onready var _stash_screen: StashScreen = $StashScreen


func _ready() -> void:
	super._ready()
	_merchant.interacted.connect(func(_npc: Npc) -> void: _shop_screen.open_shop(merchant_shop))
	_stash_chest.interacted.connect(func(_npc: Npc) -> void: _stash_screen.open())
	# Coming back from a defeat: full health (the Player heals on _ready too).
	if player.health.current < player.health.max_health:
		player.health.heal(player.health.max_health)
