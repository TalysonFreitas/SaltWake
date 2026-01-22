extends CharacterBody2D

enum State { IDLE, WALK, ATTACK, DEAD }
var current_state = State.WALK

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var walk_detector: RayCast2D = $WallDetector
@onready var ground_detector: RayCast2D = $GroundDetector
@onready var hitbox: Area2D = $Hitbox
@onready var player_detector: RayCast2D = $PlayerDetector 
@onready var bone_spawn_point: Marker2D = $BoneSpawnPoint
@onready var attack_cooldown: Timer = $AttackCooldown
@onready var dead_sfx: AudioStreamPlayer2D = $dead_sfx
@onready var bone_sfx: AudioStreamPlayer2D = $bone_sfx

@export var bone_scene: PackedScene = preload("res://scene/bone.tscn")

const SPEED = 30.0
const GRAVITY = 980.0
var direction = 1 
var has_attacked = false 
var spawn_x_offset: float

func _ready():
	spawn_x_offset = abs(bone_spawn_point.position.x)
	if spawn_x_offset == 0: spawn_x_offset = 20.0
	
	# Alcance da visão do esqueleto
	player_detector.target_position = Vector2(80, 0)
	attack_cooldown.one_shot = true

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	match current_state:
		State.IDLE:
			handle_idle_state()
		State.WALK:
			handle_walk_state()
		State.ATTACK:
			handle_attack_state()
		State.DEAD:
			velocity.x = 0
	
	move_and_slide()

func handle_idle_state():
	anim.play("idle")
	velocity.x = 0
	check_for_player_and_flip()
	
	if not player_detector.is_colliding():
		go_to_walk_state()
	elif attack_cooldown.is_stopped():
		go_to_attack_state()

func handle_walk_state():
	velocity.x = SPEED * direction
	anim.play("walk")
	check_for_player_and_flip()

	if player_detector.is_colliding() and attack_cooldown.is_stopped():
		go_to_attack_state()
	elif is_on_floor():
		if walk_detector.is_colliding() or not ground_detector.is_colliding():
			flip()

func handle_attack_state():
	velocity.x = 0 
	anim.play("attack")
	bone_sfx.play()
	check_for_player_and_flip()
	
	if anim.animation == "attack" and anim.frame == 2 and not has_attacked:
		shoot_bone()
		has_attacked = true
		attack_cooldown.start()
	
	if anim.frame == anim.sprite_frames.get_frame_count("attack") - 1:
		go_to_idle_state()

func go_to_idle_state():
	current_state = State.IDLE

func go_to_walk_state():
	current_state = State.WALK

func go_to_attack_state():
	if current_state != State.ATTACK:
		current_state = State.ATTACK
		has_attacked = false 

func flip():
	direction *= -1
	anim.flip_h = (direction == -1)
	walk_detector.target_position.x = abs(walk_detector.target_position.x) * direction
	ground_detector.position.x = abs(ground_detector.position.x) * direction
	bone_spawn_point.position.x = spawn_x_offset * direction

func check_for_player_and_flip():
	player_detector.target_position.x = abs(player_detector.target_position.x) * direction
	if player_detector.is_colliding():
		var player = player_detector.get_collider()
		if player:
			var dist_x = player.global_position.x - global_position.x
			if abs(dist_x) > 10:
				var player_dir = sign(dist_x)
				if player_dir != direction:
					flip()

func shoot_bone():
	if bone_scene:
		var bone_instance = bone_scene.instantiate()
		get_parent().add_child(bone_instance)
		bone_instance.global_position = bone_spawn_point.global_position
		if bone_instance.has_method("setup"):
			bone_instance.setup(direction)

func go_to_dead_state():
	if current_state == State.DEAD: return
	current_state = State.DEAD
	anim.play("dead")
	dead_sfx.play()
	hitbox.set_deferred("monitoring", false)
	set_collision_mask_value(2, false)
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _on_hitbox_body_entered(body):
	if body.is_in_group("player") or body.name == "player":
		if body.velocity.y > 50:
			go_to_dead_state()
			body.velocity.y = -300
		else:
			if body.has_method("levar_dano"):
				body.levar_dano()
