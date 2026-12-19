extends State
@export var movement_controller: EnemyMovement



# Called when the node enters the scene tree for the first time.
func enter_state() ->void:
	character.sprite.play("chase")
	await get_tree().physics_frame
	movement_controller.set_target_position((character.player.global_position.rotated(PI)))
	
func physics_update(delta:float) -> void:
	movement_controller.desired_position= (character.player.global_position.rotated(PI))
	movement_controller.physics_update(delta)
