extends CharacterBody2D

const SPEED = 80.0    
const JUMP_FORCE = -200.0 
const GRAVITY = 600.0

var direction = 1

func setup(dir):
	direction = dir
	velocity.x = SPEED * direction
	velocity.y = JUMP_FORCE
	
	if not is_node_ready():
		await ready
		
	if has_node("Sprite2D"):
		$Sprite2D.flip_h = (direction == -1)

func _physics_process(delta):
	velocity.y += GRAVITY * delta
	
	if has_node("Sprite2D"):
		$Sprite2D.rotation += 15 * delta * direction

	move_and_slide()
	
	if is_on_floor() or is_on_wall():
		queue_free()

func _on_hit_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") or body.name == "player":
		if body.has_method("levar_dano"):
			body.levar_dano()
		queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()
