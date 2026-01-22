extends Control

@onready var gameover_sfx: AudioStreamPlayer2D = $gameover_sfx
@onready var gameover_music: AudioStreamPlayer2D = $gameover_music

func _ready() -> void:
	gameover_music.play()
	gameover_sfx.play()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _on_reset_button_up() -> void:
	reset_global_data()
	get_tree().change_scene_to_file("res://scene/mapa.tscn")

func _on_exit_button_up() -> void:
	reset_global_data()
	get_tree().change_scene_to_file("res://scene/intro.tscn")

func reset_global_data():
	Global.moedas = 0
	Global.cristais = 0
	if Global.has_signal("pontuacao_atualizada"):
		Global.emit_signal("pontuacao_atualizada")
