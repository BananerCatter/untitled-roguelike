extends State
var direction: Vector2

func enter_state():
	character.lose_stamina(20)
	direction=character.get_input()
	character.held_item.owner_stats = character.stats
	character.held_item.on_light_attack()

func update(delta:float) -> void:
	if character.held_item.animation_manager:
		await character.held_item.animation_manager.anim_over
	else:
		print("huhuh")
	change_state.emit("reset")



		
		
func exit_state():
	character.dash_cooldown.start()
