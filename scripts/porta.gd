extends StaticBody2D

@export_enum("horizontal", "vertical") var orientacao: String = "horizontal"

@onready var anim = $anim
@onready var colisao_h = $ColisaoH
@onready var colisao_v = $ColisaoV

var esta_aberta = false

func _ready():
	# Só manda fechar assim que carregar
	fechar()

func fechar():
	esta_aberta = false
	
	# Garante que a imagem fique reta sempre que estiver fechada
	anim.rotation_degrees = 0 
	
	if orientacao == "horizontal":
		anim.play("h_close")
		colisao_h.set_deferred("disabled", false)
		colisao_v.set_deferred("disabled", true)
	else:
		anim.play("v_close")
		colisao_v.set_deferred("disabled", false)
		colisao_h.set_deferred("disabled", true)

func abrir():
	esta_aberta = true
	
	# Desliga as colisões porque o player já pode passar
	colisao_h.set_deferred("disabled", true)
	colisao_v.set_deferred("disabled", true)
	
	if orientacao == "horizontal":
		anim.rotation_degrees = 0
		anim.play("h_open")
	else:
		# --- GIRA APENAS AQUI ---
		anim.rotation_degrees = 90 
		anim.play("v_open")
