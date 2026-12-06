class_name Projectile extends Node2D

@export var hitbox:Hitbox
@export var lifetime: float
@export var sprite: Texture2D
@export var speed: float
@export var acceleration: float
var life_timer: Timer
func _ready() -> void:
	life_timer.timeout.connect(queue_free)
	life_timer.start(lifetime)
