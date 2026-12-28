extends State
@export var movement_controller: EnemyMovement



# Called when the node enters the scene tree for the first time.
func enter_state() ->void:
	#print("moviiing")
	character.sprite.play("chase")
	movement_controller.set_desired_position(character.player.global_position)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func physics_update(delta:float) -> void:
	
	if (character.player.global_position-character.global_position).length() < 30.0:
		change_state.emit("station")

	if not character.player_found:
		print("HAHHHHHHHHHHHH")
		change_state.emit("idle")
		
	movement_controller.set_desired_position(character.player.global_position)
	movement_controller.physics_update(delta)
		

	if character.chase_type == character.CHASE_TYPE.AVOID and character.player_seen and character.player_found:
		if (character.global_position- character.player.global_position).length() >100.0 :
			change_state.emit("station")


	
	if character.held_item.animation_manager and character.chase_type != character.CHASE_TYPE.AVOID :
		await character.held_item.animation_manager.anim_over
		change_state.emit("retreat")



func _on_movement_controller_stop_moving() -> void:
	await get_tree().create_timer(0.2).timeout
	change_state.emit("idle")



func _on_enter_area_body_entered(body: Node2D) -> void:
	if body == character.player:
		if character.chase_type == character.CHASE_TYPE.AVOID and character.player_seen:
			await get_tree().create_timer(2).timeout
	
			if character.player_seen:

				change_state.emit("retreat")
		return
