extends CanvasLayer

# =========================
# HUD DE CORAÇÕES CORRIGIDO
# =========================

# VIDA ATUAL
var current_health = 2

# QUANTIDADE MÁXIMA DESBLOQUEADA
var unlocked_hearts = 1

# Máximo total do jogo
const MAX_HEARTS = 3

# REFERÊNCIAS DOS NÓS DA HUD (Os TextureRects na árvore de cenas)
@onready var full_heart: TextureRect = $FullHeart
@onready var half_heart: TextureRect = $HalfHeart
@onready var empty_heart: TextureRect = $EmptyHeart
var hearts = []


#@onready var heart1: TextureRect = $Heart1
#@onready var heart2: TextureRect = $Heart2
#@onready var heart3: TextureRect = $Heart3

# TEXTURAS (Os arquivos de imagem que você arrasta no Inspector)
@export var texture_full : Texture2D
@export var texture_half : Texture2D
@export var texture_empty : Texture2D


func _ready():
	load_hearts()
	update_hearts()
#Esse codigo abaixo e novo de teste
	#current_health = 1
	#unlocked_hearts = 1

	#update_hearts()
	
	


# =====================================
# ATUALIZA A HUD
# =====================================
func update_hearts():
	var heart_nodes = [full_heart, half_heart, empty_heart]

	for i in range(MAX_HEARTS):
		var current_node = heart_nodes[i]

		# 1. Se o coração não foi desbloqueado, esconde da tela
		if i >= unlocked_hearts:
			current_node.visible = false
			continue

		# Garante que corações desbloqueados fiquem visíveis
		current_node.visible = true

		# Calcula quanta vida resta especificamente para ESTE coração do loop
		var health_value = current_health - (i * 2)

		# 2. Se a vida para este coração for 2 ou mais, ele está cheio
		if health_value >= 2:
			current_node.texture = texture_full

		# 3. Se a vida para este coração for exatamente 1, ele fica pela metade
		elif health_value == 1:
			#Esse codigo abaixo e novo de teste
			#hearts[i].texture = half_heart
			current_node.texture = half_heart

		# 4. Se for 0 ou menos, ele fica vazio
		else:
			current_node.texture = texture_empty


# =====================================
# PLAYER RECEBE DANO
# =====================================
func take_damage():
	current_health -= 1

	if current_health < 0:
		current_health = 0

	update_hearts()

	# MORTE
	if current_health <= 0:
		player_dead()


# =====================================
# CURA
# =====================================
func heal(amount):
	current_health += amount

	var max_health = unlocked_hearts * 2

	if current_health > max_health:
		current_health = max_health

	update_hearts()


# =====================================
# DESBLOQUEIA NOVO CORAÇÃO
# =====================================
func unlock_new_heart():
	if unlocked_hearts < MAX_HEARTS:
		unlocked_hearts += 1

		# aumenta vida máxima
		current_health = unlocked_hearts * 2
		save_hearts()
		update_hearts()


# =====================================
# SALVA CORAÇÕES PERMANENTEMENTE
# =====================================
func save_hearts():
	var save_data = {
		"unlocked_hearts": unlocked_hearts
	}

	var file = FileAccess.open("user://save_game.save", FileAccess.WRITE)
	file.store_var(save_data)
	file.close()


# =====================================
# CARREGA SAVE
# =====================================
func load_hearts():
	if FileAccess.file_exists("user://save_game.save"):
		var file = FileAccess.open("user://save_game.save", FileAccess.READ)
		var save_data = file.get_var()
		file.close()

		unlocked_hearts = save_data["unlocked_hearts"]
		current_health = unlocked_hearts * 2


# =====================================
# MORTE
# =====================================
func player_dead():
	print("PLAYER MORREU")
