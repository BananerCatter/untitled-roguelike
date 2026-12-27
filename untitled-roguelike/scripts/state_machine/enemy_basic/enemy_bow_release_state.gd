extends State

var can_shoot: bool
func enter_state() ->void:
	character.can_heavy = false
	character.held_item.owner_stats = character.stats
	character.held_item.on_release()


func physics_update(delta:float) -> void:
	can_shoot = false
	if character.held_item.animation_manager:
		await character.held_item.animation_manager.anim_over
	change_state.emit("reset")
	can_shoot = true
	
func update(delta:float) -> void:
	await  get_tree().create_timer(1).timeout
	if can_shoot:
		character.held_item.animation_manager._on_attack_over()
		change_state.emit("reset")

func exit_state() -> void:
	character.can_heavy= true
