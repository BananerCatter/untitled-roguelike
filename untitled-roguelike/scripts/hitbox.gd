class_name Hitbox extends Area2D
var attacker_stats: Stats
var hitbox_lifetime: float
var shape: Shape2D
var hitlog: Hitlog
var weapon_damage: float
var hitbox_position: Vector2
var total_damage: float
var status_effects: Array[PackedScene]
var parryable: bool 
signal parried


func _init(_attacker_stats: Stats, _hitbox_lifetime: float, _shape: Shape2D, _weapon_damage: int, _hitlog:Hitlog, _position: Vector2 = Vector2.ZERO ,_status_effects: Array[PackedScene]= [], _parryable: bool = true) -> void:
	attacker_stats=_attacker_stats
	hitbox_lifetime=_hitbox_lifetime
	shape=_shape
	weapon_damage = _weapon_damage
	hitlog = _hitlog
	hitbox_position = _position
	status_effects = _status_effects
	parryable = _parryable

func _ready():
	monitorable= false
	area_entered.connect(_on_area_entered)
	total_damage = attacker_stats.current_damage+weapon_damage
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
		
	set_collision_layer_value(1,false)
	set_collision_mask_value(1,false)
	
	match attacker_stats.faction:
		Stats.factions.PLAYER:
			set_collision_mask_value(1,true)
		Stats.factions.ENEMY:
			set_collision_mask_value(2,true)
	
	print("Hitbox attacker faction: ", attacker_stats.faction)
	print("Hitbox layer: ", collision_layer)
	print("Hitbox mask: ", collision_mask)

func _on_area_entered(area: Area2D):
	print("Hitbox detected area: ", area.name)
	print("Area script: ", area.get_script())
	print("Has receive_hit: ", area.has_method("receive_hit"))
	
	if area.has_method("parry"):
		area.parry()
		parried.emit()
		queue_free()	
	
	
	if not area.has_method("receive_hit"):
		print("no receive")
		return
	
	var hurbox_owner = area.owner
	if hitlog:
		if hitlog.has_hit(hurbox_owner):
			return
		else:
			hitlog.log_hit(hurbox_owner)
	area.receive_hit(total_damage)
	if not area.has_method("receive_status"):
		return
	print("Hit")
	area.receive_status(status_effects)
	
