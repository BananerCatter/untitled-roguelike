extends State
@export var movement_controller: EnemyMovement
@export var stop_area: Area2D


func enter_state() ->void:
	print ("Can attack: ",character.can_attack)
	if !stop_area.body_entered.is_connected(_retreat):
		stop_area.body_entered.connect(_retreat)
	movement_controller.set_desired_position(character.global_position)
	await get_tree().physics_frame
	movement_controller.set_target_position(character.global_position)


func physics_update(delta:float) -> void:
	character.speed = move_toward(character.speed ,0 ,delta*character.acceleration)
	movement_controller.set_desired_position(character.global_position)
	movement_controller.physics_update(delta)
	if !character.player_seen and !character.player_found:
		change_state.emit("idle")
	if !character.player_found:
		change_state.emit("idle")

func _retreat(body:Node2D) -> void:
	if body == character.player:
		if character.chase_type == character.CHASE_TYPE.AVOID && character.player_seen:
			await get_tree().create_timer(0.5).timeout
			if character.player_seen:
				change_state.emit("retreat")
		return
