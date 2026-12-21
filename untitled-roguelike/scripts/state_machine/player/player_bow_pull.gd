extends State
var last_speed: int
signal can_release
var release: bool
func enter_state() ->void:
	character.can_dash = false
	last_speed = character.max_speed 
	character.held_item.owner_stats = character.stats
	character.held_item.on_pull()
	if not character.held_item.charge_over.is_connected(_charge_over):
		character.held_item.charge_over.connect(_charge_over)
	character.max_speed /=3 

func _charge_over() -> void:
	can_release.emit()
	release = true
	
func _unhandled_input(event: InputEvent) -> void:
	if character.held_item:
		if character.held_item.item_type == HeldItem.ITEM_TYPE.RANGED_WEAPON:
			if event.is_action_released("light_attack"):
				if can_release:
					change_state.emit("bow_release")
				else: 
					await can_release
					change_state.emit("bow_release")

func exit_state() -> void:
	character.max_speed = last_speed
		
