extends State

var next_attack: String

func enter_state() ->void:
	decide_attack()

func decide_attack():
	var atk = randi_range(0,3)
	if atk <3:
		next_attack = "light_attack"
	elif character.can_heavy:
		next_attack = "charge"
	
func physics_update(delta:float) -> void:
	if character.can_attack && character.current_movement_state !="dash":
		await get_tree().create_timer(0.1).timeout
		change_state.emit(next_attack)	
