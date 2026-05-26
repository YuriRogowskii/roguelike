extends "res://scripts/inimigo.gd"

@export var stun_duration = 0.5

func _on_anim_frame_changed():
	if anim.animation != "attack": return
	match anim.frame:
		6: attack_collision.set_deferred("disabled", false)
		7: attack_collision.set_deferred("disabled", true)
		11: attack_collision.set_deferred("disabled", false)
		12: attack_collision.set_deferred("disabled", true)

func _on_attack_area_body_entered(body):
	if body.is_in_group("player") and body.has_method("receber_dano"):
		var dir = global_position.direction_to(body.global_position)
		if anim.frame <= 8:
			print(">>> [ESQUELETO 2] Acertou o 1º Hit (STUN) no Player!")
			body.receber_dano(1, 0, dir, stun_duration)
		else:
			print(">>> [ESQUELETO 2] Acertou o 2º Hit (KNOCKBACK) no Player!")
			body.receber_dano(1, 200 * knockback_force_multiplier, dir, 0)
