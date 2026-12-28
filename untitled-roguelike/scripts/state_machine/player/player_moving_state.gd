extends State

	
	
func exit_state() -> void:
	pass
	
	
func update(delta:float) -> void:
	pass
	
	
func physics_update(delta:float) -> void:
	if character.current_attacking_state != "charge":
		character.speed= move_toward(character.speed, character.max_speed, character.acceleration*delta)
	else:
		character.speed= move_toward(character.speed, character.max_speed/3, character.acceleration*3*delta)
	if character.get_input() == Vector2.ZERO:
		change_state.emit("idle")
	if Input.is_action_just_pressed("dash") && character.can_dash && character.stats.stamina >0:
			change_state.emit("dash")

	character.velocity = character.get_input()*character.speed
