extends State
@export var movement_controller: EnemyMovement



# Called when the node enters the scene tree for the first time.
func enter_state() ->void:
	character.sprite.play("chase")
	
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func physics_update(delta:float) -> void:
	if (character.player.global_position-character.global_position).length() < 30.0:
		change_state.emit("IDLE")

	if not character.player_found:
		change_state.emit("idle")
	movement_controller.physics_update(delta)
		

				
	


func _on_movement_controller_stop_moving() -> void:
	change_state.emit("idle")


func _on_enter_area_body_entered(body: Node2D) -> void:
	if character.chase_type == character.CHASE_TYPE.AVOID:
		change_state.emit("retreat")
