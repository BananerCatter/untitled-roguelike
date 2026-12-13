extends State
@export var navigation_agent: NavigationAgent2D
@export var nav_recalc_timer: Timer



# Called when the node enters the scene tree for the first time.
func enter_state() ->void:
	character.sprite.play("chase")
	if not nav_recalc_timer.timeout.is_connected(_on_nav_recalc_timer_timeout):
		nav_recalc_timer.timeout.connect(_on_nav_recalc_timer_timeout)
	navigation_agent.path_desired_distance=4.0
	navigation_agent.target_desired_distance=20.0
	call_deferred("actor_setup")
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func physics_update(delta:float) -> void:
	if navigation_agent.is_navigation_finished():
		change_state.emit("idle")
	var current_agent_pos:Vector2= character.global_position
	var next_path_pos:Vector2= navigation_agent.get_next_path_position()
	character.direction=(current_agent_pos.direction_to(next_path_pos)).normalized()
	character.speed = move_toward(character.speed, character.max_speed, character.acceleration*delta)
	clamp(character.speed, 0, character.max_speed)

	if (character.player.global_position-character.global_position).length() < 50.0:
		change_state.emit("IDLE")
	if character.chase_type == character.CHASE_TYPE.AVOID:
		if (character.player.global_position-character.global_position).length() < 50.0:
			next_path_pos =  next_path_pos.rotated(PI)

	character.velocity=character.speed*character.direction

	#if character.can_dash && character.dash_cooldown.is_stopped():
		#change_state.emit("dash")
	weapon_follow_path(delta)
	if character.stop:
		character.speed=0
	if not character.player_found:
		change_state.emit("idle")

		
func _on_nav_recalc_timer_timeout() -> void:
	match character.chase_type:
		character.CHASE_TYPE.FOLLOW:
			set_target_position(character.player.global_position)
		character.CHASE_TYPE.PREDICT:
			set_target_position(character.player.global_position+character.velocity.normalized()*80)
		character.CHASE_TYPE.AVOID:
			if character.player_seen:
				set_target_position(character.player.global_position-character.velocity.normalized()*80)
			else:
				set_target_position(character.player.global_position)
				
	
func actor_setup() ->void:
	await get_tree().physics_frame
	set_target_position(character.player.global_position)
	
func set_target_position(position:Vector2) -> void:
	navigation_agent.target_position = position

func weapon_follow_path(delta:float):
	if character.player_seen:
		var direction = navigation_agent.target_position - character.held_item.global_position
		character.held_item.global_rotation = lerp_angle(character.held_item.global_rotation, direction.angle(), delta*character.held_item.rotation_speed)
