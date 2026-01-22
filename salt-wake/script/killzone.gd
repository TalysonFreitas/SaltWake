extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Global.moedas = 0
		Global.cristais = 0
		Global.emit_signal("pontuacao_atualizada")
		if body.has_method("go_to_hurt_state"):
			body.go_to_hurt_state()
