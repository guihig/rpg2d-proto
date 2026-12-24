class_name FireSound
extends AudioStreamPlayer2D
## The crackle of a campfire, heard only close by.

const FIRE: AudioStream = preload("res://assets/audio/ambience/fire.ogg")
const HEARD_FROM: float = 150.0


func _ready() -> void:
	(FIRE as AudioStreamOggVorbis).loop = true
	stream = FIRE
	bus = SoundMix.AMBIENCE
	max_distance = HEARD_FROM
	attenuation = 2.0
	volume_db = 2.0
	play(randf() * FIRE.get_length())
