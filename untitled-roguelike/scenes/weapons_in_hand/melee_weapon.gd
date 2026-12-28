class_name HeldWeapon extends HeldItem
signal animation_over
signal charge_over
signal parried

@export var pivot_point: Marker2D
@export var hitbox_shape: Shape2D
@export var animation: AnimationPlayer
@export var sprite: Sprite2D
@export var rotation_speed: int 
@export var damage: int
@export var base_texture: Texture2D
@export var swing_texture: Texture2D
var light_attack_animation_array: Array[String] =[]
var heavy_attack_animation_array: Array[String] =[]
var charge_attack_animation_array: Array[String] =[]
@export var weapon_trail_handler: WeaponTrailHandler
var current_anim_index: int =0
var max_item_index: int
 
var item_from: Item
@export var trail_spawn_point: Marker2D
@export var hitbox_template: CollisionShape2D
var owner_stats: Stats
var hitbox_position: Vector2
@export var attack_manager: AttackManager
@export var animation_tree: AnimationTree
@onready var state_machine: AnimationNodeStateMachinePlayback = $AnimationTree.get("parameters/playback")
@export var animation_manager: Node
@export var heavy_mult: float
@export var charge_timer: Timer
var heavy_buff: StatBuff
var charge_mult: float = 0
var status_effects:Array[PackedScene]
const ENCHANTED_SHADER_MATERIAL = preload("uid://886hxm7a06eq")
@export var parry_template: CollisionShape2D
var parry_position:Vector2
var parry_shape:Shape2D


func _ready() -> void:
	hitbox_position = hitbox_template.position
	hitbox_shape = hitbox_template.shape
	parry_position = parry_template.position
	parry_shape = parry_template.shape
	

	for anim:String in animation.get_animation_list():
		if anim.begins_with("LightAttack"):
			light_attack_animation_array.append(anim)
			max_item_index+=1
		if anim.begins_with("HeavyAttack"):
			heavy_attack_animation_array.append(anim)
		if anim.begins_with("Charge"):
			charge_attack_animation_array.append(anim)
		animation_manager.max_anim_index = max_item_index
	if item_from:
		for status in item_from.status_effects:
			status_effects.append(status)
	
		if item_from.enchanted == true:
			sprite.material = ENCHANTED_SHADER_MATERIAL
		else:
			sprite.material = null
	


func on_light_attack():
	attack_manager.attack_type = attack_manager.ATTACK_TYPE.LIGHT_ATTACK
	attack_manager._generate_hitbox(owner_stats, 0.4, 0.1,status_effects)
	animation_manager._on_light_attack()
	
func on_heavy_attack_charge():
	charge_mult = 0.0
	charge_timer.start()
	animation_manager._on_charge()
	

func on_heavy_attack():
	charge_mult = ((charge_timer.wait_time-charge_timer.time_left))/charge_timer.wait_time
	if charge_mult < 0.15:
		charge_mult = 0

	charge_timer.timeout.emit()
	if not charge_timer.is_stopped():
		charge_timer.stop()

	attack_manager._generate_hitbox(owner_stats, 0.5, 0.1, status_effects,heavy_mult+charge_mult)
	animation_manager._on_charge_let_go()

	
func on_parry() -> void:
	attack_manager._generate_parry(owner_stats, 0.7,0.1)
	animation_manager._on_parry()	
	
func _physics_process(_delta: float) -> void:
		if weapon_trail_handler:
			weapon_trail_handler.update_trail(trail_spawn_point.global_position)
		

func _on_animation_player_animation_started(anim_name: StringName) -> void:
	if anim_name in light_attack_animation_array:
		sprite.texture = swing_texture


func _on_charge_timer_timeout() -> void:
	charge_over.emit()
	

func _on_get_parried() -> void:
	animation_manager._on_get_parried()	

func emit_get_parried() -> void:
		print("Should GET parried")
		parried.emit()
