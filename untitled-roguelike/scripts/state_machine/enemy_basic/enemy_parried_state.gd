extends State

var last_speed :int

func _enter_state() -> void:
	last_speed = character.speed
	
func physics_update(delta:float) -> void:
	character.speed  = move_toward(character.speed, 0 , character.acceleration)	

func update(delta:float) -> void:
	if character.held_item.animation_manager:
		await character.held_item.animation_manager.anim_over
	change_state.emit("reset")
