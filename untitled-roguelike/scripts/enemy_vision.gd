extends Area2D

signal player_detected(_is_detected:bool)

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@export var raycast_1: RayCast2D
@export var raycast_2: RayCast2D
@export var raycast_3: RayCast2D
var raycasts:Array[RayCast2D] = [raycast_1, raycast_2, raycast_3]
var player: CharacterBody2D
@export var raycast_holder: Node


func _physics_process(delta: float) -> void:
	if not player:
		player_detected.emit(false)
		
	if player && _is_detected(player):
		player_detected.emit(true)
		player=null
		
func _is_detected(detected_player:Node2D) -> bool:
	if detected_player != null:
		print("ARRRGHHHH")
		raycasts[1].look_at(detected_player.global_position -16*transform.y)
		raycasts[2].look_at(detected_player.global_position)
		raycasts[3].look_at(detected_player.global_position +16*transform.y)
	for raycast:RayCast2D in raycasts:
		if raycast.is_colliding():
			if raycast.get_collider().is_in_group("player"):
				return true
	return false
