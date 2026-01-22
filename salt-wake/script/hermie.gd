extends CharacterBody2D

enum State { WALK, HIDING, DEAD }
var current_state = State.WALK

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var walk_detector: RayCast2D = $WalkDetector
@onready var ground_detector: RayCast2D = $GroundDetector
@onready var timer: Timer = $EsconderTimer

const SPEED = 40.0
const GRAVITY = 980.0
var direction = 1 
@export var tempo_escondido = 3.0

func _ready():
	walk_detector.enabled = true
	ground_detector.enabled = true
	
	# CONEXÃO FORÇADA: Garante que o timer funcione mesmo se você esqueceu de ligar no editor
	if not timer.timeout.is_connected(_on_esconder_timer_timeout):
		timer.timeout.connect(_on_esconder_timer_timeout)

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	match current_state:
		State.WALK:
			handle_movement()
		State.HIDING:
			velocity.x = 0
			# Garante que ele fique no último frame da animação de esconder (dentro da concha)
			if anim.animation == "hiding" and anim.frame < anim.sprite_frames.get_frame_count("hiding") - 2:
				pass # Deixa tocar a animação
			else:
				anim.stop() # Para no último frame
				anim.frame = anim.sprite_frames.get_frame_count("hiding") - 2

		State.DEAD:
			velocity.x = 0
	
	move_and_slide()

func handle_movement():
	velocity.x = SPEED * direction
	anim.play("walk")

	if is_on_floor():
		if walk_detector.is_colliding() or not ground_detector.is_colliding():
			flip()

func flip():
	direction *= -1
	anim.flip_h = (direction == -1)
	walk_detector.target_position.x = abs(walk_detector.target_position.x) * direction
	ground_detector.position.x = abs(ground_detector.position.x) * direction

func take_damage():
	if current_state == State.WALK:
		entrar_na_concha()
	elif current_state == State.HIDING:
		morrer()

func entrar_na_concha():
	current_state = State.HIDING
	anim.play("hiding")
	timer.wait_time = tempo_escondido
	timer.start()
	
	walk_detector.enabled = false
	ground_detector.enabled = false

func morrer():
	current_state = State.DEAD
	timer.stop()
	anim.play("dead") 
	
	set_collision_layer_value(2, false)
	set_collision_mask_value(2, false)
	
	await get_tree().create_timer(0.2).timeout
	queue_free()

func _on_esconder_timer_timeout():
	print("Timer acabou! Caranguejo saindo...")
	if current_state == State.DEAD: return
	
	if anim.sprite_frames.has_animation("saindo"):
		anim.play("saindo")
		await anim.animation_finished
	
	current_state = State.WALK
	walk_detector.enabled = true
	ground_detector.enabled = true

func _on_hitbox_body_entered(body):
	if body.is_in_group("player") or body.name == "player":
		if body.velocity.y > 0:
			take_damage()
			body.velocity.y = -300 
		else:
			if current_state == State.WALK:
				if body.has_method("levar_dano"):
					body.levar_dano()
