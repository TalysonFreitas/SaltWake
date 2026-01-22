extends Area2D

@export var valor = 1
@onready var coleted_coin_sfx: AudioStreamPlayer2D = $coleted_coin_sfx

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		coletar(body)

func coletar(player: Node2D):
	if Global.has_method("adicionar_moeda"):
		Global.adicionar_moeda(valor)
	else:
		Global.moedas += valor
		if Global.has_signal("pontuacao_atualizada"):
			Global.emit_signal("pontuacao_atualizada")
	
	if coleted_coin_sfx:
		coleted_coin_sfx.play()
	
	visible = false
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	
	if coleted_coin_sfx:
		await coleted_coin_sfx.finished
	
	queue_free()
