extends Control

@onready var creditos_sfx: AudioStreamPlayer2D = $creditos_sfx

func _ready() -> void:
	creditos_sfx.play()

func _on_texture_button_button_up() -> void:
	get_tree().change_scene_to_file("res://scene/intro.tscn")
