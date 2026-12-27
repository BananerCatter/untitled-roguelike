extends State
var hitbox:Hitbox

# Called when the node enters the scene tree for the first time.
func enter_state() ->void:
	print("LIGHT")
	character.held_item.owner_stats = character.stats
	character.held_item.on_light_attack()
	if !character.held_item.parried.is_connected(_on_got_parried):
		character.held_item.parried.connect(_on_got_parried)

	
	
func update(delta:float) -> void:
	if character.held_item.animation_manager and character.held_item.state_machine.get_current_node().to_lower() == "reset":
		change_state.emit("reset")
	if character.held_item.animation_manager and character.held_item.state_machine.get_current_node().to_lower() != "reset":
		await character.held_item.animation_manager.anim_over
	change_state.emit("reset")

	
func physics_update(delta:float) -> void:
	character.speed = move_toward(character.speed, 0, character.acceleration*delta)




func _on_got_parried():
	print("Should Parry")
	change_state.emit("parried")

func exit_state() -> void:
	character.held_item.parried.disconnect(_on_got_parried)
