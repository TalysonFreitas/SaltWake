extends Area2D

@export var moedas_necessarias = 35   # Quantidade para vencer
@export var valor_do_cristal = 5     # Quanto cada cristal vale em moedas no final

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Global.converter_cristais_em_moedas(valor_do_cristal)
		if Global.moedas >= moedas_necessarias:
			ganhar_jogo()
		else:
			get_tree().change_scene_to_file("res://scene/gameover.tscn")
func ganhar_jogo():
	get_tree().change_scene_to_file("res://scene/vitoria.tscn")
