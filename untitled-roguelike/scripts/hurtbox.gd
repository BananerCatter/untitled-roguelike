class_name Hurtbox extends Area2D
var enabled: bool 
@onready var owner_stats: Stats = owner.stats
@onready var owner_status_handler:StatusHandler = owner.status_handler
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
		print("Hurtbox faction: ", owner_stats.faction)
		print("Health before damage: ", owner_stats.health)
		owner_stats.take_damage(damage)
		print("Health after damage: ", owner_stats.health)
		hit_received.emit(damage)
	else:
		return

func enable() -> void:
	enabled = true

func disable() -> void:
	enabled = false

func receive_status(status_effects: Array[PackedScene]) -> void:
	print(status_effects)
	for status:PackedScene in status_effects:
		print("Applied")	
		owner_status_handler.add_status_effect.call_deferred(status.instantiate())
