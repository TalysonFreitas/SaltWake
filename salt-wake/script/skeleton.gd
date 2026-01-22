extends CharacterBody2D

enum State { WALK, DEAD }
var current_state = State.WALK

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var walk_detector: RayCast2D = $WalkDetector
@onready var ground_detector: RayCast2D = $GroundDetector
@onready var hitbox: Area2D = $hitbox
@onready var dead_sfx: AudioStreamPlayer2D = $dead_sfx

const SPEED = 40.0
const GRAVITY = 980.0
var direction = 1 

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	match current_state:
		State.WALK:
			handle_movement()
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
	if current_state == State.DEAD:
		return
		
	current_state = State.DEAD
	anim.play("dead")
	dead_sfx.play()
	
	hitbox.set_deferred("monitoring", false)
	hitbox.set_deferred("monitorable", false)
	
	set_collision_mask_value(2, false) 
	
	walk_detector.enabled = false
	ground_detector.enabled = false
	
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _on_hitbox_body_entered(body):
	if body.is_in_group("player") or body.name == "player":
		if body.velocity.y > 50:
			take_damage()
			body.velocity.y = -300 
		else:
			if body.has_method("levar_dano"):
				body.levar_dano()
