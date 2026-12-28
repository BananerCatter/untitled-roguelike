extends State

var last_speed :int

func enter_state() -> void:

	print("get parried nerd")
		
	character.held_item._on_get_parried()
	
func physics_update(delta:float) -> void:
	character.speed = 0

func update(_delta:float) -> void:
	if character.held_item.animation_manager:
		await character.held_item.animation_manager.anim_over
	change_state.emit("reset")

func _exit_state() -> void:
	character.max_speed = last_speed
