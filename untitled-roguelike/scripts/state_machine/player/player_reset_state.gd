extends State

func enter_state() ->void:
	pass
	
	
	
func _unhandled_input(event: InputEvent) -> void:
	if character.held_item:
		match  character.held_item.item_type:
			
			HeldItem.ITEM_TYPE.MELEE_WEAPON:
				if event.is_action_released("light_attack")  && character.stats.stamina >0:
					if character.held_item and not character.held_item.animation.is_playing():
						change_state.emit("light_attack")
						
				if event.is_action_pressed("heavy_attack")  && character.stats.stamina >0:
					if character.held_item and not character.held_item.animation.is_playing() and character.can_heavy:
						
						change_state.emit("charge")
				if event.is_action_released("heavy_attack"):
					character.can_heavy=true
					
			HeldItem.ITEM_TYPE.RANGED_WEAPON:
				if event.is_action_pressed("light_attack") && character.stats.stamina >0:
					if character.held_item and character.can_heavy:
						change_state.emit("bow_pull")
				if event.is_action_pressed("heavy_attack")  && character.stats.stamina >0:
					pass
