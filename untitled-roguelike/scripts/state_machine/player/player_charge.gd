extends State
var direction: Vector2
func enter_state():

	direction=character.get_input()
	character.held_item.owner_stats = character.stats
	character.held_item.on_light_attack()


func physics_update(delta:float) -> void:
	character.speed = move_toward(character.speed, 0, character.acceleration*delta)
	character.velocity = character.get_input()*character.speed

		
		
func exit_state():
	character.dash_cooldown.start()
