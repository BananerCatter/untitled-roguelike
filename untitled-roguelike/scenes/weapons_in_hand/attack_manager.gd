class_name AttackManager extends Node
@export var weapon: HeldWeapon
@export var heavy_multiplier: float
var character_stats: Stats
var status_effects: Array[PackedScene]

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

func _generate_hitbox(_character_stats: Stats, duration:float, delay:float, _status_effects: Array[PackedScene], damage_buff:float = 1.0, ):
	character_stats = _character_stats
	status_effects = _status_effects
	var hitbox:Hitbox = Hitbox.new (character_stats, duration, weapon.hitbox_shape, weapon.damage, Hitlog.new(), weapon.hitbox_position, status_effects)
	weapon.sprite.add_child(hitbox)
	hitbox.total_damage*=damage_buff
	hitbox.parried.connect(weapon.emit_get_parried)

func _generate_parry(_character_stats: Stats, duration:float, delay:float)-> void:
	await get_tree().create_timer(delay).timeout
	var parry: ParryHitbox = ParryHitbox.new(_character_stats, duration, weapon.parry_shape, weapon.parry_position)
	weapon.pivot_point.add_child(parry)
	parry.rotation = -weapon.sprite.rotation



	
