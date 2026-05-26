extends CharacterBody2D

enum State { IDLE, WALK, ATTACK, HURT, DEAD }
var current_state = State.IDLE
var esta_paralisado = false 

@export_group("Status")
@export var health = 5 
@export var max_speed = 300.0
@export var max_distance = 300.0 

@export_group("Ataque")
@export var attack_area_multiplier = 1.0 
@export var attack_speed = 1.0 
@export var knockback_force = 150.0 
@export var attack_cooldown = 1.0 

@onready var anim = $anim 
@onready var attack_collision = $AttackArea/CollisionShape2D 
@onready var attack_visual = $AttackArea/SpriteCírculo 

var base_collision_scale: Vector2
var base_visual_scale: Vector2
var can_attack = true 

# Variável de recuo (Knockback)
var knockback_vector = Vector2.ZERO

# --- MEMÓRIA DA ESPADA (Evita Hit Duplo) ---
var inimigos_atingidos = [] 

func _ready():
	base_collision_scale = attack_collision.scale
	base_visual_scale = attack_visual.scale
	attack_collision.disabled = true
	attack_visual.visible = true

func _physics_process(_delta):
	# O knockback sempre diminui com o tempo (atrito)
	knockback_vector = lerp(knockback_vector, Vector2.ZERO, 0.1)
	
	if current_state == State.DEAD:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# --- TRAVA DE PARALISIA (STUN) ---
	if esta_paralisado:
		velocity = knockback_vector # Só aceita o empurrão, não o controle
		move_and_slide()
		return # Sai da função aqui, impedindo ataques e movimentos

	var mouse_pos = get_global_mouse_position()
	
	# Flip visual
	if current_state != State.HURT:
		if mouse_pos.x > global_position.x:
			anim.scale.x = 1 
		elif mouse_pos.x < global_position.x:
			anim.scale.x = -1 

	var direction = global_position.direction_to(mouse_pos)
	var distance = global_position.distance_to(mouse_pos)
	var speed_multiplier = clamp(distance / max_distance, 0.0, 1.0)

	match current_state:
		State.IDLE, State.WALK:
			velocity = knockback_vector
			
			if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and can_attack:
				iniciar_ataque()
			elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
				current_state = State.WALK
				velocity += direction * max_speed * speed_multiplier
				anim.play("walk")
			else:
				current_state = State.IDLE
				anim.play("idle")
				
		State.ATTACK:
			velocity = knockback_vector 

		State.HURT:
			velocity = knockback_vector

	move_and_slide()

# --- SISTEMA DE DANO ATUALIZADO ---
func receber_dano(quantidade, forca = 0, direcao = Vector2.ZERO, tempo_stun = 0.0):
	if current_state == State.DEAD: return
	
	print("--- [PLAYER] Ai! Tomou ", quantidade, " de dano!")
	
	health -= quantidade
	current_state = State.HURT
	anim.play("hurt")
	knockback_vector = direcao * forca
	
	print("--- [PLAYER] Vida restante: ", health)
	
	if tempo_stun > 0:
		print("--- [PLAYER] ⚠️ Sofreu STUN por ", tempo_stun, " segundos!")
		aplicar_stun(tempo_stun)
	
	attack_collision.set_deferred("disabled", true)
	anim.speed_scale = 1.0
	
	if health <= 0:
		current_state = State.DEAD
		anim.play("dead")
		print("--- [PLAYER] 💀 GAME OVER! O Player morreu.")

func aplicar_stun(tempo):
	esta_paralisado = true
	
	await get_tree().create_timer(tempo).timeout
	
	esta_paralisado = false
	anim.modulate = Color.WHITE
	# Se não estiver mais em HURT, volta pro IDLE
	if current_state == State.HURT:
		current_state = State.IDLE

# --- RESTO DAS FUNÇÕES ---
func iniciar_ataque():
	if not can_attack or current_state == State.ATTACK: return 
	
	inimigos_atingidos.clear() # Limpa a lista de inimigos no início do ataque
	
	can_attack = false 
	current_state = State.ATTACK
	
	anim.speed_scale = attack_speed
	attack_collision.scale = base_collision_scale * attack_area_multiplier
	attack_visual.scale = base_visual_scale * attack_area_multiplier
	
	# Usando set_deferred para evitar bugs de física
	attack_collision.set_deferred("disabled", false) 
	anim.play("attack")
	
func iniciar_cooldown():
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func _on_anim_animation_finished():
	if current_state == State.ATTACK:
		# Desligando com set_deferred
		attack_collision.set_deferred("disabled", true) 
		anim.speed_scale = 1.0
		current_state = State.IDLE
		
		await get_tree().create_timer(attack_cooldown).timeout
		can_attack = true 
		
	elif current_state == State.HURT:
		current_state = State.IDLE
		
func _on_attack_area_area_entered(area):
	var inimigo = area.get_parent()
	if inimigo.has_method("receber_dano"):
		
		# SÓ DÁ DANO SE NÃO ESTIVER NA LISTA
		if not inimigos_atingidos.has(inimigo):
			inimigos_atingidos.append(inimigo) # Anota quem tomou a espadada
			
			print("--- [PLAYER] ⚔️ Espada acertou o inimigo: ", inimigo.name)
			var direcao = global_position.direction_to(inimigo.global_position)
			inimigo.receber_dano(knockback_force, direcao)
