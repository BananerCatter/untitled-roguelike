extends State
var direction: Vector2
func enter_state():
	direction=character.get_input()
	character.held_item.owner_stats = character.stats
	character.held_item.on_heavy_attack_charge()
	if not character.held_item.charge_over.is_connected(_charge_over):
		character.held_item.charge_over.connect(_charge_over)
	character.hurtbox.enabled= false
	await get_tree().create_timer(0.5).timeout
	character.hurtbox.enabled= true

func physics_update(delta:float) -> void:
	character.speed = move_toward(character.speed, 0, character.acceleration*delta)
	character.velocity = character.get_input()*character.speed

		
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("heavy_attack")  && character.stats.stamina  >0 && get_parent().current_state == self: 
		if character.held_item.item_type == HeldItem.ITEM_TYPE.MELEE_WEAPON and character.can_heavy:
				character.can_heavy = false
				print("HGHGHGHGH")
				change_state.emit("heavy_attack")
				
				
				
func _charge_over() -> void:
	character.can_heavy = false
	if character.held_item and not character.held_item.animation.is_playing():
			change_state.emit("heavy_attack")
