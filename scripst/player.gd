extends CharacterBody2D

enum PlayerState {
	idle,
	walk,
	jump,
	fall,
	duck,
	slide,
	wall,
	swimming,
	hurt,
	dead
}

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var hitbox_collision_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var left_wall_detector: RayCast2D = $LeftWallDetector
@onready var rigth_wall_detector: RayCast2D = $RigthWallDetector

@onready var reload_timer: Timer = $ReloadTimer

@onready var hud = get_tree().get_first_node_in_group("hud")

@export var max_speed = 80.0
@export var acceleration = 100
@export var deceleration = 100
@export var slide_deceleration = 100
@export var wall_acceleration = 40
@export var wall_jump_velocity = 240
@export var water_max_speed = 100
@export var water_acceleration = 200
@export var water_jump_force = -100

const JUMP_VELOCITY = -300.0


# Sistema de vida
# Cada coração = 2 pontos
# Meio coração = 1 ponto
@export var max_health = 6
var current_health = 2
# impede spam de dano
var is_hurt = false

#Vida do player
#@export var max_life = 3
#var current_life = 3
#var is_hurt = false

var jump_count = 0
@export var max_jump_count = 2
var direction = 0
var status: PlayerState


func _ready() -> void:
	go_to_idle_state()
	# sincroniza HUD
	if hud:
		hud.current_health = current_health
		hud.update_hearts()
		
#func _ready() -> void:
	#go_to_idle_state()

func _physics_process(delta: float) -> void:
	
	match status:
		PlayerState.idle:
			idle_state(delta)
		PlayerState.walk:
			walk_state(delta)
		PlayerState.jump:
			jump_state(delta)
		PlayerState.fall:
			fall_state(delta)
		PlayerState.duck:
			duck_state(delta)
		PlayerState.slide:
			slide_state(delta)
		PlayerState.wall:
			wall_state(delta)
		PlayerState.swimming:
			swimming_state(delta)
		PlayerState.hurt:
			hurt_state(delta)
		PlayerState.dead:
			dead_state(delta)
			
	move_and_slide()

func go_to_idle_state():
	if status == PlayerState.dead:
		return
	status = PlayerState.idle
	anim.play("idle")
	
func go_to_walk_state():
	if status == PlayerState.dead:
		return
	status = PlayerState.walk
	anim.play("walk")

func go_to_jump_state():
	if status == PlayerState.dead:
		return
	status = PlayerState.jump
	anim.play("jump")
	velocity.y = JUMP_VELOCITY
	jump_count += 1
	
func go_to_fall_state():
	if status == PlayerState.dead:
		return
		
	status = PlayerState.fall
	anim.play("fall")
	
func go_to_duck_state():
	status = PlayerState.duck
	anim.play("duck")
	set_small_collider()
	
func exit_from_duck_state():
	set_large_collider()
	
func go_to_slide_state():
	status = PlayerState.slide
	anim.play("slide")
	set_small_collider()
	
func exit_from_slide_state():
	set_large_collider()
	
func go_to_wall_state():
	status = PlayerState.wall
	anim.play("wall")
	velocity = Vector2.ZERO
	jump_count = 0
	
func go_to_swimming_state():
	status = PlayerState.swimming
	anim.play("swimming") 
	velocity.y = min(velocity.y, 200) #Limita a volicidade/distancia da queda na água

# =========================
# FUNÇÃO DE DANO
# =========================

# =========================
# FUNÇÃO DE DANO
# =========================
func take_damage(damage := 1):

	# impede dano morto
	if status == PlayerState.dead:
		return

	# impede spam de dano
	if is_hurt:
		return

	is_hurt = true

	# perde meia vida
	current_health -= damage

	# impede negativo
	current_health = max(current_health, 0)

	# atualiza HUD
	if hud:
		hud.current_health = current_health
		hud.update_hearts()

	print("Vida atual: ", current_health)

	# morreu
	if current_health <= 0:
		go_to_dead_state()
	else:
		go_to_hurt_state()

#func take_damage(damage := 1):
	# impede tomar dano morto ou levando dano
	#if status == PlayerState.dead or is_hurt:
		#return
	#current_life -= damage
	#print("Vida atual: ", current_life)
	# Se a vida acabar ele morre
	#if current_life <= 0:
		#go_to_dead_state()
	#else:
		#go_to_hurt_state()
		
# =========================
# ESTADO DE DANO
# =========================

func go_to_hurt_state():

	status = PlayerState.hurt

	anim.play("hurt")

	# efeito vermelho
	modulate = Color(1, 0.3, 0.3)

	# knockback
	velocity.y = -150

	if anim.flip_h:
		velocity.x = 120
	else:
		velocity.x = -120
		
	recover_from_hurt()

#func go_to_hurt_state():
	#status = PlayerState.hurt
	#anim.play("hurt")
	#is_hurt = true
	# efeito visual vermelho
	#modulate = Color(1, 0.3, 0.3)
	# knockback
	#velocity.y = -150
	#if anim.flip_h:
		#velocity.x = 120
	#else:
		#velocity.x = -120


func go_to_dead_state():
	if status == PlayerState.dead:
		return
		
	status = PlayerState.dead
	anim.play("dead")
	velocity.x = 0
	# desativa colisão
	$CollisionShape2D.set_deferred("disabled", true)
	#collision_shape.disabled = true
	#hitbox_collision_shape.disabled = true
	reload_timer.start()
	
	
	
func idle_state(delta):
	apply_gravity(delta)
	move(delta)
		
	if Input.is_action_just_pressed("jump"):
		go_to_jump_state()
		return
		
	if Input.is_action_pressed("duck"):
		go_to_duck_state()
		return
		
	if velocity.x != 0:
		go_to_walk_state()
		return
	
func walk_state(delta):
	apply_gravity(delta)
	move(delta)
	if velocity.x == 0:
		go_to_idle_state()
		return
		
	if Input.is_action_just_pressed("jump"):
		go_to_jump_state()
		return
		
	if Input.is_action_just_pressed("duck"):
		go_to_slide_state()
		return
		
	if !is_on_floor():
		jump_count += 1
		go_to_fall_state()
		return
		
func jump_state(delta):
	apply_gravity(delta)
	move(delta)
	
	if Input.is_action_just_pressed("jump") && can_jump():
		go_to_jump_state()
		return
	
	if velocity.y > 0:
		go_to_fall_state()
		return
		
func fall_state(delta):
	apply_gravity(delta)
	move(delta)
	
	if Input.is_action_just_pressed("jump") && can_jump():
		go_to_jump_state()
		return
	
	if is_on_floor():
		jump_count = 0
		if velocity.x == 0:
			go_to_idle_state()
		else:
			go_to_walk_state()
		return
		
	if (left_wall_detector.is_colliding() or rigth_wall_detector.is_colliding()) && is_on_wall():#Identifica se o player está na parade se estive ele escorrega
		go_to_wall_state() #Entra na animação de escorrega
		return
		
func duck_state(delta):
	apply_gravity(delta)
	update_direction()
	if Input.is_action_just_released("duck"):
		exit_from_duck_state()
		go_to_idle_state()
		return
		
func slide_state(delta):
	apply_gravity(delta)
	velocity.x = move_toward(velocity.x, 0, slide_deceleration * delta)
	
	if Input.is_action_just_released("duck"):
		exit_from_slide_state()
		go_to_walk_state()
		return
		
	if velocity.x == 0:
		exit_from_slide_state()
		go_to_duck_state()
		return
		
func wall_state(delta): # func estado_parede
	
	velocity.y += wall_acceleration * delta # velocidade.y += aceleração_da_parede * delta
	
	if  left_wall_detector.is_colliding(): # se o detector_da_parede_esquerda.estiver_colidindo
		anim.flip_h = false
		direction = 1
	elif  rigth_wall_detector.is_colliding(): # O detector_de_parede_da_direito_está_colidindo
		anim.flip_h = true
		direction = -1
	else:
		go_to_fall_state()
		return
	
	if  is_on_floor():# se estiver no chão
		go_to_idle_state()# ir_para_estado_parado
		return
		
	if Input.is_action_just_pressed("jump"): # Se a entrada for a ação recém-pressionada ("pular")
		velocity.x = wall_jump_velocity * direction
		go_to_jump_state() # ir_para_estado_de_pulo
		return
		
func swimming_state(delta):
	update_direction()
	
	if direction:
		velocity.x = move_toward(velocity.x, water_max_speed * direction, water_acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, water_acceleration * delta)
		
	velocity.y += water_acceleration * delta
	velocity.y = min(velocity.y, water_max_speed)
	
	if Input.is_action_just_pressed("jump"):
		velocity.y = water_jump_force
		
# =========================
# ESTADO HURT
# =========================

func hurt_state(delta):

	apply_gravity(delta)

	move(delta)

	#move_and_slide()

#func hurt_state(delta):
	#apply_gravity(delta)
	#move_and_slide()
	
	# volta cor normal
	#await get_tree().create_timer(0.3).timeout
	
	#modulate = Color(1, 1, 1)
	#is_hurt = false
	
	#if status != PlayerState.dead:
		#go_to_idle_state()

#func hurt_state(_delta):
	#pass
	
func recover_from_hurt():

	await get_tree().create_timer(0.3).timeout

	modulate = Color(1, 1, 1)

	is_hurt = false

	if status != PlayerState.dead:
		go_to_idle_state()

func dead_state(_delta): # func estado_morto
	pass
	
func move(_delta):
	update_direction()
	
func apply_gravity(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if direction:
		velocity.x = move_toward(velocity.x, direction * max_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, deceleration * delta)
	
func update_direction():
	direction = Input.get_axis("left", "right")
	
	if direction < 0:
		anim.flip_h = true
	elif direction > 0:
		anim.flip_h = false

func can_jump() -> bool:
	return jump_count < max_jump_count

func set_small_collider():
	collision_shape.shape.radius = 5
	collision_shape.shape.height = 10
	collision_shape.position.y = 3
	#Baixado muda o tamanho do hitbox
	hitbox_collision_shape.shape.size.y = 10
	hitbox_collision_shape.position.y = 3
	
func set_large_collider():
	collision_shape.shape.radius = 6
	collision_shape.shape.height = 16
	collision_shape.position.y = 0
	#Baixado muda o tamanho do hitbox
	hitbox_collision_shape.shape.size.y = 15
	hitbox_collision_shape.position.y = 0.5

# Faz com o dano em encosta e o dano o osso funcione bem
func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("Enemies"):
		hit_enemy(area)
	elif area.is_in_group("LethalArea"):
		hit_lethal_area()
		
# Quando player entra em um area ele morre (Ex: Lava, água etc)
func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("LethalArea"):
		go_to_dead_state()
	elif body.is_in_group("Water"):
		go_to_swimming_state()
			
func hit_enemy(area: Area2D):
	if velocity.y > 0:
		# inimigo morre!
		area.get_parent().take_damage()
		go_to_jump_state()
	else:
		#player morre
		take_damage(1)
		#go_to_dead_state()
	
func hit_lethal_area():
	go_to_dead_state()

func _on_reload_timer_timeout() -> void: #Função _no_temporizador de recarga tempo limite
	get_tree().reload_current_scene() #obter_árvore().recarregar_cena_atual

func _on_hitbox_body_exited(body: Node2D) -> void:
	if body.is_in_group("Water"):
		#jump_count = 0 #zera o pulo e pode sai da água dando dois pulos
		go_to_jump_state()

		
