extends State
@export var movement_controller: EnemyMovement



# Called when the node enters the scene tree for the first time.
func enter_state() ->void:
	#print("retreat")
	character.sprite.play("chase")
	await get_tree().physics_frame
	movement_controller.set_desired_position(character.to_global(-character.to_local(character.player.global_position)))

	
func physics_update(delta:float) -> void:
	movement_controller.set_desired_position(character.to_global(-character.to_local(character.player.global_position)))
	
	movement_controller.physics_update(delta)
	if not character.player_found:
		change_state.emit("idle")
		
	if not character.player_seen:
		await  get_tree().create_timer(0.2).timeout
		change_state.emit("moving")
		
	if (character.global_position - character.player.global_position).length() >= 120.0:
		change_state.emit("station")

		
	if character.chase_type != character.CHASE_TYPE.AVOID:
		await  get_tree().create_timer(0.3).timeout
		change_state.emit("moving")
