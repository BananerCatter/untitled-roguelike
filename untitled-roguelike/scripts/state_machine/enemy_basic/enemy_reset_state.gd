extends State

var next_attack: String
var weapon_type: HeldItem.ITEM_TYPE

func enter_state() ->void:


	print("RESET")
	await get_tree().physics_frame
	weapon_type = character.held_item.item_type
	decide_attack()

func decide_attack():

	if weapon_type == HeldItem.ITEM_TYPE.MELEE_WEAPON:
		var atk = randi_range(0,3)
		if atk <3:
			next_attack = "light_attack"
		elif character.can_heavy:
			next_attack = "charge"
	if weapon_type == HeldItem.ITEM_TYPE.RANGED_WEAPON: 
		next_attack = "bow_pull"
	
func physics_update(delta:float) -> void:
	if character.can_attack and character.current_movement_state !="dash" and next_attack != "bow_pull" :
		await get_tree().create_timer(0.1).timeout
		change_state.emit(next_attack)
	elif next_attack == "bow_pull" and character.can_heavy and character.current_movement_state != "idle" and character.can_attack:
		change_state.emit(next_attack)
	
