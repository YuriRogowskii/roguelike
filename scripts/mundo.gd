extends Node2D

@onready var container_sala = $ContainerDaSala

# Se a transição falhar, o jogo não vai quebrar por causa destes nós
@onready var transicao = $CanvasLayer/Transicao
@onready var texto_sala = $CanvasLayer/TextoSala

# Lista de salas (CONFIRME SE OS CAMINHOS BATEM COM OS SEUS!)
var salas_aleatorias = [
	preload("res://salas/sala1.tscn"), 
	preload("res://salas/sala2.tscn"),
	preload("res://salas/sala3.tscn")
]

var sala_atual_index = 0
var max_salas = 5

# Memória para não repetir a mesma sala
var ultima_cena_carregada = null 

func _ready():
	# Garante que a transição comece invisível e não bloqueie seus cliques
	if transicao:
		transicao.modulate.a = 0
		transicao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if texto_sala:
		texto_sala.modulate.a = 0
		
	# Espera tudo carregar para não dar erro de física
	call_deferred("gerar_nova_sala")

func gerar_nova_sala():
	sala_atual_index += 1
	
	# 1. ATUALIZA O TEXTO
	if sala_atual_index > max_salas:
		if texto_sala: texto_sala.text = "FIM DA MASMORRA!"
	elif sala_atual_index == max_salas:
		if texto_sala: texto_sala.text = "SALA FINAL"
	else:
		if texto_sala: texto_sala.text = "Sala " + str(sala_atual_index) + " de " + str(max_salas)
	
	# 2. TELA ESCURECE E TEXTO APARECE (FADE OUT)
	var tween_out = create_tween()
	tween_out.set_parallel(true)
	if transicao: tween_out.tween_property(transicao, "modulate:a", 1.0, 0.5)
	if texto_sala: tween_out.tween_property(texto_sala, "modulate:a", 1.0, 0.5)
	
	await tween_out.finished # O jogo pausa aqui até a tela ficar toda preta
	
	if sala_atual_index > max_salas:
		print("--- [DUNGEON] VOCÊ VENCEU! CHEGOU NO FIM!")
		# Aqui futuramente você pode carregar a tela de Vitória ou fechar o jogo
		return
		
	# 3. APAGA A SALA VELHA NOS BASTIDORES
	for sala_velha in container_sala.get_children():
		sala_velha.queue_free()
		
	# --- LÓGICA DE NÃO REPETIR A SALA ---
	var cena_sorteada = salas_aleatorias.pick_random()
	
	# Se a gente tiver mais de uma sala, sorteia de novo caso seja repetida
	if salas_aleatorias.size() > 1:
		while cena_sorteada == ultima_cena_carregada:
			cena_sorteada = salas_aleatorias.pick_random()
			
	ultima_cena_carregada = cena_sorteada # Salva essa sala na memória para o próximo ciclo!
	
	# Cria a sala nova de fato
	var nova_sala = cena_sorteada.instantiate()
	container_sala.add_child(nova_sala)
	
	# 4. TELETRANSPORTA O PLAYER
	var player_node = get_tree().get_first_node_in_group("player")
	var spawn = nova_sala.get_node("SpawnPlayer")
	
	if player_node and spawn:
		player_node.global_position = spawn.global_position
		
	# Deixa a tela preta com o texto travada na tela por 1 segundinho pra dar aquele suspense
	await get_tree().create_timer(1.0).timeout 
		
	# 5. TELA CLAREIA E TEXTO SOME (FADE IN)
	var tween_in = create_tween()
	tween_in.set_parallel(true)
	if transicao: tween_in.tween_property(transicao, "modulate:a", 0.0, 0.5)
	if texto_sala: tween_in.tween_property(texto_sala, "modulate:a", 0.0, 0.5)
