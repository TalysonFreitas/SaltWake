extends Node2D

@onready var tropic_sfx: AudioStreamPlayer2D = $tropic_sfx

func _ready() -> void:
	tropic_sfx.play()
