extends State
var last_speed:int

func enter_state() ->void:
	last_speed = character.speed
	character.held_item.owner_stats = character.stats
	character.held_item.on_heavy_attack_charge()
	if not character.held_item.charge_over.is_connected(_charge_over):
		character.held_item.charge_over.connect(_charge_over)
		print("cnct")
	character.speed /=3 


func _charge_over() -> void:
	change_state.emit("heavy_attack")
	


func physics_update(_delta:float) -> void:
	if (character.player.global_position - character.global_position).length() > 30.0:
		change_state.emit("heavy_attack")
	if !character.can_attack:
		change_state.emit("heavy_attack")	

func exit_state() -> void:
	character.speed = last_speed
