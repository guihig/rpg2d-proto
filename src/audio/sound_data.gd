class_name SoundData
extends Resource
## One sound effect and how it is played. Written by tools/build_audio.gd into
## data/audio/sounds.tres (SoundBank).

@export var id: StringName
## The same sound in a few takes; one is picked at random.
@export var files: PackedStringArray = PackedStringArray()
@export var volume_db: float = 0.0
## Random change of pitch each time (0.06 = up to 6% up or down).
@export var jitter: float = 0.06
## Not again within this many seconds (a wide swing hitting ten enemies).
@export var gap: float = 0.03
## Audio bus: &"Effects", or &"Interface" for menus.
@export var bus: StringName = &"Effects"
