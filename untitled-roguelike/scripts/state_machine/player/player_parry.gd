extends State

func enter_state() ->void:
	character.lose_stamina(30)
	character.held_item.owner_stats = character.stats
	character.held_item.on_parry()

func update(delta:float) -> void:
	if character.held_item.animation_manager:
		await character.held_item.animation_manager.anim_over
	else:
		print("huhuh")
	change_state.emit("reset")
