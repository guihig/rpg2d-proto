class_name PlayerState
extends State
## Base for player states: typed access to the Player.

var player: Player:
	get:
		return actor as Player
