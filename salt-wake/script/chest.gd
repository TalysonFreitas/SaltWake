extends Area2D

const CRISTAL_SCENE = preload("res://scene/cristal.tscn") 

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var open_sfx: AudioStreamPlayer2D = $open_sfx

var ja_abriu: bool = false

func _ready():
	anim_sprite.play("close")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and ja_abriu == false:
		interagir()

func interagir():
	ja_abriu = true
	
	open_sfx.play()
	anim_sprite.play("open")
	
	await anim_sprite.animation_finished
	
	spawn_cristal()
	
	print("Baú aberto! Criando cristal.")
	
	await get_tree().create_timer(0.5).timeout
	
	queue_free()

func spawn_cristal():
	var novo_cristal = CRISTAL_SCENE.instantiate()
	
	novo_cristal.position = position + Vector2(0, -10)
	
	get_parent().add_child(novo_cristal)
	
