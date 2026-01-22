extends Area2D

@export var valor_cristal = 1 
@onready var colleted_cristal_sfx: AudioStreamPlayer2D = $colleted_cristal_sfx

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		coletar(body)

func coletar(player: Node2D):
	if player.has_method("adicionar_cristal"):
		player.adicionar_cristal()
	
	visible = false
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	
	if colleted_cristal_sfx:
		colleted_cristal_sfx.play()
		await colleted_cristal_sfx.finished
	
	queue_free()
