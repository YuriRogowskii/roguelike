extends "res://scripts/inimigo.gd"

func _on_anim_frame_changed():
	if anim.animation == "attack":
		if anim.frame == 10: attack_collision.set_deferred("disabled", false)
		elif anim.frame == 12: attack_collision.set_deferred("disabled", true)

func _on_attack_area_body_entered(body):
	if body.is_in_group("player") and body.has_method("receber_dano"):
		print(">>> [VAMPIRO] 🦇 Mordeu o Player no frame 10!")
		var dir = global_position.direction_to(body.global_position)
		body.receber_dano(1, 150, dir, 0)
		
		health += 1 
		print(">>> [VAMPIRO] Sugou sangue! Vida do Vampiro subiu para: ", health)
