class_name AttackManager extends Node
@export var weapon: HeldWeapon
@export var heavy_multiplier: float

enum ATTACK_TYPE{
	LIGHT_ATTACK,
	HEAVY_ATTACK,
	COUNTER_ATTACK,
}
var attack_type: ATTACK_TYPE
# Gotta remember to...actually use this 😭
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _generate_hitbox(character_stats: Stats, duration:float, delay:float, damage_buff = 1.0):
	
	await  get_tree().create_timer(delay).timeout
	var hitbox:Hitbox = Hitbox.new (character_stats, duration, weapon.hitbox_shape, weapon.damage, Hitlog.new(), weapon.hitbox_position)
	weapon.sprite.add_child(hitbox)
	


func _on_animation_manager_send_charged_attack(buff_amout: float) -> void:
	var total_hitbox_mult: float = (buff_amout+1.0)*heavy_multiplier
	
