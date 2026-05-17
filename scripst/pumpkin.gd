extends CharacterBody2D

enum PumpkinState {
	walk,
	dead
}

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var hitbox: Area2D = $Hitbox
@onready var spike_hitbox: Area2D = $SpikeHitbox
@onready var wall_detector: RayCast2D = $WallDetector
@onready var ground_detector: RayCast2D = $GroundDetector


@export var SPEED = 10.0
@export var gravity = 900.0
@export var damage = 2

# VIDA DO PUMPKIN
@export var max_life = 1
var current_life = 1


var direction = -1
var status = PumpkinState.walk



func _ready():
	add_to_group("Enemies")
	current_life = max_life
	go_to_walk_state()

	# conecta apenas o espinho
	spike_hitbox.body_entered.connect(_on_spike_body_entered)

func _physics_process(delta):
	
	if !is_on_floor():
		velocity.y += gravity * delta

	match status:

		PumpkinState.walk:
			walk_state(delta)

		PumpkinState.dead:
			dead_state(delta)

	move_and_slide()

# =========================
# ESTADOS
# =========================

func go_to_walk_state():
	status = PumpkinState.walk
	anim.play("walk")

func go_to_dead_state():
	if status == PumpkinState.dead:
		return
	status = PumpkinState.dead
	anim.play("dead")
	velocity = Vector2.ZERO
	collision.set_deferred("disabled", true)
	hitbox.monitoring = false
	spike_hitbox.monitoring = false
	await anim.animation_finished

	queue_free()

# =========================
# MOVIMENTO
# =========================

func walk_state(_delta):
	velocity.x = SPEED * direction
	#Tocando na parede ele muda para o outro lado.
	if wall_detector.is_colliding():
		scale.x *= -1
		direction *= -1
	#Quando não estiver mas chão na frete ele volta.
	if not ground_detector.is_colliding():
		scale.x *= -1
		direction *= -1

func dead_state(_delta):
	pass

# =========================
# DANO RECEBIDO
# =========================

func take_damage(damage_amount := 1):
	if status == PumpkinState.dead:
		return
	current_life -= damage_amount
	if current_life <= 0:
		go_to_dead_state()

# =========================
# ESPINHO DÁ DANO
# =========================

func _on_spike_body_entered(body):

	if status == PumpkinState.dead:
		return

	# verifica se é o player
	if body.has_method("take_damage"):

		body.take_damage(damage)

#func _on_hitbox_body_entered(body: Node2D) -> void:
	#if body.is_in_group("Player"):
		#body.take_damage(1)
