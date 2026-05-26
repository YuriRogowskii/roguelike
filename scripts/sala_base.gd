extends Node2D

var batalha_ativa = false

# Agora temos apenas a porta de saída!
@onready var spawn_player = $SpawnPlayer
@onready var porta_saida = $PortaSaida 

func _ready():
	posicionar_player()
	
	# Abrimos a porta de saída inicialmente para garantir
	if porta_saida: porta_saida.abrir()
	
	# Começa a treta
	gerar_monstros()

func posicionar_player():
	var player = get_tree().get_first_node_in_group("player")
	if player and spawn_player:
		# Puxa o player ("teletransporta") para a posição do Marker2D
		player.global_position = spawn_player.global_position
		print("--- [SALA] Player posicionado no Spawn!")
	else:
		print("--- [ERRO] Player ou SpawnPlayer não encontrados!")

func gerar_monstros():
	var pontos = $MonstrosSpawnPoints.get_children()
	var tipos_monstros = [
		preload("res://inimigos/esqueleto1.tscn"), 
		preload("res://inimigos/esqueleto2.tscn"),
		preload("res://inimigos/vampiro.tscn")
	]
	
	pontos.shuffle() 
	var quantidade = randi_range(2, 5) 
	var monstros_gerados = 0
	
	for i in range(quantidade):
		if i >= pontos.size(): break 
		
		var novo_monstro = tipos_monstros.pick_random().instantiate()
		novo_monstro.global_position = pontos[i].global_position
		novo_monstro.add_to_group("inimigos_da_sala")
		
		add_child(novo_monstro)
		monstros_gerados += 1
		
	if monstros_gerados > 0:
		batalha_ativa = true
		fechar_portas()

func _process(_delta):
	if batalha_ativa:
		var inimigos_vivos = get_tree().get_nodes_in_group("inimigos_da_sala").size()
		
		if inimigos_vivos == 0:
			print("--- [SALA] Todos os monstros foram derrotados!")
			batalha_ativa = false
			abrir_portas()

func fechar_portas():
	print("--- [SALA] 🔒 Porta de saída trancada!")
	if porta_saida: porta_saida.fechar()

func abrir_portas():
	print("--- [SALA] 🔓 Porta de saída aberta! Pode prosseguir.")
	if porta_saida: porta_saida.abrir()

func _on_area_proxima_sala_body_entered(body):
	if body.is_in_group("player") and not batalha_ativa:
		var mundo = get_parent().get_parent()
		if mundo.has_method("gerar_nova_sala"):
			mundo.call_deferred("gerar_nova_sala")
