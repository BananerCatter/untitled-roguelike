class_name Projectile extends CharacterBody2D


@export var sprite: Sprite2D
@export var projectile_data: ProjectileData
var direction: Vector2
@export var hitbox_template: CollisionShape2D
var life_timer: Timer = Timer.new()
var current_speed: float


func _ready() -> void:
	if !sprite: 
		sprite = Sprite2D.new()
		sprite.texture = projectile_data.sprite
		add_child(sprite)
	add_child(life_timer)
	await  get_tree().physics_frame
	life_timer.start(projectile_data.lifetime)
	life_timer.timeout.connect(queue_free)
	direction = direction.normalized()
	current_speed = projectile_data.base_speed
	print(current_speed)

func _add_hitbox(hitbox:Hitbox)-> void:
	hitbox.hitbox_position = hitbox_template.position
	hitbox.shape = hitbox_template.shape


func _physics_process(delta: float) -> void:
	current_speed = move_toward(current_speed, 0, projectile_data.acceleration*delta)
	velocity = direction*current_speed
	move_and_slide()
