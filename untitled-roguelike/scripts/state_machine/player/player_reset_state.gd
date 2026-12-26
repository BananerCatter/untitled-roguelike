extends State

var take_input:bool

func enter_state() ->void:
	take_input = true
	
	
	
func _unhandled_input(event: InputEvent) -> void:
	if take_input:
		if character.held_item:
			match  character.held_item.item_type:
			
				HeldItem.ITEM_TYPE.MELEE_WEAPON:

					if event.is_action_released("light_attack")  && character.stats.stamina >20:
						if character.held_item and not character.held_item.animation.is_playing():
							change_state.emit("light_attack")
						
					if event.is_action_pressed("heavy_attack")  && character.stats.stamina >0:
						if character.held_item and not character.held_item.animation.is_playing() and character.can_heavy:
							print("CHARGEEE")
							change_state.emit("charge")
						
					if event.is_action_released("heavy_attack"):
						character.can_heavy=true
					
					if event.is_action_pressed("parry") && character.stats.stamina>20:
						print("AGHTHTHGGHH")
						change_state.emit("parry")
					
				HeldItem.ITEM_TYPE.RANGED_WEAPON:

					if event.is_action_pressed("light_attack") && character.stats.stamina >0:
						if character.held_item and character.can_heavy:
							change_state.emit("bow_pull")
				

func exit_state() -> void:
	take_input = false
