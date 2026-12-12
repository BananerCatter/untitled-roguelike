
@icon("res://addons/at-icons/node2d/bullet.svg")
class_name Projectile extends CharacterBody2D


@export var sprite: Sprite2D
@export var projectile_data: ProjectileData
var direction: Vector2
@export var hitbox_template: CollisionShape2D
@export var life_timer: Timer 
var current_speed: float


func _ready() -> void:
	if !sprite: 
		sprite = Sprite2D.new()
		sprite.texture = projectile_data.sprite
		add_child(sprite)
	direction = direction.normalized()
	current_speed = projectile_data.base_speed
	print(current_speed)

func _add_hitbox(hitbox:Hitbox)-> void:
	await ready
	life_timer.start(hitbox.hitbox_lifetime)
	life_timer.timeout.connect(queue_free)
	add_child(hitbox)
	hitbox.hitbox_position = hitbox_template.position
	hitbox.shape = hitbox_template.shape



func _physics_process(delta: float) -> void:
	current_speed = move_toward(current_speed, 0, projectile_data.acceleration*delta)
	position += transform.x *current_speed*delta


func _on_area_2d_body_entered(body: Node2D) -> void:
	queue_free.call_deferred()
