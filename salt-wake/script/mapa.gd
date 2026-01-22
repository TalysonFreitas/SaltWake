extends Node2D

@onready var grassland_theme_sfx: AudioStreamPlayer2D = $grassland_theme_sfx

func _ready() -> void:
	grassland_theme_sfx.play()
