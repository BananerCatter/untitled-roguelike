class_name ParryHitbox extends Area2D
var attacker_stats: Stats
var hitbox_lifetime: float
var shape: Shape2D
var hitlog: Hitlog
var hitbox_position: Vector2



func _init(_attacker_stats:Stats, _hitbox_lifetime:float, _shape: Shape2D, _hitbox_position) -> void:
	attacker_stats = _attacker_stats
	hitbox_lifetime = _hitbox_lifetime
	shape = _shape
	hitbox_position = _hitbox_position

func _ready() -> void:
	monitoring= false

	if hitbox_lifetime > 0.0:
		var new_timer = Timer.new()
		add_child(new_timer)
		new_timer.timeout.connect(queue_free)
		new_timer.call_deferred("start", hitbox_lifetime)
	if shape:
		var collision_shape = CollisionShape2D.new()
		collision_shape.shape = shape
		collision_shape.position = hitbox_position
		add_child(collision_shape)
		collision_shape.debug_color = Color.from_rgba8(0, 229, 0, 255)
		
	set_collision_layer_value(1,false)
	set_collision_mask_value(1,false)
	
	
	match attacker_stats.faction:
		Stats.factions.PLAYER:
			set_collision_layer_value(2,true)

		Stats.factions.ENEMY:
			set_collision_layer_value(1,true)

func parry() -> void:
	print("W PARRY")
