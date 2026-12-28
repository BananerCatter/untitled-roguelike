extends State
var direction: Vector2
var hitbox: Hitbox

func enter_state():
	print("huh")
	character.lose_stamina(20)
	direction=character.get_input()
	character.held_item.owner_stats = character.stats
	character.held_item.on_heavy_attack()
	await character.held_item.animation_manager.anim_over
	change_state.emit("reset")



		
		
func exit_state():
	character.can_heavy=true
	character.dash_cooldown.start()
