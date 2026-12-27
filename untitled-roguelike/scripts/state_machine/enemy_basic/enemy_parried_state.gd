extends State

var last_speed :int

func _enter_state() -> void:
	last_speed = character.max_speed
	character.max_speed = 0
	print("get parried nerd")
	character.held_item._on_get_parried()
	

func update(_delta:float) -> void:
	if character.held_item.animation_manager:
		await character.held_item.animation_manager.anim_over
		if character.held_item.state_machine.get_current_node().to_lower() == "reset":
			change_state.emit("reset")
	change_state.emit("reset")

func _exit_state() -> void:
	character.max_speed = last_speed
