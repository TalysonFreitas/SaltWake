extends CharacterBody2D

enum PlayerState { idle, walk, jump, hurt }

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var gameover_timer: Timer = $gameover_timer
@onready var jump_sfx: AudioStreamPlayer2D = $jump_sfx

@export var hud: CanvasLayer 

const knockback_force = 150.0 
const SPEED = 80.0
const JUMP_VELOCITY = -300.0

var invulneravel: bool = false
var status: PlayerState

func _ready() -> void:
	go_to_idle_state()
	await get_tree().process_frame

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	match status:
		PlayerState.idle: idle_state()
		PlayerState.walk: walk_state()
		PlayerState.jump: jump_state()
		PlayerState.hurt: hurt_state()
			
	move_and_slide()

func adicionar_cristal():
	Global.adicionar_cristal(1)

func adicionar_moeda():
	Global.adicionar_moeda(1)

func levar_dano():
	if invulneravel or status == PlayerState.hurt:
		return
	
	if Global.cristais > 0:
		Global.cristais -= 1
		Global.emit_signal("pontuacao_atualizada")
		aplicar_recuo()
		ativar_invulnerabilidade()
	else:
		go_to_hurt_state()


func go_to_idle_state():
	status = PlayerState.idle
	anim.play("idle")
	
func go_to_walk_state():
	status = PlayerState.walk
	anim.play("walk")
	
func go_to_jump_state():
	status = PlayerState.jump
	anim.play("jump")
	if not jump_sfx.playing:
		jump_sfx.play()
	velocity.y = JUMP_VELOCITY

func go_to_hurt_state():
	status = PlayerState.hurt
	anim.play("hurt")
	velocity = Vector2.ZERO
	gameover_timer.start()

func aplicar_recuo():
	status = PlayerState.hurt
	anim.play("hurt")
	velocity.y = -100 
	await get_tree().create_timer(0.2).timeout
	if Global.cristais >= 0 and gameover_timer.is_stopped():
		go_to_idle_state()

func ativar_invulnerabilidade():
	invulneravel = true
	var tween = create_tween().set_loops(5)
	tween.tween_property(anim, "modulate:a", 0.3, 0.1)
	tween.tween_property(anim, "modulate:a", 1.0, 0.1)
	await get_tree().create_timer(1.2).timeout
	invulneravel = false
	anim.modulate.a = 1.0

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("letalarea"):
		levar_dano()
		return

	if area.is_in_group("enemies"):
		var enemy = area.get_parent()
		# Pular no inimigo
		if velocity.y > 0 and global_position.y < (area.global_position.y - 10):
			if enemy.has_method("take_damage"):
				enemy.take_damage()
			elif enemy.has_method("go_to_dead_state"):
				enemy.go_to_dead_state()
			
			velocity.y = JUMP_VELOCITY * 0.6
			go_to_jump_state()
		else:
			# Dano do inimigo
			var direcao_inimigo = (global_position.x - area.global_position.x)
			velocity.x = knockback_force if direcao_inimigo > 0 else -knockback_force
			levar_dano()

func idle_state():
	move()
	if velocity.x != 0: go_to_walk_state()
	elif Input.is_action_just_pressed("jump") and is_on_floor(): go_to_jump_state()
	
func walk_state():
	move()
	if velocity.x == 0: go_to_idle_state()
	elif Input.is_action_just_pressed("jump") and is_on_floor(): go_to_jump_state()

func jump_state():
	move()
	if is_on_floor():
		if velocity.x == 0: go_to_idle_state()
		else: go_to_walk_state()
		
func hurt_state():
	velocity.x = move_toward(velocity.x, 0, 5)
	if not is_on_floor():
		velocity += get_gravity() * get_physics_process_delta_time()
	
func move():
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
		anim.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

func _on_gameover_timeout() -> void:
	get_tree().change_scene_to_file("res://scene/gameover.tscn")
