extends State
var hitbox:Hitbox

# Called when the node enters the scene tree for the first time.
func enter_state() ->void:
	character.held_item.owner_stats = character.stats
	character.held_item.on_light_attack()

	
	
func update(delta:float) -> void:
	if character.held_item.animation_manager:
		await character.held_item.animation_manager.anim_over
	change_state.emit("idle")

	
func physics_update(delta:float) -> void:
	if character.held_item.animation.is_playing():
			character.speed = move_toward(character.speed, 0, character.acceleration*delta)
	character.velocity = character.velocity.normalized()*character.speed

func exit_state() -> void:
	character.dash_cooldown.start()
