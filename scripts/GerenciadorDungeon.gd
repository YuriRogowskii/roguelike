extends Node

# Lista com os caminhos das suas futuras salas
var salas_aleatorias = [
	"res://salas/Sala1.tscn",
	"res://salas/Sala2.tscn",
	"res://salas/Sala3.tscn"
	
]

func carregar_nova_sala():
	# Sorteia uma sala da lista e muda para ela
	var proxima = salas_aleatorias.pick_random()
	get_tree().change_scene_to_file(proxima)
