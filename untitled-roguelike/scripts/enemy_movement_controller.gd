class_name EnemyMovement extends Node
signal stop_moving
@export var character:CharacterBody2D
@export var navigation_agent: NavigationAgent2D
@export var nav_recalc_timer: Timer

var desired_position: Vector2



func _ready() -> void:
	if not nav_recalc_timer.timeout.is_connected(_on_nav_recalc_timer_timeout):
		nav_recalc_timer.timeout.connect(_on_nav_recalc_timer_timeout)
		navigation_agent.path_desired_distance=4.0
		navigation_agent.target_desired_distance=20.0
		call_deferred("actor_setup")

func physics_update(delta:float):
	var current_agent_pos:Vector2= character.global_position
	var next_path_pos:Vector2= navigation_agent.get_next_path_position()
	character.direction=(current_agent_pos.direction_to(next_path_pos)).normalized()
	character.speed = move_toward(character.speed, character.max_speed, character.acceleration*delta)
	clamp(character.speed, 0, character.max_speed)
	if navigation_agent.is_navigation_finished():
		stop_moving.emit()


	

	#if character.can_dash && character.dash_cooldown.is_stopped():
		#change_state.emit("dash")
	weapon_follow_path(delta)
	if character.stop:
		character.speed=0
	

func actor_setup() ->void:
	if get_tree():
		await get_tree().physics_frame
	set_target_position(character.player.global_position)
	
func set_target_position(position:Vector2) -> void:
	navigation_agent.target_position = position
	
func set_desired_position(position:Vector2) -> void:
	desired_position = position

func weapon_follow_path(delta:float):
	if character.player_seen:
		var direction: Vector2 = character.player.global_position - character.global_position
		character.held_item.global_rotation = lerp_angle(character.held_item.global_rotation, direction.angle(), delta*character.held_item.rotation_speed)
	else:
		var direction: Vector2= navigation_agent.target_position - character.held_item.global_position
		if character.current_movement_state != "retreat": 
			character.held_item.global_rotation = lerp_angle(character.held_item.global_rotation, direction.angle(), delta*character.held_item.rotation_speed)
		else:
			character.held_item.global_rotation = lerp_angle(character.held_item.global_rotation, (direction.angle()+PI), delta*character.held_item.rotation_speed)


func _on_nav_recalc_timer_timeout() -> void:
	match character.chase_type:
		character.CHASE_TYPE.FOLLOW:
			set_target_position(character.player.global_position)
		character.CHASE_TYPE.PREDICT:
			set_target_position(character.player.global_position+character.velocity.normalized()*80)
		character.CHASE_TYPE.AVOID:
			if character.player_seen:
				set_target_position(desired_position)
			else:
				set_target_position(character.player.global_position)
