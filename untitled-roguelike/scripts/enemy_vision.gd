extends Area2D

signal player_detected(_is_detected: bool)

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

@export var raycast_1: RayCast2D
@export var raycast_2: RayCast2D
@export var raycast_3: RayCast2D

@export var raycast_holder: Node

var raycasts: Array[RayCast2D] = []
var player: CharacterBody2D


func _ready() -> void:
	raycasts = [raycast_1, raycast_2, raycast_3]

	for raycast in raycasts:
		if raycast == null:
			push_error("Enemy Vision: A RayCast2D reference is missing!")


func _physics_process(delta: float) -> void:
	if not player:
		player_detected.emit(false)

	if player and _is_detected(player):
		player_detected.emit(true)
		player = null


func _is_detected(detected_player: Node2D) -> bool:
	if detected_player != null:
		print("ARRRGHHHH")

		raycasts[0].look_at(detected_player.global_position - 16 * transform.y)
		raycasts[1].look_at(detected_player.global_position)
		raycasts[2].look_at(detected_player.global_position + 16 * transform.y)

	for raycast: RayCast2D in raycasts:
		if raycast.is_colliding():
			if raycast.get_collider().is_in_group("player"):
				return true

	return false

func _on_body_entered(body:Node2D) -> void:
	if body.is_in_group("player"):
		look_for_player= true
		


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		look_for_player = false
		
func _set_color(color:Color)->void:
	collision_shape_2d.debug_color = color
