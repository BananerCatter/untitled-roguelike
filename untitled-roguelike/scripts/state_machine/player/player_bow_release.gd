extends State

func enter_state() ->void:
	character.can_heavy = false
	character.held_item.on_release()
	character.held_item.owner_stats = character.stats

func physics_update(delta:float) -> void:
	if character.held_item.animation_manager:
		await character.held_item.animation_manager.anim_over
	change_state.emit("reset")

func exit_state() -> void:
	character.can_heavy= true
	character.can_dash = true
