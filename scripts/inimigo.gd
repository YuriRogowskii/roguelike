extends CharacterBody2D

enum State { IDLE, CHASE, ATTACK, HURT, DEAD }
var current_state = State.IDLE

@onready var hurtbox_collision = $Hurtbox/CollisionShape2D
@onready var attack_collision = $AttackArea/CollisionShape2D
@onready var anim = $anim
@onready var raycast = $RayCast2D
@onready var collision_shape_2d = $CollisionShape2D

@export var health = 3
@export var speed = 50.0
@export var attack_distance = 25.0
@export var attack_cooldown = 1.5
@export var knockback_force_multiplier = 1.0

var knockback_vector = Vector2.ZERO
var player_na_area = false
var can_attack = true
@onready var player = get_tree().get_first_node_in_group("player")

func _ready():
	hurtbox_collision.set_deferred("disabled", false)

func _physics_process(_delta):
	knockback_vector = lerp(knockback_vector, Vector2.ZERO, 0.1)
	if not player or current_state == State.DEAD:
		velocity = knockback_vector
		move_and_slide()
		return
	
	match current_state:
		State.IDLE:
			anim.play("idle")
			if player_na_area and _check_vision(): current_state = State.CHASE
		State.CHASE:
			if not player_na_area or not _check_vision(): current_state = State.IDLE
			else: _chase_logic()
		State.ATTACK, State.HURT:
			velocity = knockback_vector
	move_and_slide()

func _check_vision() -> bool:
	raycast.target_position = to_local(player.global_position)
	raycast.force_raycast_update()
	return raycast.is_colliding() and raycast.get_collider() == player

func _chase_logic():
	var dist = global_position.distance_to(player.global_position)
	if dist <= attack_distance and can_attack:
		iniciar_ataque()
	else:
		var dir = global_position.direction_to(player.global_position)
		velocity = (dir * speed) + knockback_vector
		anim.play("walk")
		anim.scale.x = 1 if dir.x > 0 else -1

func iniciar_ataque():
	velocity = Vector2.ZERO
	current_state = State.ATTACK
	can_attack = false
	anim.play("attack")

func receber_dano(forca, direcao = Vector2.ZERO):
	if current_state == State.DEAD or hurtbox_collision.disabled: 
		return
	
	health -= 1
	print(">>> [", name, "] 🩸 Dano recebido! Vida: ", health)
	
	# --- CHECAGEM DE MORTE IMEDIATA ---
	if health <= 0:
		morrer()
		return # Sai da função aqui para não executar invencibilidade

	# Se ainda estiver vivo, aplica invencibilidade temporária e knockback
	hurtbox_collision.set_deferred("disabled", true)
	attack_collision.set_deferred("disabled", true) 
	current_state = State.HURT
	anim.play("hurt")
	anim.modulate = Color(15, 15, 15, 1) 
	knockback_vector = direcao * (forca * knockback_force_multiplier)
	
	await get_tree().create_timer(0.4).timeout
	
	if current_state != State.DEAD:
		anim.modulate = Color.WHITE
		hurtbox_collision.set_deferred("disabled", false) 
		current_state = State.CHASE
		if not can_attack:
			await get_tree().create_timer(attack_cooldown).timeout
			can_attack = true

func morrer():
	print(">>> [", name, "] ☠️ MORREU!")
	current_state = State.DEAD
	attack_collision.set_deferred("disabled", true)
	collision_shape_2d.set_deferred("disabled", true)
	hurtbox_collision.set_deferred("disabled", true)
	
	anim.play("dead")
	await anim.animation_finished
	queue_free()
	await get_tree().create_timer(10.0).timeout
	var tween = create_tween()
	tween.tween_property(anim, "modulate:a", 0.0, 2.0)
	await tween.finished
	

func _on_vision_area_body_entered(body): if body == player: player_na_area = true
func _on_vision_area_body_exited(body): if body == player: player_na_area = false

func _on_anim_animation_finished():
	if anim.animation == "attack":
		current_state = State.CHASE
		attack_collision.set_deferred("disabled", true)
		await get_tree().create_timer(attack_cooldown).timeout
		can_attack = true
