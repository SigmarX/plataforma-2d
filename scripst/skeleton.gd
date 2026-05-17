extends CharacterBody2D

enum SkeletonState{
	walk,
	attack,
	dead
}
const SPINNING_BONE = preload("uid://bvo814y066my0")

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var wall_detector: RayCast2D = $WallDetector
@onready var ground_detector: RayCast2D = $GroundDetector
@onready var play_detector: RayCast2D = $PlayDetector
@onready var bone_start_position: Node2D = $BoneStartPosition


const SPEED = 7.0
const JUMP_VELOCITY = -400.0

var status: SkeletonState

var direction = 1
var can_throw = true #Esse var ela pode começa a ataca

func _ready() -> void: # Essa função inicia sempre altomatico quando inícia jogo.
	go_to_walk_state()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	match  status:
		SkeletonState.walk:
			walk_state(delta)
		SkeletonState.attack:
			attack_state(delta)
		SkeletonState.dead:
			dead_state(delta)

	move_and_slide()

func go_to_walk_state(): #ir_para_estado_de_caminhada (skeleto)
	status = SkeletonState.walk
	anim.play("walk")
	
func go_to_attack_state(): #func ir_para_estado_de_ataque
	status = SkeletonState.attack
	anim.play("attack")
	velocity = Vector2.ZERO #Para o ataque
	can_throw = true # can_throw verdadeiro pode o skeleton ataca de novo
	
func go_to_dead_state(): #ir_para_estado_morto (skeleto)
	status = SkeletonState.dead
	anim.play("dead")
	hitbox.process_mode = Node.PROCESS_MODE_DISABLED
	velocity = Vector2.ZERO
	
func walk_state(_delta):
	if anim.frame == 3 or anim.frame == 4:
		velocity.x = SPEED * direction
	else:
		velocity.x = 0
		
	if wall_detector.is_colliding(): #Verifica "se o detector_de_parede.estiver_colidindo" o skeleto muda para o outro lado
		scale.x *= -1
		direction *= -1
		
	if not ground_detector.is_colliding(): #Verifica "se não for o detector_de_solo.está colidindo"
		scale.x *= -1
		direction *= -1
		
	# Identifica o player e ataca
	if play_detector.is_colliding():#se o detector de reprodução estiver colidindo (tem ligação com a var do inicio do codigo)
		go_to_attack_state() #ir_para_estado_de_ataque
		return
		
func attack_state(_delta):#Aqui ela ataca um vez e o skleton não pode ataca de novo pq a can_throw e falsa
	if anim.frame == 2 && can_throw:
		throw_bone()
		can_throw = false
		
func dead_state(_delta):
	pass
	
func take_damage():
	go_to_dead_state()
	
func throw_bone():#A Função toda faz o osso se movimenta e parecer
	var new_bone = SPINNING_BONE.instantiate()
	add_sibling(new_bone) #Osso vira o irmão do skeleton os dois se unir
	new_bone.position = bone_start_position.global_position #Função faz o osso aparece na mesma posição do skelton
	new_bone.set_direction(self.direction)

# Verifica se e animação de ataque se não for ele termina de ataca r volta a anda
func _on_animated_sprite_2d_animation_finished() -> void: #função de ataque acaba e o skeleton volta a patrulha
	if anim.animation == "attack":
		go_to_walk_state()
		return
