extends Area2D

signal player_detected(can_see:bool)

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var raycast_3: RayCast2D = $RaycastHolder/Raycast3
@onready var raycast_2: RayCast2D = $RaycastHolder/Raycast2
@onready var raycast_1: RayCast2D = $RaycastHolder/Raycast1
var look_for_player: bool = false
var raycasts:Array[RayCast2D]
var player: Node2D
@export var raycast_holder: Node2D

func _ready() -> void:
	for child:RayCast2D in raycast_holder.get_children():
		for enemy_child in owner.get_children():
			if enemy_child.is_class("CollisionObject2D"):
				child.add_exception(enemy_child)
		child.enabled = true
		raycasts.append(child)
	

func _physics_process(_delta: float) -> void:
	if !player:
		return		

	if look_for_player:
		await  get_tree().create_timer(0.1).timeout
		player_detected.emit(_is_detected(player))

	
		
	
		
func _is_detected(detected_player:Node2D) -> bool:
	raycasts[0].force_raycast_update()
	raycasts[0].target_position=to_local((detected_player.global_position+8*transform.y))

	raycasts[1].force_raycast_update()
	raycasts[1].target_position=to_local((detected_player.global_position))

	raycasts[2].force_raycast_update()
	raycasts[2].target_position=to_local((detected_player.global_position-8*transform.y))
	
	for raycast:RayCast2D in raycasts:
		if raycast.is_colliding():
			if raycast.get_collider().is_in_group("player") && look_for_player:
				return true
	return false



		


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		look_for_player = false
		
func _set_color(color:Color)->void:
	collision_shape_2d.debug_color = color


func _on_enter_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		look_for_player= true
