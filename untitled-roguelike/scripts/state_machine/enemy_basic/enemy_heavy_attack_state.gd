extends State


func enter_state() ->void:
	character.held_item.owner_stats = character.stats
	character.held_item.on_heavy_attack()

func update(delta:float) -> void:
	if character.held_item.animation_manager:
		await character.held_item.animation_manager.anim_over
	change_state.emit("reset")
