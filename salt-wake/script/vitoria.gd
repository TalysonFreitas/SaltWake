extends Control

@onready var winner_sfx: AudioStreamPlayer2D = $winner_sfx

func _ready() -> void:
	winner_sfx.play()

func _on_texture_button_button_up() -> void:
	get_tree().change_scene_to_file("res://scene/intro.tscn")


func _on_texture_button_2_button_up() -> void:
	get_tree().change_scene_to_file("res://scene/mapa.tscn")
	
func _on_texture_button_3_button_up() -> void:
	get_tree().change_scene_to_file("res://script/creditos.tscn")
