extends State


# Called when the node enters the scene tree for the first time.
func enter_state() ->void:
	#print("idleee")
	character.sprite.play("idle")
	character.direction=Vector2.ZERO
	
	
func physics_update(delta: float) -> void:
	character.speed = move_toward(character.speed ,0 ,delta*character.acceleration*60)
	character.velocity = character.direction * character.speed
	#Riiiighhhtttt
	if character.player_found:
		if character.chase_type == character.CHASE_TYPE.AVOID:
			if (character.global_position - character.player.global_position).length() <100:
				await  get_tree().physics_frame
				change_state.emit("retreat")

		else:
			change_state.emit("moving")

		
	
	
