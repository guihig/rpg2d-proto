class_name PlayerMeals
extends Node
## Eating for the Player: only out of a fight, healing over a few seconds (a hit ends
## that part), then the bonus of the hero's Meal until it wears off.

## Seconds without giving or taking a hit before you can sit down to eat.
const CALM: float = 5.0
const EAT_TIME: float = 8.0
const HEALS: int = 8
## A meal eaten by the drying rack of a full camp lasts this much longer.
const RACK_STRETCH: float = 1.5
const FOOD_COLOR: Color = Color("ffcd75")

var player: Player
var _since_fight: float = CALM
var _heals_left: int = 0
var _heal_each: float = 0.0
var _next_heal: float = 0.0


func _ready() -> void:
	player.hurtbox.hurt.connect(func(_info: DamageInfo) -> void: _on_hurt())
	EventBus.enemy_damaged.connect(func(_info: DamageInfo) -> void: _since_fight = 0.0)
	player.health.died.connect(player.character.meal.end)


func _physics_process(delta: float) -> void:
	_since_fight += delta
	var meal: Meal = player.character.meal
	var had: MealData = meal.item
	meal.tick(delta)
	if had != null and meal.item == null:
		_say("%s wears off" % had.display_name)
	if _heals_left <= 0:
		return
	_next_heal -= delta
	if _next_heal <= 0.0:
		_next_heal += EAT_TIME / HEALS
		_heals_left -= 1
		player.health.heal(roundi(_heal_each))


func is_eating() -> bool:
	return _heals_left > 0


func is_calm() -> bool:
	return _since_fight >= CALM


## Why the hero can't eat now ("" = they can).
func problem() -> String:
	if player.health.is_dead():
		return "Too late for that"
	return "Not during a fight" if not is_calm() else ""


## Eats the meal in inventory slot `index`. True if it is gone from there.
func eat(index: int) -> bool:
	var stack: ItemStack = player.character.inventory.slots[index]
	var dish: MealData = stack.item as MealData if stack != null else null
	if dish == null:
		return false
	var why: String = problem()
	if why != "":
		Audio.play(&"denied")
		_say(why)
		return false
	player.character.inventory.take(index, 1)
	player.character.meal.eat(dish, _stretch())
	_heals_left = HEALS
	_heal_each = maxf(1.0, dish.heal_share * player.health.max_health / HEALS)
	_next_heal = 0.0
	Audio.play(&"eat")
	_say(dish.display_name)
	return true


## Longer in a full camp, or at home once there is a kitchen.
func _stretch() -> float:
	var character: Character = player.character
	if player.owner is HomeInterior and character.home.has_room(Homestead.KITCHEN):
		return Homestead.TABLE_STRETCH
	var rack: bool = character.camp.is_full()
	if rack and CampSite.around(get_tree(), player.global_position) != null:
		return RACK_STRETCH
	return 1.0


func _on_hurt() -> void:
	_since_fight = 0.0
	_heals_left = 0


func _say(text: String) -> void:
	Fx.float_text(player.get_parent(), player.global_position + Vector2(0, -10), text, FOOD_COLOR)
