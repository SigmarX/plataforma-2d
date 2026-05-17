extends Area2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var speed = 100
var direction = 1

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position.x += speed * delta * direction

func set_direction(skeleton_direction):
	direction = skeleton_direction #self faz referencia ao proprio script, classe
	anim.flip_h = direction < 0 # Skeleton vira para outro lado e ataca com o osso rodando no sentido horario

func _on_self_destruct_timer_timeout() -> void:#Faz com que o osso jogado pelo skeleton seja destruido altomatico(para ñ gera recurso atoa no map)
	queue_free()

func _on_area_entered(_area: Area2D) -> void:
	queue_free()
	
func _on_body_entered(_body: Node2D) -> void:
	queue_free()	
