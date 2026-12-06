class_name Hurtbox extends Area2D
var enabled: bool 
@onready var owner_stats: Stats = owner.stats
signal hit_received(damage:float)

func _ready() -> void:
	enabled = true
	monitoring=false
	set_collision_layer_value(1,false)
	set_collision_mask_value(1,false)
	
	match owner_stats.faction:
		Stats.factions.PLAYER:
			set_collision_layer_value(2,true)
		Stats.factions.ENEMY:
			set_collision_layer_value(1,true)
	
func receive_hit(damage:):
	if enabled:
		owner_stats.take_damage(damage)
		hit_received.emit(damage)
	else:
		return
