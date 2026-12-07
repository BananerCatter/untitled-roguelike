class_name Projectile extends CharacterBody2D


@export var sprite: Sprite2D
@export var projectile_data: ProjectileData
var direction: Vector2
var life_timer: Timer
var current_speed: float

func _ready() -> void:
	if !sprite: 
		sprite = Sprite2D.new()
		sprite.texture = projectile_data.sprite
		add_child(sprite)
	life_timer.timeout.connect(queue_free)
	life_timer.start(projectile_data.lifetime)
	direction = direction.normalized()
	current_speed = projectile_data.base_speed

func _physics_process(delta: float) -> void:
	current_speed = move_toward(projectile_data.base_speed, 0, projectile_data.acceleration*delta)
	velocity = direction*current_speed
