extends Control

@onready var intro_sfx: AudioStreamPlayer2D = $intro_sfx

func _ready() -> void:
	intro_sfx.play()

func _on_texture_button_button_up():
	get_tree().change_scene_to_file("res://scene/mapa.tscn")


func _on_texture_button_3_button_up() -> void:
	get_tree().change_scene_to_file("res://script/creditos.tscn")
